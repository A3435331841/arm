#pragma once
#include <cstdint>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

namespace core_ir {

// ============================================================
// Type system
// ============================================================
enum class TypeKind { I32, F32, Void, Ptr, Label, V4I32, V4F32 };

struct Type {
  TypeKind kind;
  int ptrDepth = 0; // 0=scalar, >0=pointer depth, used for arrays
  static Type i32() { return {TypeKind::I32, 0}; }
  static Type f32() { return {TypeKind::F32, 0}; }
  static Type voidTy() { return {TypeKind::Void, 0}; }
  static Type ptr() { return {TypeKind::Ptr, 0}; }
  static Type label() { return {TypeKind::Label, 0}; }
  static Type v4i32() { return {TypeKind::V4I32, 0}; }
  static Type v4f32() { return {TypeKind::V4F32, 0}; }
  bool isI32() const { return kind == TypeKind::I32; }
  bool isF32() const { return kind == TypeKind::F32; }
  bool isVoid() const { return kind == TypeKind::Void; }
  bool isPtr() const { return kind == TypeKind::Ptr; }
  bool isLabel() const { return kind == TypeKind::Label; }
  bool isV4I32() const { return kind == TypeKind::V4I32; }
  bool isV4F32() const { return kind == TypeKind::V4F32; }
  bool isVector() const { return kind == TypeKind::V4I32 || kind == TypeKind::V4F32; }
  bool isIntOrPtr() const { return kind == TypeKind::I32 || kind == TypeKind::Ptr; }
  bool operator==(const Type& o) const { return kind == o.kind && ptrDepth == o.ptrDepth; }
  bool operator!=(const Type& o) const { return !(*this == o); }
};

// ============================================================
// Forward declarations
// ============================================================
class Value;
class Instruction;
class BasicBlock;
class Function;
class Module;
class IRBuilder;

// ============================================================
// Value — base of everything in the IR
// ============================================================
class Value {
public:
  Value(Type ty, const std::string& name = "");
  virtual ~Value() = default;

  Type type() const { return type_; }
  const std::string& name() const { return name_; }
  void setName(const std::string& n) { name_ = n; }
  int id() const { return id_; }

  // Use tracking (who uses this value)
  void addUse(Instruction* user);
  void removeUse(Instruction* user);
  const std::vector<Instruction*>& uses() const { return uses_; }
  void replaceAllUsesWith(Value* other);

  // Is this a constant?
  virtual bool isConstant() const { return false; }

private:
  Type type_;
  std::string name_;
  int id_;
  std::vector<Instruction*> uses_;
  static int nextId_;
};

// ============================================================
// Constants
// ============================================================
class ConstInt : public Value {
public:
  ConstInt(int32_t val) : Value(Type::i32(), "ci"), val_(val) {}
  int32_t value() const { return val_; }
  bool isConstant() const override { return true; }

private:
  int32_t val_;
};

class ConstFloat : public Value {
public:
  ConstFloat(float val) : Value(Type::f32(), "cf"), val_(val) {}
  float value() const { return val_; }
  bool isConstant() const override { return true; }

private:
  float val_;
};

class Argument : public Value {
public:
  Argument(Type ty, const std::string& name) : Value(ty, name) {}
};

// ============================================================
// Global variable
// ============================================================
class GlobalVar : public Value {
public:
  GlobalVar(const std::string& name, Type elemTy, std::vector<int> dims,
            int sizeBytes, bool isConst, bool hasInit);
  Type elemTy() const { return elemTy_; }
  const std::vector<int>& dims() const { return dims_; }
  int sizeBytes() const { return sizeBytes_; }
  bool isConst() const { return isConst_; }
  bool hasInit() const { return hasInit_; }
  // Initializer data (for non-zero init)
  std::vector<int32_t> initData;

private:
  Type elemTy_;
  std::vector<int> dims_;
  int sizeBytes_;
  bool isConst_;
  bool hasInit_;
};

// ============================================================
// Instruction opcodes
// ============================================================
enum class Opcode {
  // Terminator
  Br, CondBr, Ret,
  // Memory
  Alloca, Load, Store,
  // Integer arithmetic
  Add, Sub, Mul, SDiv, SRem,
  // Bitwise integer
  And, Or, Xor, Shl, Shr,
  // Float arithmetic
  FAdd, FSub, FMul, FDiv,
  // Comparison
  ICmp, FCmp,
  // Conversion
  SIToFP, FPToSI,
  // Other
  Call, GEP, Phi, Neg, FNeg, BitCast,
  // Move (for regalloc)
  Mov,
  // Vector operations (NEON 4×32-bit)
  VAdd, VSub, VMul, VDiv, VFMA, VLoad, VStore, VSplat, VExtract,
};

const char* opcodeName(Opcode op);

// ============================================================
// Instruction — a User of other Values, produces a Value
// ============================================================
class Instruction : public Value {
public:
  Instruction(Opcode op, Type ty, const std::string& name = "");

