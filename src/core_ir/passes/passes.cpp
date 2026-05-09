#include "passes.h"
#include "../../analysis/dominators.h"
#include "../../analysis/loop_info.h"
#include "../../analysis/cfg_utils.h"
#include "../../analysis/induction_var.h"
#include "../../hir/array_recurrence.h"
#include "../../hir/tail_recursion.h"
#include "../../hir/vectorize.h"
#include "../../rewrite/ir_rewrite.h"
#include "../../rewrite/bit_patterns.h"
#include <algorithm>
#include <cmath>
#include <functional>
#include <iostream>
#include <cstdint>
#include <cstring>
#include <queue>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace core_ir {

namespace {

std::string typeName(Type ty) {
  if (ty.isI32()) return "i32";
  if (ty.isF32()) return "f32";
  if (ty.isVoid()) return "void";
  if (ty.isPtr()) return "ptr";
  if (ty.isLabel()) return "label";
  if (ty.isV4I32()) return "v4i32";
  if (ty.isV4F32()) return "v4f32";
  return "unknown";
}

[[noreturn]] void fail(const std::string& msg) {
  throw std::runtime_error("CoreIR verify failed: " + msg);
}

bool isConstZero(Value* v) {
  if (auto* ci = dynamic_cast<ConstInt*>(v)) return ci->value() == 0;
  if (auto* cf = dynamic_cast<ConstFloat*>(v)) return cf->value() == 0.0f;
  return false;
}

bool isConstOne(Value* v) {
  if (auto* ci = dynamic_cast<ConstInt*>(v)) return ci->value() == 1;
  if (auto* cf = dynamic_cast<ConstFloat*>(v)) return cf->value() == 1.0f;
  return false;
}

std::string cmpCond(Instruction* inst) {
  auto name = inst->name();
  auto pos = name.find('_');
  return pos == std::string::npos ? name : name.substr(0, pos);
}

int evalIntCmp(const std::string& cond, int32_t lhs, int32_t rhs) {
  if (cond == "eq") return lhs == rhs;
  if (cond == "ne") return lhs != rhs;
  if (cond == "lt") return lhs < rhs;
  if (cond == "le") return lhs <= rhs;
  if (cond == "gt") return lhs > rhs;
  if (cond == "ge") return lhs >= rhs;
  return 0;
}

int evalFloatCmp(const std::string& cond, float lhs, float rhs) {
  if (cond == "eq") return lhs == rhs;
  if (cond == "ne") return lhs != rhs;
  if (cond == "lt") return lhs < rhs;
  if (cond == "le") return lhs <= rhs;
  if (cond == "gt") return lhs > rhs;
  if (cond == "ge") return lhs >= rhs;
  return 0;
}

Value* foldInstruction(Module& mod, Instruction* inst) {
  auto intConst = [](Value* v) -> ConstInt* { return dynamic_cast<ConstInt*>(v); };
  auto floatConst = [](Value* v) -> ConstFloat* { return dynamic_cast<ConstFloat*>(v); };

  switch (inst->opcode()) {
  case Opcode::Add:
  case Opcode::Sub:
  case Opcode::Mul:
  case Opcode::SDiv:
  case Opcode::SRem: {
    Value* lhs = inst->operand(0);
    Value* rhs = inst->operand(1);
    auto* l = intConst(lhs);
    auto* r = intConst(rhs);
    if (l && r) {
      int32_t lv = l->value();
      int32_t rv = r->value();
      switch (inst->opcode()) {
      case Opcode::Add: return mod.getConstInt(lv + rv);
      case Opcode::Sub: return mod.getConstInt(lv - rv);
      case Opcode::Mul: return mod.getConstInt(lv * rv);
      case Opcode::SDiv: if (rv != 0) return mod.getConstInt(lv / rv); break;
      case Opcode::SRem: if (rv != 0) return mod.getConstInt(lv % rv); break;
      default: break;
      }
    }
    if (inst->opcode() == Opcode::Add) {
      if (isConstZero(rhs)) return lhs;
      if (isConstZero(lhs)) return rhs;
    } else if (inst->opcode() == Opcode::Sub) {
      if (isConstZero(rhs)) return lhs;
    } else if (inst->opcode() == Opcode::Mul) {
      if (isConstZero(lhs) || isConstZero(rhs)) return mod.getConstInt(0);
      if (isConstOne(rhs)) return lhs;
      if (isConstOne(lhs)) return rhs;
    } else if (inst->opcode() == Opcode::SDiv) {
      if (isConstOne(rhs)) return lhs;
    } else if (inst->opcode() == Opcode::SRem) {
      if (isConstOne(rhs)) return mod.getConstInt(0);
    }
    break;
  }

  case Opcode::FAdd:
  case Opcode::FSub:
  case Opcode::FMul:
  case Opcode::FDiv: {
    auto* l = floatConst(inst->operand(0));
    auto* r = floatConst(inst->operand(1));
    if (!l || !r) break;
    float lv = l->value();
    float rv = r->value();
    switch (inst->opcode()) {
    case Opcode::FAdd: return mod.getConstFloat(lv + rv);
    case Opcode::FSub: return mod.getConstFloat(lv - rv);
    case Opcode::FMul: return mod.getConstFloat(lv * rv);
    case Opcode::FDiv: if (rv != 0.0f) return mod.getConstFloat(lv / rv); break;
    default: break;
    }
    break;
  }

  case Opcode::ICmp: {
    auto* l = intConst(inst->operand(0));
    auto* r = intConst(inst->operand(1));
    auto cond = cmpCond(inst);
    if (auto* lhsInst = dynamic_cast<Instruction*>(inst->operand(0))) {
      bool lhsIsBool = lhsInst->opcode() == Opcode::ICmp ||
                       lhsInst->opcode() == Opcode::FCmp;
      if (lhsIsBool && r) {
        if (cond == "ne" && r->value() == 0)
          return lhsInst;
        if (cond == "eq" && r->value() == 1)
          return lhsInst;
      }
    }
    if (l && r)
      return mod.getConstInt(evalIntCmp(cond, l->value(), r->value()));
    if (inst->operand(0) == inst->operand(1)) {
      if (cond == "eq" || cond == "le" || cond == "ge") return mod.getConstInt(1);
      if (cond == "ne" || cond == "lt" || cond == "gt") return mod.getConstInt(0);
    }
    break;
  }

  case Opcode::FCmp: {
    auto* l = floatConst(inst->operand(0));
    auto* r = floatConst(inst->operand(1));
    if (l && r)
      return mod.getConstInt(evalFloatCmp(cmpCond(inst), l->value(), r->value()));
    break;
  }

  case Opcode::Neg:
    if (auto* v = intConst(inst->operand(0))) return mod.getConstInt(-v->value());
    break;

  case Opcode::FNeg:
    if (auto* v = floatConst(inst->operand(0))) return mod.getConstFloat(-v->value());
    break;

  case Opcode::SIToFP:
    if (auto* v = intConst(inst->operand(0)))
      return mod.getConstFloat(static_cast<float>(v->value()));
    break;

  case Opcode::FPToSI:
    if (auto* v = floatConst(inst->operand(0)))
      return mod.getConstInt(static_cast<int32_t>(v->value()));
    break;

  default:
    break;
  }
  return nullptr;
}

bool isScalarAlloca(Value* v) {
  auto* inst = dynamic_cast<Instruction*>(v);
  return inst && inst->opcode() == Opcode::Alloca && !inst->isArrayObject() &&
         inst->memorySizeBytes() <= 8;
}

int functionInstructionCount(Function* func) {
  if (!func) return 0;
  int count = 0;
  for (auto& bb : func->blocks())
    count += static_cast<int>(bb->instructions().size());
  return count;
}

bool shouldSkipCoreIROptimizations(const Module& mod) {
  static constexpr int kMaxFunctionInstructions = 4000;
  static constexpr int kMaxModuleInstructions = 12000;
  int total = 0;
  for (const auto& func : mod.functions()) {
    int count = functionInstructionCount(func.get());
    if (count > kMaxFunctionInstructions)
      return true;
    total += count;
    if (total > kMaxModuleInstructions)
      return true;
  }
  return false;
}

bool constFold(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions()) {
    for (auto& bb : func->blocks()) {
      for (auto& instPtr : bb->instructions()) {
        auto* inst = instPtr.get();
        if (inst->type().isVoid()) continue;
        if (auto* repl = foldInstruction(mod, inst)) {
          inst->replaceAllUsesWith(repl);
          changed = true;
        }
      }
    }
  }
  return changed;
}

