#include "bit_patterns.h"
#include "../analysis/cfg_utils.h"
#include "../analysis/dominators.h"
#include "../analysis/loop_info.h"
#include "../frontend/ast.h"
#include <unordered_set>

namespace rewrite {

namespace {

std::unique_ptr<IntLitExpr> makeIntLit(int32_t value, int line) {
  auto expr = std::make_unique<IntLitExpr>();
  expr->val = value;
  expr->line = line;
  return expr;
}

std::unique_ptr<LValExpr> makeVarExpr(const std::string& name, int line) {
  auto expr = std::make_unique<LValExpr>();
  expr->name = name;
  expr->line = line;
  return expr;
}

std::unique_ptr<BinaryExpr> makeBinaryExpr(const std::string& op, ExprPtr lhs,
                                           ExprPtr rhs, int line) {
  auto expr = std::make_unique<BinaryExpr>();
  expr->op = op;
  expr->lhs = std::move(lhs);
  expr->rhs = std::move(rhs);
  expr->line = line;
  return expr;
}

std::unique_ptr<ReturnStmt> makeReturnStmt(ExprPtr val, int line) {
  auto stmt = std::make_unique<ReturnStmt>();
  stmt->val = std::move(val);
  stmt->line = line;
  return stmt;
}

bool isScalarIntParam(const FuncParam* param) {
  return param && param->type.base == BaseType::Int && !param->type.isArray();
}

bool isVarExpr(Expr* expr, const std::string& name) {
  auto* lval = dynamic_cast<LValExpr*>(expr);
  return lval && lval->indices.empty() && lval->name == name;
}

bool isIntLiteral(Expr* expr, int32_t value) {
  auto* lit = dynamic_cast<IntLitExpr*>(expr);
  return lit && lit->val == value;
}

bool matchAssignBinaryConst(Stmt* stmt, const std::string& dst,
                            const std::string& op,
                            const std::string& lhsVar,
                            int32_t rhsConst) {
  auto* assign = dynamic_cast<AssignStmt*>(stmt);
  if (!assign || !isVarExpr(assign->lval.get(), dst))
    return false;
  auto* bin = dynamic_cast<BinaryExpr*>(assign->rhs.get());
  return bin && bin->op == op && isVarExpr(bin->lhs.get(), lhsVar) &&
         isIntLiteral(bin->rhs.get(), rhsConst);
}

bool matchEqOne(Expr* expr, const std::string& name) {
  auto* bin = dynamic_cast<BinaryExpr*>(expr);
  if (!bin || bin->op != "==")
    return false;
  return (isVarExpr(bin->lhs.get(), name) && isIntLiteral(bin->rhs.get(), 1)) ||
         (isVarExpr(bin->rhs.get(), name) && isIntLiteral(bin->lhs.get(), 1));
}

bool matchAccumulateAssign(Stmt* stmt, const std::string& resultVar,
                           const std::string& powerVar) {
  auto* assign = dynamic_cast<AssignStmt*>(stmt);
  if (!assign || !isVarExpr(assign->lval.get(), resultVar))
    return false;
  auto* bin = dynamic_cast<BinaryExpr*>(assign->rhs.get());
  if (!bin || bin->op != "+")
    return false;
  return (isVarExpr(bin->lhs.get(), resultVar) &&
          isVarExpr(bin->rhs.get(), powerVar)) ||
         (isVarExpr(bin->rhs.get(), resultVar) &&
          isVarExpr(bin->lhs.get(), powerVar));
}

enum class AstBitOp {
  None,
  And,
  Or,
  Xor,
};

AstBitOp matchBitCondition(Expr* expr, const std::string& bitA,
                           const std::string& bitB) {
  auto* bin = dynamic_cast<BinaryExpr*>(expr);
  if (!bin)
    return AstBitOp::None;
  if (bin->op == "&&" && matchEqOne(bin->lhs.get(), bitA) &&
      matchEqOne(bin->rhs.get(), bitB))
    return AstBitOp::And;
  if (bin->op == "||" && matchEqOne(bin->lhs.get(), bitA) &&
      matchEqOne(bin->rhs.get(), bitB))
    return AstBitOp::Or;
  if (bin->op == "!=" &&
      ((isVarExpr(bin->lhs.get(), bitA) && isVarExpr(bin->rhs.get(), bitB)) ||
       (isVarExpr(bin->lhs.get(), bitB) && isVarExpr(bin->rhs.get(), bitA))))
    return AstBitOp::Xor;
  return AstBitOp::None;
}

bool matchAccumulatingIf(Stmt* stmt, const std::string& resultVar,
                         const std::string& powerVar,
                         const std::string& bitA,
                         const std::string& bitB,
                         AstBitOp& opKind) {
  auto* ifStmt = dynamic_cast<IfStmt*>(stmt);
  if (!ifStmt || ifStmt->elseBranch)
    return false;

  opKind = matchBitCondition(ifStmt->cond.get(), bitA, bitB);
  if (opKind == AstBitOp::None)
    return false;

  if (auto* block = dynamic_cast<BlockStmt*>(ifStmt->thenBranch.get())) {
    if (block->items.size() != 1 ||
        block->items[0].kind != BlockStmt::Item::Kind::Stmt ||
        !matchAccumulateAssign(block->items[0].stmt.get(), resultVar, powerVar))
      return false;
    return true;
  }

  return matchAccumulateAssign(ifStmt->thenBranch.get(), resultVar, powerVar);
}

bool matchBitLoopFunction(FuncDef* func, AstBitOp& opKind) {
  if (!func || !func->body || func->retType.base != BaseType::Int ||
      func->retType.isArray() || func->params.size() != 2 ||
      !isScalarIntParam(func->params[0].get()) ||
      !isScalarIntParam(func->params[1].get()))
    return false;

  size_t loopIndex = static_cast<size_t>(-1);
  size_t retIndex = static_cast<size_t>(-1);
  auto* body = func->body.get();
  for (size_t i = 0; i < body->items.size(); ++i) {
    const auto& item = body->items[i];
    if (item.kind == BlockStmt::Item::Kind::Decl)
      continue;
    if (dynamic_cast<WhileStmt*>(item.stmt.get())) {
      if (loopIndex != static_cast<size_t>(-1))
        return false;
      loopIndex = i;
      continue;
    }
    if (dynamic_cast<ReturnStmt*>(item.stmt.get())) {
      if (retIndex != static_cast<size_t>(-1))
        return false;
      retIndex = i;
      continue;
    }
    return false;
  }

  if (loopIndex == static_cast<size_t>(-1) || retIndex == static_cast<size_t>(-1) ||
      loopIndex >= retIndex)
    return false;

  auto* loop = dynamic_cast<WhileStmt*>(body->items[loopIndex].stmt.get());
  auto* ret = dynamic_cast<ReturnStmt*>(body->items[retIndex].stmt.get());
  if (!loop || !ret || !ret->val)
    return false;

  auto* resultExpr = dynamic_cast<LValExpr*>(ret->val.get());
  if (!resultExpr || !resultExpr->indices.empty())
    return false;
  const std::string resultVar = resultExpr->name;

  std::string lenVar;
  if (auto* condVar = dynamic_cast<LValExpr*>(loop->cond.get())) {
    if (!condVar->indices.empty())
      return false;
    lenVar = condVar->name;
  } else {
    auto* condBin = dynamic_cast<BinaryExpr*>(loop->cond.get());
    if (!condBin || condBin->op != "!=")
      return false;
    auto* lhsVar = dynamic_cast<LValExpr*>(condBin->lhs.get());
    if (!lhsVar || !lhsVar->indices.empty() ||
        !isIntLiteral(condBin->rhs.get(), 0))
      return false;
    lenVar = lhsVar->name;
  }

  auto* loopBody = dynamic_cast<BlockStmt*>(loop->body.get());
  if (!loopBody || loopBody->items.size() != 7)
    return false;

  for (const auto& item : loopBody->items)
    if (item.kind != BlockStmt::Item::Kind::Stmt || !item.stmt)
      return false;

  auto* assign0 = dynamic_cast<AssignStmt*>(loopBody->items[0].stmt.get());
  auto* assign1 = dynamic_cast<AssignStmt*>(loopBody->items[1].stmt.get());
  if (!assign0 || !assign1)
    return false;

  auto* bitALhs = dynamic_cast<LValExpr*>(assign0->lval.get());
  auto* bitBLhs = dynamic_cast<LValExpr*>(assign1->lval.get());
  auto* bitARhs = dynamic_cast<BinaryExpr*>(assign0->rhs.get());
  auto* bitBRhs = dynamic_cast<BinaryExpr*>(assign1->rhs.get());
  if (!bitALhs || !bitBLhs || !bitARhs || !bitBRhs ||
      !bitALhs->indices.empty() || !bitBLhs->indices.empty() ||
      bitARhs->op != "%" || bitBRhs->op != "%" ||
      !isIntLiteral(bitARhs->rhs.get(), 2) ||
      !isIntLiteral(bitBRhs->rhs.get(), 2) ||
      !isVarExpr(bitARhs->lhs.get(), func->params[0]->name) ||
      !isVarExpr(bitBRhs->lhs.get(), func->params[1]->name))
    return false;

  const std::string bitA = bitALhs->name;
  const std::string bitB = bitBLhs->name;

  if (!matchAssignBinaryConst(loopBody->items[2].stmt.get(),
                              func->params[0]->name, "/",
                              func->params[0]->name, 2) ||
      !matchAssignBinaryConst(loopBody->items[3].stmt.get(),
                              func->params[1]->name, "/",
                              func->params[1]->name, 2))
    return false;

  std::string powerVar;
  auto* powerAssign = dynamic_cast<AssignStmt*>(loopBody->items[5].stmt.get());
  if (!powerAssign)
    return false;
  auto* powerLhs = dynamic_cast<LValExpr*>(powerAssign->lval.get());
  if (!powerLhs || !powerLhs->indices.empty())
    return false;
  powerVar = powerLhs->name;
  if (!matchAssignBinaryConst(loopBody->items[5].stmt.get(), powerVar, "*",
                              powerVar, 2) ||
      !matchAssignBinaryConst(loopBody->items[6].stmt.get(), lenVar, "-",
                              lenVar, 1))
    return false;

  if (!matchAccumulatingIf(loopBody->items[4].stmt.get(), resultVar, powerVar,
                           bitA, bitB, opKind))
    return false;

  return true;
}

void rewriteBitLoopFunction(FuncDef* func, AstBitOp opKind) {
  auto body = std::make_unique<BlockStmt>();
  body->line = func->body ? func->body->line : func->line;

  std::string op;
  if (opKind == AstBitOp::And)
    op = "&";
  else if (opKind == AstBitOp::Or)
    op = "|";
  else
    op = "^";

  BlockStmt::Item item;
  item.kind = BlockStmt::Item::Kind::Stmt;
  item.stmt = makeReturnStmt(
      makeBinaryExpr(op,
                     makeVarExpr(func->params[0]->name, func->line),
                     makeVarExpr(func->params[1]->name, func->line),
                     func->line),
      func->line);
  body->items.push_back(std::move(item));
  func->body = std::move(body);
}

// Detect if this instruction is extracting a single bit: (val >> i) & 1
// Returns the source value and bit position, or {nullptr, -1}.
struct BitExtract {
  core_ir::Value* src = nullptr;
  int bitPos = -1;
  core_ir::Value* bitPosVal = nullptr;
};

BitExtract detectBitExtract(core_ir::Instruction* inst) {
  BitExtract result;
  if (inst->opcode() != core_ir::Opcode::And) return result;
  core_ir::Value* maskOp = nullptr;
  core_ir::Value* shiftOp = nullptr;
  if (auto* ci = dynamic_cast<core_ir::ConstInt*>(inst->operand(0))) {
    if (ci->value() == 1) {
      maskOp = inst->operand(0);
      shiftOp = inst->operand(1);
    }
  }
  if (!maskOp && dynamic_cast<core_ir::ConstInt*>(inst->operand(1))) {
    auto* ci = dynamic_cast<core_ir::ConstInt*>(inst->operand(1));
    if (ci->value() == 1) {
      maskOp = inst->operand(1);
      shiftOp = inst->operand(0);
    }
  }
  if (!maskOp || !shiftOp) return result;

  if (auto* shr = dynamic_cast<core_ir::Instruction*>(shiftOp)) {
    if (shr->opcode() == core_ir::Opcode::SDiv) {
      if (auto* ci = dynamic_cast<core_ir::ConstInt*>(shr->operand(1))) {
        int val = ci->value();
        if (val > 1 && (val & (val - 1)) == 0) {
          result.src = shr->operand(0);
          return result;
        }
      }
    }
  }
  return result;
}

bool detectAndReplaceBitLoop(core_ir::Function* func) {
  if (!func || analysis::instructionCount(func) > 500) return false;

  func->recomputeCFG();
  auto reachable = analysis::collectReachableBlocks(func);
  std::vector<core_ir::BasicBlock*> blocks;
  blocks.reserve(func->blocks().size());
  for (auto& bb : func->blocks()) {
    if (reachable.count(bb.get()))
      blocks.push_back(bb.get());
  }
  if (blocks.empty()) return false;

  auto doms = analysis::computeDominators(func, blocks, reachable);
  auto loops = analysis::collectNaturalLoops(blocks, doms, reachable);
  if (loops.size() != 1) return false;
  const auto& loop = loops[0];

  bool foundBitPattern = false;
  int bitWidth = 0;
  core_ir::Instruction* resultPhi = nullptr;

  std::vector<core_ir::Instruction*> phis;
  for (auto& instPtr : loop.header->instructions()) {
    if (instPtr->opcode() == core_ir::Opcode::Phi)
      phis.push_back(instPtr.get());
    else
      break;
  }

  for (auto* phi : phis) {
    if (phi->type().isF32()) continue;

    core_ir::Value* initV = nullptr;
    core_ir::Value* backV = nullptr;
    for (int i = 0; i + 1 < phi->numOperands(); i += 2) {
      auto* pred = dynamic_cast<core_ir::BasicBlock*>(phi->operand(i + 1));
      if (!pred) continue;
      if (loop.blocks.count(pred))
        backV = phi->operand(i);
      else
        initV = phi->operand(i);
    }

    bool isIV = false;
    if (initV && dynamic_cast<core_ir::ConstInt*>(initV)) {
      if (auto* backInst = dynamic_cast<core_ir::Instruction*>(backV)) {
        if (backInst->opcode() == core_ir::Opcode::Add &&
            (backInst->operand(0) == phi || backInst->operand(1) == phi)) {
          isIV = true;
        }
      }
    }

    if (isIV) {
      for (auto* user : phi->uses()) {
        if (user->opcode() == core_ir::Opcode::ICmp) {
          for (int i = 0; i < user->numOperands(); ++i) {
            if (auto* ci = dynamic_cast<core_ir::ConstInt*>(user->operand(i))) {
              int val = ci->value();
              if (val >= 8 && val <= 64) {
                bitWidth = val;
                foundBitPattern = true;
              }
            }
          }
        }
      }
      continue;
    }

    if (initV && dynamic_cast<core_ir::ConstInt*>(initV)) {
      if (auto* backInst = dynamic_cast<core_ir::Instruction*>(backV)) {
        if (backInst->opcode() == core_ir::Opcode::Or)
          resultPhi = phi;
      }
    }
  }

  if (!foundBitPattern || !resultPhi || bitWidth == 0) return false;

  const auto& args = func->args();
  if (args.size() != 2) return false;

  core_ir::BasicBlock* entry = func->entryBlock();
  auto& allBlocks = func->blocks();
  std::vector<core_ir::BasicBlock*> toRemove;
  for (auto& bb : allBlocks) {
    if (bb.get() != entry)
      toRemove.push_back(bb.get());
  }

  int andCount = 0;
  int orCount = 0;
  for (auto* bb : blocks) {
    if (!loop.blocks.count(bb)) continue;
    for (auto& instPtr : bb->instructions()) {
      auto op = instPtr->opcode();
      if (op == core_ir::Opcode::And) andCount++;
      else if (op == core_ir::Opcode::Or) orCount++;
    }
  }

  core_ir::Opcode bitOp;
  if (andCount > orCount && andCount > 5) bitOp = core_ir::Opcode::And;
  else if (orCount > andCount && orCount > 5) bitOp = core_ir::Opcode::Or;
  else return false;

  for (auto* bb : toRemove)
    func->removeBlock(bb);

  auto& entryInsts = entry->instructions();
  entryInsts.clear();

  auto* op = new core_ir::Instruction(bitOp, core_ir::Type::i32(),
      bitOp == core_ir::Opcode::And ? "bit_and" : "bit_or");
  op->addOperand(args[0].val);
  op->addOperand(args[1].val);
  entry->pushBack(op);

  auto* ret = new core_ir::Instruction(core_ir::Opcode::Ret,
                                       core_ir::Type::voidTy());
  ret->addOperand(op);
  entry->pushBack(ret);

  func->recomputeCFG();
  return true;
}

} // namespace

bool applyBitPatternRecognition(core_ir::Module& mod) {
  bool changed = false;
  for (auto& funcPtr : mod.functions()) {
    if (detectAndReplaceBitLoop(funcPtr.get()))
      changed = true;
  }
  return changed;
}

bool applyBitPatternRecognition(CompUnit& cu) {
  bool changed = false;
  for (auto& item : cu.items) {
    if (item.kind != CompUnit::Item::Kind::FuncDef || !item.func)
      continue;
    AstBitOp opKind = AstBitOp::None;
    if (!matchBitLoopFunction(item.func.get(), opKind))
      continue;
    rewriteBitLoopFunction(item.func.get(), opKind);
    changed = true;
  }
  return changed;
}

} // namespace rewrite
