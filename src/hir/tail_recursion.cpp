#include "tail_recursion.h"
#include "../analysis/cfg_utils.h"
#include "../frontend/ast.h"

namespace hir {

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

bool isScalarParam(const FuncParam* param) {
  return param && !param->type.isArray() &&
         (param->type.base == BaseType::Int || param->type.base == BaseType::Float);
}

bool exprHasSelfCall(Expr* expr, const std::string& funcName) {
  if (!expr)
    return false;
  if (auto* call = dynamic_cast<CallExpr*>(expr)) {
    if (call->name == funcName)
      return true;
    for (auto& arg : call->args) {
      if (exprHasSelfCall(arg.get(), funcName))
        return true;
    }
    return false;
  }
  if (auto* lval = dynamic_cast<LValExpr*>(expr)) {
    for (auto& idx : lval->indices) {
      if (exprHasSelfCall(idx.get(), funcName))
        return true;
    }
    return false;
  }
  if (auto* bin = dynamic_cast<BinaryExpr*>(expr))
    return exprHasSelfCall(bin->lhs.get(), funcName) ||
           exprHasSelfCall(bin->rhs.get(), funcName);
  if (auto* unary = dynamic_cast<UnaryExpr*>(expr))
    return exprHasSelfCall(unary->operand.get(), funcName);
  if (auto* cast = dynamic_cast<CastExpr*>(expr))
    return exprHasSelfCall(cast->operand.get(), funcName);
  return false;
}

bool stmtContainsLoop(Stmt* stmt) {
  if (!stmt)
    return false;
  if (dynamic_cast<WhileStmt*>(stmt))
    return true;
  if (auto* block = dynamic_cast<BlockStmt*>(stmt)) {
    for (auto& item : block->items) {
      if (item.kind == BlockStmt::Item::Kind::Stmt &&
          stmtContainsLoop(item.stmt.get()))
        return true;
    }
    return false;
  }
  if (auto* ifStmt = dynamic_cast<IfStmt*>(stmt))
    return stmtContainsLoop(ifStmt->thenBranch.get()) ||
           stmtContainsLoop(ifStmt->elseBranch.get());
  return false;
}

struct TailScan {
  bool hasTailCall = false;
  bool hasBadSelfCall = false;
};

void scanStmt(Stmt* stmt, const std::string& funcName, TailScan& scan) {
  if (!stmt || scan.hasBadSelfCall)
    return;

  if (auto* block = dynamic_cast<BlockStmt*>(stmt)) {
    for (auto& item : block->items) {
      if (item.kind == BlockStmt::Item::Kind::Stmt)
        scanStmt(item.stmt.get(), funcName, scan);
      else if (item.decl) {
        for (const auto& def : item.decl->defs) {
          if (!def || !def->initVal)
            continue;
          auto* init = dynamic_cast<ScalarInit*>(def->initVal.get());
          if (init && exprHasSelfCall(init->expr.get(), funcName)) {
            scan.hasBadSelfCall = true;
            return;
          }
        }
      }
    }
    return;
  }

  if (auto* ifStmt = dynamic_cast<IfStmt*>(stmt)) {
    if (exprHasSelfCall(ifStmt->cond.get(), funcName)) {
      scan.hasBadSelfCall = true;
      return;
    }
    scanStmt(ifStmt->thenBranch.get(), funcName, scan);
    scanStmt(ifStmt->elseBranch.get(), funcName, scan);
    return;
  }

  if (auto* ret = dynamic_cast<ReturnStmt*>(stmt)) {
    if (!ret->val)
      return;
    if (auto* call = dynamic_cast<CallExpr*>(ret->val.get())) {
      if (call->name == funcName) {
        scan.hasTailCall = true;
        for (auto& arg : call->args) {
          if (exprHasSelfCall(arg.get(), funcName)) {
            scan.hasBadSelfCall = true;
            return;
          }
        }
        return;
      }
    }
    if (exprHasSelfCall(ret->val.get(), funcName))
      scan.hasBadSelfCall = true;
    return;
  }

  if (auto* assign = dynamic_cast<AssignStmt*>(stmt)) {
    if (exprHasSelfCall(assign->lval.get(), funcName) ||
        exprHasSelfCall(assign->rhs.get(), funcName))
      scan.hasBadSelfCall = true;
    return;
  }

  if (auto* exprStmt = dynamic_cast<ExprStmt*>(stmt)) {
    if (exprHasSelfCall(exprStmt->expr.get(), funcName))
      scan.hasBadSelfCall = true;
    return;
  }
}

std::unique_ptr<BlockStmt> makeTailLoopBlock(FuncDef* func, CallExpr* call,
                                             int& tempCounter) {
  auto block = std::make_unique<BlockStmt>();
  block->line = call->line;

  std::vector<std::string> tempNames;
  tempNames.reserve(call->args.size());

  for (size_t i = 0; i < call->args.size(); ++i) {
    const auto& param = func->params[i];
    std::string tempName = "__tailrec_" + func->name + "_" +
                           std::to_string(tempCounter++) + "_" +
                           std::to_string(i);
    tempNames.push_back(tempName);

    auto decl = std::make_unique<DeclStmt>();
    decl->isConst = false;
    decl->baseType = param->type.base;

    auto def = std::make_unique<VarDef>();
    def->name = tempName;
    def->isConst = false;
    def->type.base = param->type.base;
    auto init = std::make_unique<ScalarInit>();
    init->expr = std::move(call->args[i]);
    def->initVal = std::move(init);
    decl->defs.push_back(std::move(def));

    BlockStmt::Item item;
    item.kind = BlockStmt::Item::Kind::Decl;
    item.decl = std::move(decl);
    block->items.push_back(std::move(item));
  }

  for (size_t i = 0; i < func->params.size(); ++i) {
    auto assign = std::make_unique<AssignStmt>();
    assign->line = call->line;
    assign->lval = makeVarExpr(func->params[i]->name, call->line);
    assign->rhs = makeVarExpr(tempNames[i], call->line);

    BlockStmt::Item item;
    item.kind = BlockStmt::Item::Kind::Stmt;
    item.stmt = std::move(assign);
    block->items.push_back(std::move(item));
  }

  auto cont = std::make_unique<ContinueStmt>();
  cont->line = call->line;
  BlockStmt::Item contItem;
  contItem.kind = BlockStmt::Item::Kind::Stmt;
  contItem.stmt = std::move(cont);
  block->items.push_back(std::move(contItem));
  return block;
}

bool rewriteTailReturns(StmtPtr& stmt, FuncDef* func, int& tempCounter) {
  if (!stmt)
    return false;

  if (auto* ret = dynamic_cast<ReturnStmt*>(stmt.get())) {
    auto* call = ret->val ? dynamic_cast<CallExpr*>(ret->val.get()) : nullptr;
    if (!call || call->name != func->name ||
        call->args.size() != func->params.size())
      return false;
    stmt = makeTailLoopBlock(func, call, tempCounter);
    return true;
  }

  if (auto* block = dynamic_cast<BlockStmt*>(stmt.get())) {
    bool changed = false;
    for (auto& item : block->items) {
      if (item.kind == BlockStmt::Item::Kind::Stmt)
        changed |= rewriteTailReturns(item.stmt, func, tempCounter);
    }
    return changed;
  }

  if (auto* ifStmt = dynamic_cast<IfStmt*>(stmt.get())) {
    bool changed = false;
    changed |= rewriteTailReturns(ifStmt->thenBranch, func, tempCounter);
    changed |= rewriteTailReturns(ifStmt->elseBranch, func, tempCounter);
    return changed;
  }

  return false;
}

core_ir::BasicBlock* findTailCallBlock(core_ir::Function* func) {
  for (auto& bb : func->blocks()) {
    auto& insts = bb->instructions();
    int n = static_cast<int>(insts.size());
    if (n < 2) continue;
    core_ir::Instruction* last = insts[n - 1].get();
    core_ir::Instruction* prev = insts[n - 2].get();
    if (last->opcode() != core_ir::Opcode::Ret) continue;
    if (prev->opcode() != core_ir::Opcode::Call) continue;
    if (prev->name() != func->name()) continue;
    if (last->numOperands() == 1 && last->operand(0) != prev) continue;
    if (last->numOperands() == 0 && !prev->type().isVoid()) continue;
    return bb.get();
  }
  return nullptr;
}

bool isTrivialRecursion(core_ir::Function* func, core_ir::BasicBlock* tailBlock) {
  auto& insts = tailBlock->instructions();
  for (auto& instPtr : insts)
    if (instPtr->opcode() == core_ir::Opcode::CondBr)
      return true;
  (void)func;
  return false;
}

} // namespace

