# Phase 4 接力 Prompt：O2 差距收敛专项（2026-05-06 本地最新快照）

你现在接手的是 `compiler2026-arm/` 的 ARM 性能冲刺工作。你的唯一核心目标不是“继续随便优化”，而是：

**把当前公开性能样例中所有 `ours/O2 > 2` 的样例继续压低，直到全部满足 `ours/O2 < 2`，否则不要停。**

这不是泛泛而谈的调优任务，而是一个以最新本地报告为准、以结果收敛为验收标准的闭环任务。你必须先基于最新本地证据确认现状，再逐类定位瓶颈，再做硬件感知优化，再逐样例把关。

---

## 0. 先说清楚：什么是“最新事实”

当以下文件与仓库里其他旧文档结论冲突时，**一律以这里为准**：

- `build/perf-work/full_20260506_current/report.md`
- `build/perf-work/full_20260506_current/report.csv`
- `build/perf-work/full_20260506_current/report_with_gap.csv`
- `build/perf-work/full_20260506_current/slow_cases_sorted.csv`
- `build/perf-work/full_20260506_current/family_summary_vs_prev.csv`
- `build/perf-work/full_20260506_current/compare_vs_full_after_astopt.csv`

原因：`docs/status/*.md` 和旧 prompt 里有 2026-05-05 之前的状态，已经落后于这次本地最新 sweep。

---

## 1. 你的绝对目标

你必须同时满足以下条件，缺一不可：

1. `140/140` 功能测试保持通过。
2. `60/60` 公开性能样例保持通过。
3. `report_with_gap.csv` 中所有样例都满足 `ratio_vs_o2 < 2.0`。
4. 不允许通过样例名、函数名、输入内容、输出文件、特定循环常数等做任何形式的特判。
5. 不允许为了追一个样例把已经优于 O2 的样例搞退化到很差。

你的停止条件只有一个：

**重新跑出最新性能报告，并确认 `report_with_gap.csv` 里没有任何一行 `ratio_vs_o2 >= 2.0`。**

如果没做到，就继续做。

---

## 2. 工作边界

只在 `compiler2026-arm/` 内工作。

不要修改：

- `../reference/`
- `../archive/`
- `../compiler2026-riscv/`
- 任何公开测试样例源码

不要做：

- 按测试名优化
- 按函数名识别 benchmark
- 读 `.out` 或 `.actual` 反推出答案
- 修改 benchmark 脚本的计时口径来“做漂亮结果”
- 静默回退到无优化路径

允许做的只能是**通用编译优化**、**通用后端优化**、**通用硬件感知优化**。

---

## 3. 进入代码前必须读的文件

### 3.1 最新本地结果目录，必须完整查看

先完整理解：

- `build/perf-work/full_20260506_current/report.md`
- `build/perf-work/full_20260506_current/report.csv`
- `build/perf-work/full_20260506_current/report_with_gap.csv`
- `build/perf-work/full_20260506_current/slow_cases_sorted.csv`
- `build/perf-work/full_20260506_current/family_summary_vs_prev.csv`
- `build/perf-work/full_20260506_current/compare_vs_full_after_astopt.csv`

然后知道这个目录下还有每个样例当前生成产物：

- `build/perf-work/full_20260506_current/performance_*/<case>.s`
- `build/perf-work/full_20260506_current/performance_*/<case>.elf`
- `build/perf-work/full_20260506_current/performance_*/<case>.actual`

这些 `.s` 是**当前版本真实生成汇编快照**，是你做后端诊断和“当前代码到底在干什么”的一手证据。

### 3.2 ARM 工程内的状态和路线文档，必须读

- `README.md`
- `tests/README.md`
- `docs/status/phase2_status.md`
- `docs/status/phase3_status.md`
- `docs/status/phase4_status.md`
- `docs/status/performance_coverage.md`
- `docs/roadmap/05_优化策略总表.md`
- `docs/roadmap/06_全阶段计划.md`
- `docs/prompts/phase4_ai_prompt.md`
- `docs/prompts/phase4_handoff_prompt.md`

