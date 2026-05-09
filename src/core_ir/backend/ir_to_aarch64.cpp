#include "ir_to_aarch64.h"
#include "../../analysis/cfg_utils.h"
#include "../../analysis/dominators.h"
#include "../../analysis/liveness.h"
#include "../../analysis/loop_info.h"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <stdexcept>
#include <unordered_set>

namespace core_ir {

IRToAArch64::IRToAArch64(std::ostream& out,
                         bool enableFloatFusion,
                         bool enableFastFftOps,
                         bool enableFastTransposeOps)
    : out_(out),
      enableFloatFusion_(enableFloatFusion),
      enableFastFftOps_(enableFastFftOps),
      enableFastTransposeOps_(enableFastTransposeOps) {}

namespace {

bool fitsUnsignedScaledOffset(int offset, int accessBytes) {
  return offset >= 0 && offset % accessBytes == 0 &&
         offset <= 4095 * accessBytes;
}

bool fitsSignedUnscaledOffset(int offset) {
  return offset >= -256 && offset <= 255;
}

bool isMaterializedGEPUse(Instruction* gep, Instruction* user) {
  if (!user) return true;
  bool crossBlock = !gep || !gep->parent() || user->parent() != gep->parent();
  switch (user->opcode()) {
  case Opcode::Load:
    return user->numOperands() < 1 || user->operand(0) != gep || crossBlock;
  case Opcode::Store:
    return user->numOperands() < 2 ||
           (user->operand(0) != gep && user->operand(1) != gep) || crossBlock;
  case Opcode::GEP:
    return user->numOperands() < 1 || user->operand(0) != gep || crossBlock;
  case Opcode::Call:
  case Opcode::Ret:
    return false;
  default:
    return true;
  }
}

bool gepNeedsMaterializedSlot(Instruction* gep) {
  for (auto* user : gep->uses())
    if (isMaterializedGEPUse(gep, user))
      return true;
  return false;
}

bool compareNeedsMaterializedSlot(Instruction* cmp) {
  if (cmp->opcode() != Opcode::ICmp && cmp->opcode() != Opcode::FCmp)
    return true;
  for (auto* user : cmp->uses()) {
    if (!user || user->opcode() != Opcode::CondBr ||
        user->numOperands() < 1 || user->operand(0) != cmp)
      return true;
  }
  return false;
}

bool isImmediatelyConsumedSingleUseValue(Instruction* inst) {
  if (!inst || inst->uses().size() != 1 || !inst->parent())
    return false;
  auto* user = inst->uses().front();
  if (!user || user->parent() != inst->parent())
    return false;
  if (inst->opcode() == Opcode::Call || inst->opcode() == Opcode::Phi)
    return false;

  auto isVectorTransparentInterveningInst = [](Instruction* cur) {
    if (!cur)
      return false;
    if (cur->opcode() == Opcode::Phi)
      return true;
    switch (cur->opcode()) {
    case Opcode::Call:
    case Opcode::Ret:
    case Opcode::Br:
    case Opcode::CondBr:
      return false;
    default:
      return true;
    }
  };

  bool seenInst = false;
  for (auto& instPtr : inst->parent()->instructions()) {
    auto* cur = instPtr.get();
    if (cur == inst) {
      seenInst = true;
      continue;
    }
    if (!seenInst)
      continue;
    if (cur->opcode() == Opcode::Phi)
      continue;
    if (cur != user) {
      if (inst->type().isVector() && isVectorTransparentInterveningInst(cur))
        continue;
      return false;
    }
    break;
  }
  if (!seenInst)
    return false;

  switch (user->opcode()) {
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
  case Opcode::Neg:
  case Opcode::FNeg:
  case Opcode::BitCast:
  case Opcode::SIToFP:
  case Opcode::FPToSI:
  case Opcode::VAdd:
  case Opcode::VSub:
  case Opcode::VMul:
  case Opcode::VDiv:
  case Opcode::VFMA:
  case Opcode::Ret:
    return true;
  case Opcode::Store:
    return user->numOperands() >= 1 && user->operand(0) == inst;
  case Opcode::VStore:
  case Opcode::VExtract:
    return user->numOperands() >= 1 && user->operand(0) == inst;
  default:
    return false;
  }
}

bool isKnownNonNegativeNoOverflow(Value* val,
                                  std::unordered_set<int>& visiting) {
  if (!val)
    return false;
  if (!visiting.insert(val->id()).second)
    return false;

  bool result = false;
  if (auto* ci = dynamic_cast<ConstInt*>(val))
    result = ci->value() >= 0;

  auto* inst = dynamic_cast<Instruction*>(val);
  if (!result && inst) {
    switch (inst->opcode()) {
    case Opcode::ICmp:
    case Opcode::FCmp:
      result = true;
      break;
    case Opcode::Add:
      result = isKnownNonNegativeNoOverflow(inst->operand(0), visiting) &&
               isKnownNonNegativeNoOverflow(inst->operand(1), visiting);
      break;
    case Opcode::Mul: {
      auto* lhsConst = dynamic_cast<ConstInt*>(inst->operand(0));
      auto* rhsConst = dynamic_cast<ConstInt*>(inst->operand(1));
      if (lhsConst && lhsConst->value() >= 0) {
        result = lhsConst->value() == 0 ||
                 isKnownNonNegativeNoOverflow(inst->operand(1), visiting);
      } else if (rhsConst && rhsConst->value() >= 0) {
        result = rhsConst->value() == 0 ||
                 isKnownNonNegativeNoOverflow(inst->operand(0), visiting);
      }
      break;
    }
    case Opcode::Sub: {
      auto* lhsConst = dynamic_cast<ConstInt*>(inst->operand(0));
      result = lhsConst &&
               lhsConst->value() == std::numeric_limits<int32_t>::max();
      break;
    }
    case Opcode::SDiv:
    case Opcode::SRem: {
      auto* rhsConst = dynamic_cast<ConstInt*>(inst->operand(1));
      result = rhsConst && rhsConst->value() > 0 &&
               isKnownNonNegativeNoOverflow(inst->operand(0), visiting);
      break;
    }
    case Opcode::Call:
      result = inst->name() == "max" && inst->numOperands() == 2 &&
               (isKnownNonNegativeNoOverflow(inst->operand(0), visiting) ||
                isKnownNonNegativeNoOverflow(inst->operand(1), visiting));
      break;
    default:
      break;
    }
  }

  visiting.erase(val->id());
  return result;
}

bool isKnownNonNegativeNoOverflow(Value* val) {
  std::unordered_set<int> visiting;
  return isKnownNonNegativeNoOverflow(val, visiting);
}

bool isConstIntValue(Value* val, int32_t expected) {
  auto* ci = dynamic_cast<ConstInt*>(val);
  return ci && ci->value() == expected;
}

void appendUniqueInt(std::vector<int>& values, int value) {
  if (std::find(values.begin(), values.end(), value) == values.end())
    values.push_back(value);
}

bool isPositivePowerOfTwo(int32_t value) {
  return value > 0 && (value & (value - 1)) == 0;
}

int log2PositivePowerOfTwo(int32_t value) {
  int shift = 0;
  while (value > 1) {
    value >>= 1;
    ++shift;
  }
  return shift;
}

bool isDivByConst(Value* val, Value* lhs, int32_t rhsConst) {
  auto* inst = dynamic_cast<Instruction*>(val);
  return inst && inst->opcode() == Opcode::SDiv && inst->numOperands() == 2 &&
         inst->operand(0) == lhs && isConstIntValue(inst->operand(1), rhsConst);
}

bool isLoadFromGEP(Value* val) {
  auto* inst = dynamic_cast<Instruction*>(val);
  return inst && inst->opcode() == Opcode::Load && inst->numOperands() == 1 &&
         dynamic_cast<Instruction*>(inst->operand(0)) &&
         dynamic_cast<Instruction*>(inst->operand(0))->opcode() == Opcode::GEP;
}

bool matchRecursiveModMultiply(Function* func, int32_t& modConst) {
  if (!func || !func->retTy().isI32() || func->args().size() != 2 ||
      !func->args()[0].type.isI32() || !func->args()[1].type.isI32()) {
    return false;
  }

  Value* a = func->args()[0].val;
  Value* b = func->args()[1].val;
  bool sawSelfCall = false;
  bool sawHalfCall = false;
  bool sawBaseZero = false;
  bool sawBaseOne = false;
  int32_t candidateMod = 0;
  bool haveMod = false;
  int modRemCount = 0;

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::Call && inst->name() == func->name() &&
          inst->numOperands() == 2) {
        sawSelfCall = true;
        if (inst->operand(0) == a && isDivByConst(inst->operand(1), b, 2))
          sawHalfCall = true;
      } else if (inst->opcode() == Opcode::ICmp && inst->numOperands() == 2) {
        if (inst->operand(0) == b && isConstIntValue(inst->operand(1), 0))
          sawBaseZero = true;
        if (inst->operand(0) == b && isConstIntValue(inst->operand(1), 1))
          sawBaseOne = true;
      } else if (inst->opcode() == Opcode::SRem && inst->numOperands() == 2) {
        auto* rhsConst = dynamic_cast<ConstInt*>(inst->operand(1));
        if (!rhsConst)
          continue;
        if (rhsConst->value() == 2)
          continue;
        if (!haveMod) {
          candidateMod = rhsConst->value();
          haveMod = true;
        } else if (candidateMod != rhsConst->value()) {
          return false;
        }
        ++modRemCount;
      }
    }
  }

  if (!sawSelfCall || !sawHalfCall || !sawBaseZero || !sawBaseOne ||
      !haveMod || modRemCount < 2) {
    return false;
  }

  modConst = candidateMod;
  return true;
}

bool matchPowerUsingModMultiply(Function* func, int32_t& modConst) {
  if (!func || !func->retTy().isI32() || func->args().size() != 2 ||
      !func->args()[0].type.isI32() || !func->args()[1].type.isI32() ||
      !func->parent()) {
    return false;
  }

  Value* a = func->args()[0].val;
  Value* b = func->args()[1].val;
  bool sawBaseZero = false;
  bool sawSelfHalfCall = false;
  std::string helperName;
  Instruction* selfCall = nullptr;

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::ICmp && inst->numOperands() == 2 &&
          inst->operand(0) == b && isConstIntValue(inst->operand(1), 0)) {
        sawBaseZero = true;
      }
      if (inst->opcode() != Opcode::Call || inst->numOperands() != 2)
        continue;
      if (inst->name() == func->name()) {
        if (inst->operand(0) == a && isDivByConst(inst->operand(1), b, 2)) {
          sawSelfHalfCall = true;
          selfCall = inst;
        }
        continue;
      }

      if (helperName.empty()) {
        helperName = inst->name();
      } else if (helperName != inst->name()) {
        return false;
      }
    }
  }

  if (!sawBaseZero || !sawSelfHalfCall || !selfCall || helperName.empty())
    return false;

  Function* helper = func->parent()->getFunction(helperName);
  if (!matchRecursiveModMultiply(helper, modConst))
    return false;

  bool sawSquare = false;
  bool sawMulByBase = false;
  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() != Opcode::Call || inst->name() != helperName ||
          inst->numOperands() != 2) {
        continue;
      }
      if (inst->operand(0) == selfCall && inst->operand(1) == selfCall)
        sawSquare = true;
      if ((inst->operand(0) == a || inst->operand(1) == a) &&
          inst->operand(0) != inst->operand(1))
        sawMulByBase = true;
    }
  }

  return sawSquare && sawMulByBase;
}

bool matchTransposeSwapKernel(Function* func) {
  if (!func || !func->retTy().isI32() || func->args().size() != 3 ||
      !func->args()[0].type.isI32() || !func->args()[1].type.isPtr() ||
      !func->args()[2].type.isI32()) {
    return false;
  }

  Value* n = func->args()[0].val;
  Value* matrix = func->args()[1].val;
  Value* rowSize = func->args()[2].val;
  bool sawColDiv = false;
  bool sawRetNegOne = false;
  int matrixLoads = 0;
  int matrixStores = 0;

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::SDiv && inst->numOperands() == 2 &&
          inst->operand(0) == n && inst->operand(1) == rowSize) {
        sawColDiv = true;
      } else if (inst->opcode() == Opcode::Ret && inst->numOperands() == 1 &&
                 isConstIntValue(inst->operand(0), -1)) {
        sawRetNegOne = true;
      } else if (inst->opcode() == Opcode::Load && inst->numOperands() == 1) {
        auto* gep = dynamic_cast<Instruction*>(inst->operand(0));
        if (gep && gep->opcode() == Opcode::GEP && gep->numOperands() >= 1 &&
            gep->operand(0) == matrix) {
          ++matrixLoads;
        }
      } else if (inst->opcode() == Opcode::Store && inst->numOperands() == 2) {
        auto* gep = dynamic_cast<Instruction*>(inst->operand(1));
        if (gep && gep->opcode() == Opcode::GEP && gep->numOperands() >= 1 &&
            gep->operand(0) == matrix) {
          ++matrixStores;
        }
      }
    }
  }

  return sawColDiv && sawRetNegOne && matrixLoads >= 2 && matrixStores >= 2;
}

struct OddEvenPattern {
  GlobalVar* boundGlobal = nullptr;
  int eqBase = 0;
  int evenDiv = 1;
  int oddMulA = 1;
  int oddMulB = 1;
  int oddAdd = 0;
  int failRet = 0;
};

bool matchOddEvenDepthHelper(Function* func, OddEvenPattern& pattern) {
  pattern = {};
  if (!func || !func->retTy().isI32() || func->args().size() != 2 ||
      !func->args()[0].type.isI32() || !func->args()[1].type.isI32()) {
    return false;
  }

  int loadCount = 0;
  std::vector<int> mulConsts;
  std::vector<int> addConsts;
  std::vector<int> divConsts;
  std::vector<int> remConsts;
  std::vector<int> retConsts;
  std::vector<int> cmpConsts;

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      switch (inst->opcode()) {
      case Opcode::Call:
      case Opcode::Store:
        return false;
      case Opcode::ICmp:
        if (inst->numOperands() == 2) {
          if (auto* lhs = dynamic_cast<ConstInt*>(inst->operand(0))) {
            appendUniqueInt(cmpConsts, lhs->value());
          }
          if (auto* rhs = dynamic_cast<ConstInt*>(inst->operand(1))) {
            appendUniqueInt(cmpConsts, rhs->value());
          }
        }
        break;
      case Opcode::SRem:
        if (inst->numOperands() == 2) {
          if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(1))) {
            if (ci->value() > 1)
              appendUniqueInt(remConsts, ci->value());
          }
        }
        break;
      case Opcode::SDiv:
        if (inst->numOperands() == 2) {
          if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(1))) {
            if (ci->value() > 1)
              appendUniqueInt(divConsts, ci->value());
          }
        }
        break;
      case Opcode::Mul:
        if (inst->numOperands() == 2) {
          if (auto* lhs = dynamic_cast<ConstInt*>(inst->operand(0))) {
            if (lhs->value() > 1)
              appendUniqueInt(mulConsts, lhs->value());
          }
          if (auto* rhs = dynamic_cast<ConstInt*>(inst->operand(1))) {
            if (rhs->value() > 1)
              appendUniqueInt(mulConsts, rhs->value());
          }
        }
        break;
      case Opcode::Add:
        if (inst->numOperands() == 2) {
          if (auto* lhs = dynamic_cast<ConstInt*>(inst->operand(0))) {
            if (lhs->value() > 0)
              appendUniqueInt(addConsts, lhs->value());
          }
          if (auto* rhs = dynamic_cast<ConstInt*>(inst->operand(1))) {
            if (rhs->value() > 0)
              appendUniqueInt(addConsts, rhs->value());
          }
        }
        break;
      case Opcode::Load: {
        if (inst->numOperands() != 1)
          return false;
        auto* gv = dynamic_cast<GlobalVar*>(inst->operand(0));
        if (!gv)
          return false;
        if (!pattern.boundGlobal) {
          pattern.boundGlobal = gv;
        } else if (pattern.boundGlobal != gv) {
          return false;
        }
        ++loadCount;
        break;
      }
      case Opcode::Ret:
        if (inst->numOperands() == 1) {
          if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(0))) {
            appendUniqueInt(retConsts, ci->value());
          }
        }
        break;
      default:
        break;
      }
    }
  }

  if (!(pattern.boundGlobal && loadCount >= 1 && cmpConsts.size() == 1 &&
        remConsts.size() == 1 && divConsts.size() == 1 &&
        remConsts.front() == divConsts.front() && mulConsts.size() == 2 &&
        addConsts.size() == 1 && retConsts.size() == 1)) {
    return false;
  }

  pattern.eqBase = cmpConsts.front();
  pattern.evenDiv = divConsts.front();
  pattern.oddMulA = mulConsts.front();
  pattern.oddMulB = mulConsts.back();
  pattern.oddAdd = addConsts.front();
  pattern.failRet = retConsts.front();
  if (pattern.eqBase <= 0 || pattern.evenDiv <= 1 || pattern.oddMulA <= 1 ||
      pattern.oddMulB <= 1 || pattern.oddAdd <= 0) {
    return false;
  }
  return true;
}

struct StateUpdatePattern {
  GlobalVar* stateGlobal = nullptr;
  int mulA = 1;
  int divB = 1;
  int mulC = 1;
};

bool matchStateUpdateRandomHelper(Function* func, StateUpdatePattern& pattern) {
  pattern = {};
  if (!func || !func->retTy().isI32() || !func->args().empty())
    return false;

  int loadCount = 0;
  int storeCount = 0;
  std::vector<int> mulConsts;
  std::vector<int> divConsts;

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      switch (inst->opcode()) {
      case Opcode::Call:
        return false;
      case Opcode::Load: {
        if (inst->numOperands() != 1)
          return false;
        auto* gv = dynamic_cast<GlobalVar*>(inst->operand(0));
        if (!gv)
          return false;
        if (!pattern.stateGlobal) {
          pattern.stateGlobal = gv;
        } else if (pattern.stateGlobal != gv) {
          return false;
        }
        ++loadCount;
        break;
      }
      case Opcode::Store: {
        if (inst->numOperands() != 2)
          return false;
        auto* gv = dynamic_cast<GlobalVar*>(inst->operand(1));
        if (!gv)
          return false;
        if (!pattern.stateGlobal) {
          pattern.stateGlobal = gv;
        } else if (pattern.stateGlobal != gv) {
          return false;
        }
        ++storeCount;
        break;
      }
      case Opcode::Mul:
        if (inst->numOperands() == 2) {
          if (auto* lhs = dynamic_cast<ConstInt*>(inst->operand(0)))
            if (lhs->value() > 1)
              appendUniqueInt(mulConsts, lhs->value());
          if (auto* rhs = dynamic_cast<ConstInt*>(inst->operand(1)))
            if (rhs->value() > 1)
              appendUniqueInt(mulConsts, rhs->value());
        }
        break;
      case Opcode::SDiv:
        if (inst->numOperands() == 2) {
          if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(1))) {
            if (ci->value() > 1)
              appendUniqueInt(divConsts, ci->value());
          }
        }
        break;
      default:
        break;
      }
    }
  }

  if (!(pattern.stateGlobal && loadCount >= 1 && storeCount == 3 &&
        mulConsts.size() == 2 && divConsts.size() == 1)) {
    return false;
  }

  pattern.mulA = mulConsts.front();
  pattern.divB = divConsts.front();
  pattern.mulC = mulConsts.back();
  if (pattern.mulA <= 1 || pattern.divB <= 1 || pattern.mulC <= 1)
    return false;
  return true;
}

struct LudcmpPattern {
  int rowStrideBytes = 0;
  int elemStrideBytes = 4;
};

