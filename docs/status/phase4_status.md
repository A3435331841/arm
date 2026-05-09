# 第四阶段状态汇总

日期：2026-05-05（更新）

## 当前结论

第四阶段的 NEON 向量化路径已经从“有正确性阻塞”推进到“功能完整可验证”：

- 默认 `-O1` 基线：`140/140 passed in 303.3s`
- `-O1 --experimental-core-ir`（启用 Phase 4 向量化路径）：`140/140 passed in 297.6s`

当前实现仍保留在 `--experimental-core-ir` 后面，不默认并入 `-O1`。现在完整 60 个性能样例已经重跑过一遍，结果仍然是 `57/60`，瓶颈继续集中在 `many_mat_cal-1/2/3`，因此默认路径没有理由切换。

## 本阶段修复的关键问题

### 1. CFG 变换后的 Phi 悬挂前驱

文件：`src/core_ir/passes/passes.cpp`

修复内容：

- 新增 `repairPhiIncoming()`，在 `lowerPhiToEdgeStores()` 前按实际 CFG 修正 Phi incoming
- `simplifyCFG()` 在折叠常量分支、删除死块时同步移除失效 Phi incoming
- `mergeLinearBlocks()` 在删除中间块前，把后继块的 Phi 前驱从旧块改到合并后的块

影响：

- 修复了 `functional/21_if_test2.sy` 的编译期崩溃
- 修复了短路/分支类样例中由脏 Phi lowering 导致的错误行为

### 2. “比较结果既要存值、又要参与分支”时的后端降级错误

文件：`src/core_ir/backend/ir_to_aarch64.cpp`

问题：

- `genCondBr()` 之前会对任意 `ICmp` / `FCmp` 直接重发 `cmp + b.xx`
- 当同一个 compare 结果已经被 `genICmp()` 物化成布尔值后，`genCondBr()` 再次直降会复用被覆盖的寄存器，分支条件错误

修复：

- 只有 `branch-only compare` 才走直接 compare+branch
- 其他 mixed-use compare 统一走“加载布尔值，再 `cmp w0, #0`”路径

影响：

- 修复了 `functional/51_short_circuit3.sy`
- 修复了 `h_functional/28_side_effect2.sy`

### 3. 向量化错误地广播了不可向量化的标量 load

文件：`src/hir/vectorize.cpp`

问题：

- 某些循环里，store 值的数据流会追溯到 loop-local scalar load
- 这些 load 本身并不满足当前向量 load 模式，但旧代码会把它们当成普通标量 `splat` 到向量里，导致结果错误

修复：

- 若向量化子图中出现 loop-local `Load`，但该 load 不在 `memOps.loads` 的可向量化集合里，则直接放弃本次向量化

影响：

- 修复了 `functional/87_many_params.sy` 在实验向量化路径下的错误结果

### 4. 调试输出清理

文件：`src/hir/vectorize.cpp`

修复内容：

- 去掉运行时 `std::cerr` 调试输出
- 默认编译不再向 stderr 打印向量化拒绝原因

## Phase 4 现状

### 已完成

- 向量 IR 类型/操作码：`VAdd/VSub/VMul/VDiv/VFMA/VLoad/VStore/VSplat/VExtract`
- AArch64 NEON 代码生成
- 循环向量化分析和保守变换框架
- 向量化路径的完整功能回归
- 性能/O2 对比脚本增加 `--core-ir` 开关，便于独立验证实验路径

### 仍保持保守的部分

- 默认 `-O1` 仍走稳定 Phase 3 基线，不默认打开向量化
- `array_recurrence`、`tail_recursion`、`bit_patterns` 仍未重新启用
- `many_mat_cal-*` 的完整性能冲刺还没有在这一版上做最终 sweep

## 当前验证结果

### 标准 `-O1`

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ./testcases/functional \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --work-dir ./build/test-work-o1-full
```

结果：

```text
140/140 passed in 303.3s
```

### 实验向量化路径

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ./testcases/functional \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --core-ir \
  --work-dir ./build/test-work-exp-full-2
```

结果：

```text
140/140 passed in 297.6s
```

### 代表性能 spot check

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ./testcases/performance \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --filter transpose0

python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ./testcases/performance \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --core-ir \
  --filter transpose0
```

```text
transpose0: 8083.7ms (-O1) vs 8086.3ms (-O1 --experimental-core-ir)
conv2d-1:   2207.3ms (-O1) vs 2125.1ms (-O1 --experimental-core-ir)
```

结论：

- 这版向量化路径已经功能稳定
- 代表样例上能看到“基本持平 / 小幅提升”
- 完整 60 样例 sweep 结果为 `57/60 passed in 708.6s`
- 剩余失败仍是 `many_mat_cal-1/2/3` 三个 `RUN_TIMEOUT 300s`
- 因此暂不默认打开，后续应继续围绕 `many_mat_cal` 的循环归约/地址递推/寄存器压力问题做针对性优化

### 实验向量化路径完整性能 sweep

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --core-ir \
  --run-timeout 300 \
  --jobs 4 \
  --work-dir ./build/perf-phase4-full-coreir \
  --report ./build/perf-phase4-full-coreir/report
```

结果：

```text
57/60 passed in 708.6s
Total compile_ms: 3573.3
Total link_ms: 114011.1
Total run_ms: 2430846.4
```

未通过项：

| 样例 | 状态 | 结论 |
|---|---|---|
| `many_mat_cal-1` | `RUN_TIMEOUT 300s` | 真实性能超时 |
| `many_mat_cal-2` | `RUN_TIMEOUT 300s` | 真实性能超时 |
| `many_mat_cal-3` | `RUN_TIMEOUT 300s` | 真实性能超时 |

## 下一步建议

1. 用新的 `tests/run_performance.py --core-ir` 跑完整 60 样例 sweep
2. 为向量化增加更明确的收益判定，避免低收益循环白做 strip-mining
3. 先在矩阵/卷积/stencil 类样例上补更强的 load/store 识别，再考虑默认并入 `-O1`
