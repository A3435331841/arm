#include "array_recurrence.h"
#include "../analysis/cfg_utils.h"
#include "../analysis/dominators.h"
#include "../analysis/induction_var.h"
#include "../analysis/loop_info.h"
#include <algorithm>
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace hir {

namespace {

using namespace core_ir;
using analysis::NaturalLoop;

struct OffsetRecurrence {
  int ivCoeff = 0;
  int64_t constOffset = 0;
  std::vector<std::pair<Value*, int>> invariantTerms;
};

bool isScalarSlot(Value* val) {
  auto* inst = dynamic_cast<Instruction*>(val);
  return inst && inst->opcode() == Opcode::Alloca && !inst->isArrayObject() &&
         inst->memorySizeBytes() > 0 && inst->memorySizeBytes() <= 8;
}

bool loopStoresToSlot(const NaturalLoop& loop, Value* slot) {
  for (auto* bb : loop.blocks) {
    if (!bb)
      continue;
    for (auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::Store && inst->numOperands() == 2 &&
          inst->operand(1) == slot) {
        return true;
      }
    }
  }
  return false;
}

bool isSimpleInvariantExpr(Instruction* inst) {
  if (!inst || inst->type().isVoid())
    return false;
  switch (inst->opcode()) {
  case Opcode::Add:
  case Opcode::Sub:
  case Opcode::Mul:
  case Opcode::And:
  case Opcode::Or:
  case Opcode::Xor:
  case Opcode::Shl:
  case Opcode::Shr:
  case Opcode::Neg:
  case Opcode::BitCast:
    return true;
  default:
    return false;
  }
}

bool valueDependsOnIV(Value* val, Instruction* iv,
                      std::unordered_map<int, bool>& memo) {
  if (!val)
    return false;
  if (val == iv)
    return true;
  if (val->isConstant() || dynamic_cast<Argument*>(val) ||
      dynamic_cast<GlobalVar*>(val) || dynamic_cast<BasicBlock*>(val)) {
    return false;
  }

  auto it = memo.find(val->id());
  if (it != memo.end())
    return it->second;

  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst) {
    memo[val->id()] = false;
    return false;
  }

  memo[val->id()] = false;
  bool depends = false;
  for (auto* op : inst->operands()) {
    if (valueDependsOnIV(op, iv, memo)) {
      depends = true;
      break;
    }
  }
  memo[val->id()] = depends;
  return depends;
}

bool isLoopInvariantValue(Value* val, const NaturalLoop& loop, Instruction* iv,
                          std::unordered_map<int, bool>& depMemo,
                          std::unordered_map<int, bool>& invMemo) {
  if (!val)
    return false;
  if (val->isConstant() || dynamic_cast<Argument*>(val) ||
      dynamic_cast<GlobalVar*>(val) || dynamic_cast<BasicBlock*>(val)) {
    return true;
  }

  auto it = invMemo.find(val->id());
  if (it != invMemo.end())
    return it->second;

  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst || !inst->parent()) {
    invMemo[val->id()] = true;
    return true;
  }
  if (!loop.blocks.count(inst->parent())) {
    invMemo[val->id()] = true;
    return true;
  }
  if (inst->opcode() == Opcode::Load && inst->numOperands() == 1 &&
      isScalarSlot(inst->operand(0)) && !loopStoresToSlot(loop, inst->operand(0))) {
    invMemo[val->id()] = true;
    return true;
  }
  if (valueDependsOnIV(val, iv, depMemo) || !isSimpleInvariantExpr(inst)) {
    invMemo[val->id()] = false;
    return false;
  }

  invMemo[val->id()] = false;
  for (auto* op : inst->operands()) {
    if (!isLoopInvariantValue(op, loop, iv, depMemo, invMemo))
      return false;
  }
  invMemo[val->id()] = true;
  return true;
}

bool matchScaledIV(Value* val, Instruction* iv, int& coeff) {
  if (val == iv) {
    coeff = 1;
    return true;
  }
  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst || inst->opcode() != Opcode::Mul || inst->numOperands() != 2)
    return false;

  auto* lhsConst = dynamic_cast<ConstInt*>(inst->operand(0));
  auto* rhsConst = dynamic_cast<ConstInt*>(inst->operand(1));
  if (inst->operand(0) == iv && rhsConst) {
    coeff = rhsConst->value();
    return true;
  }
  if (inst->operand(1) == iv && lhsConst) {
    coeff = lhsConst->value();
    return true;
  }
  return false;
}

