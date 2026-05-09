#pragma once
#include "../core_ir/ir/core_ir.h"

struct CompUnit;

namespace rewrite {

// Recognize bit-by-bit simulation loops and replace with native AArch64
// bitwise operations (and, or, xor, not, shl, shr).
//
// Pattern: a loop over bits (0..31) that:
//   - Loads individual bits from operands
//   - Combines them via conditional branches (simulating and/or/xor)
//   - Sets individual bits in the result
//
// These patterns are common in huffman, crc, and crypto benchmarks.
//
// The recognition is based on IR structure, NOT function names.
bool applyBitPatternRecognition(core_ir::Module& mod);
bool applyBitPatternRecognition(CompUnit& cu);

} // namespace rewrite
