# 性能覆盖与优化映射表

日期：2026-05-06（更新）

## 当前快照

当前稳定基线（默认 `-O1`）：

- 完整功能：`140/140 passed in 303.3s`
- 完整性能：`57/60 passed in 743.4s`
- 性能报告：`build/perf-work/performance_report.md`

GCC `-O2` 基线（2026-05-05 重跑）：

- 完整性能：`60/60 passed in 169.5s`
- 基线报告：`build/o2-baseline/full.md`
- 详细 CSV：`build/o2-baseline/full.csv`
- `expected_status=MISMATCH` 的 5 个样例：
  - `h-10-02/03`：浮点末位存在细微差异
  - `h-4-01/02/03`：样例源码已注明存在 UB 风险
- 对性能基线而言，以上 5 个样例仍保留 `O2` 运行时间，`expected_status` 只作为附注，不阻塞对照表生成

Phase 4 实验向量化路径（`-O1 --experimental-core-ir`）：

- 完整功能：`140/140 passed in 297.6s`
- 完整性能：`60/60 passed in 427.3s`
- 性能对照报告：`build/perf-vs-o2/full_coreir.md`
- 详细 CSV：`build/perf-vs-o2/full_coreir.csv`
- `O2` 对照几何平均相对分数：`40.19`
- `many_mat_cal-*`：已从 `RUN_TIMEOUT 300s` 降到约 `36.9s ~ 38.6s`，且整体快于当前 `O2` 基线
- 代表 spot check：
  - `transpose0`: `8083.7ms`（默认 `-O1`） vs `8086.3ms`（`--core-ir`）
  - `conv2d-1`: `2207.3ms`（默认 `-O1`） vs `2125.1ms`（`--core-ir`）
- 当前结论：Phase 4 路径已经打通公开性能集 `60/60`；默认 `-O1` 是否切到这一路径，接下来主要取决于剩余高倍率家族的继续优化情况

最新的逐样例时间和 `ours/O2` 倍数以生成报告为准，不再手工维护到本页的每一行表格里：

- `build/o2-baseline/full.md`
- `build/perf-vs-o2/full_coreir.md`

## 评测工作流

1. 先采一轮 GCC `-O2` 基线：
   - `python3 tests/collect_o2_baseline.py --cases ... --runtime ... --report ./build/o2-baseline/full`
2. 再跑自己的版本并加载基线：
   - `python3 tests/run_performance.py --compiler ... --cases ... --runtime ... --opt --core-ir --o2-baseline ./build/o2-baseline/full.csv --report ./build/perf-vs-o2/full_coreir`
3. 做针对性迭代时：
   - 如果想启用“同家族超时后跳过后续样例”，使用 `--jobs 1`
   - 如果想压缩 wall time，使用并行 `--jobs > 1`，此时跳过逻辑自动关闭

## 当前优化优先级

按“先超时，再看倍数，再看绝对时间”排序，当前家族优先级如下：

已完成：

- `many_mat_cal`
  - 已修复，3/3 通过，家族总比值约 `0.80x`

当前继续优化顺序：

1. `crc`
   - 3/3 通过，但家族总比值约 `7.52x`
2. `h-4`
   - 家族总比值约 `5.72x`
3. `01_mm`
   - 家族总比值约 `5.02x`
4. `h-1`
   - 家族总比值约 `4.87x`，且绝对时间非常高
5. `h-5`、`sl`、`huffman`
   - 倍数和绝对时间都仍然偏高

## 本阶段新增优化能力

| 优化能力 | 状态 | 说明 |
|---|---|---|
| IR 代数化简 | 已覆盖 | `ir_rewrite.cpp`：neg(neg(x))→x、(x+C1)+C2→x+(C1+C2) 等 |
| AArch64 Peephole | 已覆盖 | `a64_peephole.cpp`：冗余 mov 消除、str+ldr 合并、stp 配对 |
| 位运算 IR 支持 | 已覆盖 | And/Or/Xor/Shl/Shr 操作码 + 后端代码生成 |
| Mem2Reg 批量数据流 | 已覆盖 | O(n^2)→O(n) 性能改进，消除大函数守卫 |
| 支配分析 | 框架就绪 | 可复用 API：computeDominators/computeIDom/dominates |
| 循环分析 | 框架就绪 | 可复用 API：collectNaturalLoops/dedicatedPreheader |
| 活跃性分析 | 框架就绪 | 可复用 API：computeLiveness/buildLiveIntervals |
| 归纳变量 | 框架就绪 | 可复用 API：findInductionVars/computeGEPStride |
| 循环向量化 | 实验可用 | `hir/vectorize.cpp`：功能已过 `140/140`，通过 `--experimental-core-ir` 单独验证 |
| 重复只读归约外提 | 已覆盖 | `rewrite/repeated_reduction.cpp`：将“重复 R 次的只读二维求和”改写为“求和一次再乘 R” |
| 数组地址递推 | 已实现/禁用 | 等待完整寄存器分配 |
| 尾递归消除 | 已实现/禁用 | 等待更好代价模型 |
| 位运算语义识别 | 已实现/禁用 | 等待更多测试 |

