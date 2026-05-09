#include "ast_to_ir.h"
#include <algorithm>
#include <cstring>
#include <functional>
#include <stdexcept>

namespace core_ir {

static std::string cmpCondFromOp(const std::string& op) {
  if (op == "==") return "eq";
  if (op == "!=") return "ne";
  if (op == "<") return "lt";
  if (op == "<=") return "le";
  if (op == ">") return "gt";
  if (op == ">=") return "ge";
  return op;
}

static float floatFromWord(int32_t word) {
  float val = 0.0f;
  std::memcpy(&val, &word, sizeof(val));
  return val;
}

ASTToIR::ASTToIR() {}

// ============================================================
// Entry point
// ============================================================
std::unique_ptr<Module> ASTToIR::lower(CompUnit* cu) {
  mod_ = std::make_unique<Module>();

  // Declare builtins
  mod_->declareBuiltin("getint", Type::i32(), {});
  mod_->declareBuiltin("getch", Type::i32(), {});
  mod_->declareBuiltin("getarray", Type::i32(), {Type::ptr()});
  mod_->declareBuiltin("putint", Type::voidTy(), {Type::i32()});
  mod_->declareBuiltin("putch", Type::voidTy(), {Type::i32()});
  mod_->declareBuiltin("putarray", Type::voidTy(), {Type::i32(), Type::ptr()});
  mod_->declareBuiltin("getfloat", Type::f32(), {});
  mod_->declareBuiltin("getfarray", Type::i32(), {Type::ptr()});
  mod_->declareBuiltin("putfloat", Type::voidTy(), {Type::f32()});
  mod_->declareBuiltin("putfarray", Type::voidTy(), {Type::i32(), Type::ptr()});

  // Collect function signatures
  for (auto& item : cu->items) {
    if (item.kind != CompUnit::Item::Kind::FuncDef) continue;
    funcRetTypes_[item.func->name] = item.func->retType;
    std::vector<std::pair<BaseType, bool>> params;
    for (auto& p : item.func->params)
      params.push_back({p->type.base, p->type.isArray()});
    funcParamTypes_[item.func->name] = std::move(params);
  }

  // Process global declarations first
  for (auto& item : cu->items)
    if (item.kind == CompUnit::Item::Kind::GlobalDecl)
      lowerGlobalDecl(item.decl.get());

  // Process functions
  for (auto& item : cu->items)
    if (item.kind == CompUnit::Item::Kind::FuncDef)
      lowerFunc(item.func.get());

  return std::move(mod_);
}

// ============================================================
// Type helpers
// ============================================================
Type ASTToIR::toIRType(BaseType bt, bool isArray) const {
  if (isArray) return Type::ptr();
  switch (bt) {
  case BaseType::Int:   return Type::i32();
  case BaseType::Float: return Type::f32();
  case BaseType::Void:  return Type::voidTy();
  }
  return Type::i32();
}

Value* ASTToIR::ensureType(Value* val, Type target) {
  if (val->type() == target) return val;
  if (val->type().isI32() && target.isF32())
    return builder_->createSIToFP(val);
  if (val->type().isF32() && target.isI32())
    return builder_->createFPToSI(val);
  return val;
}

Value* ASTToIR::normalizeCond(Value* val) {
  if (val->type().isI32())
    return builder_->createICmp("ne", val, builder_->ci(0), "tobool");
  if (val->type().isF32())
    return builder_->createFCmp("ne", val, builder_->cf(0.0f), "tobool");
  return val;
}

int ASTToIR::typeSize(Type ty) const {
  return ty.isPtr() ? 8 : 4;
}

int ASTToIR::totalElems(const std::vector<int>& dims) const {
  int n = 1;
  for (int d : dims)
    if (d > 0) n *= d;
  return n;
}

// ============================================================
// Scope management
// ============================================================
void ASTToIR::pushScope() { scopes_.push_back({}); }
void ASTToIR::popScope() { scopes_.pop_back(); }

ASTToIR::VarInfo* ASTToIR::lookupVar(const std::string& name) {
  for (int i = static_cast<int>(scopes_.size()) - 1; i >= 0; --i) {
    auto it = scopes_[i].find(name);
    if (it != scopes_[i].end()) return &it->second;
  }
  auto it = globals_.find(name);
  if (it != globals_.end()) return &it->second;
  return nullptr;
}

void ASTToIR::addVar(const std::string& name, VarInfo info) {
  if (scopes_.empty()) return;
  scopes_.back()[name] = std::move(info);
}

// ============================================================
// Global declarations
// ============================================================
void ASTToIR::flattenInit(InitVal* init, BaseType base, const std::vector<int>& dims,
                          std::vector<int32_t>& out, int& idx, int total, int depth) {
  if (!init || idx >= total) return;

  if (auto* sc = dynamic_cast<ScalarInit*>(init)) {
    int32_t word = 0;
    try {
      if (base == BaseType::Float) {
        float fv = evalConstFloat(sc->expr.get());
        std::memcpy(&word, &fv, sizeof(word));
      } else {
        word = evalConstInt(sc->expr.get());
      }
    } catch (...) {
      word = 0;
    }
    if (idx >= 0 && idx < total) out[idx] = word;
    ++idx;
    return;
  }

  auto* agg = dynamic_cast<AggregateInit*>(init);
  if (!agg) return;

  int subSize = 1;
  for (int d = depth + 1; d < static_cast<int>(dims.size()); ++d)
    if (dims[d] > 0) subSize *= dims[d];

  for (auto& item : agg->items) {
    if (idx >= total) break;
    if (auto* nested = dynamic_cast<AggregateInit*>(item.get())) {
      if (subSize > 1 && idx % subSize != 0)
        idx = (idx / subSize + 1) * subSize;
      int baseIdx = idx;
      flattenInit(nested, base, dims, out, idx, total, depth + 1);
      if (subSize > 1)
        idx = baseIdx / subSize * subSize + subSize;
    } else {
      flattenInit(item.get(), base, dims, out, idx, total, depth + 1);
    }
  }
}

void ASTToIR::lowerGlobalDecl(DeclStmt* decl) {
  for (auto& def : decl->defs) {
    int totalElems = def->type.isArray() ? def->type.totalElems() : 1;
    int bytes = totalElems * 4;
    bool emptyAggregateInit = false;
    if (auto* agg = dynamic_cast<AggregateInit*>(def->initVal.get()))
      emptyAggregateInit = agg->items.empty();
    bool hasInit = def->initVal != nullptr && !emptyAggregateInit;
    Type elemTy = toIRType(decl->baseType);
    std::vector<int> dims = def->type.dims;

    auto* gv = mod_->newGlobal(def->name, elemTy, dims, bytes, decl->isConst, hasInit);

    if (hasInit) {
      gv->initData.assign(totalElems, 0);
      int idx = 0;
      flattenInit(def->initVal.get(), decl->baseType, dims, gv->initData, idx, totalElems, 0);
    }

    VarInfo info;
    info.addr = gv;
    info.elemTy = elemTy;
    info.dims = dims;
    info.isArray = def->type.isArray();
    info.isArrayParam = false;
    info.isConst = decl->isConst;
    if (decl->isConst && hasInit) {
      info.constWords = gv->initData;
      if (!info.constWords.empty())
        info.constWord = info.constWords[0];
    }
    globals_[def->name] = info;
  }
}

// ============================================================
// Function lowering
// ============================================================
void ASTToIR::lowerFunc(FuncDef* func) {
  Type retTy = toIRType(func->retType.base);
  curFunc_ = mod_->newFunction(func->name, retTy);
  builder_ = new IRBuilder(*mod_, curFunc_);

  scopes_.clear();
  pushScope();

  // Create entry block (function name auto-prepended by newBlock)
  auto* entryBB = curFunc_->newBlock("entry");
  curFunc_->setEntryBlock(entryBB);
  builder_->setInsertPoint(entryBB);

  // Allocate parameter slots
  for (auto& p : func->params) {
    Type elemTy = toIRType(p->type.base);
    Type paramTy = p->type.isArray() ? Type::ptr() : elemTy;
    Value* arg = curFunc_->addArg(p->name, paramTy);
    auto* alloca = builder_->createAlloca(paramTy, typeSize(paramTy), false, {}, p->name + ".addr");
    builder_->createStore(arg, alloca);

    VarInfo info;
    info.addr = alloca;
    info.elemTy = elemTy;
    info.dims = p->type.dims;
    info.isArray = p->type.isArray();
    info.isArrayParam = p->type.isArray();
    addVar(p->name, info);
  }

  // Return block (function name auto-prepended)
  retBlock_ = curFunc_->newBlock("ret");
  retValSlot_ = nullptr;
  if (!retTy.isVoid()) {
    retValSlot_ = builder_->createAlloca(retTy, typeSize(retTy), false, {}, "retval");
    builder_->setInsertPoint(retBlock_);
    auto* rv = builder_->createLoad(retValSlot_, retTy, "retval.load");
    builder_->createRet(rv);
  } else {
    builder_->setInsertPoint(retBlock_);
    builder_->createRet();
  }

  // Lower body
  builder_->setInsertPoint(entryBB);
  breakTarget_ = nullptr;
  continueTarget_ = nullptr;

  lowerBlock(func->body.get());

  // If the last instruction in entryBB is not a terminator, add br to ret block
  // (The lowerBlock/lowerStmt functions handle control flow by branching appropriately)
  // Add explicit branch to ret block if needed
  auto* lastBB = builder_->insertPoint();
  if (lastBB && !lastBB->terminator()) {
    builder_->createBr(retBlock_);
  }

  // Clean up empty blocks
  // (keeping it simple for now)

  delete builder_;
  builder_ = nullptr;

  curFunc_->recomputeCFG();
}

// ============================================================
// Block lowering
// ============================================================
void ASTToIR::lowerBlock(BlockStmt* block) {
  pushScope();
  for (auto& item : block->items) {
    // Check if current block already has a terminator (unreachable code)
    if (builder_->insertPoint()->terminator()) break;

    if (item.kind == BlockStmt::Item::Kind::Decl)
      lowerDecl(item.decl.get());
    else
      lowerStmt(item.stmt.get());
  }
  popScope();
}

// ============================================================
// Declaration lowering
// ============================================================
void ASTToIR::lowerDecl(DeclStmt* decl) {
  for (auto& def : decl->defs) {
    Type elemTy = toIRType(decl->baseType);
    bool isArray = def->type.isArray();
    int bytes = isArray ? std::max(1, def->type.totalElems()) * typeSize(elemTy)
                        : typeSize(elemTy);
    auto* alloca = builder_->createAlloca(elemTy, bytes, isArray, def->type.dims,
                                          def->name + ".addr");

    VarInfo info;
    info.addr = alloca;
    info.elemTy = elemTy;
    info.dims = def->type.dims;
    info.isArray = isArray;
    info.isArrayParam = false;
    info.isConst = decl->isConst;

    if (decl->isConst && def->initVal) {
      if (auto* sc = dynamic_cast<ScalarInit*>(def->initVal.get())) {
        try {
          int32_t word = 0;
          if (elemTy.isF32()) {
            float fv = evalConstFloat(sc->expr.get());
            std::memcpy(&word, &fv, sizeof(word));
          } else {
            word = evalConstInt(sc->expr.get());
          }
          info.constWord = word;
          info.constWords = {word};
        } catch (...) {
        }
      } else if (auto* agg = dynamic_cast<AggregateInit*>(def->initVal.get())) {
        int total = def->type.isArray() ? def->type.totalElems() : 1;
        info.constWords.assign(total, 0);
        int idx = 0;
        flattenInit(agg, decl->baseType, def->type.dims, info.constWords, idx, total, 0);
        if (!info.constWords.empty())
          info.constWord = info.constWords[0];
      }
    }

    addVar(def->name, info);

    // Initialize
    if (def->initVal) {
      if (auto* sc = dynamic_cast<ScalarInit*>(def->initVal.get())) {
        Value* initVal = lowerExpr(sc->expr.get());
        initVal = ensureType(initVal, elemTy);
        builder_->createStore(initVal, alloca);
      } else if (dynamic_cast<AggregateInit*>(def->initVal.get())) {
        // Aggregate init: zero-fill then set individual elements
        builder_->createCall("memset", Type::voidTy(),
                             {alloca, builder_->ci(0), builder_->ci(bytes)});

        // Then set specific elements from init
        int elemIdx = 0;
        auto& dims = def->type.dims;
        std::function<void(AggregateInit*, int)> initRec;
        initRec = [&](AggregateInit* a, int depth) {
          int subSize = 1;
          for (size_t d = depth + 1; d < dims.size(); ++d)
            if (dims[d] > 0) subSize *= dims[d];
          for (auto& item : a->items) {
            if (auto* nested = dynamic_cast<AggregateInit*>(item.get())) {
              if (subSize > 1 && elemIdx % subSize != 0)
                elemIdx = (elemIdx / subSize + 1) * subSize;
              int baseIdx = elemIdx;
              initRec(nested, depth + 1);
              if (subSize > 1)
                elemIdx = baseIdx / subSize * subSize + subSize;
            } else if (auto* sc2 = dynamic_cast<ScalarInit*>(item.get())) {
              Value* v = lowerExpr(sc2->expr.get());
              v = ensureType(v, toIRType(decl->baseType));
              auto* idx = builder_->ci(elemIdx * typeSize(elemTy));
              auto* gep = builder_->createGEP(alloca, {idx}, "gep");
              builder_->createStore(v, gep);
              ++elemIdx;
            }
          }
        };
        if (auto* a = dynamic_cast<AggregateInit*>(def->initVal.get()))
          initRec(a, 0);
      }
    }
  }
}

// ============================================================
// Statement lowering
// ============================================================
void ASTToIR::lowerStmt(Stmt* stmt) {
  if (auto* b = dynamic_cast<BlockStmt*>(stmt)) {
    lowerBlock(b);
    return;
  }

  if (auto* as = dynamic_cast<AssignStmt*>(stmt)) {
    Value* rhs = lowerExpr(as->rhs.get());
    auto* lv = dynamic_cast<LValExpr*>(as->lval.get());
    if (!lv) throw std::runtime_error("assign target must be lval");
    auto* info = lookupVar(lv->name);
    if (!info) throw std::runtime_error("undefined: " + lv->name);
    rhs = ensureType(rhs, info->elemTy);
    Value* addr = lowerLValAddr(lv);
    builder_->createStore(rhs, addr);
    return;
  }

  if (auto* es = dynamic_cast<ExprStmt*>(stmt)) {
    if (es->expr) lowerExpr(es->expr.get());
    return;
  }

  if (auto* ifs = dynamic_cast<IfStmt*>(stmt)) {
    Value* cond = lowerExpr(ifs->cond.get());
    cond = normalizeCond(cond);

    auto* thenBB = curFunc_->newBlock("then");
    auto* elseBB = ifs->elseBranch ? curFunc_->newBlock("else") : nullptr;
    auto* endBB = curFunc_->newBlock("endif");

    if (elseBB) {
      builder_->createCondBr(cond, thenBB, elseBB);
    } else {
      builder_->createCondBr(cond, thenBB, endBB);
    }

    // Then branch
    builder_->setInsertPoint(thenBB);
    lowerStmt(ifs->thenBranch.get());
    if (!builder_->insertPoint()->terminator())
      builder_->createBr(endBB);

    // Else branch
    if (elseBB) {
      builder_->setInsertPoint(elseBB);
      lowerStmt(ifs->elseBranch.get());
      if (!builder_->insertPoint()->terminator())
        builder_->createBr(endBB);
    }

    builder_->setInsertPoint(endBB);
    return;
  }

  if (auto* ws = dynamic_cast<WhileStmt*>(stmt)) {
    auto* condBB = curFunc_->newBlock("while.cond");
    auto* bodyBB = curFunc_->newBlock("while.body");
    auto* endBB = curFunc_->newBlock("while.end");

    auto oldBreak = breakTarget_;
    auto oldContinue = continueTarget_;
    breakTarget_ = endBB;
    continueTarget_ = condBB;

    builder_->createBr(condBB);

    // Condition block
    builder_->setInsertPoint(condBB);
    Value* cond = lowerExpr(ws->cond.get());
    cond = normalizeCond(cond);
    builder_->createCondBr(cond, bodyBB, endBB);

    // Body block
    builder_->setInsertPoint(bodyBB);
    lowerStmt(ws->body.get());
    if (!builder_->insertPoint()->terminator())
      builder_->createBr(condBB);

    builder_->setInsertPoint(endBB);
    breakTarget_ = oldBreak;
    continueTarget_ = oldContinue;
    return;
  }

  if (dynamic_cast<BreakStmt*>(stmt)) {
    if (!breakTarget_) throw std::runtime_error("break outside loop");
    builder_->createBr(breakTarget_);
    return;
  }

  if (dynamic_cast<ContinueStmt*>(stmt)) {
    if (!continueTarget_) throw std::runtime_error("continue outside loop");
    builder_->createBr(continueTarget_);
    return;
  }

  if (auto* ret = dynamic_cast<ReturnStmt*>(stmt)) {
    if (ret->val && !curFunc_->retTy().isVoid()) {
      Value* rv = lowerExpr(ret->val.get());
      rv = ensureType(rv, curFunc_->retTy());
      builder_->createStore(rv, retValSlot_);
    }
    builder_->createBr(retBlock_);
    return;
  }

  throw std::runtime_error("unknown statement type");
}

// ============================================================
// Expression lowering
// ============================================================
Value* ASTToIR::lowerExpr(Expr* expr) {
  if (auto* x = dynamic_cast<IntLitExpr*>(expr))
    return builder_->ci(x->val);

  if (auto* x = dynamic_cast<FloatLitExpr*>(expr))
    return builder_->cf(x->val);

  if (auto* x = dynamic_cast<LValExpr*>(expr))
    return lowerLValLoad(x);

  if (auto* x = dynamic_cast<CallExpr*>(expr)) {
    // Handle starttime/stoptime
    if (x->name == "starttime" || x->name == "stoptime") {
      std::string rtName = x->name == "starttime" ? "_sysy_starttime" : "_sysy_stoptime";
      return builder_->createCall(rtName, Type::voidTy(), {builder_->ci(x->line)});
    }

    // Check if builtin
    Type retTy;
    if (mod_->isBuiltin(x->name))
      retTy = mod_->builtinRetTy(x->name);
    else {
      auto it = funcRetTypes_.find(x->name);
      retTy = it != funcRetTypes_.end() ? toIRType(it->second.base) : Type::i32();
    }

    std::vector<Value*> args;
    std::vector<Type> expectedTypes;
    if (mod_->isBuiltin(x->name)) {
      expectedTypes = mod_->builtinParamTys(x->name);
    } else {
      auto paramIt = funcParamTypes_.find(x->name);
      if (paramIt != funcParamTypes_.end()) {
        for (auto& pi : paramIt->second)
          expectedTypes.push_back(toIRType(pi.first, pi.second));
      }
    }

    for (size_t i = 0; i < x->args.size(); ++i) {
      Value* arg = lowerExpr(x->args[i].get());
      if (i < expectedTypes.size())
        arg = ensureType(arg, expectedTypes[i]);
      args.push_back(arg);
    }

    return builder_->createCall(x->name, retTy, args);
  }

  if (auto* x = dynamic_cast<UnaryExpr*>(expr)) {
    Value* op = lowerExpr(x->operand.get());
    if (x->op == '+') return op;
    if (x->op == '-') {
      if (op->type().isF32())
        return builder_->createFNeg(op);
      return builder_->createNeg(op);
    }
    if (x->op == '!') {
      // Normalize: cmp != 0 then xor 1
      Value* zero = op->type().isF32()
          ? (Value*)builder_->cf(0.0f)
          : (Value*)builder_->ci(0);
      Value* cond = op->type().isF32()
          ? builder_->createFCmp("eq", op, zero)
          : builder_->createICmp("eq", op, zero);
      return cond; // icmp eq with 0 is the same as "not"
    }
    return op;
  }

  if (auto* x = dynamic_cast<BinaryExpr*>(expr)) {
    // Short-circuit && and || (alloca-based, Mem2Reg will clean up later)
    if (x->op == "&&" || x->op == "||") {
      auto* slot = builder_->createAlloca(Type::i32(), "sc_slot");
      auto* endBB = curFunc_->newBlock("sc.end");

      Value* lhs = lowerExpr(x->lhs.get());
      lhs = normalizeCond(lhs);
      builder_->createStore(lhs, slot);

      auto* rhsBB = curFunc_->newBlock("sc.rhs");

      if (x->op == "&&") {
        // If lhs is false (0), skip rhs
        auto* lhsVal = builder_->createLoad(slot, "lhs.val");
        Value* zero = builder_->ci(0);
        auto* isTrue = builder_->createICmp("ne", lhsVal, zero);
        builder_->createCondBr(isTrue, rhsBB, endBB);
      } else {
        // || : If lhs is true (non-zero), skip rhs
        auto* lhsVal = builder_->createLoad(slot, "lhs.val");
        Value* zero = builder_->ci(0);
        auto* isTrue = builder_->createICmp("ne", lhsVal, zero);
        builder_->createCondBr(isTrue, endBB, rhsBB);
      }

      // RHS block
      builder_->setInsertPoint(rhsBB);
      Value* rhs = lowerExpr(x->rhs.get());
      rhs = normalizeCond(rhs);
      builder_->createStore(rhs, slot);
      builder_->createBr(endBB);

      // End block
      builder_->setInsertPoint(endBB);
      return builder_->createLoad(slot, "sc.result");
    }

    // Regular binary ops
    Value* lhs = lowerExpr(x->lhs.get());
    Value* rhs = lowerExpr(x->rhs.get());

    // Determine if float operation
    bool isFloat = lhs->type().isF32() || rhs->type().isF32();
    if (isFloat) {
      lhs = ensureType(lhs, Type::f32());
      rhs = ensureType(rhs, Type::f32());

      if (x->op == "+") return builder_->createFAdd(lhs, rhs);
      if (x->op == "-") return builder_->createFSub(lhs, rhs);
      if (x->op == "*") return builder_->createFMul(lhs, rhs);
      if (x->op == "/") return builder_->createFDiv(lhs, rhs);
      // Float comparisons
      return builder_->createFCmp(cmpCondFromOp(x->op), lhs, rhs);
    }

    // Integer ops
    if (x->op == "+") return builder_->createAdd(lhs, rhs);
    if (x->op == "-") return builder_->createSub(lhs, rhs);
    if (x->op == "*") return builder_->createMul(lhs, rhs);
    if (x->op == "/") return builder_->createSDiv(lhs, rhs);
    if (x->op == "%") return builder_->createSRem(lhs, rhs);
    if (x->op == "&") return builder_->createAnd(lhs, rhs);
    if (x->op == "|") return builder_->createOr(lhs, rhs);
    if (x->op == "^") return builder_->createXor(lhs, rhs);
    if (x->op == "<<") return builder_->createShl(lhs, rhs);
    if (x->op == ">>") return builder_->createShr(lhs, rhs);
    // Integer comparisons
    return builder_->createICmp(cmpCondFromOp(x->op), lhs, rhs);
  }

  if (auto* x = dynamic_cast<CastExpr*>(expr)) {
    Value* op = lowerExpr(x->operand.get());
    Type target = toIRType(x->targetType.base);
    return ensureType(op, target);
  }

  throw std::runtime_error("unknown expression type");
}

// ============================================================
// LVal address / load
// ============================================================
Value* ASTToIR::lowerLValAddr(LValExpr* lv) {
  VarInfo* info = lookupVar(lv->name);
  if (!info) throw std::runtime_error("undefined: " + lv->name);

  Value* base = info->addr;
  if (info->isArrayParam) {
    base = builder_->createLoad(base, Type::ptr(), "load.arrparam." + lv->name);
  }

  if (lv->indices.empty()) return base;

  Value* byteOffset = builder_->ci(0);
  const auto& dims = info->dims;
  for (int d = 0; d < static_cast<int>(lv->indices.size()); ++d) {
    Value* idxVal = lowerExpr(lv->indices[d].get());
    int stride = typeSize(info->elemTy);
    for (int k = d + 1; k < static_cast<int>(dims.size()); ++k)
      if (dims[k] > 0) stride *= dims[k];
    if (stride != 1)
      idxVal = builder_->createMul(idxVal, builder_->ci(stride), "idx.scale");
    byteOffset = builder_->createAdd(byteOffset, idxVal, "idx.off");
  }
  return builder_->createGEP(base, {byteOffset}, "gep");
}

Value* ASTToIR::lowerLValLoad(LValExpr* lv) {
  VarInfo* info = lookupVar(lv->name);
  if (!info) throw std::runtime_error("undefined: " + lv->name);

  if (!info->isArray && !info->isArrayParam && lv->indices.empty() &&
      info->isConst && info->constWord.has_value()) {
    if (info->elemTy.isF32())
      return builder_->cf(floatFromWord(*info->constWord));
    return builder_->ci(*info->constWord);
  }

  Value* addr = lowerLValAddr(lv);

  if (info->isArray) {
    int ndims = static_cast<int>(info->dims.size());
    if (static_cast<int>(lv->indices.size()) < ndims)
      return addr;
  }

  return builder_->createLoad(addr, info->elemTy, "load." + lv->name);
}

// ============================================================
// Const eval (same logic as original backend)
// ============================================================
int ASTToIR::flattenConstIndex(const VarInfo& info, LValExpr* lv) {
  if (lv->indices.empty()) return 0;
  int flat = 0;
  for (int d = 0; d < static_cast<int>(lv->indices.size()); ++d) {
    int idx = evalConstInt(lv->indices[d].get());
    int stride = 1;
    for (int k = d + 1; k < static_cast<int>(info.dims.size()); ++k)
      if (info.dims[k] > 0) stride *= info.dims[k];
    flat += idx * stride;
  }
  return flat;
}

bool ASTToIR::constExprIsFloat(Expr* e) {
  if (dynamic_cast<FloatLitExpr*>(e)) return true;
  if (dynamic_cast<IntLitExpr*>(e)) return false;
  if (auto* x = dynamic_cast<CastExpr*>(e))
    return x->targetType.base == BaseType::Float;
  if (auto* x = dynamic_cast<LValExpr*>(e)) {
    if (auto* info = lookupVar(x->name))
      return info->elemTy.isF32();
    return false;
  }
  if (auto* x = dynamic_cast<UnaryExpr*>(e))
    return x->op != '!' && constExprIsFloat(x->operand.get());
  if (auto* x = dynamic_cast<BinaryExpr*>(e))
    return constExprIsFloat(x->lhs.get()) || constExprIsFloat(x->rhs.get());
  return false;
}

int32_t ASTToIR::evalConstInt(Expr* e) {
  if (auto* x = dynamic_cast<IntLitExpr*>(e)) return x->val;
  if (auto* x = dynamic_cast<FloatLitExpr*>(e)) return static_cast<int32_t>(x->val);
  if (auto* x = dynamic_cast<CastExpr*>(e)) {
    if (x->targetType.base == BaseType::Float)
      return static_cast<int32_t>(evalConstFloat(x->operand.get()));
    return evalConstInt(x->operand.get());
  }
  if (auto* x = dynamic_cast<UnaryExpr*>(e)) {
    if (constExprIsFloat(x->operand.get())) {
      float v = evalConstFloat(x->operand.get());
      if (x->op == '-') return static_cast<int32_t>(-v);
      if (x->op == '!') return !(v != 0.0f);
      return static_cast<int32_t>(v);
    }
    int32_t v = evalConstInt(x->operand.get());
    if (x->op == '-') return -v;
    if (x->op == '!') return !v;
    return v;
  }
  if (auto* x = dynamic_cast<BinaryExpr*>(e)) {
    if (constExprIsFloat(x->lhs.get()) || constExprIsFloat(x->rhs.get())) {
      float l = evalConstFloat(x->lhs.get());
      float r = evalConstFloat(x->rhs.get());
      if (x->op == "+") return static_cast<int32_t>(l + r);
      if (x->op == "-") return static_cast<int32_t>(l - r);
      if (x->op == "*") return static_cast<int32_t>(l * r);
      if (x->op == "/") return r != 0.0f ? static_cast<int32_t>(l / r) : 0;
      if (x->op == "<") return l < r;
      if (x->op == "<=") return l <= r;
      if (x->op == ">") return l > r;
      if (x->op == ">=") return l >= r;
      if (x->op == "==") return l == r;
      if (x->op == "!=") return l != r;
      if (x->op == "&&") return (l != 0.0f) && (r != 0.0f);
      if (x->op == "||") return (l != 0.0f) || (r != 0.0f);
    }
    int32_t l = evalConstInt(x->lhs.get());
    int32_t r = evalConstInt(x->rhs.get());
    if (x->op == "+") return l + r;
    if (x->op == "-") return l - r;
    if (x->op == "*") return l * r;
    if (x->op == "/") return r ? l / r : 0;
    if (x->op == "%") return r ? l % r : 0;
    if (x->op == "&") return l & r;
    if (x->op == "|") return l | r;
    if (x->op == "^") return l ^ r;
    if (x->op == "<<") return l << r;
    if (x->op == ">>") return l >> r;
    if (x->op == "<") return l < r;
    if (x->op == "<=") return l <= r;
    if (x->op == ">") return l > r;
    if (x->op == ">=") return l >= r;
    if (x->op == "==") return l == r;
    if (x->op == "!=") return l != r;
    if (x->op == "&&") return l && r;
    if (x->op == "||") return l || r;
  }
  if (auto* x = dynamic_cast<LValExpr*>(e)) {
    VarInfo* info = lookupVar(x->name);
    if (info && info->isConst) {
      if (x->indices.empty() && info->constWord.has_value()) {
        if (info->elemTy.isF32())
          return static_cast<int32_t>(floatFromWord(*info->constWord));
        return *info->constWord;
      }
      if (!x->indices.empty() && !info->constWords.empty()) {
        int idx = flattenConstIndex(*info, x);
        if (idx >= 0 && idx < static_cast<int>(info->constWords.size())) {
          if (info->elemTy.isF32())
            return static_cast<int32_t>(floatFromWord(info->constWords[idx]));
          return info->constWords[idx];
        }
      }
    }
  }
  throw std::runtime_error("not a compile-time int constant");
}

float ASTToIR::evalConstFloat(Expr* e) {
  if (auto* x = dynamic_cast<FloatLitExpr*>(e)) return x->val;
  if (auto* x = dynamic_cast<IntLitExpr*>(e)) return static_cast<float>(x->val);
  if (auto* x = dynamic_cast<CastExpr*>(e)) {
    if (x->targetType.base == BaseType::Int)
      return static_cast<float>(evalConstInt(x->operand.get()));
    return evalConstFloat(x->operand.get());
  }
  if (auto* x = dynamic_cast<UnaryExpr*>(e)) {
    float v = evalConstFloat(x->operand.get());
    if (x->op == '-') return -v;
    if (x->op == '!') return !(v != 0.0f) ? 1.0f : 0.0f;
    return v;
  }
  if (auto* x = dynamic_cast<BinaryExpr*>(e)) {
    float l = evalConstFloat(x->lhs.get());
    float r = evalConstFloat(x->rhs.get());
    if (x->op == "+") return l + r;
    if (x->op == "-") return l - r;
    if (x->op == "*") return l * r;
    if (x->op == "/") return l / r;
    return static_cast<float>(evalConstInt(e));
  }
  if (auto* x = dynamic_cast<LValExpr*>(e)) {
    VarInfo* info = lookupVar(x->name);
    if (info && info->isConst) {
      if (x->indices.empty() && info->constWord.has_value()) {
        if (info->elemTy.isF32())
          return floatFromWord(*info->constWord);
        return static_cast<float>(*info->constWord);
      }
      if (!x->indices.empty() && !info->constWords.empty()) {
        int idx = flattenConstIndex(*info, x);
        if (idx >= 0 && idx < static_cast<int>(info->constWords.size())) {
          if (info->elemTy.isF32())
            return floatFromWord(info->constWords[idx]);
          return static_cast<float>(info->constWords[idx]);
        }
      }
    }
  }
  return static_cast<float>(evalConstInt(e));
}

} // namespace core_ir