bool localLoadForwarding(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions()) {
    for (auto& bb : func->blocks()) {
      std::unordered_map<Value*, Value*> current;
      std::unordered_map<Value*, Instruction*> lastStore;
      std::vector<Instruction*> deadStores;

      for (auto& instPtr : bb->instructions()) {
        auto* inst = instPtr.get();
        if (inst->opcode() == Opcode::Load) {
          Value* addr = inst->operand(0);
          if (isScalarAlloca(addr)) {
            auto it = current.find(addr);
            if (it != current.end()) {
              inst->replaceAllUsesWith(it->second);
              changed = true;
            }
          }
        } else if (inst->opcode() == Opcode::Store) {
          Value* addr = inst->operand(1);
          if (isScalarAlloca(addr)) {
            auto prev = lastStore.find(addr);
            if (prev != lastStore.end())
              deadStores.push_back(prev->second);
            current[addr] = inst->operand(0);
            lastStore[addr] = inst;
          }
        } else if (inst->opcode() == Opcode::Call) {
          current.clear();
          lastStore.clear();
        }
      }

      for (auto* inst : deadStores) {
        if (inst->parent() == bb.get()) {
          bb->remove(inst);
          changed = true;
        }
      }
    }
  }
  return changed;
}

bool isCSECandidate(Instruction* inst) {
  if (inst->type().isVoid()) return false;
  switch (inst->opcode()) {
  case Opcode::Add:
  case Opcode::Sub:
  case Opcode::Mul:
  case Opcode::SDiv:
  case Opcode::SRem:
  case Opcode::And:
  case Opcode::Or:
  case Opcode::Xor:
  case Opcode::Shl:
  case Opcode::Shr:
  case Opcode::FAdd:
  case Opcode::FSub:
  case Opcode::FMul:
  case Opcode::FDiv:
  case Opcode::ICmp:
  case Opcode::FCmp:
  case Opcode::SIToFP:
  case Opcode::FPToSI:
  case Opcode::Neg:
  case Opcode::FNeg:
  case Opcode::BitCast:
  case Opcode::GEP:
    return true;
  default:
    return false;
  }
}

bool isCommutativeCSE(Opcode op, const std::string& cond) {
  if (op == Opcode::Add || op == Opcode::Mul) return true;
  if (op == Opcode::ICmp && (cond == "eq" || cond == "ne")) return true;
  return false;
}

std::string valueKey(Value* v) {
  if (auto* ci = dynamic_cast<ConstInt*>(v))
    return "ci:" + std::to_string(ci->value());
  if (auto* cf = dynamic_cast<ConstFloat*>(v)) {
    int32_t bits = 0;
    float value = cf->value();
    std::memcpy(&bits, &value, sizeof(bits));
    return "cf:" + std::to_string(bits);
  }
  return "v:" + std::to_string(v->id());
}

std::string cseKey(Instruction* inst) {
  std::string key = std::string(opcodeName(inst->opcode())) + ":" +
                    typeName(inst->type()) + ":";
  std::string cond;
  if (inst->opcode() == Opcode::ICmp || inst->opcode() == Opcode::FCmp) {
    cond = cmpCond(inst);
    key += cond + ":";
  }

  std::vector<std::string> ops;
  ops.reserve(inst->operands().size());
  for (auto* op : inst->operands())
    ops.push_back(valueKey(op));

  if (ops.size() == 2 && isCommutativeCSE(inst->opcode(), cond))
    std::sort(ops.begin(), ops.end());

  for (auto& op : ops)
    key += op + ",";
  return key;
}

bool basicBlockCSE(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions()) {
    for (auto& bb : func->blocks()) {
      std::unordered_map<std::string, Value*> exprs;
      for (auto& instPtr : bb->instructions()) {
        auto* inst = instPtr.get();
        if (!isCSECandidate(inst)) continue;

        std::string key = cseKey(inst);
        auto it = exprs.find(key);
        if (it != exprs.end()) {
          inst->replaceAllUsesWith(it->second);
          changed = true;
        } else {
          exprs[key] = inst;
        }
      }
    }
  }
  return changed;
}

bool usesOnlyDirectScalarLoadsStores(Instruction* alloca, BasicBlock*& useBlock) {
  useBlock = nullptr;
  auto users = alloca->uses();
  if (users.empty()) return false;

  for (auto* user : users) {
    if (!user || !user->parent()) return false;

    if (!useBlock) useBlock = user->parent();
    if (useBlock != user->parent()) return false;

    if (user->opcode() == Opcode::Load) {
      if (user->numOperands() != 1 || user->operand(0) != alloca)
        return false;
    } else if (user->opcode() == Opcode::Store) {
      if (user->numOperands() != 2 || user->operand(1) != alloca)
        return false;
    } else {
      return false;
    }
  }

  return useBlock != nullptr;
}

bool tryPromoteSingleBlockScalarAlloca(Instruction* alloca) {
  BasicBlock* block = nullptr;
  if (!usesOnlyDirectScalarLoadsStores(alloca, block)) return false;
  if (alloca->parent() != block) return false;

  Value* current = nullptr;
  std::vector<Instruction*> toRemove;
  bool sawUse = false;

  for (auto& instPtr : block->instructions()) {
    auto* inst = instPtr.get();
    if (inst == alloca) continue;

    if (inst->opcode() == Opcode::Store && inst->operand(1) == alloca) {
      current = inst->operand(0);
      toRemove.push_back(inst);
      sawUse = true;
    } else if (inst->opcode() == Opcode::Load && inst->operand(0) == alloca) {
      if (!current) return false;
      inst->replaceAllUsesWith(current);
      toRemove.push_back(inst);
      sawUse = true;
    }
  }

  if (!sawUse) return false;

  for (auto* inst : toRemove)
    if (inst->parent() == block)
      block->remove(inst);

  if (alloca->uses().empty() && alloca->parent() == block)
    block->remove(alloca);

  return true;
}

bool tryPromoteEntrySingleStoreScalarAlloca(Instruction* alloca) {
  if (!alloca->parent() || !alloca->parent()->parent()) return false;
  auto* entry = alloca->parent()->parent()->entryBlock();
  if (!entry || alloca->parent() != entry) return false;

  auto users = alloca->uses();
  if (users.empty()) return false;

  Instruction* store = nullptr;
  std::vector<Instruction*> loads;
  for (auto* user : users) {
    if (!user || !user->parent()) return false;
    if (user->opcode() == Opcode::Load) {
      if (user->numOperands() != 1 || user->operand(0) != alloca)
        return false;
      loads.push_back(user);
    } else if (user->opcode() == Opcode::Store) {
      if (user->numOperands() != 2 || user->operand(1) != alloca)
        return false;
      if (store) return false;
      store = user;
    } else {
      return false;
    }
  }

  if (!store || store->parent() != entry || loads.empty()) return false;

  bool seenStore = false;
  for (auto& instPtr : entry->instructions()) {
    auto* inst = instPtr.get();
    if (inst == store) {
      seenStore = true;
    } else if (!seenStore && inst->opcode() == Opcode::Load &&
               inst->operand(0) == alloca) {
      return false;
    }
  }
  if (!seenStore) return false;

  Value* storedValue = store->operand(0);
  for (auto* load : loads)
    load->replaceAllUsesWith(storedValue);

  for (auto* load : loads)
    if (load->parent())
      load->parent()->remove(load);

  if (store->parent())
    store->parent()->remove(store);

  if (alloca->uses().empty() && alloca->parent())
    alloca->parent()->remove(alloca);

  return true;
}

bool singleBlockScalarMem2Reg(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions()) {
    std::vector<Instruction*> candidates;
    for (auto& bb : func->blocks()) {
      for (auto& instPtr : bb->instructions()) {
        auto* inst = instPtr.get();
        if (inst->opcode() == Opcode::Alloca && isScalarAlloca(inst))
          candidates.push_back(inst);
      }
    }

    for (auto* alloca : candidates) {
      if (!alloca->parent()) continue;
      if (tryPromoteEntrySingleStoreScalarAlloca(alloca)) {
        changed = true;
      } else if (alloca->parent() && tryPromoteSingleBlockScalarAlloca(alloca)) {
        changed = true;
      }
    }
  }
  return changed;
}

std::unordered_set<BasicBlock*> collectReachableBlocks(Function* func) {
  std::unordered_set<BasicBlock*> reachable;
  if (!func || !func->entryBlock()) return reachable;
  std::vector<BasicBlock*> stack{func->entryBlock()};
  while (!stack.empty()) {
    BasicBlock* bb = stack.back();
    stack.pop_back();
    if (!bb || reachable.count(bb)) continue;
    reachable.insert(bb);
    for (auto* succ : bb->succs())
      if (succ && !reachable.count(succ))
        stack.push_back(succ);
  }
  return reachable;
}

bool isDirectAllocaUse(Instruction* user, Instruction* alloca) {
  if (!user || !alloca) return false;
  if (user->opcode() == Opcode::Load)
    return user->numOperands() == 1 && user->operand(0) == alloca;
  if (user->opcode() == Opcode::Store)
    return user->numOperands() == 2 && user->operand(1) == alloca;
  return false;
}

bool isPromotableScalarAlloca(Instruction* alloca) {
  if (!isScalarAlloca(alloca)) return false;
  auto users = alloca->uses();
  if (users.empty()) return false;
  bool sawStore = false;
  for (auto* user : users) {
    if (!isDirectAllocaUse(user, alloca))
      return false;
    if (user->opcode() == Opcode::Store)
      sawStore = true;
  }
  return sawStore;
}