  Opcode opcode() const { return op_; }
  BasicBlock* parent() const { return parent_; }
  void setParent(BasicBlock* bb) { parent_ = bb; }

  // Operand management
  int numOperands() const { return static_cast<int>(operands_.size()); }
  Value* operand(int i) const { return operands_[i]; }
  void addOperand(Value* v);
  void setOperand(int i, Value* v);
  void dropAllOperands();
  const std::vector<Value*>& operands() const { return operands_; }

  // Has side effects? (call, store, br, ret are side-effecting)
  bool hasSideEffects() const;

  bool isTerminator() const;

  void setMemoryInfo(Type elemTy, int sizeBytes, bool arrayObject,
                     std::vector<int> dims = {});
  Type memoryElemTy() const { return memoryElemTy_; }
  int memorySizeBytes() const { return memorySizeBytes_; }
  bool isArrayObject() const { return arrayObject_; }
  const std::vector<int>& dims() const { return dims_; }

  // Convenience accessors
  Value* getOperandAs(int i) const { return operands_[i]; }

private:
  Opcode op_;
  BasicBlock* parent_ = nullptr;
  std::vector<Value*> operands_;
  Type memoryElemTy_ = Type::i32();
  int memorySizeBytes_ = 0;
  bool arrayObject_ = false;
  std::vector<int> dims_;
};

// ============================================================
// BasicBlock — also a Value (type = label), so it can be used as
// an operand in br/cond_br/phi instructions.
// ============================================================
class BasicBlock : public Value {
public:
  BasicBlock(const std::string& name, Function* func);

  const std::string& name() const { return Value::name(); }
  Function* parent() const { return parent_; }

  // Instruction list
  void pushBack(Instruction* inst);
  void pushFront(Instruction* inst);
  void insertBefore(Instruction* pos, Instruction* inst);
  void remove(Instruction* inst);
  const std::vector<std::unique_ptr<Instruction>>& instructions() const { return insts_; }
  std::vector<std::unique_ptr<Instruction>>& instructions() { return insts_; }
  bool empty() const { return insts_.empty(); }
  Instruction* terminator() const;

  // Predecessors / successors
  void addPredecessor(BasicBlock* bb) { preds_.push_back(bb); }
  void addSuccessor(BasicBlock* bb) { succs_.push_back(bb); }
  const std::vector<BasicBlock*>& preds() const { return preds_; }
  const std::vector<BasicBlock*>& succs() const { return succs_; }
  void clearPreds() { preds_.clear(); }
  void clearSuccs() { succs_.clear(); }
  void replaceSuccessor(BasicBlock* oldBB, BasicBlock* newBB);
  void replacePredecessor(BasicBlock* oldBB, BasicBlock* newBB);

  // Iteration helpers
  using iterator = std::vector<std::unique_ptr<Instruction>>::iterator;
  iterator begin() { return insts_.begin(); }
  iterator end() { return insts_.end(); }

private:
  Function* parent_;
  std::vector<std::unique_ptr<Instruction>> insts_;
  std::vector<BasicBlock*> preds_;
  std::vector<BasicBlock*> succs_;
};

// ============================================================
// Function argument
// ============================================================
struct Arg {
  std::string name;
  Type type;
  Value* val = nullptr; // The Value representing this argument in IR
};

// ============================================================
// Function
// ============================================================
class Function {
public:
  Function(const std::string& name, Type retTy, Module* mod);

  const std::string& name() const { return name_; }
  Type retTy() const { return retTy_; }
  Module* parent() const { return parent_; }

  // Arguments
  Value* addArg(const std::string& name, Type ty);
  const std::vector<Arg>& args() const { return args_; }

  // Basic blocks
  BasicBlock* entryBlock() const { return entry_; }
  void setEntryBlock(BasicBlock* bb) { entry_ = bb; }
  BasicBlock* newBlock(const std::string& prefix = "");
  const std::vector<std::unique_ptr<BasicBlock>>& blocks() const { return blocks_; }
  void removeBlock(BasicBlock* bb);
  void recomputeCFG();

  // Alloca tracking (for Mem2Reg)
  const std::vector<Instruction*>& allocas() const { return allocas_; }
  void addAlloca(Instruction* a) { allocas_.push_back(a); }

private:
  std::string name_;
  Type retTy_;
  Module* parent_;
  std::vector<Arg> args_;
  std::vector<std::unique_ptr<Argument>> argValues_;
  std::vector<std::unique_ptr<BasicBlock>> blocks_;
  BasicBlock* entry_ = nullptr;
  int blockCnt_ = 0;
  std::vector<Instruction*> allocas_;
};

// ============================================================
// Module
// ============================================================
class Module {
public:
  Module();

