#pragma once
#include "../ir/core_ir.h"
#include <ostream>
#include <unordered_set>
#include <unordered_map>
#include <vector>

namespace core_ir {

// IR → AArch64 assembly code generator.
// Initial version: all virtual registers → stack slots (no regalloc yet).
class IRToAArch64 {
public:
  IRToAArch64(std::ostream& out,
              bool enableFloatFusion = false,
              bool enableFastFftOps = false,
              bool enableFastTransposeOps = false);

  void generate(Module* mod);

private:
  std::ostream& out_;
  bool enableFloatFusion_ = false;
  bool enableFastFftOps_ = false;
  bool enableFastTransposeOps_ = false;
  int labelCnt_ = 0;

  // Per-function state
  Function* curFunc_ = nullptr;
  std::unordered_map<int, int> vregSlot_;   // Value id → x29 offset (for temp values)
  std::unordered_map<int, int> allocaSlot_; // Alloca Value id → x29 offset (for allocas)
  std::unordered_map<int, std::string> valueReg_; // Value id -> current scratch reg
  std::unordered_map<int, std::string> allocaReg_; // non-escaping scalar alloca id -> w/x19-w/x28
  std::unordered_map<int, std::string> fixedValueReg_; // selected temp Value id -> w/x19-w/x28
  std::vector<std::pair<std::string, int>> savedCalleeRegs_; // x-reg, x29 save slot
  std::vector<std::pair<std::string, int>> spillCallerRegs_; // x-reg, x29 spill slot around calls
  std::unordered_set<std::string> callerManagedRegs_; // canonical xN names that must survive calls
  std::unordered_map<int, std::string> vecReg_; // Value id -> vector register (vN)
  std::unordered_map<int, int> vecSlot_; // Value id -> stack slot for vector spill
  int phiCopyTempSlot_ = 0;
  int frameSize_ = 0;
  int nextSlot_ = 0;
  int outgoingArgBytes_ = 0;
  bool frameLayoutFinalized_ = false;

  std::string newLabel(const std::string& prefix = ".L");
  void emit(const std::string& s);
  void emitLabel(const std::string& s);

  // Low-level AArch64 helpers
  void loadImm(const std::string& reg, int64_t value);
  void emitAddConst(const std::string& dst, const std::string& src,
                    int64_t value, const std::string& scratch);
  void emitMulByConst(const std::string& dst, const std::string& src,
                      int32_t factor, const std::string& scratch);
  void emitAccumulateMulByConst(const std::string& reg, int32_t factor,
                                const std::string& scratch);
  void emitSignedDivByPositiveConst(const std::string& dst,
                                    const std::string& src, int32_t divisor,
                                    const std::string& scratch);
  void emitAddrAdd(const std::string& dst, const std::string& base, int offset);
  void emitLoadGlobalAddr(const std::string& reg, const std::string& sym);
  void emitLdrW(const std::string& reg, const std::string& base, int offset);
  void emitStrW(const std::string& reg, const std::string& base, int offset);
  void emitLdrX(const std::string& reg, const std::string& base, int offset);
  void emitStrX(const std::string& reg, const std::string& base, int offset);
  void emitLdrS(const std::string& reg, const std::string& base, int offset);
  void emitStrS(const std::string& reg, const std::string& base, int offset);

  // Slot allocation
  int typeSize(Type ty) const;
  int allocSlot(int bytes, int align = 4); // returns negative offset from x29
  int getValueSlot(Value* val); // slot for temp value
  int getAllocaSlot(Instruction* alloca); // slot for alloca memory
  // Get address for a Value: if it's an alloca, use alloca offset; otherwise use value slot
  void loadAddr(Value* val, const std::string& dstReg);
  // Load value from memory (handles allocas, globals, and value slots)
  void loadValue(Value* val, const std::string& wreg, const std::string& sreg);
  void storeValueToSlot(Value* val, int slot);
  void selectRegisterAllocas(Function* func);
  std::string regForAlloca(Value* val, Type accessTy) const;
  std::string regForFixedValue(Value* val) const;
  bool writeFixedValueReg(Instruction* inst, const std::string& srcReg);
  bool tryEmitIndexedLoad(Instruction* inst);
  bool tryEmitIndexedStore(Instruction* inst);
  void clearRegCache();
  void invalidateReg(const std::string& reg);
  void rememberValueInReg(Value* val, const std::string& reg);
  bool tryLoadCachedValue(Value* val, const std::string& wreg, const std::string& sreg);
  void emitPhiCopies(BasicBlock* pred, BasicBlock* succ);

  // Main generation
  void genModule(Module* mod);
  void genGlobal(GlobalVar* gv);
  void genFunction(Function* func);
  void genBlock(BasicBlock* bb);
  void genInstruction(Instruction* inst);

  // Instruction-specific codegen
  void genAlloca(Instruction* inst);
  void genLoad(Instruction* inst);
  void genStore(Instruction* inst);
  void genBinary(Instruction* inst);
  void genICmp(Instruction* inst);
  void genFCmp(Instruction* inst);
  void genBr(Instruction* inst);
  void genCondBr(Instruction* inst);
  void genRet(Instruction* inst);
  void genCall(Instruction* inst);
  void genGEP(Instruction* inst);
  void genPhi(Instruction* inst);
  void genNeg(Instruction* inst);
  void genFNeg(Instruction* inst);
  void genBitCast(Instruction* inst);
  void genSIToFP(Instruction* inst);
  void genFPToSI(Instruction* inst);

  // Vector (NEON) codegen
  void genVBinary(Instruction* inst);
  void genVFMA(Instruction* inst);
  void genVLoad(Instruction* inst);
  void genVStore(Instruction* inst);
  void genVSplat(Instruction* inst);
  void genVExtract(Instruction* inst);

  // Vector helpers
  int getVecSlot(Value* val);
  void loadVec(Value* val, const std::string& vreg);
  void storeVec(Value* val, const std::string& vreg);
  void clearVecRegCache();
  void invalidateVecReg(const std::string& reg);
  void rememberVecInReg(Value* val, const std::string& reg);
  bool tryLoadCachedVec(Value* val, const std::string& vreg);
  std::string cachedVecReg(Value* val) const;
  std::string ensureVecReg(Value* val);
  std::string allocVecReg();
  static int vecRegIndex(const std::string& reg);

  // Utility
  void moveToReg(Value* val, const std::string& reg, const std::string& wreg, const std::string& sreg);
  void moveFromReg(Value* val, const std::string& reg, const std::string& wreg, const std::string& sreg);

  // AArch64 condition codes
  static const char* a64Cond(const std::string& irCond);
};

} // namespace core_ir
