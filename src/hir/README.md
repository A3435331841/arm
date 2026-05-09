# HIR

Phase 3 structured high-level IR for loop, array, and inter-procedural optimizations.

Current contents:
- `array_recurrence.h/.cpp` — GEP to pointer recurrence in loops (targets many_mat_cal, matmul, transpose)
- `tail_recursion.h/.cpp` — Safe tail-recursion elimination (targets h-1)

The HIR layer sits between CoreIR analysis and CoreIR rewriting:
  CoreIR + analysis/ → HIR patterns → CoreIR rewrites