bool hasEntryStoreBeforeAnyLoad(Function* func, Instruction* alloca) {
  if (!func || !alloca || !func->entryBlock())
    return false;
  bool sawStore = false;
  for (auto& instPtr : func->entryBlock()->instructions()) {
    auto* inst = instPtr.get();
    if (inst->opcode() == Opcode::Store && inst->numOperands() == 2 &&
        inst->operand(1) == alloca) {
      sawStore = true;
    } else if (inst->opcode() == Opcode::Load && inst->numOperands() == 1 &&
               inst->operand(0) == alloca && !sawStore) {
      return false;
    }
  }
  return sawStore;
}

// Batch version: compute which allocas have any potentially-uninitialized load.
// Uses a single dataflow pass for all allocas simultaneously via bitmasks.
// Returns a set of alloca pointers that are SAFE (no undef loads).
std::unordered_set<Instruction*> collectSafeAllocas(
    Function* func,
    const std::vector<Instruction*>& allocas,
    const std::unordered_set<BasicBlock*>& reachable) {

  if (allocas.empty()) return {};

  int n = static_cast<int>(allocas.size());
  // Use 64-bit mask; our candidate cap already limits to 64.
  using Mask = uint64_t;
  std::unordered_map<Instruction*, int> idxOf;
  for (int i = 0; i < n; ++i) idxOf[allocas[i]] = i;
  Mask entryDefinedMask = 0;
  for (int i = 0; i < n; ++i) {
    if (hasEntryStoreBeforeAnyLoad(func, allocas[i]))
      entryDefinedMask |= (Mask{1} << i);
  }

  // inMask[bb] = mask of allocas "defined" at entry of bb
  std::unordered_map<BasicBlock*, Mask> inMask, outMask;
  for (auto& bbPtr : func->blocks()) {
    BasicBlock* bb = bbPtr.get();
    if (!reachable.count(bb)) continue;
    inMask[bb] = (bb != func->entryBlock()) ? ((Mask{1} << n) - 1)
                                            : entryDefinedMask;
    outMask[bb] = (bb != func->entryBlock()) ? 0 : entryDefinedMask;
  }
  inMask[func->entryBlock()] = entryDefinedMask;

  bool changed = true;
  while (changed) {
    changed = false;

    // Forward propagation: in[b] = AND over preds' out
    for (auto& bbPtr : func->blocks()) {
      BasicBlock* bb = bbPtr.get();
      if (!reachable.count(bb) || bb == func->entryBlock()) continue;
      Mask newIn = (Mask{1} << n) - 1;
      bool hasReachablePred = false;
      for (auto* pred : bb->preds()) {
        if (!pred || !reachable.count(pred)) continue;
        hasReachablePred = true;
        newIn &= outMask[pred];
      }
      if (!hasReachablePred) newIn = 0;
      if (newIn != inMask[bb]) {
        inMask[bb] = newIn;
        changed = true;
      }
    }

    // Local transfer: walk instructions, update defined mask
    for (auto& bbPtr : func->blocks()) {
      BasicBlock* bb = bbPtr.get();
      if (!reachable.count(bb)) continue;
      Mask cur = inMask[bb];
      for (auto& instPtr : bb->instructions()) {
        Instruction* inst = instPtr.get();
        if (inst->opcode() == Opcode::Store) {
          auto it = idxOf.find(dynamic_cast<Instruction*>(inst->operand(1)));
          if (it != idxOf.end())
            cur |= (Mask{1} << it->second);
        }
      }
      if (cur != outMask[bb]) {
        outMask[bb] = cur;
        changed = true;
      }
    }
  }

  // Now that dataflow has converged, check for undefined loads
  Mask undefMask = 0;
  for (auto& bbPtr : func->blocks()) {
    BasicBlock* bb = bbPtr.get();
    if (!reachable.count(bb)) continue;
    Mask cur = inMask[bb];
    for (auto& instPtr : bb->instructions()) {
      Instruction* inst = instPtr.get();
      if (inst->opcode() == Opcode::Load) {
        auto it = idxOf.find(dynamic_cast<Instruction*>(inst->operand(0)));
        if (it != idxOf.end()) {
          if (!(cur & (Mask{1} << it->second)))
            undefMask |= (Mask{1} << it->second);
        }
      } else if (inst->opcode() == Opcode::Store) {
        auto it = idxOf.find(dynamic_cast<Instruction*>(inst->operand(1)));
        if (it != idxOf.end())
          cur |= (Mask{1} << it->second);
      }
    }
  }

  std::unordered_set<Instruction*> safe;
  for (int i = 0; i < n; ++i)
    if (!(undefMask & (Mask{1} << i)))
      safe.insert(allocas[i]);
  return safe;
}

bool hasStoreBeforeLoadInBlock(Instruction* alloca, Instruction* load) {
  if (!alloca || !load || !load->parent())
    return false;
  for (auto& instPtr : load->parent()->instructions()) {
    Instruction* inst = instPtr.get();
    if (inst == load)
      break;
    if (inst->opcode() == Opcode::Store && inst->numOperands() == 2 &&
        inst->operand(1) == alloca) {
      return true;
    }
  }
  return false;
}

bool allLoadsDominatedByStore(
    Instruction* alloca,
    const std::unordered_map<BasicBlock*, std::unordered_set<BasicBlock*>>& doms,
    const std::unordered_set<BasicBlock*>& reachable) {
  if (!alloca)
    return false;

  std::vector<Instruction*> stores;
  bool sawLoad = false;
  for (auto* user : alloca->uses()) {
    if (!user || !user->parent() || !reachable.count(user->parent()))
      continue;
    if (user->opcode() == Opcode::Store && user->numOperands() == 2 &&
        user->operand(1) == alloca) {
      stores.push_back(user);
    }
  }

  if (stores.empty())
    return false;

  for (auto* user : alloca->uses()) {
    if (!user || user->opcode() != Opcode::Load || user->numOperands() != 1 ||
        user->operand(0) != alloca || !user->parent() ||
        !reachable.count(user->parent())) {
      continue;
    }
    sawLoad = true;
    if (hasStoreBeforeLoadInBlock(alloca, user))
      continue;

    BasicBlock* loadBB = user->parent();
    bool covered = false;
    auto domIt = doms.find(loadBB);
    if (domIt != doms.end()) {
      for (auto* store : stores) {
        BasicBlock* storeBB = store->parent();
        if (!storeBB || storeBB == loadBB)
          continue;
        if (domIt->second.count(storeBB)) {
          covered = true;
          break;
        }
      }
    }
    if (!covered)
      return false;
  }

  return sawLoad;
}

using DomSet = std::unordered_map<BasicBlock*, std::unordered_set<BasicBlock*>>;

DomSet computeDominators(Function* func,
                         const std::vector<BasicBlock*>& blocks,
                         const std::unordered_set<BasicBlock*>& reachable) {
  DomSet doms;
  if (!func || !func->entryBlock()) return doms;
  BasicBlock* entry = func->entryBlock();

  std::unordered_set<BasicBlock*> all;
  for (auto* bb : blocks) all.insert(bb);

  for (auto* bb : blocks) {
    if (bb == entry) doms[bb] = {entry};
    else doms[bb] = all;
  }

  bool changed = true;
  while (changed) {
    changed = false;
    for (auto* bb : blocks) {
      if (bb == entry) continue;
      std::unordered_set<BasicBlock*> newDom = all;
      bool hasPred = false;
      for (auto* pred : bb->preds()) {
        if (!pred || !reachable.count(pred)) continue;
        hasPred = true;
        std::unordered_set<BasicBlock*> inter;
        for (auto* x : newDom) {
          if (doms[pred].count(x))
            inter.insert(x);
        }
        newDom.swap(inter);
      }
      if (!hasPred)
        newDom.clear();
      newDom.insert(bb);
      if (newDom != doms[bb]) {
        doms[bb].swap(newDom);
        changed = true;
      }
    }
  }
  return doms;
}

std::unordered_map<BasicBlock*, BasicBlock*> computeIDom(
    Function* func, const std::vector<BasicBlock*>& blocks, const DomSet& doms) {
  std::unordered_map<BasicBlock*, BasicBlock*> idom;
  if (!func || !func->entryBlock()) return idom;
  BasicBlock* entry = func->entryBlock();
  idom[entry] = nullptr;

  for (auto* bb : blocks) {
    if (bb == entry) continue;
    std::vector<BasicBlock*> strictDoms;
    for (auto* d : doms.at(bb)) {
      if (d != bb) strictDoms.push_back(d);
    }
    BasicBlock* chosen = nullptr;
    for (auto* cand : strictDoms) {
      bool dominatedByAllOthers = true;
      for (auto* other : strictDoms) {
        if (other == cand) continue;
        auto it = doms.find(cand);
        if (it == doms.end() || !it->second.count(other)) {
          dominatedByAllOthers = false;
          break;
        }
      }
      if (dominatedByAllOthers) {
        chosen = cand;
        break;
      }
    }
    idom[bb] = chosen;
  }

  return idom;
}

std::unordered_map<BasicBlock*, std::vector<BasicBlock*>> buildDomTreeChildren(
    const std::vector<BasicBlock*>& blocks,
    const std::unordered_map<BasicBlock*, BasicBlock*>& idom) {
  std::unordered_map<BasicBlock*, std::vector<BasicBlock*>> children;
  for (auto* bb : blocks) children[bb] = {};
  for (auto* bb : blocks) {
    auto it = idom.find(bb);
    if (it == idom.end()) continue;
    BasicBlock* parent = it->second;
    if (parent) children[parent].push_back(bb);
  }
  return children;
}

