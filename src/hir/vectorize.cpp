#include "vectorize.h"
#include "../analysis/function_analysis.h"
#include "../analysis/dominators.h"
#include "../analysis/loop_info.h"
#include "../analysis/induction_var.h"
#include "../analysis/cfg_utils.h"
#include <algorithm>
#include <cstdlib>
#include <iostream>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace hir {

namespace {

using namespace core_ir;

void traceVectorize(Function* func, BasicBlock* header, const std::string& msg) {
  if (!std::getenv("COREIR_VEC_TRACE")) {
    return;
  }
  std::cerr << "[vec] " << (func ? func->name() : "<null>") << " @"
            << (header ? header->name() : "<null>") << ": " << msg << "\n";
}

bool isScalarInvariantForVectorization(
    Value* val,
    Instruction* ivPhi,
    const std::unordered_set<Value*>& writtenBases);

Value* cloneInvariantScalar(
    Value* val,
    Instruction* ivPhi,
    const std::unordered_set<Value*>& writtenBases,
    IRBuilder& builder,
    std::unordered_map<Value*, Value*>& cache);

// Find the induction variable phi in the loop header.
Instruction* findIVPhi(BasicBlock* header, const analysis::NaturalLoop& loop) {
  for (auto& inst : header->instructions()) {
    if (inst->opcode() != Opcode::Phi) continue;
    if (!inst->type().isI32()) continue;
    bool fromOutside = false, fromInside = false;
    for (int i = 0; i < inst->numOperands(); i += 2) {
      auto* bb = dynamic_cast<BasicBlock*>(inst->operand(i + 1));
      if (!bb) continue;
      if (loop.blocks.count(bb)) fromInside = true;
      else fromOutside = true;
    }
    if (fromOutside && fromInside) return inst.get();
  }
  return nullptr;
}

// Find the constant step of the induction variable. Returns 0 if not found.
int findIVStride(Instruction* ivPhi, const analysis::NaturalLoop& loop) {
  for (int i = 0; i < ivPhi->numOperands(); i += 2) {
    auto* bb = dynamic_cast<BasicBlock*>(ivPhi->operand(i + 1));
    if (!bb || !loop.blocks.count(bb)) continue;
    if (auto* add = dynamic_cast<Instruction*>(ivPhi->operand(i))) {
      if (add->opcode() == Opcode::Add) {
        Value* lhs = add->operand(0);
        Value* rhs = add->operand(1);
        if (lhs == ivPhi) {
          if (auto* ci = dynamic_cast<ConstInt*>(rhs)) return ci->value();
        }
        if (rhs == ivPhi) {
          if (auto* ci = dynamic_cast<ConstInt*>(lhs)) return ci->value();
        }
      }
    }
  }
  return 0;
}

// Exit condition info
struct ExitInfo {
  Instruction* cond = nullptr;   // the icmp instruction
  Value* bound = nullptr;        // the loop bound operand
  BasicBlock* exitBB = nullptr;  // the exit target
  std::string cmpOp;             // comparison: "slt", "sle", etc.
  bool ivIsFirstOp = true;       // true if icmp compares IV to bound (IV < bound)
};

ExitInfo findExit(BasicBlock* header, Instruction* ivPhi) {
  ExitInfo info;
  for (auto& inst : header->instructions()) {
    if (inst->opcode() != Opcode::CondBr) continue;
    auto* cond = dynamic_cast<Instruction*>(inst->operand(0));
    if (!cond || (cond->opcode() != Opcode::ICmp && cond->opcode() != Opcode::FCmp))
      continue;
    Value* lhs = cond->operand(0);
    Value* rhs = cond->operand(1);
    auto* trueBB = dynamic_cast<BasicBlock*>(inst->operand(1));
    auto* falseBB = dynamic_cast<BasicBlock*>(inst->operand(2));
    info.cmpOp = cond->name().substr(0, cond->name().find('_'));

    bool exitOnTrue = false;
    if (lhs == ivPhi) {
      info.bound = rhs;
      info.ivIsFirstOp = true;
      // For "i < bound", exit when condition is false → exit is falseBB
      if (info.cmpOp == "slt" || info.cmpOp == "sle" || info.cmpOp == "lt" || info.cmpOp == "le")
        exitOnTrue = false;
      else
        exitOnTrue = true;
    } else if (rhs == ivPhi) {
      info.bound = lhs;
      info.ivIsFirstOp = false;
      if (info.cmpOp == "sgt" || info.cmpOp == "sge" || info.cmpOp == "gt" || info.cmpOp == "ge")
        exitOnTrue = false;
      else
        exitOnTrue = true;
    } else {
      continue;
    }
    info.cond = cond;
    info.exitBB = exitOnTrue ? trueBB : falseBB;
    return info;
  }
  return info;
}

bool addressDependsOnIV(Value* val, Instruction* ivPhi) {
  if (val == ivPhi) return true;
  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst) return false;
  if (inst->opcode() == Opcode::Load) {
    return false;
  }
  for (int i = 0; i < inst->numOperands(); ++i) {
    if (addressDependsOnIV(inst->operand(i), ivPhi)) {
      return true;
    }
  }
  return false;
}