### 3.3 根目录的外部优化材料，必须纳入参考

以下材料不是摆设，你必须把它们当作可执行的优化候选池：

- `../arm.md`
- `../硬件级优化.txt`
- `../华为优化方案.txt`
- `../扩展阅读.txt`

`../arm2.md` 是历史对话整理，可选读；若其中方案与最新代码冲突，以当前代码和最新报告为准。

### 3.4 必看的源码入口

- `src/main.cpp`
- `src/core_ir/ir/core_ir.h`
- `src/core_ir/ir/core_ir.cpp`
- `src/core_ir/passes/passes.cpp`
- `src/core_ir/backend/ir_to_aarch64.cpp`
- `src/rewrite/ir_rewrite.cpp`
- `src/rewrite/a64_peephole.cpp`
- `src/rewrite/bit_patterns.cpp`
- `src/hir/vectorize.cpp`
- `src/hir/array_recurrence.cpp`
- `src/hir/tail_recursion.cpp`
- `src/analysis/dominators.cpp`
- `src/analysis/loop_info.cpp`
- `src/analysis/induction_var.cpp`
- `src/analysis/liveness.cpp`

在读完这些之前，不要急着写代码。

---

## 4. 当前最新本地快照，你必须复述给自己

来自 `build/perf-work/full_20260506_current/report.md`：

- `60/60 passed`
- `wall_s: 247.2`
- `total_run_ms: 808585.4`
- `comparable_vs_o2: 60/60`
- `geomean_relative_score: 53.46`

这意味着：

1. 当前版本已经不是“跑不通”的问题，而是**高倍率尾部样例还没收口**。
2. 相比前一版，许多大样例已经明显下降，但还没有达到你这次的终极目标。
3. 接下来的工作重点不是广撒网，而是**围绕剩余 `ratio>=2` 的 27 个样例做系统性收敛**。

---

## 5. 当前未达标样例清单，必须精确盯住

以下 27 个样例在最新 `report_with_gap.csv` 中仍然 `ratio_vs_o2 > 2`：

| case | family | run_ms | o2_run_ms | ours/O2 | score |
|---|---|---:|---:|---:|---:|
| `performance/01_mm1.sy` | `01_mm` | 27253.0 | 5793.8 | 4.7038 | 21.26 |
| `performance/01_mm2.sy` | `01_mm` | 27235.5 | 5755.8 | 4.7319 | 21.13 |
| `performance/01_mm3.sy` | `01_mm` | 27287.7 | 5736.6 | 4.7568 | 21.02 |
| `performance/03_sort3.sy` | `03_sort` | 703.8 | 304.5 | 2.3117 | 43.26 |
| `performance/crypto-1.sy` | `crypto` | 610.6 | 130.6 | 4.6756 | 21.39 |
| `performance/crypto-2.sy` | `crypto` | 443.5 | 107.2 | 4.1373 | 24.17 |
| `performance/crypto-3.sy` | `crypto` | 281.9 | 73.5 | 3.8358 | 26.07 |
| `performance/h-1-01.sy` | `h-1` | 66989.3 | 33087.9 | 2.0246 | 49.39 |
| `performance/h-1-03.sy` | `h-1` | 31968.7 | 14907.2 | 2.1445 | 46.63 |
| `performance/h-4-01.sy` | `h-4` | 9116.6 | 1771.6 | 5.1461 | 19.43 |
| `performance/h-4-02.sy` | `h-4` | 30801.7 | 5266.9 | 5.8482 | 17.10 |
| `performance/h-4-03.sy` | `h-4` | 55961.5 | 9560.9 | 5.8532 | 17.08 |
| `performance/h-5-01.sy` | `h-5` | 23684.9 | 5044.1 | 4.6956 | 21.30 |
| `performance/h-5-02.sy` | `h-5` | 23397.7 | 4679.2 | 5.0004 | 20.00 |
| `performance/h-5-03.sy` | `h-5` | 22610.6 | 6019.1 | 3.7564 | 26.62 |
| `performance/h-8-01.sy` | `h-8` | 17651.7 | 6311.9 | 2.7966 | 35.76 |
| `performance/h-8-02.sy` | `h-8` | 17573.7 | 5878.8 | 2.9893 | 33.45 |
| `performance/h-8-03.sy` | `h-8` | 17907.4 | 5232.7 | 3.4222 | 29.22 |
| `performance/matmul1.sy` | `matmul` | 38115.3 | 12962.3 | 2.9405 | 34.01 |
| `performance/matmul2.sy` | `matmul` | 38296.2 | 12725.5 | 3.0094 | 33.23 |
| `performance/matmul3.sy` | `matmul` | 38710.0 | 12021.5 | 3.2201 | 31.06 |
| `performance/sl1.sy` | `sl` | 24682.1 | 5077.6 | 4.8610 | 20.57 |
| `performance/sl2.sy` | `sl` | 8229.7 | 2250.1 | 3.6574 | 27.34 |
| `performance/sl3.sy` | `sl` | 3062.4 | 639.0 | 4.7928 | 20.86 |
| `performance/transpose0.sy` | `transpose` | 7135.0 | 1689.5 | 4.2232 | 23.68 |
| `performance/transpose1.sy` | `transpose` | 10209.8 | 2662.1 | 3.8352 | 26.07 |
| `performance/transpose2.sy` | `transpose` | 11667.2 | 3634.7 | 3.2099 | 31.15 |