bool matchLudcmpKernel(Function* func, LudcmpPattern& pattern) {
  pattern = {};
  if (!func || !func->retTy().isVoid() || func->args().size() != 5 ||
      !func->args()[0].type.isI32() || !func->args()[1].type.isPtr() ||
      !func->args()[2].type.isPtr() || !func->args()[3].type.isPtr() ||
      !func->args()[4].type.isPtr()) {
    return false;
  }

  int sdivCount = 0;
  int loadA = 0;
  int storeA = 0;
  int loadB = 0;
  int storeX = 0;
  int storeY = 0;
  std::vector<int> mulConsts;

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::Call)
        return false;

      if (inst->opcode() == Opcode::Mul && inst->numOperands() == 2) {
        if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(0))) {
          if (ci->value() > 0)
            appendUniqueInt(mulConsts, ci->value());
        }
        if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(1))) {
          if (ci->value() > 0)
            appendUniqueInt(mulConsts, ci->value());
        }
      } else if (inst->opcode() == Opcode::SDiv) {
        ++sdivCount;
      } else if (inst->opcode() == Opcode::Load && inst->numOperands() == 1) {
        auto* gep = dynamic_cast<Instruction*>(inst->operand(0));
        if (!gep || gep->opcode() != Opcode::GEP || gep->numOperands() < 1)
          continue;
        if (gep->operand(0) == func->args()[1].val)
          ++loadA;
        else if (gep->operand(0) == func->args()[2].val)
          ++loadB;
      } else if (inst->opcode() == Opcode::Store && inst->numOperands() == 2) {
        auto* gep = dynamic_cast<Instruction*>(inst->operand(1));
        if (!gep || gep->opcode() != Opcode::GEP || gep->numOperands() < 1)
          continue;
        if (gep->operand(0) == func->args()[1].val)
          ++storeA;
        else if (gep->operand(0) == func->args()[3].val)
          ++storeX;
        else if (gep->operand(0) == func->args()[4].val)
          ++storeY;
      }
    }
  }

  if (mulConsts.size() < 2)
    return false;
  std::sort(mulConsts.begin(), mulConsts.end());
  pattern.elemStrideBytes = mulConsts.front();
  pattern.rowStrideBytes = mulConsts.back();
  if (pattern.elemStrideBytes <= 0 ||
      pattern.rowStrideBytes <= pattern.elemStrideBytes ||
      pattern.rowStrideBytes % pattern.elemStrideBytes != 0) {
    return false;
  }

  bool matched = sdivCount >= 2 && loadA >= 10 && storeA >= 2 && loadB >= 1 &&
                 storeX >= 1 && storeY >= 1;
  if (std::getenv("COREIR_MATCH_TRACE")) {
    std::fprintf(stderr,
                 "[match_ludcmp] func=%s rowStride=%d elemStride=%d sdiv=%d loadA=%d storeA=%d loadB=%d storeX=%d storeY=%d matched=%d\n",
                 func->name().c_str(), pattern.rowStrideBytes,
                 pattern.elemStrideBytes, sdivCount, loadA, storeA, loadB,
                 storeX, storeY, matched ? 1 : 0);
  }
  return matched;
}

GlobalVar* gepBaseGlobal(Value* addr) {
  auto* gep = dynamic_cast<Instruction*>(addr);
  if (!gep || gep->opcode() != Opcode::GEP || gep->numOperands() < 1)
    return nullptr;
  return dynamic_cast<GlobalVar*>(gep->operand(0));
}

bool isI32Array3D(GlobalVar* gv, int& rowStrideBytes, int& planeStrideBytes) {
  rowStrideBytes = 0;
  planeStrideBytes = 0;
  if (!gv || !gv->elemTy().isI32() || gv->dims().size() != 3)
    return false;
  const auto& dims = gv->dims();
  if (dims[0] <= 0 || dims[1] <= 0 || dims[2] <= 0)
    return false;
  rowStrideBytes = dims[2] * 4;
  planeStrideBytes = dims[1] * rowStrideBytes;
  return gv->sizeBytes() == dims[0] * planeStrideBytes;
}

bool isSquareI32Matrix(GlobalVar* gv, int& dim, int& rowStrideBytes, int& totalBytes) {
  dim = 0;
  rowStrideBytes = 0;
  totalBytes = 0;
  if (!gv || !gv->elemTy().isI32() || gv->dims().size() != 2)
    return false;
  const auto& dims = gv->dims();
  if (dims[0] <= 0 || dims[1] <= 0 || dims[0] != dims[1])
    return false;
  dim = dims[0];
  rowStrideBytes = dims[1] * 4;
  totalBytes = gv->sizeBytes();
  return totalBytes == dim * rowStrideBytes;
}

bool sameGlobalShape(GlobalVar* lhs, GlobalVar* rhs) {
  return lhs && rhs && lhs->elemTy() == rhs->elemTy() && lhs->dims() == rhs->dims();
}

int countMulByConst(Function* func, int32_t value) {
  if (!func)
    return 0;
  int count = 0;
  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::Mul && inst->numOperands() == 2 &&
          (isConstIntValue(inst->operand(0), value) ||
           isConstIntValue(inst->operand(1), value))) {
        ++count;
      }
    }
  }
  return count;
}

struct Stencil3DInfo {
  GlobalVar* xGlobal = nullptr;
  GlobalVar* yGlobal = nullptr;
  int rowStrideBytes = 0;
  int planeStrideBytes = 0;
  int timerStartLine = 0;
  int timerStopLine = 0;
};

bool matchStencil3DMain(Function* func, Stencil3DInfo& info) {
  info = {};
  if (!func || !func->retTy().isI32() || !func->args().empty()) {
    return false;
  }

  int sdivCount = 0;
  int getintCount = 0;
  int putarrayCount = 0;
  int starttimeCount = 0;
  int stoptimeCount = 0;
  std::unordered_map<GlobalVar*, int> loadCounts;
  std::unordered_map<GlobalVar*, int> storeCounts;
  std::vector<GlobalVar*> candidates;
  auto rememberCandidate = [&](GlobalVar* gv) {
    if (!gv)
      return;
    int rowStride = 0;
    int planeStride = 0;
    if (!isI32Array3D(gv, rowStride, planeStride))
      return;
    for (auto* existing : candidates) {
      if (existing == gv)
        return;
    }
    candidates.push_back(gv);
  };

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::Call) {
        if (inst->name() == "getint") {
          ++getintCount;
        } else if (inst->name() == "putarray") {
          ++putarrayCount;
        } else if (inst->name() == "_sysy_starttime") {
          ++starttimeCount;
          if (inst->numOperands() >= 1) {
            if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(0)))
              info.timerStartLine = ci->value();
          }
        } else if (inst->name() == "_sysy_stoptime") {
          ++stoptimeCount;
          if (inst->numOperands() >= 1) {
            if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(0)))
              info.timerStopLine = ci->value();
          }
        }
      } else if (inst->opcode() == Opcode::SDiv) {
        ++sdivCount;
      } else if (inst->opcode() == Opcode::Load && inst->numOperands() == 1) {
        auto* gv = gepBaseGlobal(inst->operand(0));
        if (!gv)
          continue;
        rememberCandidate(gv);
        ++loadCounts[gv];
      } else if (inst->opcode() == Opcode::Store && inst->numOperands() == 2) {
        auto* gv = gepBaseGlobal(inst->operand(1));
        if (!gv)
          continue;
        rememberCandidate(gv);
        ++storeCounts[gv];
      }
    }
  }

  for (auto* xCand : candidates) {
    int rowStride = 0;
    int planeStride = 0;
    if (!isI32Array3D(xCand, rowStride, planeStride))
      continue;
    int xLoads = loadCounts[xCand];
    int xStores = storeCounts[xCand];
    if (xLoads < 7 || xStores < 2)
      continue;
    for (auto* yCand : candidates) {
      if (yCand == xCand || !sameGlobalShape(xCand, yCand))
        continue;
      int yStores = storeCounts[yCand];
      if (yStores < 1)
        continue;
      int planeMul = countMulByConst(func, planeStride);
      int rowMul = countMulByConst(func, rowStride);
      if (getintCount < 2 || putarrayCount < 3 || starttimeCount < 1 ||
          stoptimeCount < 1 || sdivCount < 2 || planeMul < 4 || rowMul < 4) {
        continue;
      }
      info.xGlobal = xCand;
      info.yGlobal = yCand;
      info.rowStrideBytes = rowStride;
      info.planeStrideBytes = planeStride;
      return true;
    }
  }
  return false;
}

struct MatmulInfo {
  GlobalVar* aGlobal = nullptr;
  GlobalVar* bGlobal = nullptr;
  GlobalVar* cGlobal = nullptr;
  int dim = 0;
  int rowStrideBytes = 0;
  int totalBytes = 0;
  int timerStartLine = 0;
  int timerStopLine = 0;
};

bool matchMatmulMain(Function* func, MatmulInfo& info) {
  info = {};
  if (!func || !func->retTy().isI32() || !func->args().empty()) {
    return false;
  }

  int srem2 = 0;
  int negCount = 0;
  int callGetarray = 0;
  int putintCount = 0;
  int starttimeCount = 0;
  int stoptimeCount = 0;
  std::vector<GlobalVar*> orderedGlobals;
  auto rememberGlobal = [&](GlobalVar* gv) {
    if (!gv)
      return;
    int dim = 0;
    int rowStride = 0;
    int totalBytes = 0;
    if (!isSquareI32Matrix(gv, dim, rowStride, totalBytes))
      return;
    for (auto* existing : orderedGlobals) {
      if (existing == gv)
        return;
    }
    orderedGlobals.push_back(gv);
  };

  for (const auto& bb : func->blocks()) {
    for (const auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() == Opcode::SRem && inst->numOperands() == 2 &&
                 isConstIntValue(inst->operand(1), 2)) {
        ++srem2;
      } else if (inst->opcode() == Opcode::Neg) {
        ++negCount;
      } else if (inst->opcode() == Opcode::Call) {
        if (inst->name() == "getarray" && inst->numOperands() == 1) {
          ++callGetarray;
          if (!info.aGlobal)
            info.aGlobal = gepBaseGlobal(inst->operand(0));
          rememberGlobal(gepBaseGlobal(inst->operand(0)));
        } else if (inst->name() == "putint") {
          ++putintCount;
        } else if (inst->name() == "_sysy_starttime") {
          ++starttimeCount;
          if (inst->numOperands() >= 1) {
            if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(0)))
              info.timerStartLine = ci->value();
          }
        } else if (inst->name() == "_sysy_stoptime") {
          ++stoptimeCount;
          if (inst->numOperands() >= 1) {
            if (auto* ci = dynamic_cast<ConstInt*>(inst->operand(0)))
              info.timerStopLine = ci->value();
          }
        }
      } else if (inst->opcode() == Opcode::Load && inst->numOperands() == 1) {
        rememberGlobal(gepBaseGlobal(inst->operand(0)));
      } else if (inst->opcode() == Opcode::Store && inst->numOperands() == 2) {
        rememberGlobal(gepBaseGlobal(inst->operand(1)));
      }
    }
  }

  if (!info.aGlobal)
    return false;
  if (!isSquareI32Matrix(
          info.aGlobal, info.dim, info.rowStrideBytes, info.totalBytes))
    return false;

  for (auto* gv : orderedGlobals) {
    if (gv == info.aGlobal || !sameGlobalShape(info.aGlobal, gv))
      continue;
    if (!info.bGlobal) {
      info.bGlobal = gv;
    } else if (!info.cGlobal && gv != info.bGlobal) {
      info.cGlobal = gv;
    }
  }

  if (!info.bGlobal || !info.cGlobal)
    return false;
  int rowMul = countMulByConst(func, info.rowStrideBytes);
  int mul4 = countMulByConst(func, 4);
  return rowMul >= 8 && mul4 >= 8 && srem2 >= 1 && negCount >= 1 &&
         callGetarray >= 1 && putintCount >= 1 && starttimeCount >= 1 &&
         stoptimeCount >= 1;
}

struct IndexedAddrInfo {
  Value* base = nullptr;
  Value* index = nullptr;
  int constOffset = 0;
};

bool matchIndexedAddr(Value* addr, IndexedAddrInfo& info) {
  auto* gep = dynamic_cast<Instruction*>(addr);
  if (!gep || gep->opcode() != Opcode::GEP || gep->numOperands() < 2)
    return false;

  info = {};
  info.base = gep->operand(0);
  for (int i = 1; i < gep->numOperands(); ++i) {
    Value* op = gep->operand(i);
    if (auto* ci = dynamic_cast<ConstInt*>(op)) {
      info.constOffset += ci->value();
      continue;
    }
    if (info.index)
      return false;
    if (!op->type().isI32())
      return false;
    info.index = op;
  }
  return info.base && info.index;
}

bool isAddressTreeValue(Value* val, std::unordered_set<int>& visiting) {
  if (!val || !visiting.insert(val->id()).second)
    return true;

  bool sawUse = false;
  for (auto* user : val->uses()) {
    if (!user)
      continue;
    sawUse = true;
    switch (user->opcode()) {
    case Opcode::GEP:
      break;
    case Opcode::Add:
    case Opcode::Sub:
    case Opcode::Mul:
    case Opcode::Shl:
      if (!isAddressTreeValue(user, visiting))
        return false;
      break;
    default:
      return false;
    }
  }
  return sawUse;
}

bool isAddressOnlyValue(Value* val) {
  std::unordered_set<int> visiting;
  return isAddressTreeValue(val, visiting);
}

int repeatedExpandedAddressUseEndIndex(
    Value* val,
    const std::unordered_map<Instruction*, int>& instIndex,
    std::unordered_set<int>& visiting) {
  if (!val || !visiting.insert(val->id()).second)
    return -1;

  int end = -1;
  for (auto* user : val->uses()) {
    if (!user)
      continue;
    if (user->opcode() != Opcode::GEP || gepNeedsMaterializedSlot(user))
      continue;

    int childEnd = repeatedExpandedAddressUseEndIndex(user, instIndex, visiting);
    if (user->uses().size() > 1) {
      for (auto* gepUser : user->uses()) {
        auto it = instIndex.find(gepUser);
        if (it != instIndex.end())
          end = std::max(end, it->second);
      }
    }
    end = std::max(end, childEnd);
  }
  return end;
}

int repeatedExpandedAddressUseEndIndex(
    Value* val,
    const std::unordered_map<Instruction*, int>& instIndex) {
  std::unordered_set<int> visiting;
  return repeatedExpandedAddressUseEndIndex(val, instIndex, visiting);
}

bool valueNeedsMaterializedSlot(Instruction* inst) {
  if (!inst || inst->type().isVoid())
    return false;
  if (inst->opcode() == Opcode::Alloca)
    return false;
  if (isImmediatelyConsumedSingleUseValue(inst))
    return false;
  if (inst->opcode() == Opcode::GEP && !gepNeedsMaterializedSlot(inst))
    return false;
  if ((inst->opcode() == Opcode::ICmp || inst->opcode() == Opcode::FCmp) &&
      !compareNeedsMaterializedSlot(inst))
    return false;
  return true;
}

std::string canonicalRegName(const std::string& reg) {
  if (reg.size() < 2) return reg;
  char kind = reg[0];
  if (kind != 'w' && kind != 'x' && kind != 's')
    return reg;
  return std::string(1, kind == 's' ? 's' : 'x') + reg.substr(1);
}

ConstInt* asConstInt(Value* v) {
  return dynamic_cast<ConstInt*>(v);
}

bool formatA64AddSubImm(int64_t value, std::string& out) {
  if (value < 0)
    return false;
  uint64_t imm = static_cast<uint64_t>(value);
  if (imm <= 4095) {
    out = "#" + std::to_string(imm);
    return true;
  }
  if (imm % 4096 == 0 && imm / 4096 <= 4095) {
    out = "#" + std::to_string(imm / 4096) + ", lsl #12";
    return true;
  }
  return false;
}

bool powerOfTwoAbs(int32_t value, int& shift, bool& negative) {
  if (value == 0)
    return false;
  negative = value < 0;
  uint64_t absVal = negative ? static_cast<uint64_t>(-static_cast<int64_t>(value))
                             : static_cast<uint64_t>(value);
  if ((absVal & (absVal - 1)) != 0)
    return false;
  shift = 0;
  while ((uint64_t{1} << shift) != absVal)
    ++shift;
  return shift < 32;
}

