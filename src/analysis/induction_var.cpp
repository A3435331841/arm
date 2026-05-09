#include "induction_var.h"
#include <unordered_set>

namespace analysis {

std::vector<InductionVar> findInductionVars(
    core_ir::Function* func, const analysis::NaturalLoop& loop) {
  std::vector<InductionVar> result;

  // Walk loop header phis
  for (auto& instPtr : loop.header->instructions()) {
    core_ir::Instruction* inst = instPtr.get();
    if (inst->opcode() != core_ir::Opcode::Phi) continue;
    if (inst->type().isF32()) continue; // only handle integer IVs for now
    if (inst->numOperands() < 2) continue;

    // Look for pattern: phi(init, prev + step) or phi(init, prev - step)
    core_ir::Value* init = nullptr;
    core_ir::Value* backEdgeVal = nullptr;

    for (int i = 0; i + 1 < inst->numOperands(); i += 2) {
      core_ir::BasicBlock* pred = dynamic_cast<core_ir::BasicBlock*>(inst->operand(i + 1));
      if (!pred) continue;
      if (loop.blocks.count(pred))
        backEdgeVal = inst->operand(i);
      else
        init = inst->operand(i);
    }

    if (!init || !backEdgeVal) continue;

    // Check if backEdgeVal is an add/sub involving the phi itself
    auto* backInst = dynamic_cast<core_ir::Instruction*>(backEdgeVal);
    if (!backInst) continue;

    core_ir::Opcode op = backInst->opcode();
    if (op != core_ir::Opcode::Add && op != core_ir::Opcode::Sub) continue;

    // One operand must be the phi itself
    core_ir::Value* other = nullptr;
    if (backInst->operand(0) == inst)
      other = backInst->operand(1);
    else if (backInst->operand(1) == inst && op == core_ir::Opcode::Add)
      other = backInst->operand(0);
    else
      continue;

    InductionVar iv;
    iv.phi = inst;
    iv.init = init;
    iv.stepVal = other;

    if (auto* ci = dynamic_cast<core_ir::ConstInt*>(other)) {
      iv.step = ci->value();
      if (op == core_ir::Opcode::Sub) iv.step = -iv.step;
      iv.isCanonical = true;
    } else {
      iv.step = 0;
      iv.isCanonical = false;
    }

    result.push_back(iv);
  }

  return result;
}

int computeGEPStride(core_ir::Instruction* gep, core_ir::Instruction* indVar,
                     const NaturalLoop& loop) {
  if (!gep || gep->opcode() != core_ir::Opcode::GEP) return 0;
  if (gep->numOperands() < 2) return 0;

  // Look for GEP pattern: base, indVar * stride
  // The indices after the first operand represent offsets scaled by element size.
  // For a 2D array: gep(base, i, j) where i is the induction variable.
  // i contributes i * (dim1 * elemSize) bytes.

  int accumulated = 0;
  for (int i = 1; i < gep->numOperands(); ++i) {
    core_ir::Value* idx = gep->operand(i);
    // Check if this index is the induction variable
    if (idx == indVar) {
      // Found: the induction variable dimension
      // The stride is the product of remaining dimensions * elemSize
      // For simplicity, return 4 (i32 element size) — the caller will use
      // the memory access size to determine stride.
      return 4;
    }
    // Check if index is const + indVar
    if (auto* addInst = dynamic_cast<core_ir::Instruction*>(idx)) {
      if (addInst->opcode() == core_ir::Opcode::Add ||
          addInst->opcode() == core_ir::Opcode::Sub) {
        if (addInst->operand(0) == indVar || addInst->operand(1) == indVar)
          return 4;
      }
    }
    // Check if index is indVar * const
    if (auto* mulInst = dynamic_cast<core_ir::Instruction*>(idx)) {
      if (mulInst->opcode() == core_ir::Opcode::Mul) {
        if (mulInst->operand(0) == indVar || mulInst->operand(1) == indVar)
          return 4;
      }
    }
  }
  return accumulated;
}

} // namespace analysis
