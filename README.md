# compiler2026-arm

SysY2026 preliminary ARM track project scaffold.

Target:

- Source language: SysY2026 preliminary round, currently SysY2022 grammar.
- Target assembly: 64-bit AArch64, Armv8-A.
- Required compiler command:

```bash
compiler -S -o testcase.s testcase.sy
compiler -S -o testcase.s testcase.sy -O1
```

## Current State

Phase 1 is implemented. Phase 2 has enabled the CoreIR `-O1` path, basic
optimization passes, a CoreIR AArch64 backend, and performance/O2 comparison
tools. This directory is a clean ARM project, intentionally separate from
`../compiler2026-riscv` so the verified RISC-V baseline is not polluted.

Current implementation without `-O1`:

```text
SysY source -> Lexer -> Parser -> AST -> direct AArch64 assembly
```

Current implementation with `-O1`:

```text
SysY source -> Lexer -> Parser -> AST -> CoreIR -> CoreIR optimizations -> AArch64 assembly
```

`--experimental-core-ir` is accepted as the Phase 4 validation switch for the
experimental loop-vectorization path. `--no-core-ir-opt` is kept as an
internal comparison switch. The default `-O1` path remains the stable Phase 3
baseline; the Phase 4 vectorization path is functionally verified but is not
yet promoted to default pending a broader performance sweep.

Public ARM functional result recorded on 2026-05-06:

- without `-O1`: Phase 1 path previously verified 140/140
- with `-O1`: 140/140 passed in 303.3s
- with `-O1 --experimental-core-ir`: 140/140 passed in 320.7s

Public ARM performance result recorded on 2026-05-06:

- GCC `-O2` full 60-case baseline: `60/60 passed in 169.5s`
- baseline report: `build/o2-baseline/full.md`
- `-O1 --experimental-core-ir`, `--run-timeout 300`, `--jobs 4`: `60/60 passed in 427.3s`
- O2 comparison report: `build/perf-vs-o2/full_coreir.md`
- geomean relative score vs `-O2`: `40.19`
- `many_mat_cal-1/2/3` are no longer timeout cases; current run time is about `36.9s ~ 38.6s`, faster than the recorded `-O2` baseline for that family
- representative sequential spot checks:
  - `transpose0`: `8083.7ms` (`-O1`) vs `8086.3ms` (`-O1 --experimental-core-ir`)
  - `conv2d-1`: `2207.3ms` (`-O1`) vs `2125.1ms` (`-O1 --experimental-core-ir`)
- the Phase 4 path remains behind `--experimental-core-ir` for now, but the
  public performance suite itself is already fully passing

## Build

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
```

Outputs:

- `build/compiler`
- `build/libsysy_runtime.a`

## Test

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a
```

Performance correctness and timing:

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --o2-baseline ./build/o2-baseline/full.csv
```

Phase 4 experimental vectorization path:

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --core-ir
```

GCC `-O2` baseline:

```bash
python3 tests/collect_o2_baseline.py \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --report ./build/o2-baseline/full
```

## Document Map

| File | Purpose |
|------|---------|
| `docs/spec/题目.md` | ARM track requirements extracted from the provided statement |
| `docs/roadmap/00_项目总览.md` | Overall architecture, phases, test scope, submission risks |
| `docs/roadmap/01_A_前端施工手册.md` | Frontend tasks and Phase 1 acceptance criteria |
| `docs/roadmap/02_B_IR核心施工手册.md` | IR roadmap and AST/backend contracts |
| `docs/roadmap/03_C_优化施工手册.md` | Optimization roadmap and conservative rules |
| `docs/roadmap/04_D_后端施工手册.md` | AArch64 backend implementation plan |
| `docs/roadmap/05_优化策略总表.md` | Optimization priorities by benchmark category |
| `docs/roadmap/06_全阶段计划.md` | Timeline, ownership, verification checklist |
| `docs/status/phase1_status.md` | Phase 1 status and toolchain notes |
| `docs/status/phase2_status.md` | Phase 2 final status, tests, remaining risks |
| `docs/status/phase3_status.md` | Phase 3 implementation status and latest verification |
| `docs/status/phase4_status.md` | Phase 4 vectorization status, validation results, remaining promotion gate |
| `docs/status/performance_coverage.md` | Per-benchmark optimization coverage and O2 comparison matrix |
| `docs/prompts/phase1_ai_prompt.md` | Detailed Phase 1 AI execution prompt |
| `docs/prompts/phase2_ai_prompt.md` | Detailed Phase 2 AI execution prompt |
| `docs/prompts/phase3_ai_prompt.md` | Detailed Phase 3 AI execution prompt |
| `docs/prompts/phase4_ai_prompt.md` | Detailed Phase 4 AI execution prompt |
| `docs/prompts/phase4_handoff_prompt.md` | Phase 4 continuation / handoff prompt |

## Important Submission Rule

Do not submit the workspace root. The contest builder scans source files and
requires exactly one `main` function. Submit a clean project directory like
this one after implementation, without `archive/`, `reference/`, old builds, or
other teams' source code.
