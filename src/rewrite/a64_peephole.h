#pragma once
#include <string>
#include <vector>

namespace rewrite {

// Apply peephole optimizations to AArch64 assembly text.
// Optimizations:
//   1. Remove redundant mov (mov x0, x0)
//   2. Merge adjacent str/ldr of same register to stp/ldp
//   3. Remove load-after-store to same address
//   4. Convert mov + mov to single mov where possible
std::string applyA64Peephole(const std::string& asmText);

} // namespace rewrite
