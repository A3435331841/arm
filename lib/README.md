# Runtime

Phase 1 should copy `sysy_runtime.c` from `../../compiler2026-riscv/lib/` and
compile it for AArch64 with:

```bash
aarch64-linux-gnu-gcc -march=armv8-a -c lib/sysy_runtime.c -o build/libsysy_runtime.o
aarch64-linux-gnu-ar rcs build/libsysy_runtime.a build/libsysy_runtime.o
```