// Check if val is an affine byte offset of the form invariant + iv * stride.
bool isIVOrScaledIV(Value* val, Instruction* ivPhi) {
  if (val == ivPhi) return true;
  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst) return false;
  if (inst->opcode() == Opcode::Mul) {
    return (inst->operand(0) == ivPhi && dynamic_cast<ConstInt*>(inst->operand(1))) ||
           (inst->operand(1) == ivPhi && dynamic_cast<ConstInt*>(inst->operand(0)));
  }
  if (inst->opcode() == Opcode::Add || inst->opcode() == Opcode::Sub) {
    Value* lhs = inst->operand(0);
    Value* rhs = inst->operand(1);
    if (isIVOrScaledIV(lhs, ivPhi) && !addressDependsOnIV(rhs, ivPhi)) {
      return true;
    }
    if (inst->opcode() == Opcode::Add &&
        isIVOrScaledIV(rhs, ivPhi) && !addressDependsOnIV(lhs, ivPhi)) {
      return true;
    }
  }
  return false;
}

// Clone a byte-offset expression, replacing ivPhi with vecIV and cloning
// loop-invariant scalar subtrees into the vector body when needed.
Value* cloneOffsetForVector(
    Value* val,
    Instruction* ivPhi,
    Value* vecIV,
    const std::unordered_set<Value*>& writtenBases,
    IRBuilder& builder,
    std::unordered_map<Value*, Value*>& scalarCache) {
  if (val == ivPhi) return vecIV;
  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst) return val;
  if (isScalarInvariantForVectorization(inst, ivPhi, writtenBases)) {
    return cloneInvariantScalar(inst, ivPhi, writtenBases, builder, scalarCache);
  }
  std::vector<Value*> newOps;
  for (int i = 0; i < inst->numOperands(); ++i)
    newOps.push_back(cloneOffsetForVector(
        inst->operand(i), ivPhi, vecIV, writtenBases, builder, scalarCache));
  switch (inst->opcode()) {
  case Opcode::Mul: return builder.createMul(newOps[0], newOps[1]);
  case Opcode::Add: return builder.createAdd(newOps[0], newOps[1]);
  case Opcode::Sub: return builder.createSub(newOps[0], newOps[1]);
  default: return val;
  }
}

// Check if GEP accesses an array with the IV as the last index (stride-1 access).
bool isStride1GEP(Instruction* gep, Instruction* ivPhi) {
  if (!gep || gep->opcode() != Opcode::GEP) return false;
  if (gep->numOperands() < 2) return false;
  Value* lastIdx = gep->operand(gep->numOperands() - 1);
  return isIVOrScaledIV(lastIdx, ivPhi);
}

// Check if loop body is safe for vectorization (no calls).
bool isBodySafe(const analysis::NaturalLoop& loop) {
  for (auto* bb : loop.blocks) {
    if (!bb) continue;
    for (auto& inst : bb->instructions()) {
      if (inst->opcode() == Opcode::Call) return false;
      if (inst->opcode() == Opcode::Store) {
        // Be conservative: stores must go through GEP
        auto* gep = dynamic_cast<Instruction*>(inst->operand(1));
        if (!gep || gep->opcode() != Opcode::GEP) return false;
      }
    }
  }
  return true;
}

// Collect vectorizable loads and stores that access arrays with the IV as stride-1 index.
struct VecMemOps {
  std::vector<Instruction*> loads;
  std::vector<Instruction*> stores;
};

VecMemOps collectVecMemOps(const analysis::NaturalLoop& loop, Instruction* ivPhi) {
  VecMemOps ops;
  for (auto* bb : loop.blocks) {
    if (!bb) continue;
    for (auto& inst : bb->instructions()) {
      if (inst->opcode() == Opcode::Load) {
        auto* gep = dynamic_cast<Instruction*>(inst->operand(0));
        if (isStride1GEP(gep, ivPhi))
          ops.loads.push_back(inst.get());
      } else if (inst->opcode() == Opcode::Store) {
        auto* gep = dynamic_cast<Instruction*>(inst->operand(1));
        if (isStride1GEP(gep, ivPhi))
          ops.stores.push_back(inst.get());
      }
    }
  }
  return ops;
}