这 27 个样例就是你的主战场。

---

## 6. 当前优先级，不要凭感觉乱修

按“总绝对差距大 + 家族全体失守 + 典型模式可复用”排序，建议这样推进：

### 第一优先级：矩阵/数组重访存家族

- `h-4`
- `matmul`
- `01_mm`
- `h-5`
- `sl`
- `transpose`
- `h-8`

原因：

- 它们占了最大的总绝对时间差。
- 它们高度疑似共享同一类结构性问题：
  - 地址计算太重
  - spill 太多
  - load/store 密度太高
  - 循环级优化不够
  - AArch64 addressing mode 没吃满
  - NEON 没真正落到热点循环上，或者收益被额外标量维护代码吃掉

### 第二优先级：位运算/整数密集家族

- `crypto`
- `03_sort3`

原因：

- 绝对运行时间不算最大，但倍率很差。
- 很可能是：
  - 位运算语义识别未启用或不完整
  - 小函数调用/参数搬运过多
  - 分支化代码本可改写为无分支/选择指令
  - 常量模式、移位与掩码没有充分降成 AArch64 原生指令

### 第三优先级：递归/深调用家族

- `h-1-01`
- `h-1-03`

原因：

- 它们已经接近线，但还没过 `2.0`。
- 这是“容易靠正确的通用优化拿下”的家族，重点关注：
  - 尾递归消除是否可以安全重启
  - 小函数内联/调用约定开销
  - 局部栈帧与寄存器保存恢复是否过重

---

## 7. 同时要保护的样例

下面这些已经很好，甚至优于 O2，不要在大改后把它们打坏：

- `huffman-*`
- `many_mat_cal-*`
- `h-9-*`
- `optimization_scheduling1`
- `shuffle1`
- `shuffle2`

另外，这些虽然已经 `<2`，但很接近警戒线，要作为回归 watchlist：

- `fft1`：`1.9004`
- `h-1-02`：`1.8872`
- `fft0`：`1.7853`
- `conv2d-1`：`1.7422`
- `03_sort1`：`1.7596`
- `optimization_scheduling2`：`1.7181`

目标不是只把 27 个拉下来，而是要让整个报告稳定地站在 `<2` 的安全侧。

---

## 8. 硬件平台事实，所有优化必须服从它

目标板是：