bool collectOffsetRecurrence(Value* val, const NaturalLoop& loop, Instruction* iv,
                             std::unordered_map<int, bool>& depMemo,
                             std::unordered_map<int, bool>& invMemo,
                             int sign, OffsetRecurrence& out) {
  if (!val)
    return false;

  if (auto* ci = dynamic_cast<ConstInt*>(val)) {
    out.constOffset += static_cast<int64_t>(sign) * ci->value();
    return true;
  }

  int scaledCoeff = 0;
  if (matchScaledIV(val, iv, scaledCoeff)) {
    out.ivCoeff += sign * scaledCoeff;
    return true;
  }

  auto* inst = dynamic_cast<Instruction*>(val);
  if (inst && inst->numOperands() == 2 && inst->opcode() == Opcode::Add) {
    return collectOffsetRecurrence(inst->operand(0), loop, iv, depMemo, invMemo,
                                   sign, out) &&
           collectOffsetRecurrence(inst->operand(1), loop, iv, depMemo, invMemo,
                                   sign, out);
  }
  if (inst && inst->numOperands() == 2 && inst->opcode() == Opcode::Sub) {
    return collectOffsetRecurrence(inst->operand(0), loop, iv, depMemo, invMemo,
                                   sign, out) &&
           collectOffsetRecurrence(inst->operand(1), loop, iv, depMemo, invMemo,
                                   -sign, out);
  }

  if (!isLoopInvariantValue(val, loop, iv, depMemo, invMemo))
    return false;
  out.invariantTerms.push_back({val, sign});
  return true;
}

Value* cloneInvariantExpr(Value* val, BasicBlock* preheader,
                          Instruction* preheaderTerm, const NaturalLoop& loop,
                          std::unordered_map<int, Value*>& cache) {
  if (!val)
    return nullptr;
  if (val->isConstant() || dynamic_cast<Argument*>(val) ||
      dynamic_cast<GlobalVar*>(val) || dynamic_cast<BasicBlock*>(val)) {
    return val;
  }

  auto it = cache.find(val->id());
  if (it != cache.end())
    return it->second;

  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst || !inst->parent())
    return val;
  if (!loop.blocks.count(inst->parent()))
    return val;
  if (inst->opcode() == Opcode::Load && inst->numOperands() == 1 &&
      isScalarSlot(inst->operand(0)) && !loopStoresToSlot(loop, inst->operand(0))) {
    auto* clone = new Instruction(Opcode::Load, inst->type(),
                                  inst->name().empty() ? "ar.load"
                                                       : inst->name() + ".ar");
    clone->addOperand(inst->operand(0));
    preheader->insertBefore(preheaderTerm, clone);
    cache[val->id()] = clone;
    return clone;
  }
  if (!isSimpleInvariantExpr(inst))
    return nullptr;

  auto* clone = new Instruction(inst->opcode(), inst->type(),
                                inst->name().empty() ? "ar.inv"
                                                     : inst->name() + ".ar");
  for (auto* op : inst->operands()) {
    Value* clonedOp = cloneInvariantExpr(op, preheader, preheaderTerm, loop, cache);
    if (!clonedOp)
      return nullptr;
    clone->addOperand(clonedOp);
  }
  preheader->insertBefore(preheaderTerm, clone);
  cache[val->id()] = clone;
  return clone;
}

Value* buildInvariantOffset(const OffsetRecurrence& rec, Function* func,
                            BasicBlock* preheader, const NaturalLoop& loop) {
  if (!func || !func->parent() || !preheader || !preheader->terminator())
    return nullptr;

  Module* mod = func->parent();
  Instruction* preheaderTerm = preheader->terminator();
  std::unordered_map<int, Value*> cloneCache;

  Value* acc = mod->getConstInt(static_cast<int32_t>(rec.constOffset));
  for (const auto& [term, sign] : rec.invariantTerms) {
    Value* cloned = cloneInvariantExpr(term, preheader, preheaderTerm, loop, cloneCache);
    if (!cloned)
      return nullptr;
    if (sign > 0) {
      auto* add = new Instruction(Opcode::Add, Type::i32(), "ar.base.add");
      add->addOperand(acc);
      add->addOperand(cloned);
      preheader->insertBefore(preheaderTerm, add);
      acc = add;
    } else {
      auto* sub = new Instruction(Opcode::Sub, Type::i32(), "ar.base.sub");
      sub->addOperand(acc);
      sub->addOperand(cloned);
      preheader->insertBefore(preheaderTerm, sub);
      acc = sub;
    }
  }
  return acc;
}

bool isRecurrenceMemUser(Instruction* user, Instruction* gep,
                         const NaturalLoop& loop) {
  if (!user || !user->parent() || !loop.blocks.count(user->parent()))
    return false;
  if (user->opcode() == Opcode::Load || user->opcode() == Opcode::VLoad)
    return user->numOperands() >= 1 && user->operand(0) == gep;
  if (user->opcode() == Opcode::Store || user->opcode() == Opcode::VStore)
    return user->numOperands() >= 2 && user->operand(1) == gep;
  return false;
}

