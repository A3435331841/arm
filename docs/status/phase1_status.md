# Phase 1 Status

Date: 2026-05-03

## Scope

Phase 1 implements a conservative direct SysY2022-to-AArch64 compiler:

```text
SysY source -> Lexer -> Parser -> AST -> AArch64 assembly
```

It reuses the RISC-V frontend structure and replaces the backend, runtime
build target, and test runner defaults with AArch64/ARMv8-A equivalents.

## Public ARM Cases

Detected local case directories:

```text
../reference/方案探讨/2026初赛ARM赛道功能用例
../reference/方案探讨/2026初赛ARM赛道性能用例
```

Counts observed from the workspace:

- Functional `.sy`: 140
- Performance `.sy`: 60

## Toolchain Status

Checked commands:

- `aarch64-linux-gnu-gcc`
- `aarch64-linux-gnu-ar`
- `qemu-aarch64`

Current PATH result:

- `qemu-aarch64`: available at `/usr/bin/qemu-aarch64`
- `aarch64-linux-gnu-gcc`: available at `/usr/bin/aarch64-linux-gnu-gcc`
- `aarch64-linux-gnu-ar`: available at `/usr/bin/aarch64-linux-gnu-ar`

The cross compiler was installed after the initial scaffold was created.

## Build

Verified build commands:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
```

Build outputs:

- `build/compiler`
- `build/libsysy_runtime.a`

## Public Functional Tests

Command without optimization flag:

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a
```

Result:

- `functional`: 100/100 passed
- `h_functional`: 40/40 passed
- Total: 140/140 passed
- Time: 257.8s

Command with `-O1` accepted by the compiler:

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt
```

Result:

- `functional`: 100/100 passed
- `h_functional`: 40/40 passed
- Total: 140/140 passed
- Time: 249.0s

## Current Architecture

- `src/main.cpp`: command line entry; calls lexer, parser, AArch64 backend.
- `src/frontend/`: SysY2022 lexer, parser, AST definitions.
- `src/backend/aarch64_codegen.h/.cpp`: direct AST-to-AArch64 assembly emitter.
- `lib/sysy_runtime.c`: SysY runtime compiled for AArch64.
- `tests/run_functional.py`: ARM functional regression runner.

## Remaining TODO

- Establish performance-test baseline for the 60 public ARM performance cases.
- Add CoreIR/HIR only after preserving 140/140 functional correctness.
- Implement real `-O1` optimizations; currently `-O1` is accepted but does not
  enable extra optimization passes.
