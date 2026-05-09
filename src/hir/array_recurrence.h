#pragma once
#include "../core_ir/ir/core_ir.h"

namespace hir {

// Transform GEP + load/store patterns inside loops into pointer recurrence.
// For each loop with an induction variable, find GEPs that scale by that IV
// and rewrite them as:
//   ptr = base_ptr                 (before loop)
//   ptr = ptr + stride             (in loop latch)
//   use *ptr instead of gep        (in loop body)
//
// This eliminates i * stride * elemSize computations inside the loop.
bool applyArrayAddressRecurrence(core_ir::Module& mod);

} // namespace hir
