# Beta 家族优化接力 Prompt（2026-05-07）

你现在接手的是 `compiler2026-arm/` 的 ARM Cortex-A53 性能优化工作，但这一轮不是“再做一轮泛泛优化”，而是要按家族建立 **beta 试验田**，专门探索每一类样例最有希望的结构、IR 形态和 lowering 路线。

这份 prompt 的目标有两个：

1. 强制把工作方式切到“按家族做激进 beta 设计，再保守评估是否回流默认路径”。
2. 强制把实现方式切到“按需 lowering + 全局共享分析”，而不是继续每个 pass 自己临时算一套分析。

---

## 0. 根目录与工作边界

真实仓库根目录：

- `/mnt/c/Users/34353/Desktop/编译设计实现赛/compiler2026-arm`

下面提到的 `src/`、`build/`、`docs/`、`tests/` 默认都相对这个目录。

只允许修改：

- `src/`
- `docs/`
- `tests/`（仅当验证脚本确实需要补参数能力时）

不允许修改：

- `testcases/` 样例源码
- `reference/`
- `archive/`
- `../compiler2026-riscv/`

不允许做：

- 按样例名特判
- 按函数名特判
- 按输入内容特判
- 读取期望输出反推出答案
- 为了追一个样例把默认 `-O1` 路径一起搞坏

允许做：

- 显式 beta 功能
- 激进结构改造
- 专门围绕某一类 loop/IR 形态做定向 lowering
- 新增只在 beta 开关下生效的硬件感知优化

---

## 1. 这一轮的核心思路

### 1.1 不是所有家族一次性做完

当前阶段的目标不是“全家桶一次性超 O2”，而是：

1. 先选一个高价值家族建立 beta 试验田。
2. 为这个家族设计最优候选结构、最优候选 IR、最优候选 lowering。
3. 把效果、收益、退化点和实现成本记录清楚。
4. 再对下一类样例重复这个流程。

最后我们要得到的不是一堆零散 patch，而是：

- 哪类样例更适合向量化
- 哪类样例更适合 bit-pattern lowering
- 哪类样例更适合尾递归/调用约简
- 哪类样例更适合地址递推/寄存器保活

也就是一张“家族 -> 最优候选方案”的映射表。

### 1.2 先从矩阵 read-modify-write 家族开始

本轮首个 beta 家族是：

- `01_mm*`

原因：

1. 结构规则，容易抽象成通用 loop 模式。
2. 热点是内层 `j` 循环，天然适合 AArch64 NEON 4-lane。
3. 既能检验“按需 lowering”，又能检验“共享分析 + 硬件级 codegen”。
4. 当前代码里已经有向量 IR 和 NEON 后端，最小增量就能做出真实对比。

---

## 2. 你必须坚持的实现原则

### 2.1 MLIR 风格：按需 lowering，不提前把所有东西压扁

这一轮不接受“先统一降成普通标量 IR，然后靠后端自己猜回来”的路线。

你必须优先做：

1. 保留可识别的 loop 结构，直到确认可以安全改写。
2. 在匹配到目标模式后，再按需 lower 到 beta 向量 IR。
3. beta IR 必须直接表达目标硬件想要的结构，例如：
   - `vload`
   - `vstore`
   - `vsplat`
   - `vfma`

### 2.2 共享分析，不允许每个 pass 各算一遍

你必须优先复用统一分析上下文，至少覆盖：

- blocks
- reachable
- dominators
- natural loops

如果 CFG 改了，再显式失效并重建；不要继续让每个 pass 自己散落着：

- `collectReachableBlocks`
- `computeDominators`
- `collectNaturalLoops`

的重复样板代码。

### 2.3 beta 路径必须显式开关

本轮所有激进试验都必须挂在显式 beta 开关下，不能直接污染默认路径。

本轮已经落地的开关：

- `--beta-matrix-rmw`

这个开关只允许：

- 放宽矩阵型 read-modify-write loop 的向量化限制
- 启用 beta 专用的 `VFMA/MLA` 路线

默认 `-O1` / `-O1 --experimental-core-ir` 必须仍然可单独验证。

---

## 3. 本轮已经完成的 beta 试验田

### 3.1 已落地能力

代码侧已经完成以下改动：

1. `src/analysis/function_analysis.h/.cpp`
   - 新增 `FunctionAnalysisCache`
   - 提供按函数、按 CFG 失效的共享分析入口

2. `src/hir/vectorize.h/.cpp`
   - 新增 `LoopVectorizeOptions`
   - 默认路径仍保守
   - beta 路径可显式开启：
     - read-modify-write loop 放宽
     - `VFMA` 生成
     - loop-invariant scalar load 的克隆与 `splat`
     - 向量地址子树的向量体内重建

3. `src/core_ir/passes/passes.h/.cpp`
   - 新增 `PipelineOptions`
   - beta 路径与实验向量化路径参数化接入

4. `src/main.cpp`
   - 新增命令行开关 `--beta-matrix-rmw`

### 3.2 当前 beta 家族目标模式