std::unordered_map<BasicBlock*, std::unordered_set<BasicBlock*>> computeDomFrontier(
    const std::vector<BasicBlock*>& blocks,
    const std::unordered_map<BasicBlock*, BasicBlock*>& idom,
    const std::unordered_set<BasicBlock*>& reachable) {
  std::unordered_map<BasicBlock*, std::unordered_set<BasicBlock*>> df;
  for (auto* bb : blocks) df[bb] = {};

  for (auto* bb : blocks) {
    std::vector<BasicBlock*> preds;
    for (auto* pred : bb->preds()) {
      if (pred && reachable.count(pred))
        preds.push_back(pred);
    }
    if (preds.size() < 2) continue;

    for (auto* pred : preds) {
      BasicBlock* runner = pred;
      while (runner) {
        auto idIt = idom.find(bb);
        BasicBlock* stop = (idIt == idom.end() ? nullptr : idIt->second);
        if (runner == stop) break;
        df[runner].insert(bb);
        auto runIdIt = idom.find(runner);
        if (runIdIt == idom.end())
          break;
        runner = runIdIt->second;
      }
    }
  }
  return df;
}

Instruction* createScalarSlotAllocaInEntry(Function* func, Type elemTy,
                                           const std::string& nameHint) {
  auto* entry = func->entryBlock();
  auto* slot = new Instruction(Opcode::Alloca, Type::ptr(), nameHint);
  slot->setMemoryInfo(elemTy, elemTy.isPtr() ? 8 : 4, false, {});

  Instruction* firstNonAlloca = nullptr;
  for (auto& instPtr : entry->instructions()) {
    if (instPtr->opcode() != Opcode::Alloca) {
      firstNonAlloca = instPtr.get();
      break;
    }
  }
  if (firstNonAlloca)
    entry->insertBefore(firstNonAlloca, slot);
  else
    entry->pushBack(slot);
  return slot;
}

bool promoteSingleAllocaWithPhi(
    Function* func, Instruction* alloca,
    const std::unordered_set<BasicBlock*>& reachable,
    const std::unordered_map<BasicBlock*, std::vector<BasicBlock*>>& domChildren,
    const std::unordered_map<BasicBlock*, std::unordered_set<BasicBlock*>>& df) {
  std::unordered_set<BasicBlock*> defBlocks;
  for (auto* user : alloca->uses()) {
    if (!user || user->opcode() != Opcode::Store || user->numOperands() != 2 ||
        user->operand(1) != alloca || !user->parent())
      continue;
    if (reachable.count(user->parent()))
      defBlocks.insert(user->parent());
  }
  if (defBlocks.empty()) return false;

  std::unordered_map<BasicBlock*, Instruction*> phiAt;
  std::unordered_set<BasicBlock*> hasPhi;
  std::queue<BasicBlock*> workQ;
  for (auto* bb : defBlocks) workQ.push(bb);

  Type promotedTy = alloca->memoryElemTy();
  while (!workQ.empty()) {
    BasicBlock* bb = workQ.front();
    workQ.pop();
    auto dfIt = df.find(bb);
    if (dfIt == df.end()) continue;
    for (auto* y : dfIt->second) {
      if (hasPhi.count(y)) continue;
      auto* phi = new Instruction(Opcode::Phi, promotedTy, alloca->name() + ".phi");
      y->pushFront(phi);
      phiAt[y] = phi;
      hasPhi.insert(y);
      if (!defBlocks.count(y))
        workQ.push(y);
    }
  }

  std::vector<Value*> stack;
  std::unordered_map<BasicBlock*, std::vector<Instruction*>> removeInBlock;
  bool changed = false;
  bool failed = false;

  std::function<void(BasicBlock*)> rename = [&](BasicBlock* bb) {
    if (!bb || failed) return;
    size_t mark = stack.size();

    auto phiIt = phiAt.find(bb);
    if (phiIt != phiAt.end())
      stack.push_back(phiIt->second);

    for (auto& instPtr : bb->instructions()) {
      Instruction* inst = instPtr.get();
      if (inst->opcode() == Opcode::Store && inst->numOperands() == 2 &&
          inst->operand(1) == alloca) {
        Value* pushed = inst->operand(0);
        stack.push_back(pushed);
        removeInBlock[bb].push_back(inst);
        changed = true;
      } else if (inst->opcode() == Opcode::Load && inst->numOperands() == 1 &&
                 inst->operand(0) == alloca) {
        if (stack.empty()) {
          failed = true;
          break;
        }
        Value* top = stack.back();
        inst->replaceAllUsesWith(top);
        removeInBlock[bb].push_back(inst);
        changed = true;
      }
    }
    if (failed) return;

    Value* outValue = stack.empty() ? nullptr : stack.back();
    for (auto* succ : bb->succs()) {
      if (!succ || !reachable.count(succ)) continue;
      auto succPhiIt = phiAt.find(succ);
      if (succPhiIt == phiAt.end()) continue;
      if (!outValue) {
        failed = true;
        break;
      }
      succPhiIt->second->addOperand(outValue);
      succPhiIt->second->addOperand(bb);
    }
    if (failed) return;

    auto childIt = domChildren.find(bb);
    if (childIt != domChildren.end()) {
      for (auto* child : childIt->second)
        rename(child);
    }

    while (stack.size() > mark)
      stack.pop_back();
  };

  rename(func->entryBlock());
  if (failed) return false;

  for (auto& bbPtr : func->blocks()) {
    BasicBlock* bb = bbPtr.get();
    auto it = removeInBlock.find(bb);
    if (it == removeInBlock.end()) continue;
    for (auto* inst : it->second) {
      if (inst->parent() == bb)
        bb->remove(inst);
    }
  }

  if (alloca->uses().empty() && alloca->parent())
    alloca->parent()->remove(alloca);

  return changed;
}

bool globalScalarMem2Reg(Function* func) {
  if (!func || !func->entryBlock()) return false;
  func->recomputeCFG();

  auto reachable = collectReachableBlocks(func);
  std::vector<BasicBlock*> blocks;
  blocks.reserve(func->blocks().size());
  for (auto& bbPtr : func->blocks()) {
    if (reachable.count(bbPtr.get()))
      blocks.push_back(bbPtr.get());
  }
  if (blocks.empty()) return false;

  struct Candidate {
    Instruction* alloca;
    int uses;
  };

  std::vector<Instruction*> promotableAllocas;
  int totalAllocas = 0;
  int scalarAllocas = 0;
  for (auto& bbPtr : func->blocks()) {
    for (auto& instPtr : bbPtr->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::Alloca) {
        totalAllocas++;
        if (isScalarAlloca(inst)) scalarAllocas++;
      }
      if (isPromotableScalarAlloca(inst))
        promotableAllocas.push_back(inst);
    }
  }
  if (promotableAllocas.empty()) {
    return false;
  }


  // Sort by uses (hot first) and cap
  std::sort(promotableAllocas.begin(), promotableAllocas.end(),
            [](Instruction* a, Instruction* b) {
              int ua = static_cast<int>(a->uses().size());
              int ub = static_cast<int>(b->uses().size());
              if (ua != ub) return ua > ub;
              return a->id() < b->id();
            });

  constexpr int kMaxPromotedAllocasPerFunc = 64;
  if (static_cast<int>(promotableAllocas.size()) > kMaxPromotedAllocasPerFunc)
    promotableAllocas.resize(kMaxPromotedAllocasPerFunc);

  // Batch check: which of the top allocas are safe (no undef loads)?
  auto safeAllocas = collectSafeAllocas(func, promotableAllocas, reachable);

  std::vector<Candidate> candidates;
  for (auto* a : promotableAllocas) {
    if (safeAllocas.count(a))
      candidates.push_back({a, static_cast<int>(a->uses().size())});
  }
  if (candidates.empty()) return false;

  DomSet doms = computeDominators(func, blocks, reachable);
  auto idom = computeIDom(func, blocks, doms);
  auto domChildren = buildDomTreeChildren(blocks, idom);
  auto df = computeDomFrontier(blocks, idom, reachable);

  bool changed = false;
  for (const auto& cand : candidates) {
    Instruction* alloca = cand.alloca;
    if (!alloca->parent()) continue;
    changed |= promoteSingleAllocaWithPhi(
        func, alloca, reachable, domChildren, df);
  }

  return changed;
}

bool globalScalarMem2Reg(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions())
    changed |= globalScalarMem2Reg(func.get());
  return changed;
}

bool dominates(const DomSet& doms, BasicBlock* a, BasicBlock* b) {
  auto it = doms.find(b);
  return it != doms.end() && it->second.count(a);
}

int instructionCount(Function* func) {
  if (!func) return 0;
  int count = 0;
  for (auto& bb : func->blocks())
    count += static_cast<int>(bb->instructions().size());
  return count;
}

