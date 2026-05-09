# Backend

Phase 1 backend target:

```text
AST -> AArch64 ARMv8-A assembly
```

Use new files:

```text
aarch64_codegen.h
aarch64_codegen.cpp
```

Do not mechanically rename the RISC-V backend registers. AArch64 ABI, stack
alignment, global address materialization, and floating-point calling
conventions must be implemented explicitly.

