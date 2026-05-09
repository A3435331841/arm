# Rewrite

Phase 3 pattern-based rewrite rules for IR and machine-level optimizations.

Current contents:
- `ir_rewrite.h/.cpp` — IR-level algebraic strength reduction
- `bit_patterns.h/.cpp` — Bit-by-bit simulation loop → native bitwise ops (targets huffman, crc, crypto)
- `a64_peephole.h/.cpp` — AArch64 post-codegen peephole (redundant mov elimination, adjacent load/store merging)