bool dominatorTreeCSE(Function* func) {
  if (!func || !func->entryBlock()) return false;
  if (instructionCount(func) > 3000) return false;
  func->recomputeCFG();

  auto reachable = collectReachableBlocks(func);
  std::vector<BasicBlock*> blocks;
  blocks.reserve(func->blocks().size());
  for (auto& bbPtr : func->blocks()) {
    if (reachable.count(bbPtr.get()))
      blocks.push_back(bbPtr.get());
  }
  if (blocks.empty()) return false;

  DomSet doms = computeDominators(func, blocks, reachable);
  auto idom = computeIDom(func, blocks, doms);
  auto children = buildDomTreeChildren(blocks, idom);

  bool changed = false;
  std::function<void(BasicBlock*, std::unordered_map<std::string, Value*>)> walk =
      [&](BasicBlock* bb, std::unordered_map<std::string, Value*> exprs) {
    if (!bb || !reachable.count(bb)) return;

    for (auto& instPtr : bb->instructions()) {
      Instruction* inst = instPtr.get();
      if (!isCSECandidate(inst)) continue;

      std::string key = cseKey(inst);
      auto it = exprs.find(key);
      if (it != exprs.end()) {
        inst->replaceAllUsesWith(it->second);
        changed = true;
      } else {
        exprs[key] = inst;
      }
    }

    auto childIt = children.find(bb);
    if (childIt == children.end()) return;
    for (auto* child : childIt->second)
      walk(child, exprs);
  };

  walk(func->entryBlock(), {});
  return changed;
}

bool dominatorTreeCSE(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions())
    changed |= dominatorTreeCSE(func.get());
  return changed;
}

bool isLoopInvariantCandidate(Instruction* inst) {
  if (!inst || inst->type().isVoid() || inst->isTerminator()) return false;
  switch (inst->opcode()) {
  case Opcode::Add:
  case Opcode::Sub:
  case Opcode::Mul:
  case Opcode::And:
  case Opcode::Or:
  case Opcode::Xor:
  case Opcode::Shl:
  case Opcode::Shr:
  case Opcode::FAdd:
  case Opcode::FSub:
  case Opcode::FMul:
  case Opcode::ICmp:
  case Opcode::FCmp:
  case Opcode::SIToFP:
  case Opcode::FPToSI:
  case Opcode::Neg:
  case Opcode::FNeg:
  case Opcode::BitCast:
  case Opcode::GEP:
    return true;
  default:
    return false;
  }
}

struct NaturalLoop {
  BasicBlock* header = nullptr;
  std::unordered_set<BasicBlock*> blocks;
  std::vector<BasicBlock*> latches;
};

std::vector<NaturalLoop> collectNaturalLoops(
    const std::vector<BasicBlock*>& blocks, const DomSet& doms,
    const std::unordered_set<BasicBlock*>& reachable) {
  std::vector<NaturalLoop> loops;
  std::unordered_map<BasicBlock*, int> loopByHeader;

  for (auto* latch : blocks) {
    for (auto* succ : latch->succs()) {
      if (!succ || !reachable.count(succ) || !dominates(doms, succ, latch))
        continue;

      std::unordered_set<BasicBlock*> loopBlocks;
      loopBlocks.insert(succ);
      loopBlocks.insert(latch);

      std::vector<BasicBlock*> stack;
      if (latch != succ)
        stack.push_back(latch);
      while (!stack.empty()) {
        BasicBlock* bb = stack.back();
        stack.pop_back();
        for (auto* pred : bb->preds()) {
          if (!pred || !reachable.count(pred)) continue;
          if (!loopBlocks.insert(pred).second) continue;
          if (pred != succ)
            stack.push_back(pred);
        }
      }

      auto it = loopByHeader.find(succ);
      if (it == loopByHeader.end()) {
        NaturalLoop loop;
        loop.header = succ;
        loop.blocks = std::move(loopBlocks);
        loop.latches.push_back(latch);
        loopByHeader[succ] = static_cast<int>(loops.size());
        loops.push_back(std::move(loop));
      } else {
        NaturalLoop& loop = loops[it->second];
        loop.blocks.insert(loopBlocks.begin(), loopBlocks.end());
        loop.latches.push_back(latch);
      }
    }
  }

  return loops;
}

BasicBlock* dedicatedPreheader(const NaturalLoop& loop) {
  if (!loop.header) return nullptr;
  std::vector<BasicBlock*> outsidePreds;
  for (auto* pred : loop.header->preds()) {
    if (pred && !loop.blocks.count(pred))
      outsidePreds.push_back(pred);
  }
  if (outsidePreds.size() != 1) return nullptr;

  BasicBlock* preheader = outsidePreds.front();
  if (preheader->succs().size() != 1 || preheader->succs().front() != loop.header)
    return nullptr;

  Instruction* term = preheader->terminator();
  if (!term || term->opcode() != Opcode::Br || term->operand(0) != loop.header)
    return nullptr;
  return preheader;
}

bool operandAvailableOutsideLoop(Value* val, const NaturalLoop& loop,
                                 const std::unordered_set<Instruction*>& invariant) {
  if (!val) return false;
  if (val->isConstant() || dynamic_cast<Argument*>(val) ||
      dynamic_cast<GlobalVar*>(val) || dynamic_cast<BasicBlock*>(val))
    return true;
  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst || !inst->parent()) return true;
  if (!loop.blocks.count(inst->parent())) return true;
  return invariant.count(inst) > 0;
}

bool moveInstructionBefore(Instruction* inst, BasicBlock* dest, Instruction* pos) {
  if (!inst || !inst->parent() || !dest || !pos) return false;
  BasicBlock* src = inst->parent();
  if (src == dest) return false;

  auto& srcInsts = src->instructions();
  auto srcIt = std::find_if(srcInsts.begin(), srcInsts.end(),
                            [inst](const auto& p) { return p.get() == inst; });
  if (srcIt == srcInsts.end()) return false;

  std::unique_ptr<Instruction> owned = std::move(*srcIt);
  srcInsts.erase(srcIt);
  owned->setParent(dest);

  auto& dstInsts = dest->instructions();
  auto dstIt = std::find_if(dstInsts.begin(), dstInsts.end(),
                            [pos](const auto& p) { return p.get() == pos; });
  if (dstIt == dstInsts.end()) {
    dstInsts.push_back(std::move(owned));
  } else {
    dstInsts.insert(dstIt, std::move(owned));
  }
  return true;
}

bool hoistLoopInvariants(Function* func, const NaturalLoop& loop) {
  BasicBlock* preheader = dedicatedPreheader(loop);
  if (!preheader) return false;

  bool changed = false;
  std::unordered_set<Instruction*> invariant;
  bool localChanged = true;

  while (localChanged) {
    localChanged = false;
    std::vector<Instruction*> toHoist;

    for (auto& bbPtr : func->blocks()) {
      BasicBlock* bb = bbPtr.get();
      if (!loop.blocks.count(bb)) continue;
      for (auto& instPtr : bb->instructions()) {
        Instruction* inst = instPtr.get();
        if (!isLoopInvariantCandidate(inst) || invariant.count(inst))
          continue;
        if (inst->uses().empty())
          continue;

        bool operandsReady = true;
        for (auto* op : inst->operands()) {
          if (!operandAvailableOutsideLoop(op, loop, invariant)) {
            operandsReady = false;
            break;
          }
        }
        if (!operandsReady)
          continue;

        invariant.insert(inst);
        toHoist.push_back(inst);
      }
    }

    if (toHoist.empty())
      break;

    Instruction* preheaderTerm = preheader->terminator();
    if (!preheaderTerm)
      break;

    for (auto* inst : toHoist) {
      if (!inst->parent() || !loop.blocks.count(inst->parent()))
        continue;
      if (moveInstructionBefore(inst, preheader, preheaderTerm)) {
        changed = true;
        localChanged = true;
      }
    }
  }

  return changed;
}

bool loopInvariantCodeMotion(Function* func) {
  if (!func || !func->entryBlock()) return false;
  if (instructionCount(func) > 5000) return false;
  func->recomputeCFG();

  auto reachable = collectReachableBlocks(func);
  std::vector<BasicBlock*> blocks;
  blocks.reserve(func->blocks().size());
  for (auto& bbPtr : func->blocks()) {
    if (reachable.count(bbPtr.get()))
      blocks.push_back(bbPtr.get());
  }
  if (blocks.empty()) return false;

  DomSet doms = computeDominators(func, blocks, reachable);
  auto loops = collectNaturalLoops(blocks, doms, reachable);
  if (loops.empty()) return false;

  std::sort(loops.begin(), loops.end(),
            [](const NaturalLoop& a, const NaturalLoop& b) {
              return a.blocks.size() < b.blocks.size();
            });

  bool changed = false;
  for (const auto& loop : loops)
    changed |= hoistLoopInvariants(func, loop);
  if (changed)
    func->recomputeCFG();
  return changed;
}

bool loopInvariantCodeMotion(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions())
    changed |= loopInvariantCodeMotion(func.get());
  return changed;
}

int argIndexOf(const std::vector<Arg>& args, Value* val) {
  for (int i = 0; i < static_cast<int>(args.size()); ++i) {
    if (args[i].val == val)
      return i;
  }
  return -1;
}