std::string valueExprKey(
    Value* val,
    std::unordered_map<Value*, std::string>& memo) {
  if (!val) {
    return "null";
  }
  auto it = memo.find(val);
  if (it != memo.end()) {
    return it->second;
  }

  memo.emplace(val, "v:" + std::to_string(val->id()));
  std::string key;
  if (auto* ci = dynamic_cast<ConstInt*>(val)) {
    key = "ci:" + std::to_string(ci->value());
  } else if (auto* cf = dynamic_cast<ConstFloat*>(val)) {
    key = "cf:" + std::to_string(cf->value());
  } else if (auto* gv = dynamic_cast<GlobalVar*>(val)) {
    key = "g:" + gv->name();
  } else if (auto* arg = dynamic_cast<Argument*>(val)) {
    key = "arg:" + arg->name() + "#" + std::to_string(arg->id());
  } else if (auto* bb = dynamic_cast<BasicBlock*>(val)) {
    key = "bb:" + bb->name();
  } else if (auto* inst = dynamic_cast<Instruction*>(val)) {
    std::vector<std::string> opKeys;
    opKeys.reserve(inst->numOperands());
    for (int i = 0; i < inst->numOperands(); ++i) {
      opKeys.push_back(valueExprKey(inst->operand(i), memo));
    }
    switch (inst->opcode()) {
    case Opcode::Add:
    case Opcode::Mul:
    case Opcode::And:
    case Opcode::Or:
    case Opcode::Xor:
    case Opcode::VAdd:
    case Opcode::VMul:
      std::sort(opKeys.begin(), opKeys.end());
      break;
    default:
      break;
    }
    key = std::string(opcodeName(inst->opcode())) + "(";
    for (size_t i = 0; i < opKeys.size(); ++i) {
      if (i) {
        key += ",";
      }
      key += opKeys[i];
    }
    key += ")";
  } else {
    key = "v:" + std::to_string(val->id());
  }

  memo[val] = key;
  return memo[val];
}

bool sameAccessPath(Instruction* lhsGep, Instruction* rhsGep) {
  if (!lhsGep || !rhsGep || lhsGep->opcode() != Opcode::GEP ||
      rhsGep->opcode() != Opcode::GEP ||
      lhsGep->numOperands() != rhsGep->numOperands()) {
    return false;
  }
  std::unordered_map<Value*, std::string> memo;
  for (int i = 0; i < lhsGep->numOperands(); ++i) {
    if (valueExprKey(lhsGep->operand(i), memo) !=
        valueExprKey(rhsGep->operand(i), memo)) {
      return false;
    }
  }
  return true;
}

bool isStrictReadModifyWriteLoop(const VecMemOps& memOps) {
  auto isSupportedRmwExpr = [&](Value* val, auto& self) -> bool {
    if (!val) {
      return false;
    }
    if (dynamic_cast<ConstInt*>(val) || dynamic_cast<ConstFloat*>(val) ||
        dynamic_cast<Argument*>(val) || dynamic_cast<GlobalVar*>(val)) {
      return true;
    }
    auto* inst = dynamic_cast<Instruction*>(val);
    if (!inst) {
      return false;
    }
    switch (inst->opcode()) {
    case Opcode::Load:
      return true;
    case Opcode::Add:
    case Opcode::Sub:
    case Opcode::Mul:
    case Opcode::FAdd:
    case Opcode::FSub:
    case Opcode::FMul:
      for (int i = 0; i < inst->numOperands(); ++i) {
        if (!self(inst->operand(i), self)) {
          return false;
        }
      }
      return true;
    default:
      return false;
    }
  };

  auto valueDependsOnLoad = [&](Value* val, Instruction* target, auto& self) -> bool {
    if (val == target) {
      return true;
    }
    auto* inst = dynamic_cast<Instruction*>(val);
    if (!inst) {
      return false;
    }
    for (int i = 0; i < inst->numOperands(); ++i) {
      if (self(inst->operand(i), target, self)) {
        return true;
      }
    }
    return false;
  };

  std::unordered_map<Value*, std::vector<Instruction*>> loadsByBase;
  std::unordered_map<Value*, std::vector<Instruction*>> storesByBase;

  for (auto* ld : memOps.loads) {
    auto* gep = dynamic_cast<Instruction*>(ld->operand(0));
    if (!gep || gep->numOperands() < 1) {
      return false;
    }
    loadsByBase[gep->operand(0)].push_back(ld);
  }
  for (auto* st : memOps.stores) {
    auto* gep = dynamic_cast<Instruction*>(st->operand(1));
    if (!gep || gep->numOperands() < 1) {
      return false;
    }
    storesByBase[gep->operand(0)].push_back(st);
  }

  for (const auto& [base, stores] : storesByBase) {
    auto loadIt = loadsByBase.find(base);
    if (loadIt == loadsByBase.end()) {
      continue;
    }
    if (stores.size() != 1 || loadIt->second.size() != 1) {
      return false;
    }
    auto* storeGep = dynamic_cast<Instruction*>(stores.front()->operand(1));
    auto* loadGep = dynamic_cast<Instruction*>(loadIt->second.front()->operand(0));
    if (!sameAccessPath(loadGep, storeGep)) {
      return false;
    }
    if (!isSupportedRmwExpr(stores.front()->operand(0), isSupportedRmwExpr)) {
      return false;
    }
    if (!valueDependsOnLoad(stores.front()->operand(0), loadIt->second.front(),
                            valueDependsOnLoad)) {
      return false;
    }
  }

  return true;
}