当前 beta 主要覆盖这种内层 loop：

```c
while (j < n) {
    C[i][j] = C[i][j] * A[i][k] + B[k][j];
    j = j + 1;
}
```

目标 lowering 形态：

```text
vecC = vload(C_row + j)
vecB = vload(B_row + j)
broadcastA = splat(A[i][k])
vecOut = vfma(vecB, vecC, broadcastA)
vstore(vecOut, C_row + j)
```

对 Cortex-A53 来说，对应的关键指令应该能看到：

- `ld1`
- `dup`
- `mla`
- `st1`

---

## 4. 验收标准

### 4.1 必须同时满足

1. 编译器自身不能崩。
2. 目标样例必须输出正确。
3. beta 路径只能在显式开关下生效。
4. 默认路径不能被破坏。
5. 至少完成一个家族的真实收益验证，而不是只看汇编“感觉更像优化了”。

### 4.2 本轮矩阵 beta 的最低验收

至少要完成：

1. `01_mm1/2/3` 全部 `PASS`
2. 相比“无 beta、仅 `--experimental-core-ir`”的当前基线，`01_mm` 家族有可重复的正收益
3. 生成汇编中能看到真实 NEON 路线，不是纸面 IR

---

## 5. 当前已验证结果（2026-05-07 本地）

在当前仓库状态下，下面命令已经验证通过：

### 5.1 无 beta，CoreIR 实验路径

```bash
python3 tests/run_performance.py \
  --compiler build/compiler \
  --cases testcases/performance \
  --runtime build/libsysy_runtime.a \
  --work-dir build/tmp-base-01mm \
  --report build/tmp-base-01mm/report \
  --opt \
  --core-ir \
  --o2-baseline build/o2-baseline/full.csv \
  --filter 01_mm \
  --run-timeout 180 \
  --jobs 1
```

结果：

- `01_mm1`: `7897.8ms`, `ratio=1.3632`
- `01_mm2`: `7913.1ms`, `ratio=1.3748`
- `01_mm3`: `7851.5ms`, `ratio=1.3687`

### 5.2 开启 beta 矩阵 RMW 路径

```bash
python3 tests/run_performance.py \
  --compiler build/compiler \
  --cases testcases/performance \
  --runtime build/libsysy_runtime.a \
  --work-dir build/tmp-beta-01mm \
  --report build/tmp-beta-01mm/report \
  --opt \
  --core-ir \
  --extra-compiler-arg=--beta-matrix-rmw \
  --o2-baseline build/o2-baseline/full.csv \
  --filter 01_mm \
  --run-timeout 180 \
  --jobs 1
```

结果：

- `01_mm1`: `7722.4ms`, `ratio=1.3329`
- `01_mm2`: `7612.5ms`, `ratio=1.3226`
- `01_mm3`: `7720.0ms`, `ratio=1.3458`

结论：

- beta 路径在 `01_mm` 家族上已经实现了“真实正确 + 真实收益”
- 但当前收益还不够大，后续仍要继续压缩向量值落栈、地址维护和寄存器压力

---

## 6. 这一轮之后的继续方向

### 第一优先级：继续做矩阵 beta 深挖

目标不是只做出“能向量化”，而是继续逼近 O2/O3：

1. 减少向量临时值落栈
2. 改善向量值在 block 内的寄存器保活
3. 压缩地址维护指令数量
4. 评估是否值得把 `01_mm` 的 beta 方案扩到：
   - `matmul*`
   - `many_mat_cal*`
   - `sl*`

### 第二优先级：把 beta 家族方法复制到下一类

下一批推荐家族：

1. `crc` / `crypto`
   - 目标：bit-pattern lowering beta
2. `transpose`
   - 目标：地址递推 + 向量访存 beta
3. `h-1`
   - 目标：尾递归/调用约简 beta

### 第三优先级：形成统一 beta 框架

长期目标应该是：

- `--beta-matrix-rmw`
- `--beta-bit-kernel`
- `--beta-tailcall`
- `--beta-transpose-addr`

每个 beta 家族都有：

1. 明确样例族
2. 明确 IR 目标形态
3. 明确硬件目标
4. 明确收益验证命令

---

## 7. 工作纪律

1. 任何新 beta 都必须先在单家族验证正确性和收益。
2. 任何新 beta 都必须有显式开关。
3. 任何收益结论都必须来自脚本跑数，不接受“看起来应该更快”。
4. 一旦出现 `OUTPUT_DIFF` 或运行崩溃，先收缩到最后一个正确点，再继续。
5. 所有共享分析改造必须保持“失效条件清晰”，不能偷懒缓存脏数据。

---

## 8. 停止条件

这一轮工作的停止条件不是“我已经写完一个 patch”，而是：

1. 至少一个 beta 家族建立完成；
2. 有明确的开关、明确的 IR 形态、明确的验证命令；
3. 有真实正确性结果；
4. 有真实性能收益结果；
5. 有明确的下一家族迁移方向。

如果做不到这五条，不要停。