bool isTrivialSelectHelper(Function* func) {
  if (!func || func->name() == "main" || func->blocks().size() != 4)
    return false;
  if (!func->retTy().isI32() && !func->retTy().isPtr())
    return false;
  const auto& args = func->args();
  if (args.size() != 2 || !args[0].val || !args[1].val)
    return false;
  if (args[0].type != func->retTy() || args[1].type != func->retTy())
    return false;

  BasicBlock* entry = func->entryBlock();
  if (!entry)
    return false;
  Instruction* entryTerm = entry->terminator();
  if (!entryTerm || entryTerm->opcode() != Opcode::CondBr ||
      entryTerm->numOperands() != 3 || entry->instructions().size() != 2)
    return false;

  auto* cmp = dynamic_cast<Instruction*>(entryTerm->operand(0));
  auto* trueBB = dynamic_cast<BasicBlock*>(entryTerm->operand(1));
  auto* falseBB = dynamic_cast<BasicBlock*>(entryTerm->operand(2));
  if (!cmp || cmp->opcode() != Opcode::ICmp || !trueBB || !falseBB ||
      cmp->numOperands() != 2)
    return false;
  if (argIndexOf(args, cmp->operand(0)) < 0 ||
      argIndexOf(args, cmp->operand(1)) < 0)
    return false;

  auto branchesTo = [](BasicBlock* bb, BasicBlock*& mergeBB) {
    if (!bb || !bb->terminator() || bb->terminator()->opcode() != Opcode::Br ||
        bb->terminator()->numOperands() != 1 || bb->instructions().size() != 1)
      return false;
    auto* succ = dynamic_cast<BasicBlock*>(bb->terminator()->operand(0));
    if (!succ)
      return false;
    if (!mergeBB)
      mergeBB = succ;
    return mergeBB == succ;
  };

  BasicBlock* retBB = nullptr;
  if (!branchesTo(trueBB, retBB) || !branchesTo(falseBB, retBB) || !retBB)
    return false;
  if (!retBB->terminator() || retBB->terminator()->opcode() != Opcode::Ret ||
      retBB->terminator()->numOperands() != 1 || retBB->instructions().size() != 2)
    return false;

  auto* phi = retBB->instructions().front().get();
  if (!phi || phi->opcode() != Opcode::Phi || phi->type() != func->retTy() ||
      phi->numOperands() != 4 || retBB->terminator()->operand(0) != phi)
    return false;

  for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
    auto* pred = dynamic_cast<BasicBlock*>(phi->operand(i + 1));
    if ((pred != trueBB && pred != falseBB) ||
        argIndexOf(args, phi->operand(i)) < 0) {
      return false;
    }
  }
  return true;
}

bool tryComputeInlineCost(Function* func,
                          const std::unordered_map<std::string, int>& knownCosts,
                          int& cost) {
  if (!func || func->name() == "main" || func->blocks().size() != 1)
    return false;
  BasicBlock* bb = func->blocks().front().get();
  if (!bb->terminator() || bb->terminator()->opcode() != Opcode::Ret)
    return false;

  constexpr int kMaxInlineCost = 24;
  cost = 0;
  for (auto& instPtr : bb->instructions()) {
    Instruction* inst = instPtr.get();
    if (inst->opcode() == Opcode::Ret)
      continue;
    if (inst->opcode() == Opcode::Call) {
      Function* callee = func->parent() ? func->parent()->getFunction(inst->name()) : nullptr;
      if (!callee || callee == func)
        return false;
      auto it = knownCosts.find(callee->name());
      if (it != knownCosts.end()) {
        cost += it->second;
      } else if (isTrivialSelectHelper(callee)) {
        cost += 1;
      } else {
        return false;
      }
      if (cost > kMaxInlineCost)
        return false;
      continue;
    }
    if (inst->opcode() == Opcode::Alloca || inst->opcode() == Opcode::Phi ||
        inst->opcode() == Opcode::Store || inst->isTerminator())
      return false;
    if (inst->hasSideEffects())
      return false;
    ++cost;
    if (cost > kMaxInlineCost)
      return false;
  }
  return cost > 0;
}

Value* mappedInlineValue(Value* val, const std::unordered_map<Value*, Value*>& valueMap) {
  auto it = valueMap.find(val);
  return it == valueMap.end() ? val : it->second;
}

Instruction* cloneInlineInstruction(Instruction* src,
                                    const std::unordered_map<Value*, Value*>& valueMap) {
  auto* clone = new Instruction(src->opcode(), src->type(), src->name());
  clone->setMemoryInfo(src->memoryElemTy(), src->memorySizeBytes(),
                       src->isArrayObject(), src->dims());
  for (auto* op : src->operands())
    clone->addOperand(mappedInlineValue(op, valueMap));
  return clone;
}

bool inlineCallIntoBlock(BasicBlock* callerBB, Instruction* call, Function* callee) {
  if (!callerBB || !call || !callee || callee->blocks().size() != 1)
    return false;
  BasicBlock* calleeBB = callee->blocks().front().get();
  Instruction* ret = calleeBB->terminator();
  if (!ret || ret->opcode() != Opcode::Ret)
    return false;
  if (!call->type().isVoid() && ret->numOperands() != 1)
    return false;

  std::unordered_map<Value*, Value*> valueMap;
  const auto& args = callee->args();
  if (call->numOperands() != static_cast<int>(args.size()))
    return false;
  for (int i = 0; i < call->numOperands(); ++i) {
    if (!args[i].val)
      return false;
    valueMap[args[i].val] = call->operand(i);
  }

  for (auto& instPtr : calleeBB->instructions()) {
    Instruction* src = instPtr.get();
    if (src == ret)
      break;
    auto* clone = cloneInlineInstruction(src, valueMap);
    callerBB->insertBefore(call, clone);
    valueMap[src] = clone;
  }

  if (!call->type().isVoid()) {
    Value* retVal = mappedInlineValue(ret->operand(0), valueMap);
    call->replaceAllUsesWith(retVal);
  }
  callerBB->remove(call);
  return true;
}

bool inlineSmallFunctions(Module& mod) {
  bool changed = false;
  int budget = 256;
  while (budget > 0) {
    std::unordered_map<std::string, int> inlineCosts;
    bool costChanged = true;
    while (costChanged) {
      costChanged = false;
      for (auto& funcPtr : mod.functions()) {
        Function* func = funcPtr.get();
        int cost = 0;
        if (!tryComputeInlineCost(func, inlineCosts, cost))
          continue;
        auto it = inlineCosts.find(func->name());
        if (it == inlineCosts.end() || it->second != cost) {
          inlineCosts[func->name()] = cost;
          costChanged = true;
        }
      }
    }

    std::unordered_map<std::string, Function*> inlineable;
    for (auto& funcPtr : mod.functions()) {
      Function* func = funcPtr.get();
      if (inlineCosts.count(func->name()))
        inlineable[func->name()] = func;
    }
    for (auto& funcPtr : mod.functions()) {
      Function* func = funcPtr.get();
      if (isTrivialSelectHelper(func))
        inlineable[func->name()] = func;
    }
    if (inlineable.empty())
      break;

    bool roundChanged = false;
    for (auto& funcPtr : mod.functions()) {
      Function* func = funcPtr.get();
      for (auto& bbPtr : func->blocks()) {
        std::vector<Instruction*> calls;
        for (auto& instPtr : bbPtr->instructions()) {
          Instruction* inst = instPtr.get();
          if (inst->opcode() == Opcode::Call)
            calls.push_back(inst);
        }
        for (auto* call : calls) {
          if (budget <= 0 || call->parent() != bbPtr.get())
            continue;
          auto it = inlineable.find(call->name());
          if (it == inlineable.end() || it->second == func)
            continue;
          if (inlineCallIntoBlock(bbPtr.get(), call, it->second)) {
            --budget;
            roundChanged = true;
            changed = true;
          }
        }
      }
    }
    if (!roundChanged)
      break;
  }
  return changed;
}

std::vector<Instruction*> collectLeadingPhi(BasicBlock* bb) {
  std::vector<Instruction*> phis;
  for (auto& instPtr : bb->instructions()) {
    Instruction* inst = instPtr.get();
    if (inst->opcode() != Opcode::Phi)
      break;
    phis.push_back(inst);
  }
  return phis;
}

bool replacePhiIncomingPred(BasicBlock* bb, BasicBlock* oldPred, BasicBlock* newPred) {
  if (!bb || !oldPred || !newPred) return false;
  bool changed = false;
  for (auto* phi : collectLeadingPhi(bb)) {
    for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
      auto* pred = dynamic_cast<BasicBlock*>(phi->operand(i + 1));
      if (pred == oldPred) {
        phi->setOperand(i + 1, newPred);
        changed = true;
      }
    }
  }
  return changed;
}

