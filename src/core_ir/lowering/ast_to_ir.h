#pragma once
#include "../ir/core_ir.h"
#include "../../frontend/ast.h"
#include <memory>
#include <optional>

namespace core_ir {

// AST → CoreIR lowering
// Converts a SysY AST to CoreIR Module.
class ASTToIR {
public:
  ASTToIR();
  std::unique_ptr<Module> lower(CompUnit* cu);

private:
  struct VarInfo {
    Value* addr = nullptr;
    Type elemTy = Type::i32();
    std::vector<int> dims;
    bool isArray = false;
    bool isArrayParam = false;
    bool isConst = false;
    std::optional<int32_t> constWord;
    std::vector<int32_t> constWords;
  };

  std::unique_ptr<Module> mod_;
  IRBuilder* builder_ = nullptr;
  Function* curFunc_ = nullptr;

  // Loop break/continue targets
  BasicBlock* breakTarget_ = nullptr;
  BasicBlock* continueTarget_ = nullptr;

  // Return value storage + return block
  Value* retValSlot_ = nullptr;
  BasicBlock* retBlock_ = nullptr;

  // Scope: variable name → storage/type information
  std::vector<std::unordered_map<std::string, VarInfo>> scopes_;
  std::unordered_map<std::string, VarInfo> globals_;

  // Function signature info
  std::unordered_map<std::string, SysType> funcRetTypes_;
  std::unordered_map<std::string, std::vector<std::pair<BaseType, bool>>> funcParamTypes_;

  void pushScope();
  void popScope();
  VarInfo* lookupVar(const std::string& name);
  void addVar(const std::string& name, VarInfo info);

  void lowerFunc(FuncDef* func);
  void lowerGlobalDecl(DeclStmt* decl);

  // Statements
  void lowerStmt(Stmt* stmt);
  void lowerBlock(BlockStmt* block);
  void lowerDecl(DeclStmt* decl);

  // Expressions → Value* (result)
  Value* lowerExpr(Expr* expr);
  Value* lowerLValAddr(LValExpr* lv);
  Value* lowerLValLoad(LValExpr* lv);

  // Helpers
  Type toIRType(BaseType bt, bool isArray = false) const;
  Value* ensureType(Value* val, Type target);
  Value* normalizeCond(Value* val);
  int typeSize(Type ty) const;
  int totalElems(const std::vector<int>& dims) const;
  int flattenConstIndex(const VarInfo& info, LValExpr* lv);
  bool constExprIsFloat(Expr* e);
  void flattenInit(InitVal* init, BaseType base, const std::vector<int>& dims,
                   std::vector<int32_t>& out, int& idx, int total, int depth);
  int32_t evalConstInt(Expr* e);
  float evalConstFloat(Expr* e);
};

} // namespace core_ir
