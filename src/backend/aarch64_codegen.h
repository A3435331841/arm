#pragma once

#include "ast.h"
#include <optional>
#include <ostream>
#include <string>
#include <unordered_map>
#include <vector>

struct Symbol {
    std::string name;
    SysType type;
    bool isConst = false;
    bool isGlobal = false;
    bool isParam = false;

    int fpOffset = 0;

    std::optional<int32_t> constInt;
    std::optional<float> constFloat;
    std::vector<int32_t> constIntArr;
    std::vector<float> constFloatArr;
};

class AArch64CodeGen {
public:
    AArch64CodeGen(std::ostream& out, bool optimize);

    void generate(CompUnit* cu);

private:
    struct ParamInfo {
        BaseType base = BaseType::Int;
        bool isArray = false;
    };

    std::ostream& out_;
    bool optimize_ = false;
    int labelCnt_ = 0;

    std::vector<std::unordered_map<std::string, Symbol>> scopes_;
    std::unordered_map<std::string, Symbol> globals_;
    std::unordered_map<std::string, BaseType> funcRetTypes_;
    std::unordered_map<std::string, std::vector<ParamInfo>> funcParamTypes_;

    int frameLocalSize_ = 0;
    int nextOffset_ = 0;
    SysType curRetType_;
    std::string curRetLabel_;
    std::string breakLabel_;
    std::string continueLabel_;

    void pushScope();
    void popScope();
    Symbol* lookupSym(const std::string& name);
    void addSym(Symbol sym);

    std::string newLabel(const std::string& prefix = ".L");
    void emit(const std::string& s);
    void emitLabel(const std::string& label);

    static int alignTo(int value, int align);
    int allocLocal(int bytes, int align);
    int allocSizeForType(const SysType& type, bool asParam) const;
    int allocAlignForType(const SysType& type, bool asParam) const;

    void loadImm(const std::string& reg, int64_t value);
    void emitAddrAdd(const std::string& dst, const std::string& base, int offset);
    void emitLoadGlobalAddr(const std::string& reg, const std::string& sym);
    void emitLdr32(const std::string& reg, const std::string& base, int offset);
    void emitStr32(const std::string& reg, const std::string& base, int offset);
    void emitLdr64(const std::string& reg, const std::string& base, int offset);
    void emitStr64(const std::string& reg, const std::string& base, int offset);
    void emitLdrFloat(const std::string& reg, const std::string& base, int offset);
    void emitStrFloat(const std::string& reg, const std::string& base, int offset);

    void normalizeCond(BaseType type);
    void intToFloat();
    void floatToInt();
    void loadFloatConst(float value);

    int32_t evalConstInt(Expr* e);
    float evalConstFloat(Expr* e);

    void genGlobal(DeclStmt* decl);
    void emitGlobalData(const Symbol& sym, InitVal* init, int& idx, int total, int depth = 0);

    void genFunc(FuncDef* func);
    void scanDecls(BlockStmt* block, int& offset);
    void scanStmt(Stmt* stmt, int& offset);
    void genBlock(BlockStmt* block);
    void genDecl(DeclStmt* decl);
    void genLocalInit(Symbol& sym, InitVal* init);
    void genArrayInit(Symbol& sym, AggregateInit* agg, int& elemIdx, int depth);
    void genStmt(Stmt* stmt);

    BaseType genExpr(Expr* expr);
    BaseType genBinary(BinaryExpr* expr);
    BaseType genLogicalAnd(BinaryExpr* expr);
    BaseType genLogicalOr(BinaryExpr* expr);
    BaseType genUnary(UnaryExpr* expr);
    BaseType genCall(CallExpr* expr);
    BaseType genLValAddr(LValExpr* lv);
    BaseType genLValLoad(LValExpr* lv);

    void emitIntBinop(const std::string& op);
    void emitFloatBinop(const std::string& op);
    void emitIntCmp(const std::string& op);
    void emitFloatCmp(const std::string& op);
};