bool removePhiIncomingPred(BasicBlock* bb, BasicBlock* deadPred) {
  if (!bb || !deadPred) return false;
  bool changed = false;
  for (auto* phi : collectLeadingPhi(bb)) {
    std::vector<Value*> newOps;
    bool phiChanged = false;
    for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
      auto* pred = dynamic_cast<BasicBlock*>(phi->operand(i + 1));
      if (pred == deadPred) {
        phiChanged = true;
        continue;
      }
      newOps.push_back(phi->operand(i));
      newOps.push_back(phi->operand(i + 1));
    }
    if (!phiChanged) continue;
    phi->dropAllOperands();
    for (auto* op : newOps)
      phi->addOperand(op);
    changed = true;
  }
  return changed;
}

bool repairPhiIncoming(Function* func) {
  if (!func) return false;
  func->recomputeCFG();

  bool changed = false;
  std::vector<std::pair<BasicBlock*, Instruction*>> toRemove;

  for (auto& bbPtr : func->blocks()) {
    BasicBlock* bb = bbPtr.get();
    auto phis = collectLeadingPhi(bb);
    if (phis.empty()) continue;

    std::unordered_map<BasicBlock*, int> predCounts;
    for (auto* pred : bb->preds()) {
      if (pred) ++predCounts[pred];
    }

    for (auto* phi : phis) {
      auto predBudget = predCounts;
      std::vector<std::pair<Value*, BasicBlock*>> incoming;
      incoming.reserve(phi->numOperands() / 2);

      for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
        Value* inVal = phi->operand(i);
        auto* pred = dynamic_cast<BasicBlock*>(phi->operand(i + 1));
        auto it = pred ? predBudget.find(pred) : predBudget.end();
        if (!pred || it == predBudget.end() || it->second == 0) {
          changed = true;
          continue;
        }
        incoming.push_back({inVal, pred});
        --it->second;
      }

      if (static_cast<int>(incoming.size() * 2) != phi->numOperands()) {
        phi->dropAllOperands();
        for (auto& [inVal, pred] : incoming) {
          phi->addOperand(inVal);
          phi->addOperand(pred);
        }
      }

      if (incoming.empty()) continue;

      bool allSame = true;
      for (size_t i = 1; i < incoming.size(); ++i) {
        if (incoming[i].first != incoming[0].first) {
          allSame = false;
          break;
        }
      }

      if (incoming.size() == 1 || allSame) {
        phi->replaceAllUsesWith(incoming[0].first);
        toRemove.push_back({bb, phi});
        changed = true;
      }
    }
  }

  for (auto& [bb, phi] : toRemove) {
    if (bb && phi && phi->parent() == bb)
      bb->remove(phi);
  }

  if (changed)
    func->recomputeCFG();
  return changed;
}

BasicBlock* splitCriticalEdgeForPhi(Function* func, BasicBlock* pred, BasicBlock* succ) {
  if (!func || !pred || !succ) return nullptr;
  Instruction* term = pred->terminator();
  if (!term || term->numOperands() == 0) return nullptr;
  if (pred->succs().size() <= 1) return pred;

  auto* edge = func->newBlock("phi_edge");
  auto* br = new Instruction(Opcode::Br, Type::voidTy());
  br->addOperand(succ);
  edge->pushBack(br);

  bool replaced = false;
  if (term->opcode() == Opcode::Br) {
    if (term->operand(0) == succ) {
      term->setOperand(0, edge);
      replaced = true;
    }
  } else if (term->opcode() == Opcode::CondBr) {
    if (term->operand(1) == succ) {
      term->setOperand(1, edge);
      replaced = true;
    }
    if (term->operand(2) == succ) {
      term->setOperand(2, edge);
      replaced = true;
    }
  }
  if (!replaced)
    return pred;

  replacePhiIncomingPred(succ, pred, edge);
  return edge;
}

bool lowerPhiToEdgeStores(Module& mod) {
  bool changed = false;
  for (auto& funcPtr : mod.functions()) {
    Function* func = funcPtr.get();
    func->recomputeCFG();

    std::vector<BasicBlock*> blocks;
    for (auto& bbPtr : func->blocks())
      blocks.push_back(bbPtr.get());

    for (auto* bb : blocks) {
      auto phis = collectLeadingPhi(bb);
      if (phis.empty()) continue;

      std::vector<BasicBlock*> oldPreds = bb->preds();
      for (auto* pred : oldPreds)
        splitCriticalEdgeForPhi(func, pred, bb);
    }

    func->recomputeCFG();
    changed |= repairPhiIncoming(func);

    blocks.clear();
    for (auto& bbPtr : func->blocks())
      blocks.push_back(bbPtr.get());

    for (auto* bb : blocks) {
      auto phis = collectLeadingPhi(bb);
      if (phis.empty()) continue;

      Instruction* firstNonPhi = nullptr;
      for (auto& instPtr : bb->instructions()) {
        if (instPtr->opcode() != Opcode::Phi) {
          firstNonPhi = instPtr.get();
          break;
        }
      }

      std::vector<Instruction*> toRemove;
      for (auto* phi : phis) {
        Type ty = phi->type();
        auto* slot = createScalarSlotAllocaInEntry(
            func, ty, phi->name().empty() ? "phi.slot" : (phi->name() + ".slot"));

        for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
          Value* inVal = phi->operand(i);
          auto* pred = dynamic_cast<BasicBlock*>(phi->operand(i + 1));
          if (!pred) continue;
          Instruction* term = pred->terminator();
          if (!term) continue;

          auto* st = new Instruction(Opcode::Store, Type::voidTy());
          st->addOperand(inVal);
          st->addOperand(slot);
          pred->insertBefore(term, st);
        }

        auto* ld = new Instruction(Opcode::Load, ty,
                                   phi->name().empty() ? "phi.load" : (phi->name() + ".load"));
        ld->addOperand(slot);
        if (firstNonPhi)
          bb->insertBefore(firstNonPhi, ld);
        else
          bb->pushBack(ld);

        phi->replaceAllUsesWith(ld);
        toRemove.push_back(phi);
        changed = true;
      }

      for (auto* phi : toRemove) {
        if (phi->parent() == bb)
          bb->remove(phi);
      }
    }

    if (changed)
      func->recomputeCFG();
  }
  return changed;
}

bool dce(Module& mod) {
  bool changed = false;
  bool localChanged = true;
  while (localChanged) {
    localChanged = false;
    for (auto& func : mod.functions()) {
      for (auto& bb : func->blocks()) {
        auto& insts = bb->instructions();
        for (auto it = insts.begin(); it != insts.end();) {
          Instruction* inst = it->get();
          if (!inst->hasSideEffects() && inst->uses().empty()) {
            inst->dropAllOperands();
            it = insts.erase(it);
            changed = true;
            localChanged = true;
          } else {
            ++it;
          }
        }
      }
    }
  }
  return changed;
}

void markReachable(BasicBlock* bb, std::unordered_set<BasicBlock*>& seen) {
  if (!bb || seen.count(bb)) return;
  seen.insert(bb);
  auto* term = bb->terminator();
  if (!term) return;
  if (term->opcode() == Opcode::Br) {
    markReachable(dynamic_cast<BasicBlock*>(term->operand(0)), seen);
  } else if (term->opcode() == Opcode::CondBr) {
    markReachable(dynamic_cast<BasicBlock*>(term->operand(1)), seen);
    markReachable(dynamic_cast<BasicBlock*>(term->operand(2)), seen);
  }
}

bool simplifyCFG(Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions()) {
    for (auto& bb : func->blocks()) {
      Instruction* term = bb->terminator();
      if (!term || term->opcode() != Opcode::CondBr) continue;
      auto* cond = dynamic_cast<ConstInt*>(term->operand(0));
      if (!cond) continue;
      auto* trueBB = dynamic_cast<BasicBlock*>(term->operand(1));
      auto* falseBB = dynamic_cast<BasicBlock*>(term->operand(2));
      auto* target = cond->value() ? trueBB : falseBB;
      auto* deadEdge = cond->value() ? falseBB : trueBB;
      if (!target) continue;
      bb->remove(term);
      auto* br = new Instruction(Opcode::Br, Type::voidTy());
      br->addOperand(target);
      bb->pushBack(br);
      if (deadEdge && deadEdge != target)
        removePhiIncomingPred(deadEdge, bb.get());
      changed = true;
    }

    func->recomputeCFG();

    std::unordered_set<BasicBlock*> reachable;
    markReachable(func->entryBlock(), reachable);
    std::vector<BasicBlock*> deadBlocks;
    for (auto& bb : func->blocks())
      if (!reachable.count(bb.get()))
        deadBlocks.push_back(bb.get());

    if (!deadBlocks.empty()) {
      std::unordered_set<BasicBlock*> deadSet(deadBlocks.begin(), deadBlocks.end());
      for (auto& bb : func->blocks()) {
        if (deadSet.count(bb.get())) continue;
        for (auto* dead : deadBlocks)
          removePhiIncomingPred(bb.get(), dead);
      }
      for (auto* bb : deadBlocks) {
        for (auto& inst : bb->instructions())
          inst->dropAllOperands();
      }
      for (auto* bb : deadBlocks)
        func->removeBlock(bb);
      changed = true;
    }

    if (changed) func->recomputeCFG();
  }
  return changed;
}

bool hasLeadingPhi(BasicBlock* bb) {
  if (!bb || bb->instructions().empty()) return false;
  return bb->instructions().front()->opcode() == Opcode::Phi;
}