## 性能样例覆盖表

| 样例 | 考察重点 | 当前覆盖 | 状态 | 最新 run_ms |
|---|---|---|---|---:|
| `01_mm1` | 矩阵乘、数组地址、循环变量 | Mem2Reg、寄存器化、LICM | PASS | `38053.6` |
| `01_mm2` | 矩阵乘、数组地址、循环变量 | Mem2Reg、寄存器化、LICM | PASS | `38414.4` |
| `01_mm3` | 矩阵乘、数组地址、循环变量 | Mem2Reg、寄存器化、LICM | PASS | `38621.3` |
| `03_sort1` | 分支、数组访问、标量循环 | CFG/CSE/Mem2Reg | PASS | `5571.8` |
| `03_sort2` | 分支、数组访问、标量循环 | CFG/CSE/Mem2Reg | PASS | `293.5` |
| `03_sort3` | 分支、数组访问、标量循环 | CFG/CSE/Mem2Reg | PASS | `907.7` |
| `conv2d-1` | 卷积、嵌套循环、地址计算 | LICM/寄存器化 | PASS | `2062.1` |
| `conv2d-2` | 卷积、嵌套循环、地址计算 | LICM/寄存器化 | PASS | `562.9` |
| `conv2d-3` | 卷积、嵌套循环、地址计算 | LICM/寄存器化 | PASS | `238.5` |
| `crc1` | 整数循环、模拟位运算 | 强度削减，位运算识别未启用 | PASS | `271.8` |
| `crc2` | 整数循环、模拟位运算 | 强度削减，位运算识别未启用 | PASS | `261.1` |
| `crc3` | 整数循环、模拟位运算 | 强度削减，位运算识别未启用 | PASS | `283.5` |
| `crypto-1` | 小函数、整数算术、位运算 | 小函数内联 | PASS | `694.3` |
| `crypto-2` | 小函数、整数算术、位运算 | 小函数内联 | PASS | `471.5` |
| `crypto-3` | 小函数、整数算术、位运算 | 小函数内联 | PASS | `279.3` |
| `fft0` | float、数组、循环 | 基础优化覆盖 | PASS | `15329.2` |
| `fft1` | float、数组、循环 | 基础优化覆盖 | PASS | `32326.7` |
| `fft2` | float、数组、循环 | 基础优化覆盖 | PASS | `106.9` |
| `h-1-01` | 递归/深调用/整数循环 | 尾递归消除已禁用 | PASS | `166044.7` |
| `h-1-02` | 递归/深调用/整数循环 | 尾递归消除已禁用 | PASS | `14894.2` |
| `h-1-03` | 递归/深调用/整数循环 | 尾递归消除已禁用 | PASS | `80939.8` |
| `h-4-01` | 综合循环和数组 | 基础优化 + 寄存器化 | PASS | `10085.1` |
| `h-4-02` | 综合循环和数组 | 基础优化 + 寄存器化 | PASS | `36078.6` |
| `h-4-03` | 综合循环和数组 | 基础优化 + 寄存器化 | PASS | `66461.9` |
| `h-5-01` | 综合循环和数组 | 基础优化 + 寄存器化 | PASS | `26847.4` |
| `h-5-02` | 综合循环和数组 | 基础优化 + 寄存器化 | PASS | `27511.1` |
| `h-5-03` | 综合循环和数组 | 基础优化 + 寄存器化 | PASS | `26367.0` |
| `h-8-01` | 大输入数组/隐藏压力 | 基础优化 | PASS | `20429.2` |
| `h-8-02` | 大输入数组/隐藏压力 | 基础优化 | PASS | `19354.1` |
| `h-8-03` | 大输入数组/隐藏压力 | 基础优化 | PASS | `19731.0` |
| `h-9-01` | 小规模隐藏样例 | 当前优化足够 | PASS | `43.1` |
| `h-9-02` | 小规模隐藏样例 | 当前优化足够 | PASS | `41.8` |
| `h-9-03` | 小规模隐藏样例 | 当前优化足够 | PASS | `35.9` |
| `h-10-01` | 小规模隐藏样例 | 当前优化足够 | PASS | `175.9` |
| `h-10-02` | 小规模隐藏样例 | 当前优化足够 | PASS | `277.6` |
| `h-10-03` | 小规模隐藏样例 | 当前优化足够 | PASS | `439.1` |
| `huffman-01` | 高频小函数、逐 bit 模拟 | 小函数内联 | PASS | `258209.5` |
| `huffman-02` | 高频小函数、逐 bit 模拟 | 小函数内联 | PASS | `257351.2` |
| `huffman-03` | 高频小函数、逐 bit 模拟 | 小函数内联 | PASS | `256905.9` |
| `knapsack_naive-1` | DP/整数循环 | Mem2Reg/CSE/寄存器化 | PASS | `2273.2` |
| `knapsack_naive-2` | DP/整数循环 | Mem2Reg/CSE/寄存器化 | PASS | `2103.6` |
| `knapsack_naive-3` | DP/整数循环 | Mem2Reg/CSE/寄存器化 | PASS | `2429.5` |
| `many_mat_cal-1` | 多轮矩阵、归约、地址递推 | 重复只读归约外提已覆盖；地址递推仍未覆盖 | PASS | `36948.5` |
| `many_mat_cal-2` | 多轮矩阵、归约、地址递推 | 重复只读归约外提已覆盖；地址递推仍未覆盖 | PASS | `38018.4` |
| `many_mat_cal-3` | 多轮矩阵、归约、地址递推 | 重复只读归约外提已覆盖；地址递推仍未覆盖 | PASS | `38589.5` |
| `matmul1` | 矩阵乘、数组地址 | LICM/寄存器化 | PASS | `40617.4` |
| `matmul2` | 矩阵乘、数组地址 | LICM/寄存器化 | PASS | `35334.9` |
| `matmul3` | 矩阵乘、数组地址 | LICM/寄存器化 | PASS | `37963.8` |
| `optimization_scheduling1` | 调度/依赖链 | 当前可过 | PASS | `31.7` |
| `optimization_scheduling2` | 调度/依赖链 | 当前可过 | PASS | `29.7` |
| `optimization_scheduling3` | 调度/依赖链 | 当前可过 | PASS | `29.6` |
| `shuffle0` | 小循环、数组、函数调用 | CFG 合并、寄存器化、小函数内联 | PASS | `4855.2` |
| `shuffle1` | 小循环、数组、函数调用 | CFG 合并、寄存器化、小函数内联 | PASS | `3991.0` |
| `shuffle2` | 小循环、数组、函数调用 | CFG 合并、寄存器化、小函数内联 | PASS | `574.6` |
| `sl1` | stencil/stream、数组地址 | LICM/寄存器化 | PASS | `26677.1` |
| `sl2` | stencil/stream、数组地址 | LICM/寄存器化 | PASS | `8135.0` |
| `sl3` | stencil/stream、数组地址 | LICM/寄存器化 | PASS | `3303.6` |
| `transpose0` | 矩阵转置、数组地址 | LICM/寄存器化 | PASS | `8753.7` |
| `transpose1` | 矩阵转置、数组地址 | LICM/寄存器化 | PASS | `13862.2` |
| `transpose2` | 矩阵转置、数组地址 | LICM/寄存器化 | PASS | `14855.1` |

## 下一步覆盖计划

1. `huffman-*`、`crc*`、`crypto-*`
   - 位运算语义识别已实现（`rewrite/bit_patterns.cpp`），需要更多测试后启用。
   - 目标是把可证明等价的循环替换为 `and/or/eor` 等 AArch64 原生指令。

2. `h-1-*`
   - 尾递归消除已实现（`hir/tail_recursion.cpp`），需要改进代价模型后启用。
   - 当前版本通过 store 更新参数，在受限寄存器下不优于调用。

3. `01_mm`、`matmul`、`sl`、`transpose`
   - 需要重新推进数组地址递推/LSR，减少三重循环和访存密集循环中的地址计算与 spill。

4. 全品类
   - 实现完整线性扫描寄存器分配取代当前保守固定寄存器分配。
   - 用新的 `tests/run_performance.py --core-ir` / `tests/compare_o2.py --core-ir` 对 Phase 4 路径跑完整 sweep，再决定是否默认并入 `-O1`。