std::unordered_set<Value*> collectWrittenBases(const analysis::NaturalLoop& loop) {
  std::unordered_set<Value*> written;
  for (auto* bb : loop.blocks) {
    if (!bb) {
      continue;
    }
    for (auto& inst : bb->instructions()) {
      if (inst->opcode() != Opcode::Store) {
        continue;
      }
      auto* gep = dynamic_cast<Instruction*>(inst->operand(1));
      if (gep && gep->opcode() == Opcode::GEP && gep->numOperands() >= 1) {
        written.insert(gep->operand(0));
      } else {
        written.insert(inst->operand(1));
      }
    }
  }
  return written;
}

// Compute the set of instructions that need to be vectorized.
// This includes instructions on the dataflow path from vectorizable loads
// to vectorizable stores.
std::unordered_set<Instruction*> computeVecInstructions(
    const VecMemOps& memOps, const analysis::NaturalLoop& loop) {

  std::unordered_set<Instruction*> vecSet;
  std::vector<Instruction*> worklist;

  // Start from vector stores — their stored value must be vectorized
  for (auto* store : memOps.stores) {
    vecSet.insert(store);
    worklist.push_back(store);
  }

  while (!worklist.empty()) {
    auto* inst = worklist.back();
    worklist.pop_back();

    // If this is a store, examine the stored VALUE (operand 0)
    // If this is a load, it's a leaf in the vectorization graph
    // For arithmetic ops, propagate to their operands
    int maxOps = inst->numOperands();
    if (inst->opcode() == Opcode::Store) maxOps = 1; // only the value

    for (int i = 0; i < maxOps; ++i) {
      auto* op = dynamic_cast<Instruction*>(inst->operand(i));
      if (!op) continue;
      if (!op->parent() || !loop.blocks.count(op->parent())) continue;

      switch (op->opcode()) {
      case Opcode::Add: case Opcode::Sub: case Opcode::Mul:
      case Opcode::FAdd: case Opcode::FSub: case Opcode::FMul:
      case Opcode::Load:
        if (vecSet.insert(op).second)
          worklist.push_back(op);
        break;
      default:
        break;
      }
    }
  }

  return vecSet;
}

// Map scalar type to vector type
Type toVecType(Type scalar) {
  if (scalar.isF32()) return Type::v4f32();
  return Type::v4i32();
}

// Create a vector binary instruction using the builder
Instruction* createVecBinary(IRBuilder& builder, Opcode scalarOp,
                              Value* lhs, Value* rhs) {
  switch (scalarOp) {
  case Opcode::Add: case Opcode::FAdd: return builder.createVAdd(lhs, rhs);
  case Opcode::Sub: case Opcode::FSub: return builder.createVSub(lhs, rhs);
  case Opcode::Mul: case Opcode::FMul: return builder.createVMul(lhs, rhs);
  default: return nullptr;
  }
}

bool isScalarInvariantForVectorization(
    Value* val,
    Instruction* ivPhi,
    const std::unordered_set<Value*>& writtenBases) {
  if (!val || val == ivPhi) {
    return false;
  }
  if (dynamic_cast<ConstInt*>(val) || dynamic_cast<ConstFloat*>(val) ||
      dynamic_cast<Argument*>(val) || dynamic_cast<GlobalVar*>(val)) {
    return true;
  }

  auto* inst = dynamic_cast<Instruction*>(val);
  if (!inst) {
    return true;
  }
  if (inst->opcode() == Opcode::Alloca) {
    return true;
  }

  switch (inst->opcode()) {
  case Opcode::Load: {
    Value* addr = inst->operand(0);
    auto* gep = dynamic_cast<Instruction*>(addr);
    if (gep && gep->opcode() == Opcode::GEP && gep->numOperands() >= 1) {
      if (writtenBases.count(gep->operand(0))) {
        return false;
      }
    } else if (writtenBases.count(addr)) {
      return false;
    }
    return !addressDependsOnIV(addr, ivPhi) &&
           isScalarInvariantForVectorization(addr, ivPhi, writtenBases);
  }
  case Opcode::GEP:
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
  case Opcode::SIToFP:
  case Opcode::FPToSI:
  case Opcode::Neg:
  case Opcode::FNeg:
    for (int i = 0; i < inst->numOperands(); ++i) {
      if (!isScalarInvariantForVectorization(
              inst->operand(i), ivPhi, writtenBases)) {
        return false;
      }
    }
    return true;
  default:
    return false;
  }
}