bool eliminateTailRecursion(core_ir::Module& mod) {
  bool changed = false;

  for (auto& funcPtr : mod.functions()) {
    core_ir::Function* func = funcPtr.get();
    if (func->name() == "main") continue;
    if (analysis::instructionCount(func) > 2000) continue;

    core_ir::BasicBlock* tailBlock = findTailCallBlock(func);
    if (!tailBlock) continue;
    if (!isTrivialRecursion(func, tailBlock)) continue;

    auto& insts = tailBlock->instructions();
    int n = static_cast<int>(insts.size());
    core_ir::Instruction* call = insts[n - 2].get();
    core_ir::Instruction* ret = insts[n - 1].get();

    int nArgs = call->numOperands();
    const auto& args = func->args();

    std::vector<core_ir::Instruction*> paramStores;
    for (int i = 0; i < nArgs && i < static_cast<int>(args.size()); ++i) {
      if (!args[i].val) continue;
      core_ir::Value* newVal = call->operand(i);
      auto* argSlot = dynamic_cast<core_ir::Instruction*>(args[i].val);
      if (!argSlot) continue;

      auto* store = new core_ir::Instruction(core_ir::Opcode::Store,
                                             core_ir::Type::voidTy());
      store->addOperand(newVal);
      store->addOperand(argSlot);
      paramStores.push_back(store);
    }

    for (auto* st : paramStores)
      tailBlock->insertBefore(call, st);

    auto* br = new core_ir::Instruction(core_ir::Opcode::Br,
                                        core_ir::Type::voidTy());
    br->addOperand(func->entryBlock());
    tailBlock->pushBack(br);

    tailBlock->remove(ret);
    tailBlock->remove(call);

    func->recomputeCFG();
    changed = true;
  }

  return changed;
}