  // Functions
  Function* newFunction(const std::string& name, Type retTy);
  const std::vector<std::unique_ptr<Function>>& functions() const { return funcs_; }
  Function* getFunction(const std::string& name) const;

  // Globals
  GlobalVar* newGlobal(const std::string& name, Type elemTy, std::vector<int> dims,
                       int sizeBytes, bool isConst, bool hasInit);
  const std::vector<std::unique_ptr<GlobalVar>>& globals() const { return globals_; }

  // Constants (deduplicated)
  ConstInt* getConstInt(int32_t val);
  ConstFloat* getConstFloat(float val);

  // Builtin function declarations (getint, putint, etc.)
  void declareBuiltin(const std::string& name, Type retTy, const std::vector<Type>& paramTys);
  bool isBuiltin(const std::string& name) const;
  Type builtinRetTy(const std::string& name) const;
  const std::vector<Type>& builtinParamTys(const std::string& name) const;

private:
  std::vector<std::unique_ptr<Function>> funcs_;
  std::vector<std::unique_ptr<GlobalVar>> globals_;
  std::unordered_map<int32_t, ConstInt*> constInts_;
  std::unordered_map<int32_t, ConstFloat*> constFloats_; // keyed by float bits
  std::vector<std::unique_ptr<ConstInt>> ownedConstInts_;
  std::vector<std::unique_ptr<ConstFloat>> ownedConstFloats_;
  struct BuiltinInfo {
    Type retTy;
    std::vector<Type> paramTys;
  };
  std::unordered_map<std::string, BuiltinInfo> builtins_;
};

// ============================================================
// IRBuilder — helper to construct IR
// ============================================================
class IRBuilder {
public:
  IRBuilder(Module& mod, Function* func);

  void setInsertPoint(BasicBlock* bb);
  BasicBlock* insertPoint() const { return bb_; }
  Function* function() const { return func_; }
  Module& module() { return mod_; }

  // Constants
  ConstInt* ci(int32_t v);
  ConstFloat* cf(float v);

  // Terminators
  Instruction* createBr(BasicBlock* target);
  Instruction* createCondBr(Value* cond, BasicBlock* trueBB, BasicBlock* falseBB);
  Instruction* createRet(Value* val = nullptr);

  // Memory
  Instruction* createAlloca(Type elemTy, int sizeBytes, bool arrayObject,
                            const std::vector<int>& dims,
                            const std::string& name = "");
  Instruction* createAlloca(Type ty, const std::string& name = "");
  Instruction* createLoad(Value* addr, Type ty, const std::string& name = "");
  Instruction* createLoad(Value* addr, const std::string& name = "");
  Instruction* createStore(Value* val, Value* addr);

  // Integer arithmetic
  Instruction* createAdd(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createSub(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createMul(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createSDiv(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createSRem(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createAnd(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createOr(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createXor(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createShl(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createShr(Value* lhs, Value* rhs, const std::string& name = "");

  // Float arithmetic
  Instruction* createFAdd(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createFSub(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createFMul(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createFDiv(Value* lhs, Value* rhs, const std::string& name = "");

  // Comparison
  Instruction* createICmp(const std::string& cond, Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createFCmp(const std::string& cond, Value* lhs, Value* rhs, const std::string& name = "");

  // Conversion
  Instruction* createSIToFP(Value* val);
  Instruction* createFPToSI(Value* val);

  // Other
  Instruction* createNeg(Value* val);
  Instruction* createFNeg(Value* val);
  Instruction* createCall(const std::string& callee, Type retTy, const std::vector<Value*>& args, const std::string& name = "");
  Instruction* createGEP(Value* base, const std::vector<Value*>& indices, const std::string& name = "");
  Instruction* createPhi(Type ty, const std::vector<std::pair<Value*, BasicBlock*>>& incoming, const std::string& name = "");
  Instruction* createBitCast(Value* val, Type targetTy, const std::string& name = "");

  // Vector operations (NEON)
  Instruction* createVAdd(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createVSub(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createVMul(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createVDiv(Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createVFMA(Value* acc, Value* lhs, Value* rhs, const std::string& name = "");
  Instruction* createVLoad(Value* addr, Type vecTy, const std::string& name = "");
  Instruction* createVStore(Value* val, Value* addr);
  Instruction* createVSplat(Value* scalar, Type vecTy, const std::string& name = "");
  Instruction* createVExtract(Value* vec, int lane, const std::string& name = "");

private:
  Instruction* insert(Instruction* inst);

  Module& mod_;
  Function* func_;
  BasicBlock* bb_ = nullptr;
};

// ============================================================
// IR Printer (for debugging)
// ============================================================
void printModule(std::ostream& out, const Module& mod);

} // namespace core_ir
