# Tests

ARM defaults:

```text
gcc:  aarch64-linux-gnu-gcc
qemu: qemu-aarch64
```

Public ARM cases are currently under:

```text
../reference/方案探讨/2026初赛ARM赛道功能用例
../reference/方案探讨/2026初赛ARM赛道性能用例
```

功能测试：

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a
```

性能正确性和计时：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --o2-baseline ./build/o2-baseline/full.csv \
  --run-timeout 300 \
  --jobs 4 \
  --report ./build/perf-work/full_performance_parallel_300s
```

说明：

- `--jobs` 可以并行跑性能样例，用来缩短 wall time。
- `--skip-family-timeout` 默认开启，但只在 `--jobs 1` 时生效；某个家族一旦出现 `RUN_TIMEOUT`，同家族后续样例会标记为 `SKIPPED_FAMILY_TIMEOUT`，避免浪费时间。
- `--run-timeout` 可以拉长单样例运行时间，区分“错误输出”和“只是很慢”。
- `--o2-baseline` 可以直接把 O2 运行时间、`ours/O2` 倍数和相对分数写进报告。
- 当前 Phase 4 全量对比报告是 `build/perf-vs-o2/full_coreir.md`，GCC `-O2` 基线报告是 `build/o2-baseline/full.md`。
- 当前 Phase 4 最新全量结果是 `60/60 passed in 427.3s`，`O2` 对照几何平均相对分数 `40.19`。
- `many_mat_cal-1/2/3` 已脱离超时，当前约 `36.9s ~ 38.6s`，且快于当前 O2 基线。

先采一轮 GCC `-O2` 基线：

```bash
python3 tests/collect_o2_baseline.py \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --run-timeout 300 \
  --jobs 4 \
  --report ./build/o2-baseline/full
```

再跑自己的版本并写入对照列：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --core-ir \
  --o2-baseline ./build/o2-baseline/full.csv \
  --run-timeout 300 \
  --jobs 4 \
  --report ./build/perf-vs-o2/full_coreir
```

`compare_o2.py` 仍保留给小范围 spot check；完整基线和持续对照统一走上面这两条命令。
