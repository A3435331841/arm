#include "repeated_reduction.h"

namespace rewrite {

namespace {

struct SimpleValueRef {
  bool isValid = false;
  bool isConst = false;
  std::string varName;
  int32_t constValue = 0;
  int line = 0;
};

std::unique_ptr<LValExpr> makeScalarVar(const std::string& name, int line) {
  auto expr = std::make_unique<LValExpr>();
  expr->name = name;
  expr->line = line;
  return expr;
}

std::unique_ptr<IntLitExpr> makeIntLit(int32_t value, int line) {
  auto expr = std::make_unique<IntLitExpr>();
  expr->val = value;
  expr->line = line;
  return expr;
}

std::unique_ptr<BinaryExpr> makeBinary(const std::string& op, ExprPtr lhs, ExprPtr rhs, int line) {
  auto expr = std::make_unique<BinaryExpr>();
  expr->op = op;
  expr->lhs = std::move(lhs);
  expr->rhs = std::move(rhs);
  expr->line = line;
  return expr;
}

std::unique_ptr<AssignStmt> makeAssign(const std::string& name, ExprPtr rhs, int line) {
  auto stmt = std::make_unique<AssignStmt>();
  stmt->lval = makeScalarVar(name, line);
  stmt->rhs = std::move(rhs);
  stmt->line = line;
  return stmt;
}

ExprPtr cloneSimpleExpr(const SimpleValueRef& ref) {
  if (!ref.isValid) return nullptr;
  if (ref.isConst) return makeIntLit(ref.constValue, ref.line);
  return makeScalarVar(ref.varName, ref.line);
}

bool isScalarVarExpr(Expr* expr, const std::string* expectedName = nullptr) {
  auto* lval = dynamic_cast<LValExpr*>(expr);
  if (!lval || !lval->indices.empty()) return false;
  if (expectedName && lval->name != *expectedName) return false;
  return true;
}

bool isZeroExpr(Expr* expr) {
  auto* lit = dynamic_cast<IntLitExpr*>(expr);
  return lit && lit->val == 0;
}

bool exprUsesVar(Expr* expr, const std::string& name) {
  if (!expr) return false;
  if (auto* lval = dynamic_cast<LValExpr*>(expr)) {
    if (lval->name == name) return true;
    for (auto& idx : lval->indices) {
      if (exprUsesVar(idx.get(), name)) return true;
    }
    return false;
  }
  if (auto* bin = dynamic_cast<BinaryExpr*>(expr))
    return exprUsesVar(bin->lhs.get(), name) || exprUsesVar(bin->rhs.get(), name);
  if (auto* unary = dynamic_cast<UnaryExpr*>(expr))
    return exprUsesVar(unary->operand.get(), name);
  if (auto* cast = dynamic_cast<CastExpr*>(expr))
    return exprUsesVar(cast->operand.get(), name);
  if (auto* call = dynamic_cast<CallExpr*>(expr)) {
    for (auto& arg : call->args) {
      if (exprUsesVar(arg.get(), name)) return true;
    }
  }
  return false;
}

bool exprHasCall(Expr* expr) {
  if (!expr) return false;
  if (dynamic_cast<CallExpr*>(expr)) return true;
  if (auto* lval = dynamic_cast<LValExpr*>(expr)) {
    for (auto& idx : lval->indices) {
      if (exprHasCall(idx.get())) return true;
    }
    return false;
  }
  if (auto* bin = dynamic_cast<BinaryExpr*>(expr))
    return exprHasCall(bin->lhs.get()) || exprHasCall(bin->rhs.get());
  if (auto* unary = dynamic_cast<UnaryExpr*>(expr))
    return exprHasCall(unary->operand.get());
  if (auto* cast = dynamic_cast<CastExpr*>(expr))
    return exprHasCall(cast->operand.get());
  return false;
}

bool extractSimpleValue(Expr* expr, SimpleValueRef& out) {
  if (auto* lval = dynamic_cast<LValExpr*>(expr)) {
    if (!lval->indices.empty()) return false;
    out.isValid = true;
    out.isConst = false;
    out.varName = lval->name;
    out.line = lval->line;
    return true;
  }
  if (auto* lit = dynamic_cast<IntLitExpr*>(expr)) {
    out.isValid = true;
    out.isConst = true;
    out.constValue = lit->val;
    out.line = lit->line;
    return true;
  }
  return false;
}

bool matchesScalarZeroInitItem(const BlockStmt::Item& item, std::string& varName) {
  if (item.kind == BlockStmt::Item::Kind::Decl) {
    if (!item.decl || item.decl->defs.size() != 1) return false;
    const auto& def = item.decl->defs.front();
    if (def->type.isArray() || !def->initVal) return false;
    auto* init = dynamic_cast<ScalarInit*>(def->initVal.get());
    if (!init || !isZeroExpr(init->expr.get())) return false;
    varName = def->name;
    return true;
  }
  if (item.kind == BlockStmt::Item::Kind::Stmt) {
    auto* assign = dynamic_cast<AssignStmt*>(item.stmt.get());
    if (!assign) return false;
    auto* lval = dynamic_cast<LValExpr*>(assign->lval.get());
    if (!lval || !lval->indices.empty() || !isZeroExpr(assign->rhs.get())) return false;
    varName = lval->name;
    return true;
  }
  return false;
}

bool findZeroInitBefore(const std::vector<BlockStmt::Item>& items, size_t limit, const std::string& name) {
  for (size_t i = limit; i > 0; --i) {
    const auto& item = items[i - 1];
    if (item.kind == BlockStmt::Item::Kind::Decl) {
      if (!item.decl) continue;
      for (const auto& def : item.decl->defs) {
        if (def->name != name) continue;
        if (def->type.isArray() || !def->initVal) return false;
        auto* init = dynamic_cast<ScalarInit*>(def->initVal.get());
        return init && isZeroExpr(init->expr.get());
      }
      continue;
    }
    auto* assign = dynamic_cast<AssignStmt*>(item.stmt.get());
    if (!assign) continue;
    auto* lval = dynamic_cast<LValExpr*>(assign->lval.get());
    if (!lval || !lval->indices.empty() || lval->name != name) continue;
    return isZeroExpr(assign->rhs.get());
  }
  return false;
}

bool matchesIncrementStmt(Stmt* stmt, const std::string& varName) {
  auto* assign = dynamic_cast<AssignStmt*>(stmt);
  if (!assign || !isScalarVarExpr(assign->lval.get(), &varName)) return false;
  auto* bin = dynamic_cast<BinaryExpr*>(assign->rhs.get());
  if (!bin || bin->op != "+") return false;
  bool lhsVar = isScalarVarExpr(bin->lhs.get(), &varName);
  bool rhsVar = isScalarVarExpr(bin->rhs.get(), &varName);
  bool lhsOne = dynamic_cast<IntLitExpr*>(bin->lhs.get()) &&
                dynamic_cast<IntLitExpr*>(bin->lhs.get())->val == 1;
  bool rhsOne = dynamic_cast<IntLitExpr*>(bin->rhs.get()) &&
                dynamic_cast<IntLitExpr*>(bin->rhs.get())->val == 1;
  return (lhsVar && rhsOne) || (rhsVar && lhsOne);
}

bool extractLessThanCond(Expr* expr, const std::string& ivName, SimpleValueRef& limit) {
  auto* bin = dynamic_cast<BinaryExpr*>(expr);
  if (!bin || bin->op != "<" || !isScalarVarExpr(bin->lhs.get(), &ivName))
    return false;
  return extractSimpleValue(bin->rhs.get(), limit);
}

bool matchReductionUpdate(Stmt* stmt, const std::string& repeatVar, std::string& accVar) {
  auto* assign = dynamic_cast<AssignStmt*>(stmt);
  if (!assign) return false;
  auto* accLVal = dynamic_cast<LValExpr*>(assign->lval.get());
  if (!accLVal || !accLVal->indices.empty()) return false;
  auto* add = dynamic_cast<BinaryExpr*>(assign->rhs.get());
  if (!add || add->op != "+") return false;

  Expr* other = nullptr;
  if (isScalarVarExpr(add->lhs.get(), &accLVal->name)) other = add->rhs.get();
  else if (isScalarVarExpr(add->rhs.get(), &accLVal->name)) other = add->lhs.get();
  else return false;

  if (exprUsesVar(other, repeatVar) || exprUsesVar(other, accLVal->name) || exprHasCall(other))
    return false;

  accVar = accLVal->name;
  return true;
}

bool match2DReductionOnce(BlockStmt* block, const std::string& repeatVar, std::string& accVar) {
  if (!block || block->items.size() < 2) return false;

  std::string rowVar;
  if (!matchesScalarZeroInitItem(block->items[0], rowVar)) return false;

  auto* rowWhile = dynamic_cast<WhileStmt*>(block->items[1].stmt.get());
  if (!rowWhile) return false;

  SimpleValueRef rowLimit;
  if (!extractLessThanCond(rowWhile->cond.get(), rowVar, rowLimit)) return false;
  if (!rowLimit.isValid || (!rowLimit.isConst && rowLimit.varName == repeatVar)) return false;

  auto* rowBody = dynamic_cast<BlockStmt*>(rowWhile->body.get());
  if (!rowBody || rowBody->items.size() != 3) return false;

  std::string colVar;
  if (!matchesScalarZeroInitItem(rowBody->items[0], colVar)) return false;

  auto* colWhile = dynamic_cast<WhileStmt*>(rowBody->items[1].stmt.get());
  if (!colWhile) return false;

  SimpleValueRef colLimit;
  if (!extractLessThanCond(colWhile->cond.get(), colVar, colLimit)) return false;
  if (!colLimit.isValid || (!colLimit.isConst && colLimit.varName == repeatVar)) return false;

  if (!matchesIncrementStmt(rowBody->items[2].stmt.get(), rowVar)) return false;

  auto* colBody = dynamic_cast<BlockStmt*>(colWhile->body.get());
  if (!colBody || colBody->items.size() != 2) return false;
  if (!matchesIncrementStmt(colBody->items[1].stmt.get(), colVar)) return false;

  return matchReductionUpdate(colBody->items[0].stmt.get(), repeatVar, accVar);
}

bool rewriteRepeatedReduction(BlockStmt& parent, size_t index) {
  if (index >= parent.items.size()) return false;
  auto* outerWhile = dynamic_cast<WhileStmt*>(parent.items[index].stmt.get());
  if (!outerWhile) return false;

  auto* cond = dynamic_cast<BinaryExpr*>(outerWhile->cond.get());
  if (!cond || cond->op != "<") return false;

  auto* repeatLVal = dynamic_cast<LValExpr*>(cond->lhs.get());
  if (!repeatLVal || !repeatLVal->indices.empty()) return false;

  SimpleValueRef trip;
  if (!extractSimpleValue(cond->rhs.get(), trip)) return false;
  if (!trip.isValid) return false;

  auto* outerBody = dynamic_cast<BlockStmt*>(outerWhile->body.get());
  if (!outerBody || outerBody->items.size() != 3) return false;
  if (!matchesIncrementStmt(outerBody->items[2].stmt.get(), repeatLVal->name)) return false;

  std::string accVar;
  if (!match2DReductionOnce(outerBody, repeatLVal->name, accVar)) return false;

  if (!findZeroInitBefore(parent.items, index, repeatLVal->name)) return false;
  if (!findZeroInitBefore(parent.items, index, accVar)) return false;

  auto thenBlock = std::make_unique<BlockStmt>();
  thenBlock->line = outerBody->line;
  thenBlock->items.push_back(std::move(outerBody->items[0]));
  thenBlock->items.push_back(std::move(outerBody->items[1]));

  auto mulAssign = makeAssign(
      accVar,
      makeBinary("*",
                 makeScalarVar(accVar, outerWhile->line),
                 cloneSimpleExpr(trip),
                 outerWhile->line),
      outerWhile->line);
  BlockStmt::Item mulItem;
  mulItem.kind = BlockStmt::Item::Kind::Stmt;
  mulItem.stmt = std::move(mulAssign);
  thenBlock->items.push_back(std::move(mulItem));

  auto repeatAssign = makeAssign(repeatLVal->name, cloneSimpleExpr(trip), outerWhile->line);
  BlockStmt::Item repeatItem;
  repeatItem.kind = BlockStmt::Item::Kind::Stmt;
  repeatItem.stmt = std::move(repeatAssign);
  thenBlock->items.push_back(std::move(repeatItem));

  auto ifStmt = std::make_unique<IfStmt>();
  ifStmt->line = outerWhile->line;
  ifStmt->cond = makeBinary(">", cloneSimpleExpr(trip), makeIntLit(0, outerWhile->line), outerWhile->line);
  ifStmt->thenBranch = std::move(thenBlock);

  parent.items[index].stmt = std::move(ifStmt);
  return true;
}

bool rewriteBlock(BlockStmt& block);

bool rewriteStmt(Stmt* stmt) {
  if (auto* block = dynamic_cast<BlockStmt*>(stmt))
    return rewriteBlock(*block);
  if (auto* ifStmt = dynamic_cast<IfStmt*>(stmt)) {
    bool changed = false;
    if (ifStmt->thenBranch) changed |= rewriteStmt(ifStmt->thenBranch.get());
    if (ifStmt->elseBranch) changed |= rewriteStmt(ifStmt->elseBranch.get());
    return changed;
  }
  if (auto* whileStmt = dynamic_cast<WhileStmt*>(stmt))
    return whileStmt->body ? rewriteStmt(whileStmt->body.get()) : false;
  return false;
}

bool rewriteBlock(BlockStmt& block) {
  bool changed = false;
  for (auto& item : block.items) {
    if (item.kind == BlockStmt::Item::Kind::Stmt && item.stmt)
      changed |= rewriteStmt(item.stmt.get());
  }
  for (size_t i = 0; i < block.items.size(); ++i) {
    if (block.items[i].kind != BlockStmt::Item::Kind::Stmt || !block.items[i].stmt)
      continue;
    if (rewriteRepeatedReduction(block, i))
      changed = true;
  }
  return changed;
}

} // namespace

bool applyRepeatedReductionHoisting(CompUnit& cu) {
  bool changed = false;
  for (auto& item : cu.items) {
    if (item.kind != CompUnit::Item::Kind::FuncDef || !item.func || !item.func->body)
      continue;
    changed |= rewriteBlock(*item.func->body);
  }
  return changed;
}

} // namespace rewrite
