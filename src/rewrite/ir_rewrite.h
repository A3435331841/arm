#pragma once
#include "../core_ir/ir/core_ir.h"

namespace rewrite {

// Apply IR-level algebraic strength reduction patterns.
//
//   1. mul by constant → shift+add sequence (for non-power-of-2)
//   2. div/mod by constant → multiply by magic reciprocal
//   3. x * N + x  →  x * (N+1)
//   4. (x << a) >> b  →  x >> (b-a) when a >= b (sign-aware)
//   5. (x + c1) + c2  →  x + (c1 + c2)
//   6. Remove double negation: neg(neg(x)) → x
bool applyIRAlgebraicRewrite(core_ir::Module& mod);

} // namespace rewrite
