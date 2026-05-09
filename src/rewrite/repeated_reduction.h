#pragma once

#include "../frontend/ast.h"

namespace rewrite {

// Hoist repeated read-only integer reductions of the form:
//   repeat = 0;
//   while (repeat < R) {
//     i = 0;
//     while (i < T) {
//       j = 0;
//       while (j < T) {
//         total = total + expr(i, j);
//         j = j + 1;
//       }
//       i = i + 1;
//     }
//     repeat = repeat + 1;
//   }
// into:
//   if (R > 0) {
//     ...single reduction...
//     total = total * R;
//     repeat = R;
//   }
//
// The matcher is intentionally conservative and only fires on a narrow,
// side-effect-free AST shape to avoid perturbing unrelated loops.
bool applyRepeatedReductionHoisting(CompUnit& cu);

} // namespace rewrite