bool mergeLinearBlocks(Module& mod) {
  bool changed = false;
  bool localChanged = true;
  while (localChanged) {
    localChanged = false;

    for (auto& funcPtr : mod.functions()) {
      Function* func = funcPtr.get();
      func->recomputeCFG();

      std::vector<BasicBlock*> blocks;
      for (auto& bbPtr : func->blocks())
        blocks.push_back(bbPtr.get());

      for (auto* bb : blocks) {
        if (!bb || !bb->parent()) continue;
        Instruction* term = bb->terminator();
        if (!term || term->opcode() != Opcode::Br) continue;
        auto* op0 = term->operand(0);
        if (!op0) continue;
        auto* succ = dynamic_cast<BasicBlock*>(op0);
        if (!succ || succ == bb || succ == func->entryBlock()) continue;
        if (succ->preds().size() != 1 || succ->preds().front() != bb) continue;
        if (hasLeadingPhi(succ)) continue;
        // Don't merge if any phi in bb references succ via an incoming
        // edge: after merging the phi would reference bb itself, creating
        // a self-loop that breaks downstream passes.
        {
          bool bbPhiUsesSucc = false;
          for (auto& inst : bb->instructions()) {
            if (inst->opcode() != Opcode::Phi) break;
            for (int i = 0; i < inst->numOperands(); i += 2) {
              auto* incomingBB = dynamic_cast<BasicBlock*>(inst->operand(i + 1));
              if (incomingBB && incomingBB == succ) {
                bbPhiUsesSucc = true;
                break;
              }
            }
            if (bbPhiUsesSucc) break;
          }
          if (bbPhiUsesSucc) continue;
        }

        bb->remove(term);

        auto& srcInsts = succ->instructions();
        auto& dstInsts = bb->instructions();
        while (!srcInsts.empty()) {
          std::unique_ptr<Instruction> inst = std::move(srcInsts.front());
          srcInsts.erase(srcInsts.begin());
          inst->setParent(bb);
          dstInsts.push_back(std::move(inst));
        }

        for (auto* succSucc : succ->succs())
          replacePhiIncomingPred(succSucc, succ, bb);

        func->removeBlock(succ);
        func->recomputeCFG();
        changed = true;
        localChanged = true;
        break;
      }

      if (localChanged)
        break;
    }
  }
  return changed;
}

} // namespace

void verifyModule(const Module& mod) {
  for (auto& func : mod.functions()) {
    if (!func->entryBlock())
      fail("function " + func->name() + " has no entry block");

    for (auto& bb : func->blocks()) {
      bool sawTerminator = false;
      for (auto& instPtr : bb->instructions()) {
        auto* inst = instPtr.get();
        if (sawTerminator)
          fail("instruction after terminator in block " + bb->name());
        if (inst->parent() != bb.get())
          fail("instruction parent mismatch in block " + bb->name());
        for (int i = 0; i < inst->numOperands(); ++i)
          if (!inst->operand(i))
            fail("null operand in " + std::string(opcodeName(inst->opcode())));

        switch (inst->opcode()) {
        case Opcode::Br:
          if (inst->numOperands() != 1 || !dynamic_cast<BasicBlock*>(inst->operand(0)))
            fail("bad br in " + bb->name());
          break;
        case Opcode::CondBr:
          if (inst->numOperands() != 3 || !inst->operand(0)->type().isI32() ||
              !dynamic_cast<BasicBlock*>(inst->operand(1)) ||
              !dynamic_cast<BasicBlock*>(inst->operand(2)))
            fail("bad cond_br in " + bb->name());
          break;
        case Opcode::Ret:
          if (func->retTy().isVoid()) {
            if (inst->numOperands() != 0)
              fail("void function " + func->name() + " returns a value");
          } else if (inst->numOperands() != 1 || inst->operand(0)->type() != func->retTy()) {
            fail("return type mismatch in " + func->name() + ": expected " +
                 typeName(func->retTy()));
          }
          break;
        default:
          break;
        }

        if (inst->isTerminator()) sawTerminator = true;
      }

      if (!bb->terminator())
        fail("block " + bb->name() + " has no terminator");
    }
  }
}

bool runCoreIROptimizations(Module& mod, const PipelineOptions& options) {
  verifyModule(mod);
  if (shouldSkipCoreIROptimizations(mod))
    return false;
  bool changed = false;
  for (int iter = 0; iter < 4; ++iter) {
    bool iterChanged = false;
    iterChanged |= localLoadForwarding(mod);
    iterChanged |= singleBlockScalarMem2Reg(mod);
    iterChanged |= constFold(mod);
    iterChanged |= rewrite::applyIRAlgebraicRewrite(mod);
    iterChanged |= basicBlockCSE(mod);
    iterChanged |= mergeLinearBlocks(mod);
    iterChanged |= simplifyCFG(mod);
    iterChanged |= dce(mod);
    changed |= iterChanged;
    if (!iterChanged) break;
  }
  bool mem2regChanged = globalScalarMem2Reg(mod);
  changed |= mem2regChanged;
  if (mem2regChanged) {
    for (int iter = 0; iter < 2; ++iter) {
      bool cleanChanged = false;
      cleanChanged |= localLoadForwarding(mod);
      cleanChanged |= constFold(mod);
      cleanChanged |= rewrite::applyIRAlgebraicRewrite(mod);
      cleanChanged |= basicBlockCSE(mod);
      cleanChanged |= dominatorTreeCSE(mod);
      cleanChanged |= mergeLinearBlocks(mod);
      cleanChanged |= simplifyCFG(mod);
      cleanChanged |= dce(mod);
      changed |= cleanChanged;
      if (!cleanChanged) break;
    }
  }
  bool scalarChanged = false;
  scalarChanged |= inlineSmallFunctions(mod);
  scalarChanged |= dominatorTreeCSE(mod);
  scalarChanged |= loopInvariantCodeMotion(mod);
  // Bit pattern recognition: requires more testing before enabling
  // scalarChanged |= rewrite::applyBitPatternRecognition(mod);
  changed |= scalarChanged;
  if (scalarChanged) {
    for (int iter = 0; iter < 2; ++iter) {
      bool cleanChanged = false;
      cleanChanged |= constFold(mod);
      cleanChanged |= rewrite::applyIRAlgebraicRewrite(mod);
      cleanChanged |= basicBlockCSE(mod);
      cleanChanged |= dominatorTreeCSE(mod);
      cleanChanged |= mergeLinearBlocks(mod);
      cleanChanged |= simplifyCFG(mod);
      cleanChanged |= dce(mod);
      changed |= cleanChanged;
      if (!cleanChanged) break;
    }
  }
  // Loop vectorization (NEON SIMD): transforms scalar loops to use 4-wide vectors.
  // The pass is conservative and only runs when the optimized CoreIR path is enabled.
  if (options.enableVectorize || options.enableBetaMatrixRmw) {
    hir::LoopVectorizeOptions vecOptions;
    vecOptions.allowReadModifyWrite = options.enableBetaMatrixRmw;
    vecOptions.enableFusedMultiplyAdd = options.enableBetaMatrixRmw;
    bool vecChanged = hir::applyLoopVectorization(mod, vecOptions);
    changed |= vecChanged;
    if (vecChanged) {
      // Run cleanup passes to simplify vectorized code
      for (int iter = 0; iter < 1; ++iter) {
      bool cleanChanged = false;
      cleanChanged |= constFold(mod);
      cleanChanged |= rewrite::applyIRAlgebraicRewrite(mod);
      cleanChanged |= basicBlockCSE(mod);
      cleanChanged |= dominatorTreeCSE(mod);
      cleanChanged |= mergeLinearBlocks(mod);
      cleanChanged |= simplifyCFG(mod);
      cleanChanged |= dce(mod);
      changed |= cleanChanged;
      if (!cleanChanged) break;
    }
  }

  }
  // High-level loop/array optimizations (after basic cleanup)
  // NOTE: applyArrayAddressRecurrence and eliminateTailRecursion are disabled
  // because they currently cause >10-25% performance regressions on key
  // benchmarks (huffman, matrix, etc.). The transformations need more work
  // on register pressure modeling before re-enabling.
  bool hirChanged = false;
  // hirChanged |= hir::applyArrayAddressRecurrence(mod);
  // hirChanged |= hir::eliminateTailRecursion(mod);
  changed |= hirChanged;
  if (hirChanged) {
    for (int iter = 0; iter < 2; ++iter) {
      bool cleanChanged = false;
      cleanChanged |= constFold(mod);
      cleanChanged |= rewrite::applyIRAlgebraicRewrite(mod);
      cleanChanged |= basicBlockCSE(mod);
      cleanChanged |= dominatorTreeCSE(mod);
      cleanChanged |= simplifyCFG(mod);
      cleanChanged |= dce(mod);
      changed |= cleanChanged;
      if (!cleanChanged) break;
    }
  }
  // Keep SSA phis for the AArch64 backend. Lowering them to entry allocas and
  // edge stores reintroduces heavy loop-carried stack traffic on Cortex-A53.
  verifyModule(mod);
  return changed;
}

} // namespace core_ir