Value* cloneInvariantScalar(
    Value* val,
    Instruction* ivPhi,
    const std::unordered_set<Value*>& writtenBases,
    IRBuilder& builder,
    std::unordered_map<Value*, Value*>& cache) {
  if (!val) {
    return nullptr;
  }
  auto it = cache.find(val);
  if (it != cache.end()) {
    return it->second;
  }
  if (!dynamic_cast<Instruction*>(val) ||
      !isScalarInvariantForVectorization(val, ivPhi, writtenBases)) {
    cache[val] = val;
    return val;
  }

  auto* inst = static_cast<Instruction*>(val);
  Value* cloned = val;
  switch (inst->opcode()) {
  case Opcode::Load: {
    Value* addr = cloneInvariantScalar(
        inst->operand(0), ivPhi, writtenBases, builder, cache);
    cloned = builder.createLoad(addr, inst->type());
    break;
  }
  case Opcode::GEP: {
    std::vector<Value*> indices;
    indices.reserve(inst->numOperands() > 0 ? inst->numOperands() - 1 : 0);
    for (int i = 1; i < inst->numOperands(); ++i) {
      indices.push_back(cloneInvariantScalar(
          inst->operand(i), ivPhi, writtenBases, builder, cache));
    }
    Value* base = cloneInvariantScalar(
        inst->operand(0), ivPhi, writtenBases, builder, cache);
    cloned = builder.createGEP(base, indices);
    break;
  }
  case Opcode::Add:
    cloned = builder.createAdd(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::Sub:
    cloned = builder.createSub(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::Mul:
    cloned = builder.createMul(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::SDiv:
    cloned = builder.createSDiv(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::SRem:
    cloned = builder.createSRem(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::And:
    cloned = builder.createAnd(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::Or:
    cloned = builder.createOr(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::Xor:
    cloned = builder.createXor(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::Shl:
    cloned = builder.createShl(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::Shr:
    cloned = builder.createShr(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::FAdd:
    cloned = builder.createFAdd(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::FSub:
    cloned = builder.createFSub(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::FMul:
    cloned = builder.createFMul(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::FDiv:
    cloned = builder.createFDiv(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache),
        cloneInvariantScalar(inst->operand(1), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::SIToFP:
    cloned = builder.createSIToFP(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::FPToSI:
    cloned = builder.createFPToSI(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::Neg:
    cloned = builder.createNeg(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache));
    break;
  case Opcode::FNeg:
    cloned = builder.createFNeg(
        cloneInvariantScalar(inst->operand(0), ivPhi, writtenBases, builder, cache));
    break;
  default:
    break;
  }

  cache[val] = cloned;
  return cloned;
}

Value* materializeVectorOperand(
    Value* op,
    Type vecTy,
    Instruction* ivPhi,
    Value* vecIV,
    IRBuilder& builder,
    const std::unordered_set<Value*>& writtenBases,
    const std::unordered_map<Instruction*, Value*>& s2v,
    std::unordered_map<Value*, Value*>& scalarCache) {
  auto* opInst = dynamic_cast<Instruction*>(op);
  if (opInst && s2v.count(opInst)) {
    return s2v.at(opInst);
  }
  if (opInst && isScalarInvariantForVectorization(opInst, ivPhi, writtenBases)) {
    Value* scalar = cloneInvariantScalar(
        opInst, ivPhi, writtenBases, builder, scalarCache);
    return builder.createVSplat(scalar, vecTy);
  }
  if (op == ivPhi) {
    return builder.createVSplat(vecIV, vecTy);
  }
  return builder.createVSplat(op, vecTy);
}

Instruction* tryCreateVectorFMA(
    Instruction* inst,
    Type vecTy,
    Instruction* ivPhi,
    Value* vecIV,
    IRBuilder& builder,
    const std::unordered_set<Value*>& writtenBases,
    const std::unordered_map<Instruction*, Value*>& s2v,
    std::unordered_map<Value*, Value*>& scalarCache,
    const LoopVectorizeOptions& options) {
  if (!options.enableFusedMultiplyAdd) {
    return nullptr;
  }
  if (inst->opcode() != Opcode::Add && inst->opcode() != Opcode::FAdd) {
    return nullptr;
  }

  auto tryPattern = [&](Value* maybeMul, Value* acc) -> Instruction* {
    auto* mulInst = dynamic_cast<Instruction*>(maybeMul);
    if (!mulInst) {
      return nullptr;
    }
    if (mulInst->opcode() != Opcode::Mul && mulInst->opcode() != Opcode::FMul) {
      return nullptr;
    }
    Value* accVec = materializeVectorOperand(
        acc, vecTy, ivPhi, vecIV, builder, writtenBases, s2v, scalarCache);
    Value* lhsVec = materializeVectorOperand(
        mulInst->operand(0), vecTy, ivPhi, vecIV, builder,
        writtenBases, s2v, scalarCache);
    Value* rhsVec = materializeVectorOperand(
        mulInst->operand(1), vecTy, ivPhi, vecIV, builder,
        writtenBases, s2v, scalarCache);
    return builder.createVFMA(accVec, lhsVec, rhsVec);
  };

  if (auto* fma = tryPattern(inst->operand(0), inst->operand(1))) {
    return fma;
  }
  return tryPattern(inst->operand(1), inst->operand(0));
}

// Attempt to vectorize a single loop. Returns true if successful.
bool vectorizeLoop(Function* func, const analysis::NaturalLoop& loop,
                   BasicBlock* preheader, IRBuilder& builder,
                   const LoopVectorizeOptions& options) {
  BasicBlock* header = loop.header;
  if (!header) return false;

  // 1. Find induction variable
  Instruction* ivPhi = findIVPhi(header, loop);
  if (!ivPhi) {
    traceVectorize(func, header, "skip: no canonical iv phi");
    return false;
  }

  // 2. IV must have step 1
  int step = findIVStride(ivPhi, loop);
  if (step != 1) {
    traceVectorize(func, header, "skip: iv step != 1");
    return false;
  }

  // 3. Find exit condition
  ExitInfo exit = findExit(header, ivPhi);
  if (!exit.cond || !exit.bound || !exit.exitBB) {
    traceVectorize(func, header, "skip: unsupported exit");
    return false;
  }
  // Only handle "i < bound" patterns
  if (exit.cmpOp != "slt" && exit.cmpOp != "sle" &&
      exit.cmpOp != "lt" && exit.cmpOp != "le") {
    traceVectorize(func, header, "skip: exit compare not < / <=");
    return false;
  }
  if (!exit.ivIsFirstOp) {
    traceVectorize(func, header, "skip: iv not lhs of compare");
    return false;
  }

  // 4. Safety: no calls, all stores through GEP
  if (!isBodySafe(loop)) {
    traceVectorize(func, header, "skip: body has unsafe ops");
    return false;
  }

  // 5. Collect vectorizable memory ops
  VecMemOps memOps = collectVecMemOps(loop, ivPhi);
  if (memOps.loads.empty() && memOps.stores.empty()) {
    traceVectorize(func, header, "skip: no stride-1 memops");
    return false;
  }
  auto writtenBases = collectWrittenBases(loop);
  // Keep store-only vectorization restricted to invariant-fill loops such as
  // bulk initialization. Single-store fill loops still regress.
  if (memOps.loads.empty()) {
    if (memOps.stores.size() < 2) {
      traceVectorize(func, header, "skip: no vector load");
      return false;
    }
    for (auto* st : memOps.stores) {
      if (!isScalarInvariantForVectorization(st->operand(0), ivPhi, writtenBases)) {
        traceVectorize(func, header, "skip: no vector load");
        return false;
      }
    }
  }
  // For now, require at least one vectorizable store
  if (memOps.stores.empty()) {
    traceVectorize(func, header, "skip: no vector store");
    return false;
  }

  // Bail out if any load reads from an array that is also written to
  // in the loop body. The vectorizer places all loads before all stores,
  // which would read stale data.
  {
    std::unordered_set<Value*> storeArrays;
    for (auto* st : memOps.stores) {
      auto* gep = dynamic_cast<Instruction*>(st->operand(1));
      if (gep && gep->numOperands() >= 1)
        storeArrays.insert(gep->operand(0));
    }
    bool readModifyWriteOk = isStrictReadModifyWriteLoop(memOps);
    for (auto* ld : memOps.loads) {
      auto* gep = dynamic_cast<Instruction*>(ld->operand(0));
      if (gep && gep->numOperands() >= 1 && storeArrays.count(gep->operand(0)) &&
          !readModifyWriteOk) {
        traceVectorize(func, header, "skip: store/load alias without beta rmw");
        return false;
      }
    }
  }

  // 6. Compute instructions to vectorize
  auto vecInsts = computeVecInstructions(memOps, loop);
  for (auto* ld : memOps.loads) vecInsts.insert(ld);

  {
    std::unordered_set<Instruction*> vecLoads(memOps.loads.begin(), memOps.loads.end());
    for (auto* inst : vecInsts) {
      if (inst->opcode() != Opcode::Load) continue;
      if (!vecLoads.count(inst) &&
          !isScalarInvariantForVectorization(inst, ivPhi, writtenBases)) {
        traceVectorize(func, header, "skip: load in vec graph is neither vector nor invariant");
        return false;
      }
    }
  }

  // 7. Find IV init value from preheader
  Value* ivInit = nullptr;
  for (int i = 0; i < ivPhi->numOperands(); i += 2) {
    auto* bb = dynamic_cast<BasicBlock*>(ivPhi->operand(i + 1));
    if (bb == preheader) {
      ivInit = ivPhi->operand(i);
      break;
    }
  }
  if (!ivInit) return false;

  // 8. Find the body block (successor of header inside the loop)
  BasicBlock* body = nullptr;
  for (auto* succ : header->succs()) {
    if (succ != exit.exitBB && loop.blocks.count(succ)) {
      body = succ;
      break;
    }
  }
  if (!body) return false;

  // Bail out if any stored value transitively uses the IV phi.
  // We only support splat of vector IV, not step vectors [iv, iv+1, iv+2, iv+3].
  // Don't recurse through Load instructions: the loaded value doesn't
  // computationally depend on IV (the address does, but that's separate).
  auto dependsOnIV = [&ivPhi](Value* v, auto& self) -> bool {
    if (v == ivPhi) return true;
    auto* inst = dynamic_cast<Instruction*>(v);
    if (!inst) return false;
    if (inst->opcode() == Opcode::Load) return false;
    for (int i = 0; i < inst->numOperands(); ++i)
      if (self(inst->operand(i), self)) return true;
    return false;
  };
  for (auto* store : memOps.stores) {
    if (dependsOnIV(store->operand(0), dependsOnIV)) {
      traceVectorize(func, header, "skip: store value depends on lane iv");
      return false;
    }
  }

  // =============================================================
  // Transform: create vector loop + remainder (original loop)
  // =============================================================

  bool cloneLoopLocalBound = false;
  if (auto* boundInst = dynamic_cast<Instruction*>(exit.bound)) {
    if (boundInst->parent() && loop.blocks.count(boundInst->parent())) {
      if (!isScalarInvariantForVectorization(boundInst, ivPhi, writtenBases)) {
        traceVectorize(func, header, "skip: loop-local bound is not invariant");
        return false;
      }
      cloneLoopLocalBound = true;
    }
  }

  // --- Modify preheader ---
  Instruction* preheaderTerm = preheader->terminator();
  preheader->remove(preheaderTerm);
  builder.setInsertPoint(preheader);

  Value* boundValue = exit.bound;
  if (cloneLoopLocalBound) {
    std::unordered_map<Value*, Value*> preheaderScalarCache;
    boundValue = cloneInvariantScalar(
        exit.bound, ivPhi, writtenBases, builder, preheaderScalarCache);
  }

  // Compute aligned bound: n_aligned = bound - (bound % 4)
  Value* c4 = builder.ci(4);
  Value* boundRem = builder.createSRem(boundValue, c4);
  Value* boundAligned = builder.createSub(boundValue, boundRem);
  // Guard: ivInit < boundAligned? (only if there's at least one vector iteration)
  Value* guard = builder.createICmp("lt", ivInit, boundAligned);

  auto* vecPreheader = func->newBlock("vec_ph");
  auto* vecBody = func->newBlock("vec_body");
  auto* vecLatch = func->newBlock("vec_latch");
  auto* remPreheader = func->newBlock("rem_ph");

  builder.createCondBr(guard, vecPreheader, remPreheader);

  // --- vecPreheader ---
  builder.setInsertPoint(vecPreheader);
  builder.createBr(vecBody);

  // --- vecBody ---
  builder.setInsertPoint(vecBody);

  // Vector IV: starts at ivInit, increments by 4 (updated in vecLatch)
  auto* vecIV = builder.createPhi(Type::i32(), {
    {ivInit, vecPreheader},
    {ivInit, vecLatch} // patched below (placeholder)
  });

  // Map original scalar instructions to their vector replacements
  std::unordered_map<Instruction*, Value*> s2v;
  std::unordered_map<Value*, Value*> scalarCache;

  // Vectorize loads
  for (auto* ld : memOps.loads) {
    auto* gep = dynamic_cast<Instruction*>(ld->operand(0));
    std::vector<Value*> indices;
    for (int i = 1; i < gep->numOperands(); ++i) {
      Value* idx = gep->operand(i);
      indices.push_back(cloneOffsetForVector(
          idx, ivPhi, vecIV, writtenBases, builder, scalarCache));
    }
    auto* vecGep = builder.createGEP(gep->operand(0), indices);
    auto* vload = builder.createVLoad(vecGep, toVecType(ld->type()));
    s2v[ld] = vload;
  }

  // Vectorize intermediate arithmetic BEFORE stores so s2v is populated
  std::vector<Instruction*> sortedVec(vecInsts.begin(), vecInsts.end());
  std::sort(sortedVec.begin(), sortedVec.end(),
            [](Instruction* a, Instruction* b) { return a->id() < b->id(); });

  for (auto* inst : sortedVec) {
    if (inst->opcode() == Opcode::Load || inst->opcode() == Opcode::Store)
      continue;
    if (s2v.count(inst)) continue;
    if (inst->numOperands() < 2) continue;

    Type vTy = toVecType(inst->type());
    if (auto* fused = tryCreateVectorFMA(
            inst, vTy, ivPhi, vecIV, builder,
            writtenBases, s2v, scalarCache, options)) {
      s2v[inst] = fused;
      continue;
    }

    std::vector<Value*> vecOps;
    vecOps.reserve(inst->numOperands());
    for (int i = 0; i < inst->numOperands(); ++i) {
      vecOps.push_back(
          materializeVectorOperand(
              inst->operand(i), vTy, ivPhi, vecIV, builder,
              writtenBases, s2v, scalarCache));
    }

    Instruction* vi = createVecBinary(builder, inst->opcode(),
                                       vecOps[0], vecOps[1]);
    if (vi) s2v[inst] = vi;
  }

  // Vectorize stores
  for (auto* store : memOps.stores) {
    Value* val = store->operand(0);
    auto* gep = dynamic_cast<Instruction*>(store->operand(1));
    std::vector<Value*> indices;
    for (int i = 1; i < gep->numOperands(); ++i) {
      Value* idx = gep->operand(i);
      indices.push_back(cloneOffsetForVector(
          idx, ivPhi, vecIV, writtenBases, builder, scalarCache));
    }
    auto* vecGep = builder.createGEP(gep->operand(0), indices);

    Value* vecVal = nullptr;
    auto* valInst = dynamic_cast<Instruction*>(val);
    if (valInst && s2v.count(valInst)) {
      vecVal = s2v[valInst];
    } else if (val == ivPhi) {
      return false;
    } else {
      vecVal = builder.createVSplat(val, toVecType(val->type()));
    }
    builder.createVStore(vecVal, vecGep);
  }

  // --- vecBody ends with unconditional branch to vecLatch ---
  builder.createBr(vecLatch);

  // --- vecLatch: computes vecIV+4, checks loop condition, branches back or exits ---
  builder.setInsertPoint(vecLatch);
  Value* vecIVNext = builder.createAdd(vecIV, c4);

  // Patch vecIV's second incoming (now from vecLatch)
  for (int i = 0; i < vecIV->numOperands(); i += 2) {
    if (dynamic_cast<BasicBlock*>(vecIV->operand(i + 1)) == vecLatch)
      vecIV->setOperand(i, vecIVNext);
  }

  // Vector loop condition
  Value* vcond = builder.createICmp("lt", vecIVNext, boundAligned);
  builder.createCondBr(vcond, vecBody, remPreheader);

  // --- remPreheader: bridges into the original loop (remainder) ---
  builder.setInsertPoint(remPreheader);
  auto* remIV = builder.createPhi(Type::i32(), {
    {ivInit, preheader},
    {vecIVNext, vecLatch}
  });
  builder.createBr(header);

  // --- Rewire original header's IV phi ---
  // Change the IV phi's incoming from preheader to remPreheader, using remIV
  for (int i = 0; i < ivPhi->numOperands(); i += 2) {
    auto* bb = dynamic_cast<BasicBlock*>(ivPhi->operand(i + 1));
    if (bb == preheader) {
      ivPhi->setOperand(i, remIV);
      ivPhi->setOperand(i + 1, remPreheader);
      break;
    }
  }

  // Update header predecessors: replace preheader with remPreheader
  for (auto& inst : header->instructions()) {
    if (inst->opcode() != Opcode::Phi) continue;
    if (inst.get() == ivPhi) continue; // already handled
    for (int i = 0; i < inst->numOperands(); i += 2) {
      if (dynamic_cast<BasicBlock*>(inst->operand(i + 1)) == preheader)
        inst->setOperand(i + 1, remPreheader);
    }
  }

  // Update preheader: successors now point to vecPreheader and remPreheader
  preheader->clearSuccs();
  preheader->addSuccessor(vecPreheader);
  preheader->addSuccessor(remPreheader);

  // Update header predecessors
  header->replacePredecessor(preheader, remPreheader);

  // Update CFG
  func->recomputeCFG();
  traceVectorize(func, header, "success");

  return true;
}

} // namespace

bool applyLoopVectorization(Module& mod, const LoopVectorizeOptions& options) {
  bool changed = false;

  for (auto& funcPtr : mod.functions()) {
    Function* func = funcPtr.get();
    if (!func || !func->entryBlock()) continue;
    analysis::FunctionAnalysisCache analysisCache(func);

    // Track headers that have already been vectorized (or are remainder loops)
    // to prevent infinite re-vectorization of the same loop.
    std::unordered_set<BasicBlock*> processedHeaders;

    bool funcChanged = true;
    while (funcChanged) {
      funcChanged = false;
      func->recomputeCFG();
      analysisCache.invalidateCFG();
      auto loops = analysisCache.loops();

      // Process innermost loops first (smallest block count)
      std::sort(loops.begin(), loops.end(),
                [](const analysis::NaturalLoop& a, const analysis::NaturalLoop& b) {
                  return a.blocks.size() < b.blocks.size();
                });

      for (auto& loop : loops) {
        if (processedHeaders.count(loop.header)) continue;
        auto* preheader = analysis::dedicatedPreheader(loop);
        if (!preheader) continue;

        IRBuilder builder(mod, func);
        if (vectorizeLoop(func, loop, preheader, builder, options)) {
          processedHeaders.insert(loop.header);
          funcChanged = true;
          changed = true;
          break; // CFG changed, restart analysis
        }
      }
    }
  }

  return changed;
}

} // namespace hir