bool eliminateTailRecursion(CompUnit& cu) {
  bool changed = false;

  for (auto& item : cu.items) {
    if (item.kind != CompUnit::Item::Kind::FuncDef || !item.func ||
        !item.func->body || item.func->name == "main")
      continue;
    if (item.func->params.empty())
      continue;

    bool allScalar = true;
    for (const auto& param : item.func->params) {
      if (!isScalarParam(param.get())) {
        allScalar = false;
        break;
      }
    }
    if (!allScalar)
      continue;

    if (stmtContainsLoop(item.func->body.get()))
      continue;

    TailScan scan;
    scanStmt(item.func->body.get(), item.func->name, scan);
    if (!scan.hasTailCall || scan.hasBadSelfCall)
      continue;

    int tempCounter = 0;
    auto oldBody = std::move(item.func->body);
    StmtPtr bodyStmt = std::move(oldBody);
    if (!rewriteTailReturns(bodyStmt, item.func.get(), tempCounter)) {
      item.func->body.reset(dynamic_cast<BlockStmt*>(bodyStmt.release()));
      continue;
    }

    auto* newBodyBlock = dynamic_cast<BlockStmt*>(bodyStmt.release());
    if (!newBodyBlock) {
      item.func->body = std::move(oldBody);
      continue;
    }

    auto loop = std::make_unique<WhileStmt>();
    loop->line = item.func->line;
    loop->cond = makeIntLit(1, item.func->line);
    loop->body.reset(newBodyBlock);

    auto wrapper = std::make_unique<BlockStmt>();
    wrapper->line = item.func->line;
    BlockStmt::Item loopItem;
    loopItem.kind = BlockStmt::Item::Kind::Stmt;
    loopItem.stmt = std::move(loop);
    wrapper->items.push_back(std::move(loopItem));
    item.func->body = std::move(wrapper);
    changed = true;
  }

  return changed;
}

} // namespace hir