- CPU：`XCZU15EG ARM Cortex-A53 MP Core`
- 架构：`ARMv8-A AArch64`
- 2 个隔离核用于测评
- `L1D 32KB 4-way`
- `L1I 32KB 2-way`
- `L2 1MB 16-way`
- 支持 `NEON`
- 支持单精度/双精度浮点
- OS：`Ubuntu 22.04 64-bit`
- 汇编和链接：`gcc 11.2.0`，`gcc -march=armv8-a`
- 测评命令：
  - 功能：`compiler testcase.sysy -S -o testcase.s`
  - 性能：`compiler testcase.sysy -S -o testcase.s -O1`
- 运行环境使用 `isolcpus=2,3`

你必须按 **Cortex-A53 的顺序双发射、单核内存层次和有限寄存器压力** 来思考，而不是按桌面 OoO 大核的习惯乱推导。

### 8.1 对 Cortex-A53 最重要的现实含义

1. 这是顺序核，**多余的 load/store、长依赖链和 spill 极其伤**。
2. `L1D` 只有 32KB，矩阵/转置/stencil 类循环要极度在意局部性。
3. 地址计算指令和访存不能白给，热点循环里大量 `mul + add + add + ldr/str` 会非常贵。
4. NEON 有价值，但**不是“开了向量化就一定赢”**；如果 strip-mining、remainder、搬运、对齐处理过重，可能反而不值。
5. 对 A53，通用收益很大的通常是：
   - 减少访存次数
   - 减少地址重算
   - 减少 spill
   - 利用 `madd/msub`
   - 利用 base+imm / post-index / pair load-store
   - 在热点小循环里做更合理的指令选择和调度

### 8.2 你应优先尝试的通用方向

对于第一优先级家族，优先看这些：

- 数组地址递推 / LSR：把循环内重复地址计算变成递增指针
- 更完整的寄存器分配：降低三重循环中的 spill
- 更激进但可证明安全的 LICM
- 循环内归纳变量简化
- 合理的循环展开，优先小幅展开
- 更强的 AArch64 addressing mode 降低
- `madd/msub` 选择
- `ldp/stp`、后索引更新、base+offset 形式
- 针对 A53 的热点块简易调度
- 对矩阵/转置/stream 类循环的保守 NEON 化

对于 `crypto`/`crc`/`huffman` 类位操作热点，优先看：

- `bit_patterns` 能否安全重新启用
- 模拟位逻辑能否识别成 `and/or/eor/lsl/lsr/asr`
- 小函数内联是否足够
- 条件分支能否压成 `csel/cset` 风格

对于 `h-1`，优先看：

- `tail_recursion` 是否能在当前寄存器模型下安全恢复
- 调用前后保存恢复是否过重
- 是否存在明显可内联小函数

---

## 9. 你必须怎么做，而不是“想到哪改到哪”

按下面的闭环执行，不要跳步。

### 阶段 A：读报告，做自己的问题分桶

你先自己重做一份分类，但至少要覆盖：

- 访存密集三重循环
- 地址计算主导
- bitwise/branch-heavy
- recursion/call-heavy
- 近线样例

你的分类必须能解释为什么：

- `many_mat_cal` 已经优于 O2
- 但 `01_mm/matmul/sl/transpose/h-4/h-5/h-8` 还很差

如果你解释不清，就说明你还没读懂当前编译器生成代码。

### 阶段 B：从现有汇编快照反推瓶颈

对每个重点家族至少抽 1 个代表样例，直接看：

- `build/perf-work/full_20260506_current/performance_*/<case>.s`

检查：

- 热点循环里是否仍然存在大量 `ldr/str`
- 是否每次迭代都在重算二维/三维下标
- 是否频繁从栈上取临时值
- 是否没有用上 `madd`
- 是否存在明显多余 move
- 是否有本可合并的 load/store
- 向量化是否根本没命中热点
- 向量化是否只覆盖外围低收益循环

必要时自己为重点样例重新生成 GCC `-O2` 汇编做对照，不要只看时间不看代码形态。

### 阶段 C：先做“跨家族复用”的结构性优化

不要一上来围着单个样例微调。优先做对多个家族一起生效的优化，例如：