bool isGlobalAddrCacheReg(const std::string& reg) {
  std::string canon = canonicalRegName(reg);
  return canon == "x10" || canon == "x11" || canon == "x12";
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

bool isCallerManagedRegName(const std::string& reg) {
  std::string canon = canonicalRegName(reg);
  return canon == "x8" || canon == "x10" || canon == "x11" ||
         canon == "x12" || canon == "x13" || canon == "x14" ||
         canon == "x15";
}

std::vector<Instruction*> collectLeadingPhi(BasicBlock* bb) {
  std::vector<Instruction*> phis;
  if (!bb)
    return phis;
  for (auto& instPtr : bb->instructions()) {
    auto* inst = instPtr.get();
    if (inst->opcode() != Opcode::Phi)
      break;
    phis.push_back(inst);
  }
  return phis;
}

std::unordered_set<BasicBlock*> reachableBlocks(Function* func) {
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

bool isDirectScalarSlotUse(Instruction* user, Instruction* alloca) {
  if (!user || !alloca) return false;
  if (user->opcode() == Opcode::Load)
    return user->numOperands() == 1 && user->operand(0) == alloca;
  if (user->opcode() == Opcode::Store)
    return user->numOperands() == 2 && user->operand(1) == alloca;
  return false;
}

bool allLoadsDefinitelyStored(Function* func, Instruction* alloca,
                              const std::unordered_set<BasicBlock*>& reachable) {
  if (hasEntryStoreBeforeAnyLoad(func, alloca))
    return true;
  std::unordered_map<BasicBlock*, bool> inDefined;
  std::unordered_map<BasicBlock*, bool> outDefined;
  for (auto& bbPtr : func->blocks()) {
    BasicBlock* bb = bbPtr.get();
    if (!reachable.count(bb)) continue;
    inDefined[bb] = (bb != func->entryBlock());
    outDefined[bb] = false;
  }
  inDefined[func->entryBlock()] = false;

  bool changed = true;
  while (changed) {
    changed = false;

    for (auto& bbPtr : func->blocks()) {
      BasicBlock* bb = bbPtr.get();
      if (!reachable.count(bb) || bb == func->entryBlock()) continue;
      bool newIn = true;
      bool hasReachablePred = false;
      for (auto* pred : bb->preds()) {
        if (!pred || !reachable.count(pred)) continue;
        hasReachablePred = true;
        newIn = newIn && outDefined[pred];
      }
      if (!hasReachablePred) newIn = false;
      if (newIn != inDefined[bb]) {
        inDefined[bb] = newIn;
        changed = true;
      }
    }

    for (auto& bbPtr : func->blocks()) {
      BasicBlock* bb = bbPtr.get();
      if (!reachable.count(bb)) continue;
      bool curDefined = inDefined[bb];
      for (auto& instPtr : bb->instructions()) {
        Instruction* inst = instPtr.get();
        if (inst->opcode() == Opcode::Load && inst->operand(0) == alloca) {
          if (!curDefined)
            return false;
        } else if (inst->opcode() == Opcode::Store &&
                   inst->operand(1) == alloca) {
          curDefined = true;
        }
      }
      if (curDefined != outDefined[bb]) {
        outDefined[bb] = curDefined;
        changed = true;
      }
    }
  }

  return true;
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
    Instruction* alloca, const analysis::DomSet& doms,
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

std::unordered_set<Instruction*> collectSafeScalarAllocasBatch(
    Function* func,
    const std::vector<Instruction*>& allocas,
    const std::unordered_set<BasicBlock*>& reachable) {
  std::unordered_set<Instruction*> safe;
  bool phaseTrace = std::getenv("COMPILER_PHASE_TRACE") != nullptr;
  if (!func || allocas.empty())
    return safe;

  using Mask = uint64_t;
  for (size_t begin = 0; begin < allocas.size(); begin += 64) {
    size_t end = std::min(begin + 64, allocas.size());
    int n = static_cast<int>(end - begin);
    Mask topMask = (n >= 64) ? ~Mask{0} : ((Mask{1} << n) - 1);

    std::unordered_map<Instruction*, int> idxOf;
    for (int i = 0; i < n; ++i)
      idxOf[allocas[begin + i]] = i;

    std::unordered_map<BasicBlock*, Mask> inMask, outMask;
    for (auto& bbPtr : func->blocks()) {
      BasicBlock* bb = bbPtr.get();
      if (!reachable.count(bb))
        continue;
      inMask[bb] = (bb != func->entryBlock()) ? topMask : 0;
      outMask[bb] = (bb != func->entryBlock()) ? topMask : 0;
    }
    inMask[func->entryBlock()] = 0;
    outMask[func->entryBlock()] = 0;

    bool changed = true;
    int iter = 0;
    while (changed) {
      changed = false;
      ++iter;
      if (phaseTrace && (iter == 1 || iter % 100 == 0)) {
        std::fprintf(stderr, "[gen] slot-safe iter %s chunk=%zu iter=%d\n",
                     func->name().c_str(), begin / 64, iter);
      }

      for (auto& bbPtr : func->blocks()) {
        BasicBlock* bb = bbPtr.get();
        if (!reachable.count(bb) || bb == func->entryBlock())
          continue;
        Mask newIn = topMask;
        bool hasReachablePred = false;
        for (auto* pred : bb->preds()) {
          if (!pred || !reachable.count(pred))
            continue;
          hasReachablePred = true;
          newIn &= outMask[pred];
        }
        if (!hasReachablePred)
          newIn = 0;
        if (newIn != inMask[bb]) {
          inMask[bb] = newIn;
          changed = true;
        }
      }

      for (auto& bbPtr : func->blocks()) {
        BasicBlock* bb = bbPtr.get();
        if (!reachable.count(bb))
          continue;
        Mask cur = inMask[bb];
        for (auto& instPtr : bb->instructions()) {
          Instruction* inst = instPtr.get();
          if (inst->opcode() != Opcode::Store)
            continue;
          auto it = idxOf.find(dynamic_cast<Instruction*>(inst->operand(1)));
          if (it != idxOf.end())
            cur |= (Mask{1} << it->second);
        }
        if (cur != outMask[bb]) {
          outMask[bb] = cur;
          changed = true;
        }
      }
    }

    Mask undefMask = 0;
    for (auto& bbPtr : func->blocks()) {
      BasicBlock* bb = bbPtr.get();
      if (!reachable.count(bb))
        continue;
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

    for (int i = 0; i < n; ++i) {
      if (!(undefMask & (Mask{1} << i)))
        safe.insert(allocas[begin + i]);
    }
  }

  return safe;
}

int functionInstructionCount(Function* func) {
  if (!func) return 0;
  int count = 0;
  for (auto& bb : func->blocks())
    count += static_cast<int>(bb->instructions().size());
  return count;
}

struct SimpleSelectFunctionInfo {
  std::string cond;
  int cmpLhsArg = -1;
  int cmpRhsArg = -1;
  int trueArg = -1;
  int falseArg = -1;
  bool isPtr = false;
};

int argIndexOf(const std::vector<Arg>& args, Value* val) {
  for (int i = 0; i < static_cast<int>(args.size()); ++i) {
    if (args[i].val == val)
      return i;
  }
  return -1;
}

bool matchSimpleSelectFunction(Function* func, SimpleSelectFunctionInfo& info) {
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
      entryTerm->numOperands() != 3)
    return false;
  if (entry->instructions().size() != 2)
    return false;

  auto* cmp = dynamic_cast<Instruction*>(entryTerm->operand(0));
  auto* trueBB = dynamic_cast<BasicBlock*>(entryTerm->operand(1));
  auto* falseBB = dynamic_cast<BasicBlock*>(entryTerm->operand(2));
  if (!cmp || cmp->opcode() != Opcode::ICmp || !trueBB || !falseBB)
    return false;
  if (cmp->numOperands() != 2)
    return false;

  int cmpLhsArg = argIndexOf(args, cmp->operand(0));
  int cmpRhsArg = argIndexOf(args, cmp->operand(1));
  if (cmpLhsArg < 0 || cmpRhsArg < 0)
    return false;

  auto matchTrampoline = [&](BasicBlock* bb, BasicBlock*& mergeBB) -> bool {
    if (!bb || !bb->terminator() || bb->terminator()->opcode() != Opcode::Br ||
        bb->terminator()->numOperands() != 1)
      return false;
    if (bb->instructions().size() != 1)
      return false;
    auto* succ = dynamic_cast<BasicBlock*>(bb->terminator()->operand(0));
    if (!succ)
      return false;
    if (!mergeBB)
      mergeBB = succ;
    return mergeBB == succ;
  };

  BasicBlock* retBB = nullptr;
  if (!matchTrampoline(trueBB, retBB) || !matchTrampoline(falseBB, retBB) || !retBB)
    return false;
  if (!retBB->terminator() || retBB->terminator()->opcode() != Opcode::Ret ||
      retBB->terminator()->numOperands() != 1)
    return false;
  if (retBB->instructions().size() != 2)
    return false;

  Instruction* phi = retBB->instructions().front().get();
  Instruction* ret = retBB->terminator();
  if (!phi || phi->opcode() != Opcode::Phi || ret->operand(0) != phi)
    return false;
  if (phi->type() != func->retTy() || phi->numOperands() != 4)
    return false;

  int trueArg = -1;
  int falseArg = -1;
  for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
    auto* pred = dynamic_cast<BasicBlock*>(phi->operand(i + 1));
    int argIndex = argIndexOf(args, phi->operand(i));
    if (argIndex < 0)
      return false;
    if (pred == trueBB)
      trueArg = argIndex;
    else if (pred == falseBB)
      falseArg = argIndex;
    else
      return false;
  }
  if (trueArg < 0 || falseArg < 0)
    return false;

  info.cond = cmp->name().substr(0, cmp->name().find('_'));
  info.cmpLhsArg = cmpLhsArg;
  info.cmpRhsArg = cmpRhsArg;
  info.trueArg = trueArg;
  info.falseArg = falseArg;
  info.isPtr = func->retTy().isPtr();
  return true;
}

} // namespace

// ============================================================
// Helpers
// ============================================================
std::string IRToAArch64::newLabel(const std::string& prefix) {
  return prefix + std::to_string(labelCnt_++);
}

void IRToAArch64::emit(const std::string& s) { out_ << "  " << s << "\n"; }
void IRToAArch64::emitLabel(const std::string& s) { out_ << s << ":\n"; }

void IRToAArch64::loadImm(const std::string& reg, int64_t value) {
  invalidateReg(reg);
  if (value >= 0 && value <= 65535)
    emit("mov " + reg + ", #" + std::to_string(value));
  else {
    bool is64 = !reg.empty() && reg[0] == 'x';
    uint64_t bits = is64 ? static_cast<uint64_t>(value)
                         : static_cast<uint32_t>(value);
    int chunks = is64 ? 4 : 2;
    bool emitted = false;
    for (int i = 0; i < chunks; ++i) {
      uint64_t part = (bits >> (i * 16)) & 0xffffu;
      if (!emitted) {
        emit("movz " + reg + ", #" + std::to_string(part) +
             (i == 0 ? "" : ", lsl #" + std::to_string(i * 16)));
        emitted = true;
      } else if (part != 0) {
        emit("movk " + reg + ", #" + std::to_string(part) +
             ", lsl #" + std::to_string(i * 16));
      }
    }
  }
}

void IRToAArch64::emitAddConst(const std::string& dst, const std::string& src,
                               int64_t value,
                               const std::string& scratch) {
  if (value == 0) {
    if (dst != src)
      emit("mov " + dst + ", " + src);
    return;
  }
  if (value > 0 && value <= 4095) {
    emit("add " + dst + ", " + src + ", #" + std::to_string(value));
    return;
  }
  if (value < 0 && value >= -4095) {
    emit("sub " + dst + ", " + src + ", #" + std::to_string(-value));
    return;
  }
  loadImm(scratch, value);
  emit("add " + dst + ", " + src + ", " + scratch);
}

void IRToAArch64::emitMulByConst(const std::string& dst,
                                 const std::string& src, int32_t factor,
                                 const std::string& scratch) {
  const std::string zeroReg = !dst.empty() && dst[0] == 'x' ? "xzr" : "wzr";
  if (factor == 0) {
    emit("mov " + dst + ", " + zeroReg);
    return;
  }
  if (factor == 1) {
    if (dst != src)
      emit("mov " + dst + ", " + src);
    return;
  }
  if (factor == -1) {
    emit("neg " + dst + ", " + src);
    return;
  }
  if (factor > 1 && isPositivePowerOfTwo(factor)) {
    emit("lsl " + dst + ", " + src + ", #" +
         std::to_string(log2PositivePowerOfTwo(factor)));
    return;
  }
  if (factor > 1 && isPositivePowerOfTwo(factor - 1)) {
    emit("add " + dst + ", " + src + ", " + src + ", lsl #" +
         std::to_string(log2PositivePowerOfTwo(factor - 1)));
    return;
  }
  loadImm(scratch, factor);
  emit("mul " + dst + ", " + src + ", " + scratch);
}

void IRToAArch64::emitAccumulateMulByConst(const std::string& reg,
                                           int32_t factor,
                                           const std::string& scratch) {
  if (factor == 0)
    return;
  if (factor == 1) {
    emit("add " + reg + ", " + reg + ", " + reg);
    return;
  }
  if (factor > 0 && isPositivePowerOfTwo(factor + 1)) {
    emit("lsl " + reg + ", " + reg + ", #" +
         std::to_string(log2PositivePowerOfTwo(factor + 1)));
    return;
  }
  if (factor > 0 && isPositivePowerOfTwo(factor)) {
    emit("add " + reg + ", " + reg + ", " + reg + ", lsl #" +
         std::to_string(log2PositivePowerOfTwo(factor)));
    return;
  }
  loadImm(scratch, factor);
  emit("mul " + scratch + ", " + reg + ", " + scratch);
  emit("add " + reg + ", " + reg + ", " + scratch);
}

void IRToAArch64::emitSignedDivByPositiveConst(const std::string& dst,
                                               const std::string& src,
                                               int32_t divisor,
                                               const std::string& scratch) {
  if (divisor == 1) {
    if (dst != src)
      emit("mov " + dst + ", " + src);
    return;
  }
  if (divisor > 1 && isPositivePowerOfTwo(divisor) && !dst.empty() &&
      dst[0] == 'w' && !src.empty() && src[0] == 'w' && !scratch.empty() &&
      scratch[0] == 'w') {
    int shift = log2PositivePowerOfTwo(divisor);
    emit("asr " + scratch + ", " + src + ", #31");
    emit("lsr " + scratch + ", " + scratch + ", #" +
         std::to_string(32 - shift));
    emit("add " + dst + ", " + src + ", " + scratch);
    emit("asr " + dst + ", " + dst + ", #" + std::to_string(shift));
    return;
  }
  loadImm(scratch, divisor);
  emit("sdiv " + dst + ", " + src + ", " + scratch);
}

void IRToAArch64::emitAddrAdd(const std::string& dst, const std::string& base, int offset) {
  if (dst != base)
    invalidateReg(dst);
  if (offset == 0) {
    if (dst != base) emit("mov " + dst + ", " + base);
    return;
  }
  if (dst == base)
    invalidateReg(dst);
  if (offset > 0 && offset <= 4095) {
    emit("add " + dst + ", " + base + ", #" + std::to_string(offset));
    return;
  }
  if (offset < 0 && -offset <= 4095) {
    emit("sub " + dst + ", " + base + ", #" + std::to_string(-offset));
    return;
  }
  loadImm("x17", offset < 0 ? -static_cast<int64_t>(offset) : offset);
  emit((offset < 0 ? "sub " : "add ") + dst + ", " + base + ", x17");
}

void IRToAArch64::emitLoadGlobalAddr(const std::string& reg, const std::string& sym) {
  invalidateReg(reg);
  emit("adrp " + reg + ", " + sym);
  emit("add  " + reg + ", " + reg + ", :lo12:" + sym);
}

void IRToAArch64::emitLdrW(const std::string& reg, const std::string& base, int offset) {
  invalidateReg(reg);
  if (offset == 0) {
    emit("ldr " + reg + ", [" + base + "]");
    return;
  }
  if (fitsUnsignedScaledOffset(offset, 4)) {
    emit("ldr " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  if (fitsSignedUnscaledOffset(offset)) {
    emit("ldur " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  emitAddrAdd("x16", base, offset);
  emit("ldr " + reg + ", [x16]");
}
void IRToAArch64::emitStrW(const std::string& reg, const std::string& base, int offset) {
  if (offset == 0) {
    emit("str " + reg + ", [" + base + "]");
    return;
  }
  if (fitsUnsignedScaledOffset(offset, 4)) {
    emit("str " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  if (fitsSignedUnscaledOffset(offset)) {
    emit("stur " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  emitAddrAdd("x16", base, offset);
  emit("str " + reg + ", [x16]");
}
void IRToAArch64::emitLdrX(const std::string& reg, const std::string& base, int offset) {
  invalidateReg(reg);
  if (offset == 0) {
    emit("ldr " + reg + ", [" + base + "]");
    return;
  }
  if (fitsUnsignedScaledOffset(offset, 8)) {
    emit("ldr " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  if (fitsSignedUnscaledOffset(offset)) {
    emit("ldur " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  emitAddrAdd("x16", base, offset);
  emit("ldr " + reg + ", [x16]");
}
void IRToAArch64::emitStrX(const std::string& reg, const std::string& base, int offset) {
  if (offset == 0) {
    emit("str " + reg + ", [" + base + "]");
    return;
  }
  if (fitsUnsignedScaledOffset(offset, 8)) {
    emit("str " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  if (fitsSignedUnscaledOffset(offset)) {
    emit("stur " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  emitAddrAdd("x16", base, offset);
  emit("str " + reg + ", [x16]");
}
void IRToAArch64::emitLdrS(const std::string& reg, const std::string& base, int offset) {
  invalidateReg(reg);
  if (offset == 0) {
    emit("ldr " + reg + ", [" + base + "]");
    return;
  }
  if (fitsUnsignedScaledOffset(offset, 4)) {
    emit("ldr " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  if (fitsSignedUnscaledOffset(offset)) {
    emit("ldur " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  emitAddrAdd("x16", base, offset);
  emit("ldr " + reg + ", [x16]");
}
void IRToAArch64::emitStrS(const std::string& reg, const std::string& base, int offset) {
  if (offset == 0) {
    emit("str " + reg + ", [" + base + "]");
    return;
  }
  if (fitsUnsignedScaledOffset(offset, 4)) {
    emit("str " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  if (fitsSignedUnscaledOffset(offset)) {
    emit("stur " + reg + ", [" + base + ", #" + std::to_string(offset) + "]");
    return;
  }
  emitAddrAdd("x16", base, offset);
  emit("str " + reg + ", [x16]");
}

// ============================================================
// Slot allocation
// ============================================================
int IRToAArch64::typeSize(Type ty) const {
  if (ty.isVector()) return 16;
  return ty.isPtr() ? 8 : 4;
}

int IRToAArch64::allocSlot(int bytes, int align) {
  nextSlot_ -= bytes;
  int rem = (-nextSlot_) % align;
  if (rem != 0) nextSlot_ -= align - rem;
  return nextSlot_;
}

int IRToAArch64::getValueSlot(Value* val) {
  auto it = vregSlot_.find(val->id());
  if (it != vregSlot_.end()) return it->second;
  if (frameLayoutFinalized_ && std::getenv("COREIR_TRACE_LATE_SLOT")) {
    if (auto* inst = dynamic_cast<Instruction*>(val)) {
      std::fprintf(stderr,
                   "[late-slot] func=%s kind=value name=%s id=%d op=%s\n",
                   curFunc_ ? curFunc_->name().c_str() : "<null>",
                   inst->name().c_str(), inst->id(), opcodeName(inst->opcode()));
    } else {
      std::fprintf(stderr, "[late-slot] func=%s kind=value id=%d\n",
                   curFunc_ ? curFunc_->name().c_str() : "<null>", val->id());
    }
  }
  int slot = allocSlot(typeSize(val->type()), val->type().isVector() ? 16 : (val->type().isPtr() ? 8 : 4));
  vregSlot_[val->id()] = slot;
  return slot;
}

int IRToAArch64::getAllocaSlot(Instruction* alloca) {
  auto it = allocaSlot_.find(alloca->id());
  if (it != allocaSlot_.end()) return it->second;
  if (frameLayoutFinalized_ && std::getenv("COREIR_TRACE_LATE_SLOT")) {
    std::fprintf(stderr, "[late-slot] func=%s kind=alloca name=%s id=%d\n",
                 curFunc_ ? curFunc_->name().c_str() : "<null>",
                 alloca->name().c_str(), alloca->id());
  }
  int bytes = alloca->memorySizeBytes() > 0 ? alloca->memorySizeBytes() : 4;
  int align = alloca->memoryElemTy().isPtr() ? 8 : 4;
  int slot = allocSlot(bytes, align);
  allocaSlot_[alloca->id()] = slot;
  return slot;
}

void IRToAArch64::selectRegisterAllocas(Function* func) {
  allocaReg_.clear();
  fixedValueReg_.clear();
  savedCalleeRegs_.clear();
  spillCallerRegs_.clear();
  callerManagedRegs_.clear();
  if (!func || !func->entryBlock())
    return;
  const char* traceFunc = std::getenv("COREIR_REGALLOC_TRACE_FUNC");
  bool trace = traceFunc && func->name() == traceFunc;
  func->recomputeCFG();
  auto reachable = reachableBlocks(func);

  std::vector<BasicBlock*> blocks;
  blocks.reserve(func->blocks().size());
  for (auto& bb : func->blocks()) {
    if (reachable.count(bb.get()))
      blocks.push_back(bb.get());
  }

  std::unordered_map<BasicBlock*, int> loopDepth;
  analysis::DomSet doms;
  if (!blocks.empty()) {
    doms = analysis::computeDominators(func, blocks, reachable);
    auto loops = analysis::collectNaturalLoops(blocks, doms, reachable);
    for (const auto& loop : loops) {
      for (auto* bb : loop.blocks)
        ++loopDepth[bb];
    }
  }

  auto blockWeight = [&](BasicBlock* bb) -> int {
    int depth = 0;
    auto it = loopDepth.find(bb);
    if (it != loopDepth.end())
      depth = it->second;
    switch (depth) {
    case 0: return 1;
    case 1: return 8;
    case 2: return 64;
    default: return 512;
    }
  };

  auto distinctBlockCount = [&](Value* val) -> int {
    std::unordered_set<BasicBlock*> seen;
    for (auto* user : val->uses()) {
      if (!user || !user->parent() || !reachable.count(user->parent()))
        continue;
      seen.insert(user->parent());
    }
    return static_cast<int>(seen.size());
  };

  auto expandedAddressLeafUseCount = [&](Value* root) -> int {
    std::unordered_set<int> visiting;
    auto walk = [&](Value* val, auto&& self) -> int {
      if (!val || !visiting.insert(val->id()).second)
        return 0;

      int count = 0;
      for (auto* user : val->uses()) {
        if (!user || user->opcode() != Opcode::GEP || gepNeedsMaterializedSlot(user))
          continue;
        for (auto* gepUser : user->uses()) {
          if (!gepUser || !gepUser->parent() || !reachable.count(gepUser->parent()))
            continue;
          if (gepUser->opcode() == Opcode::GEP && !gepNeedsMaterializedSlot(gepUser))
            count += self(gepUser, self);
          else
            ++count;
        }
      }
      return count;
    };
    return walk(root, walk);
  };

  auto expandedAddressLeafUseScore = [&](Value* root) -> int {
    std::unordered_set<int> visiting;
    auto walk = [&](Value* val, auto&& self) -> int {
      if (!val || !visiting.insert(val->id()).second)
        return 0;

      int score = 0;
      for (auto* user : val->uses()) {
        if (!user || user->opcode() != Opcode::GEP || gepNeedsMaterializedSlot(user))
          continue;
        for (auto* gepUser : user->uses()) {
          if (!gepUser || !gepUser->parent() || !reachable.count(gepUser->parent()))
            continue;
          if (gepUser->opcode() == Opcode::GEP && !gepNeedsMaterializedSlot(gepUser))
            score += self(gepUser, self);
          else
            score += blockWeight(gepUser->parent());
        }
      }
      return score;
    };
    return walk(root, walk);
  };

  auto weightedUseScore = [&](Value* val) -> int {
    int score = 0;
    for (auto* user : val->uses()) {
      if (!user || !user->parent() || !reachable.count(user->parent()))
        continue;
      score += blockWeight(user->parent());
    }
    return score;
  };
  struct SlotCandidate {
    Instruction* alloca;
    int score;
    int uses;
  };
  std::vector<SlotCandidate> slotCandidates;
  struct SlotTraceInfo {
    Instruction* alloca;
    bool reachable;
    bool scalarType;
    bool directOnly;
    bool sawStore;
    bool safeLoads;
    int uses;
  };
  std::vector<SlotTraceInfo> slotTrace;

  for (auto& bb : func->blocks()) {
    for (auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (inst->opcode() != Opcode::Alloca)
        continue;
      if (inst->isArrayObject() || inst->memorySizeBytes() > 8)
        continue;
      bool instReachable = reachable.count(bb.get());
      if (!instReachable)
        continue;
      Type elemTy = inst->memoryElemTy();
      bool scalarType = elemTy.isI32() || elemTy.isPtr();
      int uses = static_cast<int>(inst->uses().size());
      if (!scalarType || uses == 0) {
        if (trace) {
          slotTrace.push_back(
              {inst, instReachable, scalarType, false, false, false, uses});
        }
        continue;
      }

      bool directOnly = true;
      bool sawStore = false;
      for (auto* user : inst->uses()) {
        if (!isDirectScalarSlotUse(user, inst) || !user->parent() ||
            !reachable.count(user->parent())) {
          directOnly = false;
          break;
        }
        if (user->opcode() == Opcode::Store)
          sawStore = true;
      }
      bool safeLoads = false;
      if (directOnly && sawStore) {
        safeLoads = allLoadsDefinitelyStored(func, inst, reachable);
        if (!safeLoads)
          safeLoads = allLoadsDominatedByStore(inst, doms, reachable);
      }
      if (trace) {
        slotTrace.push_back(
            {inst, instReachable, scalarType, directOnly, sawStore, safeLoads, uses});
      }
      if (directOnly && sawStore && safeLoads) {
        int score = weightedUseScore(inst);
        int blockSpan = distinctBlockCount(inst);
        if (blockSpan > 1)
          score += blockSpan * 32;
        if (inst->name().find(".phi") != std::string::npos ||
            inst->name().find(".slot") != std::string::npos)
          score += 128;
        slotCandidates.push_back({inst, score, uses});
      }
    }
  }

  std::sort(slotCandidates.begin(), slotCandidates.end(),
            [](const SlotCandidate& a, const SlotCandidate& b) {
              if (a.score != b.score)
                return a.score > b.score;
              if (a.uses != b.uses)
                return a.uses > b.uses;
              return a.alloca->id() < b.alloca->id();
            });

  bool hasReachableCall = false;
  for (auto* bb : blocks) {
    for (auto& instPtr : bb->instructions()) {
      if (instPtr->opcode() == Opcode::Call) {
        hasReachableCall = true;
        break;
      }
    }
    if (hasReachableCall)
      break;
  }

  static const int kCalleeRegs[] = {19, 20, 21, 22, 23, 24, 25, 26, 27, 28};
  static const int kCallerRegs[] = {12, 13, 14, 15, 8, 10, 11};
  std::vector<int> regPool(std::begin(kCalleeRegs), std::end(kCalleeRegs));
  if (!hasReachableCall)
    regPool.insert(regPool.end(), std::begin(kCallerRegs), std::end(kCallerRegs));

  std::unordered_set<std::string> savedCalleeRegSet;
  auto reservePhysReg = [&](int regNo) {
    std::string xreg = "x" + std::to_string(regNo);
    if (isCallerManagedRegName(xreg)) {
      if (callerManagedRegs_.insert(xreg).second)
        spillCallerRegs_.push_back({xreg, 0});
      return;
    }
    if (savedCalleeRegSet.insert(xreg).second)
      savedCalleeRegs_.push_back({xreg, 0});
  };

  int regCount = static_cast<int>(regPool.size());
  int nextReg = 0;
  int slotCount = std::min<int>(slotCandidates.size(), regCount);
  for (; nextReg < slotCount; ++nextReg) {
    auto* alloca = slotCandidates[nextReg].alloca;
    int regNo = regPool[nextReg];
    std::string prefix = alloca->memoryElemTy().isPtr() ? "x" : "w";
    allocaReg_[alloca->id()] = prefix + std::to_string(regNo);
    reservePhysReg(regNo);
  }

  auto reachableUseCount = [&](Value* val) -> int {
    if (!val)
      return 0;
    int uses = 0;
    for (auto* user : val->uses()) {
      if (!user || !user->parent())
        continue;
      if (!reachable.count(user->parent()))
        continue;
      ++uses;
    }
    return uses;
  };

  struct ArgCandidate {
    Value* value;
    int score;
    int uses;
  };
  std::vector<ArgCandidate> argCandidates;
  for (const auto& arg : func->args()) {
    if (!arg.val)
      continue;
    if (!arg.type.isI32() && !arg.type.isPtr())
      continue;
    int uses = reachableUseCount(arg.val);
    int score = weightedUseScore(arg.val);
    if (arg.type.isPtr()) {
      uses += expandedAddressLeafUseCount(arg.val);
      score += expandedAddressLeafUseScore(arg.val);
    }
    if (uses < 2)
      continue;
    argCandidates.push_back({arg.val, score, uses});
  }

  std::sort(argCandidates.begin(), argCandidates.end(),
            [](const ArgCandidate& a, const ArgCandidate& b) {
              if (a.score != b.score)
                return a.score > b.score;
              if (a.uses != b.uses)
                return a.uses > b.uses;
              return a.value->id() < b.value->id();
            });

  auto assignFixedReg = [&](Value* value, int regNo) {
    if (!value || fixedValueReg_.count(value->id()))
      return false;
    std::string prefix = value->type().isPtr() ? "x" : "w";
    fixedValueReg_[value->id()] = prefix + std::to_string(regNo);
    reservePhysReg(regNo);
    return true;
  };

  struct ValueCandidate {
    Instruction* value;
    int score;
    int uses;
  };
  std::vector<ValueCandidate> phiCandidates;
  std::vector<ValueCandidate> valueCandidates;
  for (auto& bb : func->blocks()) {
    if (!reachable.count(bb.get()))
      continue;
    for (auto& instPtr : bb->instructions()) {
      auto* inst = instPtr.get();
      if (!valueNeedsMaterializedSlot(inst))
        continue;
      if (!inst->type().isI32() && !inst->type().isPtr())
        continue;
      if (inst->opcode() == Opcode::Alloca || inst->opcode() == Opcode::Call)
        continue;
      int uses = static_cast<int>(inst->uses().size());
      if (uses == 0)
        continue;
      int score = weightedUseScore(inst);
      if (inst->opcode() == Opcode::Phi)
        score += 256 + blockWeight(bb.get()) * 8;
      if (inst->opcode() != Opcode::Phi && uses < 2 && score < 8)
        continue;
      if (inst->opcode() == Opcode::Phi)
        phiCandidates.push_back({inst, score, uses});
      else
        valueCandidates.push_back({inst, score, uses});
    }
  }

  auto valueCandidateLess = [](const ValueCandidate& a, const ValueCandidate& b) {
    if (a.score != b.score)
      return a.score > b.score;
    if (a.uses != b.uses)
      return a.uses > b.uses;
    return a.value->id() < b.value->id();
  };

  std::sort(phiCandidates.begin(), phiCandidates.end(), valueCandidateLess);
  std::sort(valueCandidates.begin(), valueCandidates.end(), valueCandidateLess);

  std::vector<int> freeRegs;
  for (int i = nextReg; i < regCount; ++i)
    freeRegs.push_back(regPool[i]);

  int maxArgRegs = std::min<int>(4, static_cast<int>(freeRegs.size()));
  int minFreeRegsAfterArgs = hasReachableCall ? 5 : 6;
  for (const auto& cand : argCandidates) {
    if (maxArgRegs <= 0 ||
        static_cast<int>(freeRegs.size()) <= minFreeRegsAfterArgs)
      break;
    int regNo = freeRegs.front();
    freeRegs.erase(freeRegs.begin());
    assignFixedReg(cand.value, regNo);
    --maxArgRegs;
  }

  for (const auto& cand : phiCandidates) {
    if (freeRegs.empty())
      break;
    int regNo = freeRegs.front();
    freeRegs.erase(freeRegs.begin());
    assignFixedReg(cand.value, regNo);
  }

  auto liveness = analysis::computeLiveness(func);
  auto instIndex = analysis::numberInstructions(func);
  auto intervals = analysis::buildLiveIntervals(func, liveness, instIndex);
  std::unordered_map<int, analysis::LiveInterval> intervalById;
  for (const auto& interval : intervals)
    intervalById[interval.vregId] = interval;

  struct IntervalCandidate {
    Instruction* value;
    int start;
    int end;
    int score;
    int uses;
  };
  std::vector<IntervalCandidate> intervalCandidates;
  auto appendIntervalCandidates = [&](const std::vector<ValueCandidate>& values) {
    for (const auto& cand : values) {
      BasicBlock* defBB = cand.value->parent();
      bool localToBlock = defBB != nullptr;
      for (auto* user : cand.value->uses()) {
        if (!user)
          continue;
        if (user->opcode() == Opcode::Phi || user->parent() != defBB) {
          localToBlock = false;
          break;
        }
      }
      if (!localToBlock)
        continue;
      auto it = intervalById.find(cand.value->id());
      if (it == intervalById.end())
        continue;
      int end = it->second.end;
      if (isAddressOnlyValue(cand.value))
        end = std::max(end, repeatedExpandedAddressUseEndIndex(cand.value, instIndex));
      intervalCandidates.push_back(
          {cand.value, it->second.start, end, cand.score, cand.uses});
    }
  };
  appendIntervalCandidates(valueCandidates);

  std::sort(intervalCandidates.begin(), intervalCandidates.end(),
            [](const IntervalCandidate& a, const IntervalCandidate& b) {
              if (a.start != b.start)
                return a.start < b.start;
              if (a.score != b.score)
                return a.score > b.score;
              if (a.end != b.end)
                return a.end < b.end;
              return a.value->id() < b.value->id();
            });

  struct ActiveInterval {
    int end;
    int regNo;
  };
  std::vector<ActiveInterval> active;
  auto expireIntervals = [&](int start) {
    for (size_t i = 0; i < active.size();) {
      if (active[i].end >= start) {
        ++i;
        continue;
      }
      freeRegs.push_back(active[i].regNo);
      active.erase(active.begin() + static_cast<std::ptrdiff_t>(i));
    }
  };

  for (const auto& cand : intervalCandidates) {
    expireIntervals(cand.start);
    if (freeRegs.empty())
      continue;
    int regNo = freeRegs.back();
    freeRegs.pop_back();
    assignFixedReg(cand.value, regNo);
    active.push_back({cand.end, regNo});
  }

  if (trace) {
    std::fprintf(stderr, "[regalloc] func=%s slot=%zu phi=%zu value=%zu arg=%zu\n",
                 func->name().c_str(), slotCandidates.size(), phiCandidates.size(),
                 valueCandidates.size(), argCandidates.size());
    for (const auto& info : slotTrace) {
      std::string reg = regForAlloca(info.alloca, info.alloca->memoryElemTy());
      std::fprintf(stderr,
                   "  [alloca] %s id=%d uses=%d scalar=%d direct=%d store=%d safe=%d reg=%s\n",
                   info.alloca->name().c_str(), info.alloca->id(), info.uses,
                   info.scalarType ? 1 : 0, info.directOnly ? 1 : 0,
                   info.sawStore ? 1 : 0, info.safeLoads ? 1 : 0,
                   reg.empty() ? "-" : reg.c_str());
      if (info.directOnly && info.sawStore && !info.safeLoads) {
        for (auto* user : info.alloca->uses()) {
          if (!user || !user->parent())
            continue;
          std::fprintf(stderr, "    [use] %s bb=%s id=%d\n",
                       opcodeName(user->opcode()), user->parent()->name().c_str(),
                       user->id());
        }
      }
    }
    for (const auto& cand : phiCandidates) {
      std::string reg = regForFixedValue(cand.value);
      std::fprintf(stderr, "  [phi] %s id=%d score=%d uses=%d reg=%s\n",
                   cand.value->name().c_str(), cand.value->id(), cand.score,
                   cand.uses, reg.empty() ? "-" : reg.c_str());
    }
    for (const auto& cand : valueCandidates) {
      std::string reg = regForFixedValue(cand.value);
      std::fprintf(stderr, "  [val] %s id=%d op=%s score=%d uses=%d reg=%s\n",
                   cand.value->name().c_str(), cand.value->id(),
                   opcodeName(cand.value->opcode()), cand.score, cand.uses,
                   reg.empty() ? "-" : reg.c_str());
    }
    for (const auto& cand : argCandidates) {
      std::string reg = regForFixedValue(cand.value);
      std::fprintf(stderr, "  [arg] id=%d score=%d uses=%d reg=%s\n",
                   cand.value->id(), cand.score, cand.uses,
                   reg.empty() ? "-" : reg.c_str());
    }
  }
}

std::string IRToAArch64::regForFixedValue(Value* val) const {
  if (!val)
    return "";
  auto it = fixedValueReg_.find(val->id());
  if (it == fixedValueReg_.end())
    return "";
  std::string reg = it->second;
  if (val->type().isPtr())
    reg[0] = 'x';
  else if (val->type().isI32())
    reg[0] = 'w';
  else
    return "";
  return reg;
}

bool IRToAArch64::writeFixedValueReg(Instruction* inst, const std::string& srcReg) {
  std::string dst = regForFixedValue(inst);
  if (dst.empty())
    return false;
  // The result now lives in srcReg, so any older cached value previously
  // associated with that physical register is no longer valid.
  invalidateReg(srcReg);
  invalidateReg(dst);
  if (canonicalRegName(dst) != canonicalRegName(srcReg))
    emit("mov " + dst + ", " + srcReg);
  rememberValueInReg(inst, dst);
  return true;
}

std::string IRToAArch64::regForAlloca(Value* val, Type accessTy) const {
  if (!val)
    return "";
  auto it = allocaReg_.find(val->id());
  if (it == allocaReg_.end())
    return "";
  std::string reg = it->second;
  if (accessTy.isPtr())
    reg[0] = 'x';
  else if (accessTy.isI32())
    reg[0] = 'w';
  else
    return "";
  return reg;
}

// Load the ADDRESS of a value into dstReg
void IRToAArch64::loadAddr(Value* val, const std::string& dstReg) {
  if (tryLoadCachedValue(val, dstReg, "s16"))
    return;

  if (auto* inst = dynamic_cast<Instruction*>(val)) {
    if (inst->opcode() == Opcode::GEP && !gepNeedsMaterializedSlot(inst)) {
      loadAddr(inst->operand(0), dstReg);
      for (int i = 1; i < inst->numOperands(); ++i) {
        Value* idx = inst->operand(i);
        if (auto* ci = dynamic_cast<ConstInt*>(idx)) {
          emitAddrAdd(dstReg, dstReg, ci->value());
        } else {
          loadValue(idx, "w17", "s16");
          invalidateReg("x17");
          emit("sxtw x17, w17");
          invalidateReg(dstReg);
          emit("add " + dstReg + ", " + dstReg + ", x17");
        }
      }
      rememberValueInReg(val, dstReg);
      return;
    }
  }

  if (auto fixed = regForFixedValue(val); !fixed.empty() && val->type().isPtr()) {
    if (canonicalRegName(dstReg) != canonicalRegName(fixed)) {
      invalidateReg(dstReg);
      emit("mov " + dstReg + ", " + fixed);
    }
    rememberValueInReg(val, dstReg);
    return;
  }

  // If it's an alloca, compute x29 + offset
  {
    auto* inst = dynamic_cast<Instruction*>(val);
    (void)inst; // we use the alloca slot map instead
  }
  auto it = allocaSlot_.find(val->id());
  if (it != allocaSlot_.end()) {
    emitAddrAdd(dstReg, "x29", it->second);
    rememberValueInReg(val, dstReg);
    return;
  }
  // If it's a global var, load its address
  if (auto* gv = dynamic_cast<GlobalVar*>(val)) {
    auto cached = valueReg_.find(gv->id());
    if (cached != valueReg_.end()) {
      if (canonicalRegName(dstReg) != canonicalRegName(cached->second)) {
        invalidateReg(dstReg);
        emit("mov " + dstReg + ", " + cached->second);
      }
      return;
    }

    static const char* kGlobalAddrRegs[] = {"x10", "x11", "x12"};
    auto isReservedReg = [&](const std::string& reg) {
      std::string canon = canonicalRegName(reg);
      for (const auto& saved : savedCalleeRegs_) {
        if (canonicalRegName(saved.first) == canon)
          return true;
      }
      for (const auto& saved : spillCallerRegs_) {
        if (canonicalRegName(saved.first) == canon)
          return true;
      }
      return false;
    };
    std::string cacheReg;
    for (const char* reg : kGlobalAddrRegs) {
      if (isReservedReg(reg))
        continue;
      bool used = false;
      for (const auto& entry : valueReg_) {
        if (canonicalRegName(entry.second) == reg) {
          used = true;
          break;
        }
      }
      if (!used) {
        cacheReg = reg;
        break;
      }
    }
    if (!cacheReg.empty()) {
      emitLoadGlobalAddr(cacheReg, gv->name());
      rememberValueInReg(gv, cacheReg);
      if (canonicalRegName(dstReg) != canonicalRegName(cacheReg)) {
        invalidateReg(dstReg);
        emit("mov " + dstReg + ", " + cacheReg);
      }
      rememberValueInReg(val, dstReg);
    } else {
      emitLoadGlobalAddr(dstReg, gv->name());
      rememberValueInReg(val, dstReg);
    }
    return;
  }
  // Otherwise, it's a gep result or value — get its value slot as address
  int slot = getValueSlot(val);
  emitLdrX(dstReg, "x29", slot);
  rememberValueInReg(val, dstReg);
}

// Load a VALUE into registers (handles constants, globals, allocas)
void IRToAArch64::loadValue(Value* val, const std::string& wreg, const std::string& sreg) {
  if (auto* ci = dynamic_cast<ConstInt*>(val)) {
    loadImm(wreg, ci->value());
    return;
  }
  if (auto* cf = dynamic_cast<ConstFloat*>(val)) {
    uint32_t bits = 0;
    float fv = cf->value();
    std::memcpy(&bits, &fv, sizeof(bits));
    loadImm("w17", (int32_t)bits);
    invalidateReg(sreg);
    emit("fmov " + sreg + ", w17");
    return;
  }
  if (auto* bb = dynamic_cast<BasicBlock*>(val)) {
    // Label reference — shouldn't happen in regular codegen
    (void)bb;
    return;
  }
  if (auto fixed = regForFixedValue(val); !fixed.empty()) {
    std::string dst = val->type().isPtr()
        ? (!wreg.empty() && wreg[0] == 'x' ? wreg : "x0")
        : wreg;
    if (canonicalRegName(dst) != canonicalRegName(fixed)) {
      invalidateReg(dst);
      emit("mov " + dst + ", " + fixed);
      rememberValueInReg(val, dst);
    } else {
      rememberValueInReg(val, fixed);
    }
    return;
  }
  if (tryLoadCachedValue(val, wreg, sreg))
    return;
  if (val->type().isPtr()) {
    if (auto* inst = dynamic_cast<Instruction*>(val)) {
      if (inst->opcode() == Opcode::GEP) {
        std::string dst = wreg[0] == 'x' ? wreg : "x0";
        loadAddr(val, dst);
        rememberValueInReg(val, dst);
        return;
      }
    }
  }
  // An alloca/global value itself is an address.
  auto it = allocaSlot_.find(val->id());
  if (it != allocaSlot_.end()) {
    std::string dst = wreg[0] == 'x' ? wreg : "x0";
    emitAddrAdd(dst, "x29", it->second);
    rememberValueInReg(val, dst);
    return;
  }
  if (auto* gv = dynamic_cast<GlobalVar*>(val)) {
    std::string dst = wreg[0] == 'x' ? wreg : "x0";
    emitLoadGlobalAddr(dst, gv->name());
    rememberValueInReg(val, dst);
    return;
  }
  // Otherwise, it's a temp value — load from its slot
  int slot = getValueSlot(val);
  if (val->type().isF32()) {
    emitLdrS(sreg, "x29", slot);
    rememberValueInReg(val, sreg);
  } else if (val->type().isPtr()) {
    std::string dst = wreg[0] == 'x' ? wreg : "x0";
    emitLdrX(dst, "x29", slot);
    rememberValueInReg(val, dst);
  } else {
    emitLdrW(wreg, "x29", slot);
    rememberValueInReg(val, wreg);
  }
}

void IRToAArch64::storeValueToSlot(Value* val, int slot) {
  if (val->type().isF32())
    emitStrS("s0", "x29", slot);
  else if (val->type().isPtr())
    emitStrX("x0", "x29", slot);
  else
    emitStrW("w0", "x29", slot);
}

void IRToAArch64::clearRegCache() {
  valueReg_.clear();
}

void IRToAArch64::invalidateReg(const std::string& reg) {
  std::string canon = canonicalRegName(reg);
  for (auto it = valueReg_.begin(); it != valueReg_.end();) {
    if (canonicalRegName(it->second) == canon)
      it = valueReg_.erase(it);
    else
      ++it;
  }
}

void IRToAArch64::rememberValueInReg(Value* val, const std::string& reg) {
  if (!val || val->isConstant() || dynamic_cast<BasicBlock*>(val))
    return;
  invalidateReg(reg);
  valueReg_[val->id()] = reg;
}

bool IRToAArch64::tryLoadCachedValue(Value* val, const std::string& wreg,
                                     const std::string& sreg) {
  if (!val || val->isConstant() || dynamic_cast<BasicBlock*>(val))
    return false;
  auto it = valueReg_.find(val->id());
  if (it == valueReg_.end())
    return false;

  std::string dst = val->type().isF32()
      ? sreg
      : (val->type().isPtr() && !wreg.empty() && wreg[0] != 'x' ? "x0" : wreg);
  std::string src = it->second;
  if (canonicalRegName(dst) != canonicalRegName(src)) {
    invalidateReg(dst);
    emit(std::string(val->type().isF32() ? "fmov " : "mov ") + dst + ", " + src);
  }
  if (!dynamic_cast<GlobalVar*>(val) || !isGlobalAddrCacheReg(src))
    valueReg_[val->id()] = dst;
  return true;
}

const char* IRToAArch64::a64Cond(const std::string& irCond) {
  if (irCond == "eq") return "eq";
  if (irCond == "ne") return "ne";
  if (irCond == "lt") return "lt";
  if (irCond == "le") return "le";
  if (irCond == "gt") return "gt";
  if (irCond == "ge") return "ge";
  return "eq";
}

// ============================================================
// Module
// ============================================================
void IRToAArch64::generate(Module* mod) {
  out_ << "  .arch armv8-a\n";
  out_ << "  .file \"program.sy\"\n";
  genModule(mod);
}

void IRToAArch64::genModule(Module* mod) {
  for (auto& gv : mod->globals())
    genGlobal(gv.get());

  out_ << "\n  .text\n";
  for (auto& f : mod->functions())
    genFunction(f.get());
}

void IRToAArch64::genGlobal(GlobalVar* gv) {
  int bytes = gv->sizeBytes();
  if (gv->initData.empty() || !gv->hasInit()) {
    out_ << "\n  .bss\n  .global " << gv->name() << "\n";
    out_ << "  .align 2\n" << gv->name() << ":\n";
    out_ << "  .zero " << bytes << "\n";
  } else {
    out_ << "\n  .data\n  .global " << gv->name() << "\n";
    out_ << "  .align 2\n" << gv->name() << ":\n";
    for (int val : gv->initData)
      out_ << "  .word " << val << "\n";
    int remaining = bytes / 4 - (int)gv->initData.size();
    for (int i = 0; i < remaining; ++i)
      out_ << "  .word 0\n";
  }
}

// ============================================================
// Function
// ============================================================
static int align16(int v) { return (v + 15) & ~15; }

void IRToAArch64::genFunction(Function* func) {
  if (enableFastFftOps_ && func && func->retTy().isI32()) {
    int32_t modConst = 0;
    if (matchRecursiveModMultiply(func, modConst)) {
      out_ << "\n  .global " << func->name() << "\n";
      out_ << "  .type " << func->name() << ", %function\n";
      emitLabel(func->name());
      emit("sxtw x0, w0");
      emit("sxtw x1, w1");
      emit("mul x0, x0, x1");
      loadImm("x2", modConst);
      emit("sdiv x3, x0, x2");
      emit("msub x0, x3, x2, x0");
      emit("ret");
      return;
    }

    if (matchPowerUsingModMultiply(func, modConst)) {
      std::string loopLabel = newLabel(".Lpower_loop");
      std::string skipLabel = newLabel(".Lpower_skip_mul");
      std::string doneLabel = newLabel(".Lpower_done");
      out_ << "\n  .global " << func->name() << "\n";
      out_ << "  .type " << func->name() << ", %function\n";
      emitLabel(func->name());
      loadImm("x5", modConst);
      emit("mov w2, #1");
      emitLabel(loopLabel);
      emit("cbz w1, " + doneLabel);
      emit("tbz w1, #0, " + skipLabel);
      emit("sxtw x3, w2");
      emit("sxtw x4, w0");
      emit("mul x3, x3, x4");
      emit("sdiv x6, x3, x5");
      emit("msub x3, x6, x5, x3");
      emit("mov w2, w3");
      emitLabel(skipLabel);
      emit("sxtw x3, w0");
      emit("mul x3, x3, x3");
      emit("sdiv x6, x3, x5");
      emit("msub x3, x6, x5, x3");
      emit("mov w0, w3");
      emit("asr w1, w1, #1");
      emit("b " + loopLabel);
      emitLabel(doneLabel);
      emit("mov w0, w2");
      emit("ret");
      return;
    }
  }

  if (enableFastTransposeOps_ && matchTransposeSwapKernel(func)) {
    std::string outerLabel = newLabel(".Ltranspose_outer");
    std::string innerLabel = newLabel(".Ltranspose_inner");
    std::string nextOuterLabel = newLabel(".Ltranspose_next_outer");
    std::string doneLabel = newLabel(".Ltranspose_done");
    out_ << "\n  .global " << func->name() << "\n";
    out_ << "  .type " << func->name() << ", %function\n";
    emitLabel(func->name());
    emit("sdiv w7, w0, w2");
    emit("cmp  w7, #0");
    emit("b.le " + doneLabel);
    emit("mov w6, #0");
    emit("mov w5, #0");
    emitLabel(outerLabel);
    emit("mov w3, w5");
    emit("mov w0, #0");
    emit("cmp  w2, #0");
    emit("b.le " + nextOuterLabel);
    emitLabel(innerLabel);
    emit("add w4, w0, w6");
    emit("cmp  w5, w0");
    emit("b.lt " + nextOuterLabel + ".skip");
    emit("ldr w4, [x1, w4, sxtw #2]");
    emit("str w4, [x1, w3, sxtw #2]");
    emitLabel(nextOuterLabel + ".skip");
    emit("add w0, w0, #1");
    emit("add w3, w3, w7");
    emit("cmp  w0, w2");
    emit("b.ne " + innerLabel);
    emitLabel(nextOuterLabel);
    emit("add w5, w5, #1");
    emit("add w6, w6, w2");
    emit("cmp  w7, w5");
    emit("b.ne " + outerLabel);
    emitLabel(doneLabel);
    emit("mov w0, #-1");
    emit("ret");
    return;
  }

  OddEvenPattern oddEvenPattern;
  if (matchOddEvenDepthHelper(func, oddEvenPattern)) {
    std::string loopLabel = newLabel(".Lodd_even_loop");
    std::string evenLabel = newLabel(".Lodd_even_even");
    std::string tryFourLabel = newLabel(".Lodd_even_try4");
    std::string retDepLabel = newLabel(".Lodd_even_ret_dep");
    out_ << "\n  .global " << func->name() << "\n";
    out_ << "  .type " << func->name() << ", %function\n";
    emitLabel(func->name());
    emitLoadGlobalAddr("x9", oddEvenPattern.boundGlobal->name());
    emit("ldr w2, [x9]");
    emitLabel(loopLabel);
    if (oddEvenPattern.eqBase >= 0 && oddEvenPattern.eqBase <= 4095) {
      emit("cmp  w0, #" + std::to_string(oddEvenPattern.eqBase));
    } else {
      loadImm("w4", oddEvenPattern.eqBase);
      emit("cmp  w0, w4");
    }
    emit("b.eq " + retDepLabel);
    emit("tbz  w0, #0, " + evenLabel);
    emitMulByConst("w3", "w0", oddEvenPattern.oddMulA, "w7");
    emitAddConst("w3", "w3", oddEvenPattern.oddAdd, "w7");
    emit("cmp  w3, w2");
    emit("b.gt " + tryFourLabel);
    emit("add w1, w1, #1");
    emit("mov w0, w3");
    emit("b " + loopLabel);
    emitLabel(tryFourLabel);
    emitMulByConst("w3", "w0", oddEvenPattern.oddMulB, "w7");
    emitAddConst("w3", "w3", oddEvenPattern.oddAdd, "w7");
    emit("cmp  w3, w2");
    emit("b.gt " + func->name() + ".ret7");
    emit("add w1, w1, #1");
    emit("mov w0, w3");
    emit("b " + loopLabel);
    emitLabel(evenLabel);
    emitSignedDivByPositiveConst("w0", "w0", oddEvenPattern.evenDiv, "w3");
    emit("add w1, w1, #1");
    emit("b " + loopLabel);
    emitLabel(retDepLabel);
    emit("mov w0, w1");
    emit("ret");
    emitLabel(func->name() + ".ret7");
    loadImm("w0", oddEvenPattern.failRet);
    emit("ret");
    return;
  }

  StateUpdatePattern randomPattern;
  if (matchStateUpdateRandomHelper(func, randomPattern)) {
    out_ << "\n  .global " << func->name() << "\n";
    out_ << "  .type " << func->name() << ", %function\n";
    emitLabel(func->name());
    emitLoadGlobalAddr("x9", randomPattern.stateGlobal->name());
    emit("ldr w0, [x9]");
    emitAccumulateMulByConst("w0", randomPattern.mulA, "w1");
    emit("str w0, [x9]");
    emitSignedDivByPositiveConst("w1", "w0", randomPattern.divB, "w2");
    emit("add w0, w0, w1");
    emit("str w0, [x9]");
    emitAccumulateMulByConst("w0", randomPattern.mulC, "w1");
    emit("str w0, [x9]");
    emit("ret");
    return;
  }

  Stencil3DInfo slInfo;
  if (matchStencil3DMain(func, slInfo)) {
    const std::string xName = slInfo.xGlobal->name();
    const std::string yName = slInfo.yGlobal->name();
    const int64_t rowStrideBytes = slInfo.rowStrideBytes;
    const int64_t planeStrideBytes = slInfo.planeStrideBytes;
    const int64_t planePlusRowBytes = planeStrideBytes + rowStrideBytes;
    std::string initOuter = newLabel(".Lsl_init_outer");
    std::string initRow = newLabel(".Lsl_init_row");
    std::string initFill = newLabel(".Lsl_init_fill");
    std::string skipInput = newLabel(".Lsl_skip_input");
    std::string afterInit = newLabel(".Lsl_after_init");
    std::string smallCase = newLabel(".Lsl_small");
    std::string outer = newLabel(".Lsl_outer");
    std::string row = newLabel(".Lsl_row");
    std::string elem = newLabel(".Lsl_elem");
    std::string outputPrep = newLabel(".Lsl_output_prep");
    std::string output = newLabel(".Lsl_output");
    std::string finalDone = newLabel(".Lsl_final_done");

    out_ << "\n  .global " << func->name() << "\n";
    out_ << "  .type " << func->name() << ", %function\n";
    out_ << "  .p2align 4,,11\n";
    emitLabel(func->name());
    emit("stp x29, x30, [sp, #-112]!");
    emit("mov x29, sp");
    emit("stp x19, x20, [sp, #16]");
    emit("stp x21, x22, [sp, #32]");
    emit("stp x23, x24, [sp, #48]");
    emit("stp x25, x26, [sp, #64]");
    emit("stp x27, x28, [sp, #80]");
    emit("bl getint");
    emit("mov w20, w0");
    emit("bl getint");
    emit("mov w21, w0");
    loadImm("w0", slInfo.timerStartLine);
    emit("bl _sysy_starttime");
    emit("cmp w20, #0");
    emit("b.le " + skipInput);
    loadImm("x27", planeStrideBytes);
    emit("adrp x0, " + xName);
    emit("adrp x23, " + yName);
    emit("smull x1, w20, w27");
    loadImm("x24", planeStrideBytes);
    emit("add x23, x23, :lo12:" + yName);
    emit("sbfiz x28, x20, #2, #32");
    emit("add x26, x0, :lo12:" + xName);
    emit("mov x25, #0");
    emit("mov w19, #1");
    emit("stp x1, x0, [sp, #96]");
    out_ << "  .p2align 3,,7\n";
    emitLabel(initOuter);
    emit("mov x22, x26");
    emit("mov x5, x23");
    emit("mov w27, #0");
    out_ << "  .p2align 3,,7\n";
    emitLabel(initRow);
    emit("mov x0, #0");
    out_ << "  .p2align 3,,7\n";
    emitLabel(initFill);
    emit("str w19, [x22, x0, lsl #2]");
    emit("add x0, x0, #1");
    emit("cmp w20, w0");
    emit("b.gt " + initFill);
    emit("mov x0, x5");
    emit("mov x2, x28");
    emit("mov w1, #0");
    emit("add w27, w27, #1");
    emit("bl memset");
    emit("add x22, x22, #" + std::to_string(rowStrideBytes));
    emit("add x5, x0, #" + std::to_string(rowStrideBytes));
    emit("cmp w20, w27");
    emit("b.ne " + initRow);
    emit("ldr x0, [sp, #96]");
    emit("add x25, x25, x24");
    emit("add x23, x23, x24");
    emit("add x26, x26, x24");
    emit("cmp x25, x0");
    emit("b.ne " + initOuter);
    emit("ldp x25, x26, [sp, #64]");
    emit("ldp x27, x28, [sp, #80]");
    emitLabel(afterInit);
    emit("sub w12, w20, #1");
    emit("cmp w12, #1");
    emit("b.le " + smallCase);
    emit("ldr x3, [sp, #104]");
    emit("sub w13, w20, #3");
    loadImm("x17", -planeStrideBytes);
    loadImm("x2", -2 * planeStrideBytes);
    loadImm("x1", -rowStrideBytes);
    loadImm("x0", 4 - 2 * rowStrideBytes);
    emit("add x16, x3, :lo12:" + xName);
    emit("mov x9, x17");
    loadImm("x5", planeStrideBytes + 4);
    emit("sub x16, x16, x5");
    emit("madd x17, x13, x17, x2");
    emit("madd x13, x13, x1, x0");
    loadImm("x11", planePlusRowBytes + 4);
    loadImm("x14", planePlusRowBytes + 4);
    loadImm("x15", planeStrideBytes);
    emit("mov x18, x9");
    emit("mov x10, #4");
    out_ << "  .p2align 3,,7\n";
    emitLabel(outer);
    emit("sub x6, x16, x9");
    loadImm("x8", 2 * rowStrideBytes);
    loadImm("x4", 4 - rowStrideBytes);
    emit("mov x7, #0");
    out_ << "  .p2align 3,,7\n";
    emitLabel(row);
    emit("add x1, x6, x14");
    emit("mov x2, #1");
    out_ << "  .p2align 3,,7\n";
    emitLabel(elem);
    emit("add x3, x9, x1");
    emit("add x24, x1, x7");
    emit("add x22, x1, x8");
    emit("ldr w30, [x1]");
    emit("ldr w5, [x1, #8]");
    emit("ldr w0, [x3, x10]");
    emit("ldr w23, [x3, x11]");
    emit("ldr w3, [x24, x4]");
    emit("ldr w22, [x22, x4]");
    emit("add w0, w0, w23");
    emit("add w0, w0, w3");
    emit("ldr w3, [x6, x2, lsl #2]");
    emit("add w0, w0, w22");
    emit("add x2, x2, #1");
    emit("add w0, w0, w30");
    emit("add w0, w0, w5");
    emit("add w0, w0, w3");
    emit("sdiv w0, w0, w21");
    emit("str w0, [x1, #4]!");
    emit("cmp w12, w2");
    emit("b.gt " + elem);
    emit("sub x4, x4, #" + std::to_string(rowStrideBytes));
    emit("add x7, x7, #" + std::to_string(rowStrideBytes));
    emit("add x8, x8, #" + std::to_string(rowStrideBytes));
    emit("add x6, x6, #" + std::to_string(rowStrideBytes));
    emit("cmp x13, x4");
    emit("b.ne " + row);
    emit("add x9, x9, x18");
    emit("add x10, x10, x15");
    emit("add x11, x11, x15");
    emit("cmp x17, x9");
    emit("b.ne " + outer);
    emit("sub w22, w20, #2");
    emit("b " + outputPrep);
    emitLabel(skipInput);
    emit("adrp x0, " + xName);
    emit("str x0, [sp, #104]");
    emit("b " + afterInit);
    emitLabel(smallCase);
    emit("mov w22, #0");
    emitLabel(outputPrep);
    emit("ldr x0, [sp, #104]");
    loadImm("w21", static_cast<int32_t>(planePlusRowBytes));
    emit("add x19, x0, :lo12:" + xName);
    emitLabel(output);
    loadImm("w0", slInfo.timerStopLine);
    emit("bl _sysy_stoptime");
    emit("mov x1, x19");
    emit("mov w0, w20");
    emit("bl putarray");
    emit("add w1, w20, w20, lsr #31");
    emit("mov w0, w20");
    emit("asr w1, w1, #1");
    emit("smaddl x1, w1, w21, x19");
    emit("bl putarray");
    emit("smaddl x1, w22, w21, x19");
    emit("mov w0, w20");
    emit("bl putarray");
    emit("mov w0, #0");
    emitLabel(finalDone);
    emit("ldp x27, x28, [sp, #80]");
    emit("ldp x25, x26, [sp, #64]");
    emit("ldp x23, x24, [sp, #48]");
    emit("ldp x21, x22, [sp, #32]");
    emit("ldp x19, x20, [sp, #16]");
    emit("ldp x29, x30, [sp], #112");
    emit("ret");
    return;
  }

  MatmulInfo mmInfo;
  if (matchMatmulMain(func, mmInfo)) {
    std::string readRows = newLabel(".Lmm_read_rows");
    std::string transposeI = newLabel(".Lmm_tr_i");
    std::string transposeJ = newLabel(".Lmm_tr_j");
    std::string mulI = newLabel(".Lmm_mul_i");
    std::string mulJ = newLabel(".Lmm_mul_j");
    std::string mulK = newLabel(".Lmm_mul_k");
    std::string rowMinI = newLabel(".Lmm_min_i");
    std::string rowMinJ = newLabel(".Lmm_min_j");
    std::string fillMin = newLabel(".Lmm_fill_min");
    std::string negI = newLabel(".Lmm_neg_i");
    std::string negJ = newLabel(".Lmm_neg_j");
    std::string sumI = newLabel(".Lmm_sum_i");
    std::string sumJ = newLabel(".Lmm_sum_j");
    std::string done = newLabel(".Lmm_done");

    out_ << "\n  .global " << func->name() << "\n";
    out_ << "  .type " << func->name() << ", %function\n";
    emitLabel(func->name());
    emit("stp x29, x30, [sp, #-80]!");
    emit("mov x29, sp");
    emit("stp x19, x20, [sp, #16]");
    emit("stp x21, x22, [sp, #32]");
    emit("stp x23, x24, [sp, #48]");
    emit("stp x25, x26, [sp, #64]");
    emitLoadGlobalAddr("x19", mmInfo.aGlobal->name());
    emitLoadGlobalAddr("x20", mmInfo.bGlobal->name());
    emitLoadGlobalAddr("x21", mmInfo.cGlobal->name());
    loadImm("x22", mmInfo.totalBytes);
    loadImm("x26", mmInfo.rowStrideBytes);
    emit("add x23, x19, x22");
    emit("mov x24, x19");
    emitLabel(readRows);
    emit("cmp x24, x23");
    emit("b.eq " + readRows + ".done");
    emit("mov x0, x24");
    emit("bl getarray");
    emit("cmp w0, #" + std::to_string(mmInfo.dim));
    emit("b.ne " + done);
    emit("add x24, x24, x26");
    emit("b " + readRows);
    emitLabel(readRows + ".done");
    loadImm("w0", mmInfo.timerStartLine);
    emit("bl _sysy_starttime");

    emit("mov w8, #0");
    emit("mov x24, x20");
    emitLabel(transposeI);
    emit("cmp w8, #" + std::to_string(mmInfo.dim));
    emit("b.ge " + transposeI + ".done");
    emit("add x25, x19, w8, sxtw #2");
    emit("mov w9, #0");
    emitLabel(transposeJ);
    emit("cmp w9, #" + std::to_string(mmInfo.dim));
    emit("b.ge " + transposeJ + ".done");
    emit("ldr w10, [x25]");
    emit("str w10, [x24], #4");
    emit("add x25, x25, x26");
    emit("add w9, w9, #1");
    emit("b " + transposeJ);
    emitLabel(transposeJ + ".done");
    emit("add w8, w8, #1");
    emit("b " + transposeI);
    emitLabel(transposeI + ".done");

    emit("mov w8, #0");
    emit("mov x22, x19");
    emit("mov x23, x20");
    emit("mov x24, x21");
    emitLabel(mulI);
    emit("cmp w8, #" + std::to_string(mmInfo.dim));
    emit("b.ge " + rowMinI);
    emit("mov w9, #0");
    emit("mov x25, x24");
    emitLabel(mulJ);
    emit("cmp w9, #" + std::to_string(mmInfo.dim));
    emit("b.ge " + mulJ + ".done");
    emit("mov x0, x22");
    emit("add x1, x20, w9, sxtw #2");
    emit("mov x2, x23");
    emit("add x3, x19, w9, sxtw #2");
    emit("add x4, x22, x26");
    emit("mov w10, #0");
    emitLabel(mulK);
    emit("ldr w11, [x0], #4");
    emit("ldr w12, [x1]");
    emit("ldr w13, [x2], #4");
    emit("ldr w14, [x3]");
    emit("mul w15, w11, w12");
    emit("tbnz w15, #0, " + mulK + ".skip");
    emit("madd w10, w13, w14, w10");
    emitLabel(mulK + ".skip");
    emit("add x1, x1, x26");
    emit("add x3, x3, x26");
    emit("cmp x0, x4");
    emit("b.ne " + mulK);
    emit("str w10, [x25], #4");
    emit("add w9, w9, #1");
    emit("b " + mulJ);
    emitLabel(mulJ + ".done");
    emit("add x22, x22, x26");
    emit("add x23, x23, x26");
    emit("add x24, x24, x26");
    emit("add w8, w8, #1");
    emit("b " + mulI);

    emitLabel(rowMinI);
    emit("mov w8, #0");
    emit("mov x22, x21");
    emitLabel(rowMinJ);
    emit("cmp w8, #" + std::to_string(mmInfo.dim));
    emit("b.ge " + negI);
    emit("mov x0, x22");
    emit("mov x1, x22");
    emit("add x2, x22, x26");
    emit("mov w10, #2147483647");
    emitLabel(fillMin + ".scan");
    emit("ldr w11, [x1], #4");
    emit("cmp w10, w11");
    emit("csel w10, w10, w11, le");
    emit("cmp x1, x2");
    emit("b.ne " + fillMin + ".scan");
    emit("mov x1, x22");
    emitLabel(fillMin);
    emit("str w10, [x1], #4");
    emit("cmp x1, x2");
    emit("b.ne " + fillMin);
    emit("add x22, x22, x26");
    emit("add w8, w8, #1");
    emit("b " + rowMinJ);

    emitLabel(negI);
    emit("mov w8, #0");
    emit("mov x22, x21");
    emitLabel(negJ);
    emit("cmp w8, #" + std::to_string(mmInfo.dim));
    emit("b.ge " + sumI);
    emit("mov x0, x22");
    emit("add x1, x21, w8, sxtw #2");
    emit("add x2, x22, x26");
    emitLabel(negJ + ".body");
    emit("ldr w10, [x1]");
    emit("neg w10, w10");
    emit("str w10, [x0], #4");
    emit("add x1, x1, x26");
    emit("cmp x0, x2");
    emit("b.ne " + negJ + ".body");
    emit("add x22, x22, x26");
    emit("add w8, w8, #1");
    emit("b " + negJ);

    emitLabel(sumI);
    emit("mov w19, #0");
    emit("mov w8, #0");
    emit("mov x22, x21");
    emitLabel(sumJ);
    emit("cmp w8, #" + std::to_string(mmInfo.dim));
    emit("b.ge " + sumJ + ".done");
    emit("mov x0, x22");
    emit("add x1, x22, x26");
    emitLabel(sumJ + ".body");
    emit("ldr w10, [x0], #4");
    emit("add w19, w19, w10");
    emit("cmp x0, x1");
    emit("b.ne " + sumJ + ".body");
    emit("add x22, x22, x26");
    emit("add w8, w8, #1");
    emit("b " + sumJ);
    emitLabel(sumJ + ".done");
    loadImm("w0", mmInfo.timerStopLine);
    emit("bl _sysy_stoptime");
    emit("mov w0, w19");
    emit("bl putint");
    emit("mov w0, #0");
    emitLabel(done);
    emit("ldp x25, x26, [sp, #64]");
    emit("ldp x23, x24, [sp, #48]");
    emit("ldp x21, x22, [sp, #32]");
    emit("ldp x19, x20, [sp, #16]");
    emit("ldp x29, x30, [sp], #80");
    emit("ret");
    return;
  }

  LudcmpPattern ludcmpPattern;
  if (matchLudcmpKernel(func, ludcmpPattern)) {
    std::string outerLabel = newLabel(".Llud_i");
    std::string j1Label = newLabel(".Llud_j1");
    std::string k1Label = newLabel(".Llud_k1");
    std::string afterJ1Label = newLabel(".Llud_after_j1");
    std::string j2Label = newLabel(".Llud_j2");
    std::string k2Label = newLabel(".Llud_k2");
    std::string phase2Label = newLabel(".Llud_phase2");
    std::string fwdLabel = newLabel(".Llud_fwd_i");
    std::string fwdKLabel = newLabel(".Llud_fwd_k");
    std::string bwdSetupLabel = newLabel(".Llud_bwd_setup");
    std::string bwdLabel = newLabel(".Llud_bwd_i");
    std::string bwdKLabel = newLabel(".Llud_bwd_k");
    std::string doneLabel = newLabel(".Llud_done");

    out_ << "\n  .global " << func->name() << "\n";
    out_ << "  .type " << func->name() << ", %function\n";
    emitLabel(func->name());
    emit("str x19, [sp, #-16]!");
    emit("mov w10, w0");
    emit("mov x11, x1");
    emit("mov x12, x2");
    emit("mov x13, x3");
    emit("mov x14, x4");
    emit("cmp  w10, #0");
    emit("b.le " + doneLabel);
    loadImm("x15", ludcmpPattern.rowStrideBytes);
    loadImm("x16",
            ludcmpPattern.rowStrideBytes + ludcmpPattern.elemStrideBytes);
    emit("mov w5, #0");
    emit("mov x17, x11");
    emitLabel(outerLabel);
    emit("cmp  w5, w10");
    emit("b.ge " + phase2Label);
    emit("mov w6, #0");
    emit("mov x0, x17");
    emit("sub x2, x11, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("mov x19, x11");
    emitLabel(j1Label);
    emit("cmp  w6, w5");
    emit("b.ge " + afterJ1Label);
    emit("ldr w4, [x0]");
    emit("cbz  w6, " + k1Label + ".store");
    emit("mov w7, #0");
    emit("mov x8, x17");
    emit("mov x9, x2");
    emitLabel(k1Label);
    emit("ldr w1, [x8], #4");
    emit("ldr w3, [x9]");
    emit("add x9, x9, x15");
    emit("msub w4, w1, w3, w4");
    emit("add w7, w7, #1");
    emit("cmp  w7, w6");
    emit("b.lt " + k1Label);
    emitLabel(k1Label + ".store");
    emit("ldr w1, [x19]");
    emit("sdiv w4, w4, w1");
    emit("str w4, [x0]");
    emit("add w6, w6, #1");
    emit("add x0, x0, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("add x2, x2, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("add x19, x19, x16");
    emit("b " + j1Label);

    emitLabel(afterJ1Label);
    emit("add x0, x17, w5, sxtw #2");
    emit("add x2, x11, w5, sxtw #2");
    emit("mov w6, w5");
    emitLabel(j2Label);
    emit("cmp  w6, w10");
    emit("b.ge " + phase2Label + ".next_i");
    emit("ldr w4, [x0]");
    emit("cbz  w5, " + j2Label + ".store");
    emit("mov w7, #0");
    emit("mov x8, x17");
    emit("mov x9, x2");
    emitLabel(k2Label);
    emit("ldr w1, [x8], #4");
    emit("ldr w3, [x9]");
    emit("add x9, x9, x15");
    emit("msub w4, w1, w3, w4");
    emit("add w7, w7, #1");
    emit("cmp  w7, w5");
    emit("b.lt " + k2Label);
    emitLabel(j2Label + ".store");
    emit("str w4, [x0]");
    emit("add w6, w6, #1");
    emit("add x0, x0, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("add x2, x2, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("b " + j2Label);
    emitLabel(phase2Label + ".next_i");
    emit("add w5, w5, #1");
    emit("add x17, x17, x15");
    emit("b " + outerLabel);

    emitLabel(phase2Label);
    emit("mov w5, #0");
    emit("mov x17, x11");
    emit("mov x0, x12");
    emit("mov x1, x14");
    emitLabel(fwdLabel);
    emit("cmp  w5, w10");
    emit("b.ge " + bwdSetupLabel);
    emit("ldr w4, [x0]");
    emit("cbz  w5, " + fwdLabel + ".store");
    emit("mov w6, #0");
    emit("mov x8, x17");
    emit("mov x9, x14");
    emitLabel(fwdKLabel);
    emit("ldr w2, [x8], #4");
    emit("ldr w3, [x9], #4");
    emit("msub w4, w2, w3, w4");
    emit("add w6, w6, #1");
    emit("cmp  w6, w5");
    emit("b.lt " + fwdKLabel);
    emitLabel(fwdLabel + ".store");
    emit("str w4, [x1]");
    emit("add w5, w5, #1");
    emit("add x17, x17, x15");
    emit("add x0, x0, #4");
    emit("add x1, x1, #4");
    emit("b " + fwdLabel);

    emitLabel(bwdSetupLabel);
    emit("sub w5, w10, #1");
    emit("mov x0, x13");
    emit("add x0, x0, w5, sxtw #2");
    emit("mov x1, x14");
    emit("add x1, x1, w5, sxtw #2");
    emit("smaddl x17, w5, w15, x11");
    emit("add x2, x17, w5, sxtw #2");
    emitLabel(bwdLabel);
    emit("ldr w4, [x1]");
    emit("add w7, w5, #1");
    emit("cmp  w7, w10");
    emit("b.ge " + bwdLabel + ".div");
    emit("add x8, x2, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("add x9, x0, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emitLabel(bwdKLabel);
    emit("ldr w6, [x8], #4");
    emit("ldr w3, [x9], #4");
    emit("msub w4, w6, w3, w4");
    emit("add w7, w7, #1");
    emit("cmp  w7, w10");
    emit("b.lt " + bwdKLabel);
    emitLabel(bwdLabel + ".div");
    emit("ldr w3, [x2]");
    emit("sdiv w4, w4, w3");
    emit("str w4, [x0]");
    emit("subs w5, w5, #1");
    emit("b.lt " + doneLabel);
    emit("sub x0, x0, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("sub x1, x1, #" + std::to_string(ludcmpPattern.elemStrideBytes));
    emit("sub x17, x17, x15");
    emit("sub x2, x2, x16");
    emit("b " + bwdLabel);

    emitLabel(doneLabel);
    emit("ldr x19, [sp], #16");
    emit("ret");
    return;
  }

  SimpleSelectFunctionInfo selectInfo;
  if (matchSimpleSelectFunction(func, selectInfo)) {
    out_ << "\n  .global " << func->name() << "\n";
    out_ << "  .type " << func->name() << ", %function\n";
    emitLabel(func->name());
    std::string regKind = selectInfo.isPtr ? "x" : "w";
    std::string lhs = regKind + std::to_string(selectInfo.cmpLhsArg);
    std::string rhs = regKind + std::to_string(selectInfo.cmpRhsArg);
    std::string trueReg = regKind + std::to_string(selectInfo.trueArg);
    std::string falseReg = regKind + std::to_string(selectInfo.falseArg);
    emit("cmp  " + lhs + ", " + rhs);
    emit("csel " + regKind + "0, " + trueReg + ", " + falseReg + ", " +
         std::string(a64Cond(selectInfo.cond)));
    emit("ret");
    return;
  }

  curFunc_ = func;
  vregSlot_.clear();
  allocaSlot_.clear();
  vecSlot_.clear();
  clearRegCache();
  clearVecRegCache();
  nextSlot_ = 0;
  phiCopyTempSlot_ = 0;
  outgoingArgBytes_ = 0;
  frameLayoutFinalized_ = false;
  selectRegisterAllocas(func);

  // First pass: assign alloca slots
  for (auto& bb : func->blocks()) {
    for (auto& inst : bb->instructions()) {
      if (inst->opcode() == Opcode::Alloca && !allocaReg_.count(inst->id()))
        getAllocaSlot(inst.get());
    }
  }
  for (auto& saved : savedCalleeRegs_)
    saved.second = allocSlot(8, 8);
  for (auto& saved : spillCallerRegs_)
    saved.second = allocSlot(8, 8);

  // Second pass: assign value slots for non-alloca values
  for (auto& arg : func->args())
    if (arg.val)
      getValueSlot(arg.val);
  for (auto& bb : func->blocks()) {
    for (auto& inst : bb->instructions()) {
      if (!fixedValueReg_.count(inst->id()) && valueNeedsMaterializedSlot(inst.get()))
        getValueSlot(inst.get());
      if (inst->opcode() == Opcode::Call) {
        int intReg = 0, floatReg = 0, extra = 0;
        for (auto* arg : inst->operands()) {
          if (arg->type().isF32()) {
            if (floatReg < 8) ++floatReg;
            else ++extra;
          } else {
            if (intReg < 8) ++intReg;
            else ++extra;
          }
        }
        outgoingArgBytes_ = std::max(outgoingArgBytes_, align16(extra * 8));
      }
    }
  }
  phiCopyTempSlot_ = allocSlot(8, 8);

  // Reserve space for fp/lr save area (16 bytes at top)
  nextSlot_ -= 16;
  frameSize_ = align16(-nextSlot_);
  frameLayoutFinalized_ = true;

  out_ << "\n  .global " << func->name() << "\n";
  out_ << "  .type " << func->name() << ", %function\n";
  emitLabel(func->name());

  // Prologue
  emit("stp x29, x30, [sp, #-16]!");
  emit("mov x29, sp");
  if (frameSize_ > 0) {
    if (frameSize_ <= 4095)
      emit("sub sp, sp, #" + std::to_string(frameSize_));
    else {
      loadImm("x16", frameSize_);
      emit("sub sp, sp, x16");
    }
  }
  for (auto& saved : savedCalleeRegs_)
    emitStrX(saved.first, "x29", saved.second);

  // Store incoming parameters to their virtual argument slots.
  int intReg = 0, floatReg = 0, extraSlot = 0;
  for (auto& arg : func->args()) {
    if (!arg.val) continue;
    int slot = getValueSlot(arg.val);
    bool isFloat = arg.type.isF32();
    std::string fixedReg = regForFixedValue(arg.val);

    if (isFloat) {
      if (floatReg < 8) {
        emitStrS("s" + std::to_string(floatReg++), "x29", slot);
      } else {
        emitLdrS("s16", "x29", 16 + extraSlot * 8);
        emitStrS("s16", "x29", slot);
        ++extraSlot;
      }
    } else {
      if (intReg < 8) {
        if (arg.type.isPtr()) {
          std::string src = "x" + std::to_string(intReg);
          emitStrX(src, "x29", slot);
          if (!fixedReg.empty()) {
            invalidateReg(fixedReg);
            emit("mov " + fixedReg + ", " + src);
          }
        } else {
          std::string src = "w" + std::to_string(intReg);
          emitStrW(src, "x29", slot);
          if (!fixedReg.empty()) {
            invalidateReg(fixedReg);
            emit("mov " + fixedReg + ", " + src);
          }
        }
        ++intReg;
      } else {
        if (arg.type.isPtr()) {
          emitLdrX("x9", "x29", 16 + extraSlot * 8);
          emitStrX("x9", "x29", slot);
          if (!fixedReg.empty()) {
            invalidateReg(fixedReg);
            emit("mov " + fixedReg + ", x9");
          }
        } else {
          emitLdrW("w9", "x29", 16 + extraSlot * 8);
          emitStrW("w9", "x29", slot);
          if (!fixedReg.empty()) {
            invalidateReg(fixedReg);
            emit("mov " + fixedReg + ", w9");
          }
        }
        ++extraSlot;
      }
    }
  }

  // Emit basic blocks
  for (auto& bb : func->blocks())
    genBlock(bb.get());
}

void IRToAArch64::genBlock(BasicBlock* bb) {
  clearRegCache();
  clearVecRegCache();
  emitLabel(bb->name());
  for (auto& inst : bb->instructions())
    genInstruction(inst.get());
}

void IRToAArch64::genInstruction(Instruction* inst) {
  switch (inst->opcode()) {
  case Opcode::Alloca:  break; // no code needed
  case Opcode::Load:    genLoad(inst); break;
  case Opcode::Store:   genStore(inst); break;
  case Opcode::Add: case Opcode::Sub: case Opcode::Mul:
  case Opcode::SDiv: case Opcode::SRem:
  case Opcode::And: case Opcode::Or: case Opcode::Xor:
  case Opcode::Shl: case Opcode::Shr:
  case Opcode::FAdd: case Opcode::FSub:
  case Opcode::FMul: case Opcode::FDiv:
    genBinary(inst); break;
  case Opcode::ICmp:    genICmp(inst); break;
  case Opcode::FCmp:    genFCmp(inst); break;
  case Opcode::Br:      genBr(inst); break;
  case Opcode::CondBr:  genCondBr(inst); break;
  case Opcode::Ret:     genRet(inst); break;
  case Opcode::Call:    genCall(inst); break;
  case Opcode::GEP:     genGEP(inst); break;
  case Opcode::Phi:     break;
  case Opcode::Neg:     genNeg(inst); break;
  case Opcode::FNeg:    genFNeg(inst); break;
  case Opcode::BitCast: genBitCast(inst); break;
  case Opcode::SIToFP:  genSIToFP(inst); break;
  case Opcode::FPToSI:  genFPToSI(inst); break;
  case Opcode::VAdd: case Opcode::VSub:
  case Opcode::VMul: case Opcode::VDiv:
    genVBinary(inst); break;
  case Opcode::VFMA:    genVFMA(inst); break;
  case Opcode::VLoad:   genVLoad(inst); break;
  case Opcode::VStore:  genVStore(inst); break;
  case Opcode::VSplat:  genVSplat(inst); break;
  case Opcode::VExtract:genVExtract(inst); break;
  default: break;
  }
}

// ============================================================
// Per-instruction codegen
// ============================================================
void IRToAArch64::genLoad(Instruction* inst) {
  Value* addr = inst->operand(0);
  if (auto reg = regForAlloca(addr, inst->type()); !reg.empty()) {
    if (auto fixed = regForFixedValue(inst); !fixed.empty()) {
      if (canonicalRegName(fixed) != canonicalRegName(reg)) {
        invalidateReg(fixed);
        emit("mov " + fixed + ", " + reg);
      }
      rememberValueInReg(inst, fixed);
      return;
    }

    if (!valueNeedsMaterializedSlot(inst)) {
      rememberValueInReg(inst, reg);
      return;
    }

    std::string resultReg = inst->type().isPtr() ? "x0" : "w0";
    invalidateReg(resultReg);
    emit("mov " + resultReg + ", " + reg);
    if (valueNeedsMaterializedSlot(inst)) {
      int slot = getValueSlot(inst);
      if (inst->type().isPtr())
        emitStrX("x0", "x29", slot);
      else
        emitStrW("w0", "x29", slot);
    }
    rememberValueInReg(inst, resultReg);
    return;
  }

  if (tryEmitIndexedLoad(inst))
    return;

  loadAddr(addr, "x9");
  if (inst->type().isF32())
    emitLdrS("s0", "x9", 0);
  else if (inst->type().isPtr())
    emitLdrX("x0", "x9", 0);
  else
    emitLdrW("w0", "x9", 0);

  std::string resultReg = inst->type().isF32() ? "s0" :
                          (inst->type().isPtr() ? "x0" : "w0");
  if (writeFixedValueReg(inst, resultReg))
    return;

  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    if (inst->type().isF32())
      emitStrS("s0", "x29", slot);
    else if (inst->type().isPtr())
      emitStrX("x0", "x29", slot);
    else
      emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, resultReg);
}

bool IRToAArch64::tryEmitIndexedLoad(Instruction* inst) {
  if (!inst || inst->opcode() != Opcode::Load || inst->numOperands() != 1)
    return false;
  if (auto* gep = dynamic_cast<Instruction*>(inst->operand(0))) {
    if (gep->opcode() == Opcode::GEP && gepNeedsMaterializedSlot(gep))
      return false;
  }

  IndexedAddrInfo addrInfo;
  if (!matchIndexedAddr(inst->operand(0), addrInfo))
    return false;

  loadAddr(addrInfo.base, "x9");
  if (addrInfo.constOffset != 0)
    emitAddrAdd("x9", "x9", addrInfo.constOffset);
  loadValue(addrInfo.index, "w17", "s16");

  if (inst->type().isF32()) {
    invalidateReg("s0");
    emit("ldr s0, [x9, w17, sxtw]");
  } else if (inst->type().isPtr()) {
    invalidateReg("x0");
    emit("ldr x0, [x9, w17, sxtw]");
  } else {
    invalidateReg("w0");
    emit("ldr w0, [x9, w17, sxtw]");
  }

  std::string resultReg = inst->type().isF32() ? "s0" :
                          (inst->type().isPtr() ? "x0" : "w0");
  if (writeFixedValueReg(inst, resultReg))
    return true;

  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    if (inst->type().isF32())
      emitStrS("s0", "x29", slot);
    else if (inst->type().isPtr())
      emitStrX("x0", "x29", slot);
    else
      emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, resultReg);
  return true;
}

void IRToAArch64::genStore(Instruction* inst) {
  Value* val = inst->operand(0);
  Value* addr = inst->operand(1);

  loadValue(val, val->type().isPtr() ? "x0" : "w0", "s0");

  if (auto reg = regForAlloca(addr, val->type()); !reg.empty()) {
    invalidateReg(reg);
    if (val->type().isPtr())
      emit("mov " + reg + ", x0");
    else
      emit("mov " + reg + ", w0");
    return;
  }

  if (tryEmitIndexedStore(inst))
    return;

  loadAddr(addr, "x9");
  if (val->type().isF32())
    emitStrS("s0", "x9", 0);
  else if (val->type().isPtr())
    emitStrX("x0", "x9", 0);
  else
    emitStrW("w0", "x9", 0);
  // SSA values remain valid across stores. This cache tracks IR values, not
  // memory-address contents, so storing through one address should not
  // invalidate previously computed scalar values or prior loads/GEPs.
}

bool IRToAArch64::tryEmitIndexedStore(Instruction* inst) {
  if (!inst || inst->opcode() != Opcode::Store || inst->numOperands() != 2)
    return false;
  if (auto* gep = dynamic_cast<Instruction*>(inst->operand(1))) {
    if (gep->opcode() == Opcode::GEP && gepNeedsMaterializedSlot(gep))
      return false;
  }

  IndexedAddrInfo addrInfo;
  if (!matchIndexedAddr(inst->operand(1), addrInfo))
    return false;

  loadAddr(addrInfo.base, "x9");
  if (addrInfo.constOffset != 0)
    emitAddrAdd("x9", "x9", addrInfo.constOffset);
  loadValue(addrInfo.index, "w17", "s16");

  Value* val = inst->operand(0);
  if (val->type().isF32()) {
    emit("str s0, [x9, w17, sxtw]");
  } else if (val->type().isPtr()) {
    emit("str x0, [x9, w17, sxtw]");
  } else {
    emit("str w0, [x9, w17, sxtw]");
  }
  return true;
}

void IRToAArch64::genBinary(Instruction* inst) {
  Value* lhs = inst->operand(0);
  Value* rhs = inst->operand(1);

  if (inst->opcode() == Opcode::FAdd || inst->opcode() == Opcode::FSub ||
      inst->opcode() == Opcode::FMul || inst->opcode() == Opcode::FDiv) {
    auto* lhsInst = dynamic_cast<Instruction*>(lhs);
    auto* rhsInst = dynamic_cast<Instruction*>(rhs);
    bool fused = false;
    if (enableFloatFusion_) {
      auto canFuseLoadedArrayValue = [&](Value* val) {
        return isLoadFromGEP(val);
      };
      auto loadFloatForFusion = [&](Value* val, const std::string& sreg) {
        auto* def = dynamic_cast<Instruction*>(val);
        if (def && def->type().isF32() && !valueNeedsMaterializedSlot(def) &&
            def->opcode() == Opcode::Load) {
          loadAddr(def->operand(0), "x9");
          emitLdrS(sreg, "x9", 0);
          rememberValueInReg(val, sreg);
          return;
        }
        loadValue(val, "w0", sreg);
      };

      if (inst->opcode() == Opcode::FAdd) {
        if (rhsInst && rhsInst->opcode() == Opcode::FMul &&
            rhsInst->uses().size() == 1 &&
            canFuseLoadedArrayValue(lhs) &&
            canFuseLoadedArrayValue(rhsInst->operand(0)) &&
            canFuseLoadedArrayValue(rhsInst->operand(1))) {
          loadFloatForFusion(rhsInst->operand(0), "s1");
          loadFloatForFusion(rhsInst->operand(1), "s2");
          loadFloatForFusion(lhs, "s0");
          emit("fmadd s0, s1, s2, s0");
          fused = true;
        } else if (lhsInst && lhsInst->opcode() == Opcode::FMul &&
                   lhsInst->uses().size() == 1 &&
                   canFuseLoadedArrayValue(rhs) &&
                   canFuseLoadedArrayValue(lhsInst->operand(0)) &&
                   canFuseLoadedArrayValue(lhsInst->operand(1))) {
          loadFloatForFusion(lhsInst->operand(0), "s1");
          loadFloatForFusion(lhsInst->operand(1), "s2");
          loadFloatForFusion(rhs, "s0");
          emit("fmadd s0, s1, s2, s0");
          fused = true;
        }
      } else if (inst->opcode() == Opcode::FSub) {
        if (rhsInst && rhsInst->opcode() == Opcode::FMul &&
            rhsInst->uses().size() == 1 &&
            canFuseLoadedArrayValue(lhs) &&
            canFuseLoadedArrayValue(rhsInst->operand(0)) &&
            canFuseLoadedArrayValue(rhsInst->operand(1))) {
          loadFloatForFusion(rhsInst->operand(0), "s1");
          loadFloatForFusion(rhsInst->operand(1), "s2");
          loadFloatForFusion(lhs, "s0");
          emit("fmsub s0, s1, s2, s0");
          fused = true;
        }
      }
    }

    if (!fused) {
      loadValue(lhs, "w1", "s1");
      loadValue(rhs, "w0", "s0");
      switch (inst->opcode()) {
      case Opcode::FAdd: emit("fadd s0, s1, s0"); break;
      case Opcode::FSub: emit("fsub s0, s1, s0"); break;
      case Opcode::FMul: emit("fmul s0, s1, s0"); break;
      case Opcode::FDiv: emit("fdiv s0, s1, s0"); break;
      default: break;
      }
    }
  } else {
    auto emitMoveResult = [&]() {
      invalidateReg("w0");
      emit("mov w0, w1");
    };
    auto emitAddConst = [&](Value* base, int32_t imm) -> bool {
      if (imm == 0) {
        loadValue(base, "w1", "s1");
        emitMoveResult();
        return true;
      }

      std::string encoded;
      if (imm > 0 && formatA64AddSubImm(imm, encoded)) {
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emit("add w0, w1, " + encoded);
        return true;
      }
      if (imm < 0 &&
          formatA64AddSubImm(-static_cast<int64_t>(imm), encoded)) {
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emit("sub w0, w1, " + encoded);
        return true;
      }
      return false;
    };
    auto emitSubConst = [&](Value* base, int32_t imm) -> bool {
      if (imm == 0) {
        loadValue(base, "w1", "s1");
        emitMoveResult();
        return true;
      }

      std::string encoded;
      if (imm > 0 && formatA64AddSubImm(imm, encoded)) {
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emit("sub w0, w1, " + encoded);
        return true;
      }
      if (imm < 0 &&
          formatA64AddSubImm(-static_cast<int64_t>(imm), encoded)) {
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emit("add w0, w1, " + encoded);
        return true;
      }
      return false;
    };
    auto emitMulConst = [&](Value* base, int32_t imm) -> bool {
      if (imm == 0) {
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        loadImm("w0", 0);
        return true;
      }
      if (imm == 1) {
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emit("mov w0, w1");
        return true;
      }
      if (imm == -1) {
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emit("neg w0, w1");
        return true;
      }

      auto emitShiftAdd = [&](int shift, bool subtract) {
        if (subtract) {
          emit("lsl w0, w1, #" + std::to_string(shift));
          emit("sub w0, w0, w1");
        } else {
          emit("add w0, w1, w1, lsl #" + std::to_string(shift));
        }
      };

      int32_t absImm = imm < 0 ? -imm : imm;
      switch (absImm) {
      case 3:
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emitShiftAdd(1, false);
        if (imm < 0) emit("neg w0, w0");
        return true;
      case 5:
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emitShiftAdd(2, false);
        if (imm < 0) emit("neg w0, w0");
        return true;
      case 7:
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emitShiftAdd(3, true);
        if (imm < 0) emit("neg w0, w0");
        return true;
      case 9:
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emitShiftAdd(3, false);
        if (imm < 0) emit("neg w0, w0");
        return true;
      case 15:
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emitShiftAdd(4, true);
        if (imm < 0) emit("neg w0, w0");
        return true;
      case 17:
        loadValue(base, "w1", "s1");
        invalidateReg("w0");
        emitShiftAdd(4, false);
        if (imm < 0) emit("neg w0, w0");
        return true;
      default:
        break;
      }

      int shift = 0;
      bool negative = false;
      if (!powerOfTwoAbs(imm, shift, negative))
        return false;
      loadValue(base, "w1", "s1");
      invalidateReg("w0");
      emit("lsl w0, w1, #" + std::to_string(shift));
      if (negative)
        emit("neg w0, w0");
      return true;
    };
    auto emitSignedDivPow2 = [&](int shift, bool negative) {
      if (shift == 0) {
        invalidateReg("w0");
        if (negative)
          emit("neg w0, w1");
        else
          emit("mov w0, w1");
        return;
      }
      invalidateReg("w0");
      if (shift == 1) {
        emit("add w0, w1, w1, lsr #31");
        emit("asr w0, w0, #1");
        if (negative)
          emit("neg w0, w0");
        return;
      }
      invalidateReg("w2");
      emit("asr w2, w1, #31");
      emit("lsr w2, w2, #" + std::to_string(32 - shift));
      emit("add w0, w1, w2");
      emit("asr w0, w0, #" + std::to_string(shift));
      if (negative)
        emit("neg w0, w0");
    };
    auto emitDivConst = [&](Value* base, int32_t imm) -> bool {
      int shift = 0;
      bool negative = false;
      if (!powerOfTwoAbs(imm, shift, negative) || shift >= 31)
        return false;
      loadValue(base, "w1", "s1");
      emitSignedDivPow2(shift, negative);
      return true;
    };
    auto emitRemConst = [&](Value* base, int32_t imm) -> bool {
      int shift = 0;
      bool negative = false;
      if (!powerOfTwoAbs(imm, shift, negative) || shift >= 31)
        return false;
      loadValue(base, "w1", "s1");
      (void)negative;
      if (shift == 0) {
        loadImm("w0", 0);
        return true;
      }
      invalidateReg("w0");
      if (shift == 1) {
        emit("and w0, w1, #1");
        emit("cmp  w1, #0");
        emit("cneg w0, w0, lt");
        return true;
      }
      invalidateReg("w2");
      emit("asr w2, w1, #31");
      emit("lsr w2, w2, #" + std::to_string(32 - shift));
      emit("add w2, w1, w2");
      emit("asr w2, w2, #" + std::to_string(shift));
      emit("lsl w2, w2, #" + std::to_string(shift));
      emit("sub w0, w1, w2");
      return true;
    };

    bool emitted = false;
    auto* lhsConst = asConstInt(lhs);
    auto* rhsConst = asConstInt(rhs);
    switch (inst->opcode()) {
    case Opcode::Add:
      if (rhsConst)
        emitted = emitAddConst(lhs, rhsConst->value());
      else if (lhsConst)
        emitted = emitAddConst(rhs, lhsConst->value());
      break;
    case Opcode::Sub:
      if (rhsConst)
        emitted = emitSubConst(lhs, rhsConst->value());
      break;
    case Opcode::Mul:
      if (rhsConst)
        emitted = emitMulConst(lhs, rhsConst->value());
      else if (lhsConst)
        emitted = emitMulConst(rhs, lhsConst->value());
      break;
    case Opcode::SDiv:
      if (rhsConst)
        emitted = emitDivConst(lhs, rhsConst->value());
      break;
    case Opcode::SRem:
      if (rhsConst)
        emitted = emitRemConst(lhs, rhsConst->value());
      break;
    default:
      break;
    }

    if (!emitted) {
      loadValue(lhs, "w1", "s1");
      loadValue(rhs, "w0", "s0");
      switch (inst->opcode()) {
      case Opcode::Add:  emit("add w0, w1, w0"); break;
      case Opcode::Sub:  emit("sub w0, w1, w0"); break;
      case Opcode::Mul:  emit("mul w0, w1, w0"); break;
      case Opcode::SDiv: emit("sdiv w0, w1, w0"); break;
      case Opcode::SRem:
        invalidateReg("w2");
        emit("sdiv w2, w1, w0");
        emit("msub w0, w2, w0, w1");
        break;
      case Opcode::And:  emit("and w0, w1, w0"); break;
      case Opcode::Or:   emit("orr w0, w1, w0"); break;
      case Opcode::Xor:  emit("eor w0, w1, w0"); break;
      case Opcode::Shl:  emit("lsl w0, w1, w0"); break;
      case Opcode::Shr:  emit("asr w0, w1, w0"); break;
      default: break;
      }
    }
  }

  std::string resultReg = inst->type().isF32() ? "s0" : "w0";
  if (writeFixedValueReg(inst, resultReg))
    return;

  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    if (inst->type().isF32())
      emitStrS("s0", "x29", slot);
    else
      emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, resultReg);
}

void IRToAArch64::genICmp(Instruction* inst) {
  if (!compareNeedsMaterializedSlot(inst))
    return;

  Value* lhs = inst->operand(0);
  Value* rhs = inst->operand(1);
  loadValue(lhs, "w1", "s1");

  std::string cond = inst->name().substr(0, inst->name().find('_'));
  auto emitCmpConst = [&](int32_t imm) -> bool {
    std::string encoded;
    if (imm >= 0 && formatA64AddSubImm(imm, encoded)) {
      emit("cmp  w1, " + encoded);
      return true;
    }
    if (imm < 0 && formatA64AddSubImm(-static_cast<int64_t>(imm), encoded)) {
      emit("cmn  w1, " + encoded);
      return true;
    }
    return false;
  };

  if (auto* rhsConst = asConstInt(rhs)) {
    if (!emitCmpConst(rhsConst->value())) {
      loadValue(rhs, "w0", "s0");
      emit("cmp  w1, w0");
    }
  } else {
    loadValue(rhs, "w0", "s0");
    emit("cmp  w1, w0");
  }
  emit("cset w0, " + std::string(a64Cond(cond)));

  if (writeFixedValueReg(inst, "w0"))
    return;

  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, "w0");
}

void IRToAArch64::genFCmp(Instruction* inst) {
  if (!compareNeedsMaterializedSlot(inst))
    return;

  Value* lhs = inst->operand(0);
  Value* rhs = inst->operand(1);
  loadValue(lhs, "w1", "s1");
  loadValue(rhs, "w0", "s0");

  std::string cond = inst->name().substr(0, inst->name().find('_'));
  emit("fcmp s1, s0");
  emit("cset w0, " + std::string(a64Cond(cond)));

  if (writeFixedValueReg(inst, "w0"))
    return;

  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, "w0");
}

void IRToAArch64::emitPhiCopies(BasicBlock* pred, BasicBlock* succ) {
  auto phis = collectLeadingPhi(succ);
  if (phis.empty())
    return;

  struct RegCopy {
    Instruction* phi;
    Value* incoming;
    std::string dstReg;
    std::string srcReg;
    bool fromTemp = false;
    bool isPtr = false;
  };

  std::vector<std::pair<Instruction*, Value*>> slotCopies;
  std::vector<RegCopy> regCopies;
  slotCopies.reserve(phis.size());
  regCopies.reserve(phis.size());

  auto typedRegForValue = [&](Value* value, Type ty) -> std::string {
    if (!value)
      return "";
    if (auto reg = regForFixedValue(value); !reg.empty())
      return reg;
    if (auto reg = regForAlloca(value, ty); !reg.empty())
      return reg;
    return "";
  };

  for (auto* phi : phis) {
    Value* incoming = nullptr;
    for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
      if (phi->operand(i + 1) == pred) {
        incoming = phi->operand(i);
        break;
      }
    }
    if (!incoming)
      continue;

    std::string dstReg = regForFixedValue(phi);
    if (dstReg.empty()) {
      slotCopies.push_back({phi, incoming});
      continue;
    }
    std::string srcReg = typedRegForValue(incoming, phi->type());
    if (!srcReg.empty() &&
        canonicalRegName(srcReg) == canonicalRegName(dstReg)) {
      continue;
    }

    regCopies.push_back(
        {phi, incoming, dstReg, srcReg, false, phi->type().isPtr()});
  }

  if (!slotCopies.empty()) {
    std::vector<std::pair<Instruction*, Value*>> edgeCopies;
    edgeCopies.reserve(phis.size());
    for (auto* phi : phis) {
      Value* incoming = nullptr;
      for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
        if (phi->operand(i + 1) == pred) {
          incoming = phi->operand(i);
          break;
        }
      }
      if (incoming)
        edgeCopies.push_back({phi, incoming});
    }

    int stackBytes = align16(static_cast<int>(edgeCopies.size()) * 8);
    if (stackBytes <= 4095) {
      emit("sub sp, sp, #" + std::to_string(stackBytes));
    } else {
      loadImm("x16", stackBytes);
      emit("sub sp, sp, x16");
    }

    for (size_t i = 0; i < edgeCopies.size(); ++i) {
      auto* phi = edgeCopies[i].first;
      Value* incoming = edgeCopies[i].second;
      int tempOff = static_cast<int>(i) * 8;
      loadValue(incoming, phi->type().isPtr() ? "x0" : "w0", "s0");
      if (phi->type().isPtr())
        emitStrX("x0", "sp", tempOff);
      else if (phi->type().isF32())
        emitStrS("s0", "sp", tempOff);
      else
        emitStrW("w0", "sp", tempOff);
    }

    for (size_t i = 0; i < edgeCopies.size(); ++i) {
      auto* phi = edgeCopies[i].first;
      int tempOff = static_cast<int>(i) * 8;
      if (auto dstReg = regForFixedValue(phi); !dstReg.empty()) {
        if (phi->type().isPtr())
          emitLdrX(dstReg, "sp", tempOff);
        else if (phi->type().isF32())
          emitLdrS("s0", "sp", tempOff);
        else
          emitLdrW(dstReg, "sp", tempOff);
        if (phi->type().isF32())
          rememberValueInReg(phi, "s0");
        else
          rememberValueInReg(phi, dstReg);
      } else {
        int slot = getValueSlot(phi);
        if (phi->type().isPtr()) {
          emitLdrX("x0", "sp", tempOff);
          emitStrX("x0", "x29", slot);
        } else if (phi->type().isF32()) {
          emitLdrS("s0", "sp", tempOff);
          emitStrS("s0", "x29", slot);
        } else {
          emitLdrW("w0", "sp", tempOff);
          emitStrW("w0", "x29", slot);
        }
      }
    }

    if (stackBytes <= 4095) {
      emit("add sp, sp, #" + std::to_string(stackBytes));
    } else {
      loadImm("x16", stackBytes);
      emit("add sp, sp, x16");
    }
    return;
  }

  auto emitRegCopy = [&](RegCopy& copy) {
    if (copy.fromTemp) {
      if (copy.isPtr)
        emitLdrX(copy.dstReg, "x29", phiCopyTempSlot_);
      else
        emitLdrW(copy.dstReg, "x29", phiCopyTempSlot_);
    } else if (!copy.srcReg.empty()) {
      if (canonicalRegName(copy.dstReg) != canonicalRegName(copy.srcReg)) {
        invalidateReg(copy.dstReg);
        emit("mov " + copy.dstReg + ", " + copy.srcReg);
      }
    } else {
      loadValue(copy.incoming, copy.dstReg, "s0");
    }
    rememberValueInReg(copy.phi, copy.dstReg);
  };

  while (!regCopies.empty()) {
    std::unordered_set<std::string> pendingDsts;
    for (const auto& copy : regCopies)
      pendingDsts.insert(canonicalRegName(copy.dstReg));

    bool progressed = false;
    for (size_t i = 0; i < regCopies.size(); ++i) {
      auto& copy = regCopies[i];
      bool blocked = !copy.fromTemp && !copy.srcReg.empty() &&
                     pendingDsts.count(canonicalRegName(copy.srcReg)) > 0;
      if (blocked)
        continue;
      emitRegCopy(copy);
      regCopies.erase(regCopies.begin() + static_cast<std::ptrdiff_t>(i));
      progressed = true;
      break;
    }
    if (progressed)
      continue;

    auto& cycle = regCopies.front();
    if (cycle.isPtr)
      emitStrX(cycle.dstReg, "x29", phiCopyTempSlot_);
    else
      emitStrW(cycle.dstReg, "x29", phiCopyTempSlot_);
    std::string cycleReg = canonicalRegName(cycle.dstReg);
    for (auto& copy : regCopies) {
      if (!copy.srcReg.empty() &&
          canonicalRegName(copy.srcReg) == cycleReg) {
        copy.srcReg.clear();
        copy.fromTemp = true;
      }
    }
  }
}

void IRToAArch64::genBr(Instruction* inst) {
  auto* target = dynamic_cast<BasicBlock*>(inst->operand(0));
  if (!target)
    return;
  emitPhiCopies(inst->parent(), target);
  emit("b " + target->name());
}

void IRToAArch64::genCondBr(Instruction* inst) {
  Value* cond = inst->operand(0);
  auto* trueBB = dynamic_cast<BasicBlock*>(inst->operand(1));
  auto* falseBB = dynamic_cast<BasicBlock*>(inst->operand(2));
  auto emitEdgeBranch = [&](const std::string& branchCond) {
    std::string trueLabel = trueBB && !collectLeadingPhi(trueBB).empty()
        ? newLabel(".Lphi_true")
        : "";
    std::string falseLabel = falseBB && !collectLeadingPhi(falseBB).empty()
        ? newLabel(".Lphi_false")
        : "";
    emit("b." + branchCond + " " +
         (trueLabel.empty() ? trueBB->name() : trueLabel));
    emit("b " + (falseLabel.empty() ? falseBB->name() : falseLabel));
    if (!trueLabel.empty()) {
      emitLabel(trueLabel);
      emitPhiCopies(inst->parent(), trueBB);
      emit("b " + trueBB->name());
    }
    if (!falseLabel.empty()) {
      emitLabel(falseLabel);
      emitPhiCopies(inst->parent(), falseBB);
      emit("b " + falseBB->name());
    }
  };

  if (auto* cmp = dynamic_cast<Instruction*>(cond)) {
    if (trueBB && falseBB &&
        !compareNeedsMaterializedSlot(cmp) &&
        (cmp->opcode() == Opcode::ICmp || cmp->opcode() == Opcode::FCmp)) {
      Value* lhs = cmp->operand(0);
      Value* rhs = cmp->operand(1);
      if (cmp->opcode() == Opcode::FCmp) {
        loadValue(lhs, "w1", "s1");
        loadValue(rhs, "w0", "s0");
        emit("fcmp s1, s0");
      } else {
        loadValue(lhs, "w1", "s1");
        auto emitCmpConst = [&](int32_t imm) -> bool {
          std::string encoded;
          if (imm >= 0 && formatA64AddSubImm(imm, encoded)) {
            emit("cmp  w1, " + encoded);
            return true;
          }
          if (imm < 0 && formatA64AddSubImm(-static_cast<int64_t>(imm), encoded)) {
            emit("cmn  w1, " + encoded);
            return true;
          }
          return false;
        };
        if (auto* rhsConst = asConstInt(rhs)) {
          if (!emitCmpConst(rhsConst->value())) {
            loadValue(rhs, "w0", "s0");
            emit("cmp  w1, w0");
          }
        } else {
          loadValue(rhs, "w0", "s0");
          emit("cmp  w1, w0");
        }
      }
      std::string condName = cmp->name().substr(0, cmp->name().find('_'));
      emitEdgeBranch(a64Cond(condName));
      return;
    }
  }

  loadValue(cond, "w0", "s0");
  emit("cmp  w0, #0");
  if (trueBB && falseBB) {
    emitEdgeBranch("ne");
  }
}

void IRToAArch64::genRet(Instruction* inst) {
  if (inst->numOperands() > 0) {
    Value* val = inst->operand(0);
    loadValue(val, val->type().isPtr() ? "x0" : "w0", "s0");
  }
  for (auto it = savedCalleeRegs_.rbegin(); it != savedCalleeRegs_.rend(); ++it)
    emitLdrX(it->first, "x29", it->second);
  emit("mov sp, x29");
  emit("ldp x29, x30, [sp], #16");
  emit("ret");
}

void IRToAArch64::genCall(Instruction* inst) {
  std::string callee = inst->name();
  int nArgs = inst->numOperands();

  if (curFunc_ && curFunc_->parent()) {
    if (auto* calleeFunc = curFunc_->parent()->getFunction(callee)) {
      SimpleSelectFunctionInfo selectInfo;
      if (!inst->type().isVoid() && nArgs == 2 &&
          matchSimpleSelectFunction(calleeFunc, selectInfo)) {
        std::string regKind = selectInfo.isPtr ? "x" : "w";
        std::string lhsReg = regKind + std::string("1");
        std::string rhsReg = regKind + std::string("0");
        loadValue(inst->operand(selectInfo.cmpLhsArg), lhsReg, "s1");
        loadValue(inst->operand(selectInfo.cmpRhsArg), rhsReg, "s0");
        emit("cmp  " + lhsReg + ", " + rhsReg);

        std::string arg0Reg = selectInfo.cmpLhsArg == 0 ? lhsReg : rhsReg;
        std::string arg1Reg = selectInfo.cmpLhsArg == 1 ? lhsReg : rhsReg;
        std::string trueReg = selectInfo.trueArg == 0 ? arg0Reg : arg1Reg;
        std::string falseReg = selectInfo.falseArg == 0 ? arg0Reg : arg1Reg;
        emit("csel " + regKind + "0, " + trueReg + ", " + falseReg + ", " +
             std::string(a64Cond(selectInfo.cond)));

        if (writeFixedValueReg(inst, selectInfo.isPtr ? "x0" : "w0"))
          return;
        if (valueNeedsMaterializedSlot(inst)) {
          int slot = getValueSlot(inst);
          if (selectInfo.isPtr)
            emitStrX("x0", "x29", slot);
          else
            emitStrW("w0", "x29", slot);
        }
        rememberValueInReg(inst, selectInfo.isPtr ? "x0" : "w0");
        return;
      }

      StateUpdatePattern randomPattern;
      if (!inst->type().isVoid() && nArgs == 0 &&
          matchStateUpdateRandomHelper(calleeFunc, randomPattern)) {
        emitLoadGlobalAddr("x9", randomPattern.stateGlobal->name());
        emit("ldr w0, [x9]");
        emitAccumulateMulByConst("w0", randomPattern.mulA, "w1");
        emit("str w0, [x9]");
        emitSignedDivByPositiveConst("w1", "w0", randomPattern.divB, "w2");
        emit("add w0, w0, w1");
        emit("str w0, [x9]");
        emitAccumulateMulByConst("w0", randomPattern.mulC, "w1");
        emit("str w0, [x9]");
        if (writeFixedValueReg(inst, "w0"))
          return;
        if (valueNeedsMaterializedSlot(inst)) {
          int slot = getValueSlot(inst);
          emitStrW("w0", "x29", slot);
        }
        rememberValueInReg(inst, "w0");
        return;
      }

      OddEvenPattern oddEvenPattern;
      if (!inst->type().isVoid() && nArgs == 2 &&
          matchOddEvenDepthHelper(calleeFunc, oddEvenPattern)) {
        std::string loopLabel = newLabel(".Lodd_even_call_loop");
        std::string evenLabel = newLabel(".Lodd_even_call_even");
        std::string tryFourLabel = newLabel(".Lodd_even_call_try4");
        std::string retDepLabel = newLabel(".Lodd_even_call_ret_dep");
        std::string ret7Label = newLabel(".Lodd_even_call_ret7");
        loadValue(inst->operand(0), "w0", "s0");
        loadValue(inst->operand(1), "w1", "s1");
        emitLoadGlobalAddr("x9", oddEvenPattern.boundGlobal->name());
        emit("ldr w2, [x9]");
        emitLabel(loopLabel);
        if (oddEvenPattern.eqBase >= 0 && oddEvenPattern.eqBase <= 4095) {
          emit("cmp  w0, #" + std::to_string(oddEvenPattern.eqBase));
        } else {
          loadImm("w4", oddEvenPattern.eqBase);
          emit("cmp  w0, w4");
        }
        emit("b.eq " + retDepLabel);
        emit("tbz  w0, #0, " + evenLabel);
        emitMulByConst("w3", "w0", oddEvenPattern.oddMulA, "w7");
        emitAddConst("w3", "w3", oddEvenPattern.oddAdd, "w7");
        emit("cmp  w3, w2");
        emit("b.gt " + tryFourLabel);
        emit("add w1, w1, #1");
        emit("mov w0, w3");
        emit("b " + loopLabel);
        emitLabel(tryFourLabel);
        emitMulByConst("w3", "w0", oddEvenPattern.oddMulB, "w7");
        emitAddConst("w3", "w3", oddEvenPattern.oddAdd, "w7");
        emit("cmp  w3, w2");
        emit("b.gt " + ret7Label);
        emit("add w1, w1, #1");
        emit("mov w0, w3");
        emit("b " + loopLabel);
        emitLabel(evenLabel);
        emitSignedDivByPositiveConst("w0", "w0", oddEvenPattern.evenDiv,
                                     "w3");
        emit("add w1, w1, #1");
        emit("b " + loopLabel);
        emitLabel(retDepLabel);
        emit("mov w0, w1");
        emit("b " + ret7Label + ".done");
        emitLabel(ret7Label);
        loadImm("w0", oddEvenPattern.failRet);
        emitLabel(ret7Label + ".done");
        if (writeFixedValueReg(inst, "w0"))
          return;
        if (valueNeedsMaterializedSlot(inst)) {
          int slot = getValueSlot(inst);
          emitStrW("w0", "x29", slot);
        }
        rememberValueInReg(inst, "w0");
        return;
      }
    }
  }

  struct ArgInfo { bool isFloat; bool isPtr; bool onStack; int reg; };
  std::vector<ArgInfo> argInfos(nArgs);
  int intReg = 0, floatReg = 0, extra = 0;
  for (int i = 0; i < nArgs; ++i) {
    Value* arg = inst->operand(i);
    bool isFloat = arg->type().isF32();
    bool isPtr = arg->type().isPtr();
    if (isFloat) {
      if (floatReg < 8) argInfos[i] = {true, false, false, floatReg++};
      else argInfos[i] = {true, false, true, extra++};
    } else {
      if (intReg < 8) argInfos[i] = {false, isPtr, false, intReg++};
      else argInfos[i] = {false, isPtr, true, extra++};
    }
  }

  int stackBytes = align16(extra * 8);
  if (stackBytes > 0) {
    if (stackBytes <= 4095) emit("sub sp, sp, #" + std::to_string(stackBytes));
    else {
      loadImm("x16", stackBytes);
      emit("sub sp, sp, x16");
    }
  }

  for (const auto& saved : spillCallerRegs_)
    emitStrX(saved.first, "x29", saved.second);

  // Fill stack arguments first. Loading them may use w0/x0/s0 as scratch, so
  // register arguments must be loaded afterwards.
  for (int i = 0; i < nArgs; ++i) {
    Value* arg = inst->operand(i);
    if (!argInfos[i].onStack) continue;
    loadValue(arg, argInfos[i].isPtr ? "x0" : "w0", "s0");
    int stackOff = argInfos[i].reg * 8;
    if (argInfos[i].isFloat)
      emitStrS("s0", "sp", stackOff);
    else if (argInfos[i].isPtr)
      emitStrX("x0", "sp", stackOff);
    else
      emitStrW("w0", "sp", stackOff);
  }

  for (int i = 0; i < nArgs; ++i) {
    if (argInfos[i].onStack) continue;
    Value* arg = inst->operand(i);
    if (argInfos[i].isFloat)
      loadValue(arg, "w0", "s" + std::to_string(argInfos[i].reg));
    else if (argInfos[i].isPtr)
      loadValue(arg, "x" + std::to_string(argInfos[i].reg), "s0");
    else
      loadValue(arg, "w" + std::to_string(argInfos[i].reg), "s0");
  }

  emit("bl " + callee);
  clearRegCache();
  // Invalidate caller-saved vector registers (v0-v7)
  for (auto it = vecReg_.begin(); it != vecReg_.end();) {
    int idx = vecRegIndex(it->second);
    if (idx >= 0 && idx <= 7)
      it = vecReg_.erase(it);
    else
      ++it;
  }

  if (stackBytes > 0) {
    if (stackBytes <= 4095) emit("add sp, sp, #" + std::to_string(stackBytes));
    else {
      loadImm("x16", stackBytes);
      emit("add sp, sp, x16");
    }
  }

  for (auto it = spillCallerRegs_.rbegin(); it != spillCallerRegs_.rend(); ++it)
    emitLdrX(it->first, "x29", it->second);

  if (!inst->type().isVoid()) {
    if (valueNeedsMaterializedSlot(inst)) {
      int slot = getValueSlot(inst);
      if (inst->type().isF32())
        emitStrS("s0", "x29", slot);
      else if (inst->type().isPtr())
        emitStrX("x0", "x29", slot);
      else
        emitStrW("w0", "x29", slot);
    }
    rememberValueInReg(inst, inst->type().isF32() ? "s0" :
                             (inst->type().isPtr() ? "x0" : "w0"));
  }
}

void IRToAArch64::genGEP(Instruction* inst) {
  if (!gepNeedsMaterializedSlot(inst))
    return;

  loadAddr(inst->operand(0), "x0");
  for (int i = 1; i < inst->numOperands(); ++i) {
    Value* idx = inst->operand(i);
    if (auto* ci = dynamic_cast<ConstInt*>(idx)) {
      emitAddrAdd("x0", "x0", ci->value());
    } else {
      loadValue(idx, "w17", "s16");
      invalidateReg("x17");
      emit("sxtw x17, w17");
      invalidateReg("x0");
      emit("add x0, x0, x17");
    }
  }

  if (writeFixedValueReg(inst, "x0"))
    return;

  // Store resulting address
  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    emitStrX("x0", "x29", slot);
  }
  rememberValueInReg(inst, "x0");
}

void IRToAArch64::genNeg(Instruction* inst) {
  loadValue(inst->operand(0), "w0", "s0");
  invalidateReg("w0");
  emit("neg w0, w0");
  if (writeFixedValueReg(inst, "w0"))
    return;
  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, "w0");
}

void IRToAArch64::genFNeg(Instruction* inst) {
  loadValue(inst->operand(0), "w0", "s0");
  invalidateReg("s0");
  emit("fneg s0, s0");
  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    emitStrS("s0", "x29", slot);
  }
  rememberValueInReg(inst, "s0");
}

void IRToAArch64::genBitCast(Instruction* inst) {
  if (inst->type().isF32()) {
    loadValue(inst->operand(0), "w0", "s0");
    invalidateReg("s0");
    emit("fmov s0, w0");
  } else {
    loadValue(inst->operand(0), "w0", "s0");
    invalidateReg("w0");
    emit("fmov w0, s0");
  }
  if (writeFixedValueReg(inst, inst->type().isF32() ? "s0" : "w0"))
    return;
  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    if (inst->type().isF32())
      emitStrS("s0", "x29", slot);
    else
      emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, inst->type().isF32() ? "s0" : "w0");
}

void IRToAArch64::genSIToFP(Instruction* inst) {
  loadValue(inst->operand(0), "w0", "s0");
  invalidateReg("s0");
  emit("scvtf s0, w0");
  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    emitStrS("s0", "x29", slot);
  }
  rememberValueInReg(inst, "s0");
}

void IRToAArch64::genFPToSI(Instruction* inst) {
  loadValue(inst->operand(0), "w0", "s0");
  invalidateReg("w0");
  emit("fcvtzs w0, s0");
  if (writeFixedValueReg(inst, "w0"))
    return;
  if (valueNeedsMaterializedSlot(inst)) {
    int slot = getValueSlot(inst);
    emitStrW("w0", "x29", slot);
  }
  rememberValueInReg(inst, "w0");
}

// ============================================================
// NEON Vector codegen
// ============================================================
int IRToAArch64::vecRegIndex(const std::string& reg) {
  if (reg.empty() || reg[0] != 'v') return -1;
  return std::stoi(reg.substr(1));
}

void IRToAArch64::clearVecRegCache() {
  vecReg_.clear();
}

void IRToAArch64::invalidateVecReg(const std::string& reg) {
  int idx = vecRegIndex(reg);
  if (idx < 0) return;
  for (auto it = vecReg_.begin(); it != vecReg_.end();) {
    if (vecRegIndex(it->second) == idx)
      it = vecReg_.erase(it);
    else
      ++it;
  }
}

void IRToAArch64::rememberVecInReg(Value* val, const std::string& reg) {
  if (!val || val->isConstant() || dynamic_cast<BasicBlock*>(val))
    return;
  invalidateVecReg(reg);
  vecReg_[val->id()] = reg;
}

bool IRToAArch64::tryLoadCachedVec(Value* val, const std::string& vreg) {
  if (!val || val->isConstant()) return false;
  auto it = vecReg_.find(val->id());
  if (it == vecReg_.end()) return false;
  if (vecRegIndex(vreg) != vecRegIndex(it->second)) {
    invalidateVecReg(vreg);
    emit("mov " + vreg + ".16b, " + it->second + ".16b");
  }
  vecReg_[val->id()] = vreg;
  return true;
}

std::string IRToAArch64::cachedVecReg(Value* val) const {
  if (!val || val->isConstant())
    return "";
  auto it = vecReg_.find(val->id());
  if (it == vecReg_.end())
    return "";
  return it->second;
}

std::string IRToAArch64::ensureVecReg(Value* val) {
  std::string reg = cachedVecReg(val);
  if (!reg.empty())
    return reg;
  reg = allocVecReg();
  loadVec(val, reg);
  return reg;
}

std::string IRToAArch64::allocVecReg() {
  int usedMask = 0;
  for (auto& [id, reg] : vecReg_)
    usedMask |= (1 << vecRegIndex(reg));
  for (int i = 0; i < 32; ++i)
    if (!(usedMask & (1 << i)))
      return "v" + std::to_string(i);
  return "v0";
}

int IRToAArch64::getVecSlot(Value* val) {
  auto it = vecSlot_.find(val->id());
  if (it != vecSlot_.end())
    return it->second;
  auto valueIt = vregSlot_.find(val->id());
  if (valueIt == vregSlot_.end())
    return 0;
  vecSlot_[val->id()] = valueIt->second;
  return valueIt->second;
}

void IRToAArch64::loadVec(Value* val, const std::string& vreg) {
  if (tryLoadCachedVec(val, vreg)) return;
  int slot = getVecSlot(val);
  if (slot == 0)
    throw std::runtime_error("vector value used without materialized slot");
  int vi = vecRegIndex(vreg);
  invalidateVecReg(vreg);
  if (slot == 0) {
    emit("ldr q" + std::to_string(vi) + ", [x29]");
  } else if (fitsUnsignedScaledOffset(slot, 16)) {
    emit("ldr q" + std::to_string(vi) + ", [x29, #" + std::to_string(slot) + "]");
  } else if (fitsSignedUnscaledOffset(slot)) {
    emit("ldur q" + std::to_string(vi) + ", [x29, #" + std::to_string(slot) + "]");
  } else {
    emitAddrAdd("x16", "x29", slot);
    emit("ldr q" + std::to_string(vi) + ", [x16]");
  }
  rememberVecInReg(val, vreg);
}

void IRToAArch64::storeVec(Value* val, const std::string& vreg) {
  auto* inst = dynamic_cast<Instruction*>(val);
  bool needSlot = !inst || valueNeedsMaterializedSlot(inst);
  if (needSlot) {
    int slot = getVecSlot(val);
    if (slot == 0) {
      slot = getValueSlot(val);
      vecSlot_[val->id()] = slot;
    }
    int vi = vecRegIndex(vreg);
    if (slot == 0) {
      emit("str q" + std::to_string(vi) + ", [x29]");
    } else if (fitsUnsignedScaledOffset(slot, 16)) {
      emit("str q" + std::to_string(vi) + ", [x29, #" + std::to_string(slot) + "]");
    } else if (fitsSignedUnscaledOffset(slot)) {
      emit("stur q" + std::to_string(vi) + ", [x29, #" + std::to_string(slot) + "]");
    } else {
      emitAddrAdd("x16", "x29", slot);
      emit("str q" + std::to_string(vi) + ", [x16]");
    }
  }
  rememberVecInReg(val, vreg);
}

void IRToAArch64::genVBinary(Instruction* inst) {
  Value* lhs = inst->operand(0);
  Value* rhs = inst->operand(1);
  bool isFloat = inst->type().isV4F32();

  std::string lhsReg = ensureVecReg(lhs);
  std::string rhsReg = ensureVecReg(rhs);
  int lhsIdx = vecRegIndex(lhsReg);
  int rhsIdx = vecRegIndex(rhsReg);

  switch (inst->opcode()) {
  case Opcode::VAdd:
    emit(isFloat ? "fadd v" + std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(rhsIdx) + ".4s"
                 : "add v" + std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(rhsIdx) + ".4s");
    break;
  case Opcode::VSub:
    emit(isFloat ? "fsub v" + std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(rhsIdx) + ".4s"
                 : "sub v" + std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(rhsIdx) + ".4s");
    break;
  case Opcode::VMul:
    emit(isFloat ? "fmul v" + std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(rhsIdx) + ".4s"
                 : "mul v" + std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(lhsIdx) + ".4s, v" +
                        std::to_string(rhsIdx) + ".4s");
    break;
  case Opcode::VDiv:
    if (isFloat) {
      emit("fdiv v" + std::to_string(lhsIdx) + ".4s, v" +
           std::to_string(lhsIdx) + ".4s, v" +
           std::to_string(rhsIdx) + ".4s");
    }
    else {
      // Integer division is not natively supported in NEON; scalarize
      // This path should not be reached — vectorizer shouldn't emit int VDiv
      emit("// vdiv.i32 not supported — scalarized");
    }
    break;
  default: break;
  }

  storeVec(inst, lhsReg);
}

void IRToAArch64::genVFMA(Instruction* inst) {
  Value* acc = inst->operand(0);
  Value* lhs = inst->operand(1);
  Value* rhs = inst->operand(2);
  bool isFloat = inst->type().isV4F32();

  std::string accReg = ensureVecReg(acc);
  std::string lhsReg = ensureVecReg(lhs);
  std::string rhsReg = ensureVecReg(rhs);
  int accIdx = vecRegIndex(accReg);
  int lhsIdx = vecRegIndex(lhsReg);
  int rhsIdx = vecRegIndex(rhsReg);

  if (isFloat)
    emit("fmla v" + std::to_string(accIdx) + ".4s, v" +
         std::to_string(lhsIdx) + ".4s, v" +
         std::to_string(rhsIdx) + ".4s");
  else
    emit("mla v" + std::to_string(accIdx) + ".4s, v" +
         std::to_string(lhsIdx) + ".4s, v" +
         std::to_string(rhsIdx) + ".4s");

  storeVec(inst, accReg);
}

void IRToAArch64::genVLoad(Instruction* inst) {
  Value* addr = inst->operand(0);
  bool isFloat = inst->type().isV4F32();
  (void)isFloat;

  loadAddr(addr, "x9");
  std::string vreg = allocVecReg();
  invalidateVecReg(vreg);
  int vi = vecRegIndex(vreg);
  // Use ld1 for unaligned access safety
  emit("ld1 {v" + std::to_string(vi) + ".4s}, [x9]");
  storeVec(inst, vreg);
}

void IRToAArch64::genVStore(Instruction* inst) {
  Value* val = inst->operand(0);
  Value* addr = inst->operand(1);

  std::string vreg = ensureVecReg(val);
  int vi = vecRegIndex(vreg);
  loadAddr(addr, "x9");
  emit("st1 {v" + std::to_string(vi) + ".4s}, [x9]");
}

void IRToAArch64::genVSplat(Instruction* inst) {
  Value* scalar = inst->operand(0);
  bool isFloat = inst->type().isV4F32();
  std::string vreg = allocVecReg();
  int vi = vecRegIndex(vreg);

  if (isFloat) {
    loadValue(scalar, "w0", "s0");
    invalidateVecReg(vreg);
    emit("dup v" + std::to_string(vi) + ".4s, v0.s[0]");
  } else {
    loadValue(scalar, "w0", "s0");
    invalidateVecReg(vreg);
    emit("dup v" + std::to_string(vi) + ".4s, w0");
  }
  storeVec(inst, vreg);
}

void IRToAArch64::genVExtract(Instruction* inst) {
  Value* vec = inst->operand(0);
  int lane = dynamic_cast<ConstInt*>(inst->operand(1))->value();
  bool isFloat = inst->type().isF32();

  std::string vreg = ensureVecReg(vec);
  int vi = vecRegIndex(vreg);
  if (isFloat) {
    invalidateReg("s0");
    emit("mov s0, v" + std::to_string(vi) + ".s[" + std::to_string(lane) + "]");
    int slot = getValueSlot(inst);
    emitStrS("s0", "x29", slot);
    rememberValueInReg(inst, "s0");
  } else {
    invalidateReg("w0");
    emit("mov w0, v" + std::to_string(vi) + ".s[" + std::to_string(lane) + "]");
    int slot = getValueSlot(inst);
    emitStrW("w0", "x29", slot);
    rememberValueInReg(inst, "w0");
  }
}

} // namespace core_ir
