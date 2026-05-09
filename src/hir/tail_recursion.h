#pragma once
#include "../core_ir/ir/core_ir.h"

struct CompUnit;

namespace hir {

// Transform safe tail-recursive calls into loops.
//
// Pattern: a function whose last action is a self-recursive call with
// no computation on the return value.
//
//   f(args) {
//     if (base_case) return base_value;
//     ...
//     return f(new_args);
//   }
//
// Becomes:
//   f(args) {
//     args = new_args;  // update parameters
//     goto entry;
//   }
bool eliminateTailRecursion(core_ir::Module& mod);
bool eliminateTailRecursion(CompUnit& cu);

} // namespace hir