- 地址递推/LSR
- 改进寄存器分配
- 改进 IR 到 AArch64 的 addressing lowering
- 改进 peephole
- 安全重启 `bit_patterns` / `tail_recursion` / `array_recurrence`
- 修正向量化收益判定，让它只打真正热点

只有当某类样例已经缩小到只剩个别异常点时，才进入“单类深挖”，但依然必须写成通用规则。

### 阶段 D：每次改动后必须回归

每做一批改动，至少按这个顺序验证：

1. 构建
2. 功能测试
3. 小范围 spot check
4. 全量性能 sweep
5. 重新检查 `report_with_gap.csv`

没有全量报告，不许宣布完成。

---

## 10. 推荐验证命令

### 10.1 构建

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
```

### 10.2 功能测试

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --run-timeout 90
```

### 10.3 定向性能测试

先盯代表家族：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --o2-baseline ./build/o2-baseline/full.csv \
  --run-timeout 300 \
  --jobs 1 \
  --filter '01_mm|matmul|sl|transpose|h-4|h-5|h-8|crypto|h-1|03_sort3'
```

### 10.4 全量性能 sweep

最终必须跑：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --o2-baseline ./build/o2-baseline/full.csv \
  --run-timeout 300 \
  --jobs 4 \
  --report ./build/perf-work/full_20260506_next
```

跑完后以：

- `./build/perf-work/full_20260506_next/report.md`
- `./build/perf-work/full_20260506_next/report_with_gap.csv`

作为新的完成判据。

---

## 11. 你最可能需要重点重看的代码区域

如果你的优化重点是矩阵/地址/访存类，请重点看：

- `src/hir/array_recurrence.cpp`
- `src/core_ir/passes/passes.cpp`
- `src/core_ir/backend/ir_to_aarch64.cpp`
- `src/rewrite/a64_peephole.cpp`
- `src/analysis/induction_var.cpp`
- `src/analysis/liveness.cpp`

如果你的优化重点是位模式/整数逻辑类，请重点看：

- `src/rewrite/bit_patterns.cpp`
- `src/rewrite/ir_rewrite.cpp`
- `src/core_ir/backend/ir_to_aarch64.cpp`

如果你的优化重点是递归/调用开销，请重点看：

- `src/hir/tail_recursion.cpp`
- `src/core_ir/passes/passes.cpp`
- `src/core_ir/backend/ir_to_aarch64.cpp`

如果你的优化重点是向量化，请强制自问：

- 这次向量化命中的真的是最热点的最内层循环吗？
- A53 上这次 NEON 化的收益，能否覆盖额外控制流和 remainder 开销？
- 是否引入了更多寄存器压力和 spill？

如果回答不清楚，不要盲目扩大向量化范围。

---

## 12. 你必须写回的结果

完成后你至少要更新：

- `docs/status/performance_coverage.md`
- `docs/status/phase4_status.md`

并明确记录：

1. 做了哪些通用优化
2. 哪些家族因此下降
3. 哪些样例仍未过线
4. 新的 `report_with_gap.csv` 路径
5. `ratio>=2` 是否已经清零

如果没有清零，就继续。

---

## 13. 你最后交付时必须回答的 5 个问题

1. 当前最新全量性能报告路径是什么？
2. 还有哪些样例 `ours/O2 >= 2`？
3. 这次收益最大的优化是哪几个？分别影响了哪些家族？
4. 有没有为了某类样例引入潜在功能风险或性能回退风险？
5. 你为什么认为当前版本已经可以停，或者为什么还不能停？

如果第 2 问答案不是“没有”，那就不算完成。

---

## 14. 最后的硬约束

不要把这件事做成“写了很多优化名词，但没有报告闭环”。

这次任务只认两个东西：

- 最新全量 `report_with_gap.csv`
- 是否所有样例都 `< 2.0`

你不是在写论文，你是在把 27 个未达标样例收敛掉。先吃掉结构性收益，再逐样例把关。**不达标，不停止。**
