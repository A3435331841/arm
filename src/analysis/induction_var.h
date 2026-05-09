#pragma once
#include "../core_ir/ir/core_ir.h"
#include "loop_info.h"
#include <vector>

namespace analysis {

struct InductionVar {
  core_ir::Instruction* phi;      // the phi that defines the induction variable
  core_ir::Value* init;           // initial value (before loop)
  int64_t step;                   // constant step (+c or -c)
  core_ir::Value* stepVal;        // the step value (if not constant, nullptr)
  bool isCanonical;               // i = i ± c, simple form
};

// Recognize simple induction variables of the form i = phi(init, i + c).
std::vector<InductionVar> findInductionVars(
    core_ir::Function* func, const analysis::NaturalLoop& loop);

// For a GEP inside a loop using an induction variable, compute:
//   base_address + induction_var * stride * elem_size
// If this can be turned into a pointer recurrence, return the stride in bytes.
// Returns 0 if not analyzable.
int computeGEPStride(core_ir::Instruction* gep, core_ir::Instruction* indVar,
                     const NaturalLoop& loop);

} // namespace analysis