bool loopHasCalls(const NaturalLoop& loop) {
  for (auto* bb : loop.blocks) {
    if (!bb)
      continue;
    for (auto& instPtr : bb->instructions()) {
      if (instPtr->opcode() == Opcode::Call)
        return true;
    }
  }
  return false;
}

bool applyToLoop(Function* func, const NaturalLoop& loop) {
  bool trace = std::getenv("ARRAY_RECURRENCE_TRACE") != nullptr;
  if (!func || !loop.header || loop.blocks.empty())
    return false;
  if (trace) {
    std::fprintf(stderr, "[array_recurrence] inspect func=%s header=%s blocks=%zu latches=%zu\n",
                 func->name().c_str(), loop.header->name().c_str(),
                 loop.blocks.size(), loop.latches.size());
  }
  if (loop.blocks.size() > 64 || loop.latches.size() != 1 || loopHasCalls(loop))
    return false;

  BasicBlock* preheader = analysis::dedicatedPreheader(loop);
  if (!preheader || !preheader->terminator())
    return false;
  BasicBlock* latch = loop.latches.front();
  if (!latch || !latch->terminator())
    return false;

  auto ivs = analysis::findInductionVars(func, loop);
  if (ivs.empty())
    return false;

  struct Candidate {
    Instruction* gep = nullptr;
    int byteStep = 0;
    int useCount = 0;
    OffsetRecurrence rec;
  };

  std::vector<Candidate> candidates;
  std::unordered_set<int> seenGepIds;

  for (const auto& iv : ivs) {
    if (!iv.phi || !iv.isCanonical || iv.step == 0)
      continue;

    std::unordered_map<int, bool> depMemo;
    std::unordered_map<int, bool> invMemo;

    for (auto* bb : loop.blocks) {
      for (auto& instPtr : bb->instructions()) {
        auto* inst = instPtr.get();
        if (!inst || inst->opcode() != Opcode::GEP || inst->numOperands() != 2)
          continue;
        if (!seenGepIds.insert(inst->id()).second)
          continue;

        OffsetRecurrence rec;
        bool matched = collectOffsetRecurrence(inst->operand(1), loop, iv.phi,
                                               depMemo, invMemo, 1, rec);
        if (trace) {
          auto* offsetInst = dynamic_cast<Instruction*>(inst->operand(1));
          std::fprintf(stderr,
                       "    [scan] gep=%s id=%d iv=%s off=%s/%s matched=%d coeff=%d const=%lld inv=%zu\n",
                       inst->name().c_str(), inst->id(), iv.phi->name().c_str(),
                       offsetInst ? opcodeName(offsetInst->opcode()) : "leaf",
                       offsetInst ? offsetInst->name().c_str() : inst->operand(1)->name().c_str(),
                       matched ? 1 : 0, rec.ivCoeff,
                       static_cast<long long>(rec.constOffset),
                       rec.invariantTerms.size());
          if (offsetInst && offsetInst->numOperands() == 2) {
            auto* lhsInst = dynamic_cast<Instruction*>(offsetInst->operand(0));
            auto* rhsInst = dynamic_cast<Instruction*>(offsetInst->operand(1));
            std::fprintf(stderr,
                         "      [off-op] lhs=%s/%s rhs=%s/%s\n",
                         lhsInst ? opcodeName(lhsInst->opcode()) : "leaf",
                         offsetInst->operand(0)->name().c_str(),
                         rhsInst ? opcodeName(rhsInst->opcode()) : "leaf",
                         offsetInst->operand(1)->name().c_str());
            auto dumpMul = [&](Instruction* mul, const char* tag) {
              if (!mul || mul->opcode() != Opcode::Mul || mul->numOperands() != 2)
                return;
              auto* aInst = dynamic_cast<Instruction*>(mul->operand(0));
              auto* bInst = dynamic_cast<Instruction*>(mul->operand(1));
              std::fprintf(stderr,
                           "        [%s-mul] a=%s/%s b=%s/%s\n",
                           tag,
                           aInst ? opcodeName(aInst->opcode()) : "leaf",
                           mul->operand(0)->name().c_str(),
                           bInst ? opcodeName(bInst->opcode()) : "leaf",
                           mul->operand(1)->name().c_str());
            };
            dumpMul(lhsInst, "lhs");
            dumpMul(rhsInst, "rhs");
          }
        }
        if (!matched) {
          continue;
        }
        if (rec.ivCoeff == 0)
          continue;

        int useCount = 0;
        bool badUsers = false;
        for (auto* user : inst->uses()) {
          if (!user || !user->parent() || !loop.blocks.count(user->parent()))
            continue;
          if (!isRecurrenceMemUser(user, inst, loop)) {
            badUsers = true;
            break;
          }
          ++useCount;
        }
        if (badUsers || useCount == 0)
          continue;
        if (rec.invariantTerms.empty() && rec.constOffset == 0)
          continue;

        candidates.push_back(
            {inst, static_cast<int>(rec.ivCoeff * iv.step), useCount, rec});
      }
    }
  }

  if (candidates.empty())
    return false;

  std::sort(candidates.begin(), candidates.end(),
            [](const Candidate& a, const Candidate& b) {
              if (a.useCount != b.useCount)
                return a.useCount > b.useCount;
              if (std::abs(a.byteStep) != std::abs(b.byteStep))
                return std::abs(a.byteStep) < std::abs(b.byteStep);
              return a.gep->id() < b.gep->id();
            });

  constexpr size_t kMaxRecurrencesPerLoop = 3;
  if (candidates.size() > kMaxRecurrencesPerLoop)
    candidates.resize(kMaxRecurrencesPerLoop);

  bool changed = false;
  if (trace) {
    std::fprintf(stderr, "[array_recurrence] func=%s header=%s blocks=%zu cand=%zu\n",
                 func->name().c_str(), loop.header->name().c_str(),
                 loop.blocks.size(), candidates.size());
  }
  for (const auto& cand : candidates) {
    if (trace) {
      std::fprintf(stderr,
                   "  [cand] gep=%s id=%d step=%d uses=%d const=%lld inv=%zu\n",
                   cand.gep->name().c_str(), cand.gep->id(), cand.byteStep,
                   cand.useCount, static_cast<long long>(cand.rec.constOffset),
                   cand.rec.invariantTerms.size());
    }
    Value* baseOffset = buildInvariantOffset(cand.rec, func, preheader, loop);
    if (!baseOffset)
      continue;

    auto* basePtr = new Instruction(Opcode::GEP, Type::ptr(),
                                    cand.gep->name().empty()
                                        ? "ar.base"
                                        : cand.gep->name() + ".ar.base");
    basePtr->addOperand(cand.gep->operand(0));
    basePtr->addOperand(baseOffset);
    preheader->insertBefore(preheader->terminator(), basePtr);

    auto* ptrPhi = new Instruction(Opcode::Phi, Type::ptr(),
                                   cand.gep->name().empty()
                                       ? "ar.ptr"
                                       : cand.gep->name() + ".ar.ptr");
    ptrPhi->addOperand(basePtr);
    ptrPhi->addOperand(preheader);
    ptrPhi->addOperand(basePtr);
    ptrPhi->addOperand(latch);
    loop.header->pushFront(ptrPhi);

    auto* nextPtr = new Instruction(Opcode::GEP, Type::ptr(),
                                    cand.gep->name().empty()
                                        ? "ar.next"
                                        : cand.gep->name() + ".ar.next");
    nextPtr->addOperand(ptrPhi);
    nextPtr->addOperand(func->parent()->getConstInt(cand.byteStep));
    latch->insertBefore(latch->terminator(), nextPtr);
    ptrPhi->setOperand(2, nextPtr);

    std::vector<Instruction*> loopUsers = cand.gep->uses();
    for (auto* user : loopUsers) {
      if (!isRecurrenceMemUser(user, cand.gep, loop))
        continue;
      if ((user->opcode() == Opcode::Load || user->opcode() == Opcode::VLoad) &&
          user->operand(0) == cand.gep) {
        user->setOperand(0, ptrPhi);
      } else if ((user->opcode() == Opcode::Store ||
                  user->opcode() == Opcode::VStore) &&
                 user->operand(1) == cand.gep) {
        user->setOperand(1, ptrPhi);
      }
    }

    changed = true;
  }

  return changed;
}

} // namespace

bool applyArrayAddressRecurrence(core_ir::Module& mod) {
  bool changed = false;
  for (auto& func : mod.functions()) {
    if (analysis::instructionCount(func.get()) > 5000)
      continue;

    func->recomputeCFG();
    auto reachable = analysis::collectReachableBlocks(func.get());
    std::vector<BasicBlock*> blocks;
    blocks.reserve(func->blocks().size());
    for (auto& bb : func->blocks()) {
      if (reachable.count(bb.get()))
        blocks.push_back(bb.get());
    }
    if (blocks.empty())
      continue;

    auto doms = analysis::computeDominators(func.get(), blocks, reachable);
    auto loops = analysis::collectNaturalLoops(blocks, doms, reachable);
    std::sort(loops.begin(), loops.end(),
              [](const NaturalLoop& a, const NaturalLoop& b) {
                return a.blocks.size() < b.blocks.size();
              });

    bool funcChanged = false;
    for (const auto& loop : loops)
      funcChanged |= applyToLoop(func.get(), loop);

    if (funcChanged) {
      func->recomputeCFG();
      changed = true;
    }
  }
  return changed;
}

} // namespace hir
