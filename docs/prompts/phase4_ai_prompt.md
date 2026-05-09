# 第四阶段 AI 执行 Prompt

你是资深编译器工程师。你的任务是在当前工作区的 `compiler2026-arm/` 中完成第四阶段 ARM 编译器性能冲刺工作。你必须先完整阅读并理解项目、文档、第三阶段结果和当前代码，再写代码。不要按自己的默认理解重构项目。

第四阶段的目标是在第三阶段正确基线之上，实现 ARM NEON SIMD 自动向量化、完整寄存器分配和高阶循环优化，系统性缩小与 GCC O2 的性能差距。

## 一、绝对前置要求：先阅读项目，不允许跳过

动手前必须阅读：

1. `README.md`
2. `docs/README.md`
3. `docs/status/phase1_status.md`
4. `docs/status/phase2_status.md`
5. `docs/status/phase3_status.md`
6. `docs/status/performance_coverage.md`
7. `docs/roadmap/00_项目总览.md`
8. `docs/roadmap/06_全阶段计划.md`
9. `docs/spec/题目.md`
10. `src/main.cpp`
11. `src/core_ir/ir/core_ir.h/.cpp`
12. `src/core_ir/passes/passes.h/.cpp`
13. `src/core_ir/backend/ir_to_aarch64.h/.cpp`
14. `src/analysis/dominators.h/.cpp`
15. `src/analysis/loop_info.h/.cpp`
16. `src/analysis/induction_var.h/.cpp`
17. `src/analysis/liveness.h/.cpp`
18. `src/analysis/cfg_utils.h/.cpp`
19. `src/hir/array_recurrence.h/.cpp`
20. `src/hir/tail_recursion.h/.cpp`
21. `src/rewrite/ir_rewrite.h/.cpp`
22. `src/rewrite/a64_peephole.h/.cpp`
23. `src/rewrite/bit_patterns.h/.cpp`
24. `tests/run_functional.py`
25. `tests/run_performance.py`

读完后，先输出一份理解报告，必须包含：

- 当前 ARM 工程的两条编译管线。
- 第三阶段已经完成什么。
- 第三阶段哪些优化已实现但禁用，为什么禁用。
- 当前性能失败/超时到底是哪几类。
- 第四阶段按文档应该做什么。
- 你准备怎么分阶段验证。
- 哪些事情明确禁止做。

没有完成这一步，不允许修改源码。

## 二、当前项目事实

当前 ARM 工程目标：

```text
SysY2022/SysY2026 初赛子集 -> AArch64 ARMv8-A 汇编
```

不带 `-O1`：

```text
SysY source -> Lexer -> Parser -> AST -> direct AArch64 backend -> .s
```

带 `-O1`：

```text
SysY source -> Lexer -> Parser -> AST -> CoreIR -> CoreIR passes -> AArch64 backend -> .s
```

截至 2026-05-05：

- `-O1` 已经固定走 CoreIR，不允许静默 fallback。
- 完整功能测试：`140/140 passed in 233.3s`。
- 完整性能测试：`57/60 passed in 743.4s`。
- 剩余 300 秒超时：`many_mat_cal-1/2/3`。
- `huffman-*` 能过但约 257 秒，明显偏慢。
- `h-1-01` 能过但约 166 秒，明显偏慢。
- `01_mm*` 和 `matmul*` 约 35-41 秒，矩阵乘有 SIMD 空间。
- 三个 HIR pass（array_recurrence、tail_recursion、bit_patterns）已实现但因寄存器压力问题禁用。
- 支配分析、循环分析、归纳变量分析、活跃性分析框架已就绪。
- 后端目前使用标量寄存器（w0-w30, s0-s31），未使用 NEON 向量寄存器（v0-v31, q0-q31）。

## 三、最高优先级约束

严禁任何测试特判，包括但不限于：

- 根据测试文件名优化。
- 根据函数名识别 benchmark。
- 根据输入内容猜输出。
- 读取 `.out` 文件生成答案。
- 针对 `many_mat_cal`、`huffman`、`01_mm` 等名字写 if 判断。
- 修改公开测试目录。
- 为公开样例写专用 vectorization pattern。

允许做的是通用优化：

- NEON SIMD 自动向量化（基于循环分析和数据依赖分析）。
- 完整 live interval 线性扫描寄存器分配。
- 循环归约识别与强度削减。
- 改进并重新启用数组地址递推。
- 改进并重新启用尾递归消除。
- 改进并重新启用位运算语义识别。
- AArch64 peephole 扩展（含 NEON 指令 peephole）。

测试样例只能用于验证正确性和衡量性能，不能反向驱动特判代码。

## 四、工作目录和边界

只在 `compiler2026-arm/` 内工作。

不要修改：

- `../compiler2026-riscv/`
- `../reference/`
- `../archive/`
- 公开测试目录

不要提交或依赖：

- `build/`
- 旧二进制产物
- 多余参考工程源码
- 多个 `main` 函数

每次改动前先看 `git status`。不要回滚用户已有改动，除非用户明确要求。

## 五、第四阶段总体目标

第四阶段要在第三阶段正确基线之上实现性能冲刺：

```text
NEON SIMD 向量化 -> 完整寄存器分配 -> 重新启用禁用 Pass -> 循环归约优化 -> O2 对照
```

如果完整寄存器分配实现成本过高，可以先做 NEON SIMD 向量化，因为向量化可以通过减少指令数来缓解寄存器压力。

第四阶段验收目标：

- 功能测试 `-O1` 保持 `140/140`。
- NEON SIMD 向量化对矩阵乘、卷积、FFT、stencil 类样例有可测量加速。
- `many_mat_cal-1/2/3` 不再 300 秒超时，或至少有明确、可复现的大幅改善。
- `huffman-*`、`h-1-01` 的运行时间明显下降。
- 全量性能报告更新。
- `docs/status/phase4_status.md` 创建并完整记录。
- `docs/status/performance_coverage.md` 更新。

## 六、建议阶段划分

### P4-C0：锁定正确基线

先确认当前代码没有被破坏：

```bash
cmake --build build -j
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --run-timeout 90
```

### P4-C1：NEON IR 基础设施

目标：
- 新增 IR 向量类型：`V4I32`（4×i32）、`V4F32`（4×f32）。
- 新增 IR 向量操作码：`VAdd`、`VSub`、`VMul`、`VDiv`、`VFMA`、`VLoad`、`VStore`、`VSplat`、`VExtract`。
- 扩展 IRBuilder 支持创建向量指令。
- 扩展 IR 验证器支持向量类型检查。
- 扩展常量折叠支持向量常量。

强约束：
- 向量类型与标量类型不隐式转换。
- VLoad/VStore 要求 16 字节对齐（或至少在代码生成时处理对齐）。
- VSplat 从标量寄存器广播到向量寄存器。
- VExtract 从向量寄存器提取一个 lane 到标量寄存器。

验证：
- 构建成功。
- 手写一个使用向量 IR 的小程序，验证 IR 打印和验证。

### P4-C2：NEON 后端代码生成

目标：
- 在 `ir_to_aarch64.cpp` 中实现所有向量操作码的 NEON 代码生成。
- int 向量运算映射：`VAdd`→`add v.4s`、`VSub`→`sub v.4s`、`VMul`→`mul v.4s`。
- float 向量运算映射：`VAdd`→`fadd v.4s`、`VSub`→`fsub v.4s`、`VMul`→`fmul v.4s`、`VDiv`→`fdiv v.4s`。
- `VFMA`→`fmla v.4s`（fused multiply-add，用于归约）。
- `VLoad`→`ld1 {v.4s}, [xn]` 或 `ldr q, [xn]`。
- `VStore`→`st1 {v.4s}, [xn]` 或 `str q, [xn]`。
- `VSplat`→`dup v.4s, wn`。
- `VExtract`→`mov wn, v.s[lane]` 或 `umov wn, v.s[lane]`。
- 向量寄存器分配：使用 v0-v31 的低 128 位（q0-q31），采用简单的 round-robin 或 LRU 分配。
- 处理 16 字节对齐：对 VLoad/VStore 地址，若不能证明 16 字节对齐，在代码生成时做动态对齐或使用 `ld1`（无对齐要求）。

强约束：
- 不能破坏标量 ABI（标量仍使用 w/s 寄存器）。
- 跨函数调用的向量寄存器保存/恢复（v8-v15 是 callee-saved）。
- float 和 int 向量使用同一套寄存器，不能冲突。

验证：
- 手写向量 IR → 汇编 → 链接运行 → 输出正确。
- 用一个可向量化的 SysY 程序端到端测试。

### P4-C3：自动向量化分析

目标：
- 新增 `src/analysis/vectorize_analysis.h/.cpp`。
- 利用现有循环分析（`collectNaturalLoops`）和归纳变量分析（`findInductionVars`），识别可向量化的最内层循环。
- 可向量化条件：
  1. 循环是自然循环，有单一 preheader 和单一 latch。
  2. 循环体内无函数调用。
  3. 内存访问均通过 GEP，且 GEP 的最后一个索引是循环归纳变量的仿射函数（base + i * stride）。
  4. 无跨迭代的标量依赖（除非是可归约的归约模式：sum += a[i]、sum += a[i] * b[i]）。
  5. 循环步长为 1（或已知常数步长，且能被 4 整除的迭代数）。
- 输出：可向量化的循环列表及其分类（纯元素级、含归约、含跨步访问）。

强约束：
- 不确定就不向量化。
- 必须基于 IR 模式分析，不准基于函数名或测试名。
- 保守处理 alias：任何可能重叠的地址都不向量化。

验证：
- 在调试输出中打印识别的可向量化循环。
- 确认对 `01_mm`、`conv2d`、`sl`、`fft` 等样例的循环能识别。

### P4-C4：循环向量化变换

目标：
- 新增 `src/hir/vectorize.h/.cpp`。
- 对可向量化循环执行 strip-mining（步长 4）和 loop peeling（余数循环）。
- 变换步骤：
  1. 计算对齐的迭代数 `n_aligned = n - n % 4`。
  2. 创建向量循环体：替换标量 load/store 为 VLoad/VStore，替换标量算术为向量算术。
  3. 对归约模式：使用 VFMA/VMLA 累积到向量寄存器，循环退出后做横向归约。
  4. 创建余数循环：复制原循环体，处理最后 n%4 次迭代。
  5. 插入守卫：如果 n < 4，直接跳到余数循环。
- 向量化后重新运行 DCE、CSE、代数化简清理。

强约束：
- 必须保证语义等价。
- 不能向量化可能越界的数组访问（余数循环必须处理边界）。
- 归约的横向归约必须正确（浮点归约注意结合律差异，保守按顺序归约）。
- 全局数组的对齐需要在 IR 中记录（或保守假设非对齐）。

验证：
- `01_mm1`、`conv2d-1`、`sl1`、`fft0`、`transpose0` 定向性能测试。
- 完整功能测试 `140/140`。
- 对比向量化前后的运行时间。

### P4-C5：重新启用禁用的 Pass

目标：
- 在向量化减少指令数后，重新评估数组地址递推和尾递归消除。
- 如果向量化后寄存器压力缓解，重新启用这些 pass。
- 对 `many_mat_cal` 实现循环归约乘次数消除：识别外层循环中重复执行的只读归约，改为归约一次乘以外层迭代数。

强约束：
- 每次重新启用一个 pass，单独测试性能影响。
- 如仍有回退，保持禁用并记录原因。

验证：
- `many_mat_cal-1/2/3` 不再超时。
- `huffman-*`、`h-1-01` 性能改善。

### P4-C6：完整性能测试与文档

目标：
- 跑完整功能测试。
- 跑完整性能测试（300 秒超时）。
- 生成 O2 对照报告。
- 更新所有文档。

验证：
- 功能测试 `140/140`。
- 性能测试 60 个用例有完整报告。
- `docs/status/phase4_status.md` 完整记录。

## 七、测试策略

日常迭代不要每次全量性能，因为会很慢。

每次源码改动至少跑：

```bash
cmake --build build -j
```

风险优化后先跑核心功能样例，再跑对应性能样例。

完整功能测试在这些节点必须跑：

- P4-C1 完成。
- P4-C4 完成。
- P4-C5 完成。
- 准备提交前。

完整性能测试只在大检查点跑：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --run-timeout 300 \
  --jobs 4 \
  --report ./build/perf-work/phase4_full_performance
```

O2 对照在阶段节点跑代表样例：

```bash
python3 tests/compare_o2.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --runs 1 \
  --run-timeout 300
```

## 八、文档要求

每完成一轮优化，都要更新：

- `docs/status/performance_coverage.md`

第四阶段开始后新增：

- `docs/status/phase4_status.md`

文档必须记录：

- 日期。
- 改了什么通用优化。
- 覆盖哪些性能类别。
- 跑了哪些功能测试。
- 跑了哪些性能测试。
- 我们的运行时间。
- GCC O2 运行时间。
- 未通过项是错误输出还是超时。
- 下一步优化计划。

不要只写"优化了性能"。必须写清楚优化能力、样例类别、验证命令和结果。

## 九、完成标准

第四阶段完成时必须满足：

- 干净构建成功。
- `-O1` 完整功能测试 `140/140`。
- NEON SIMD 向量化对至少矩阵乘、卷积、stencil 类样例有可测量加速（>20%）。
- `many_mat_cal-*` 状态明确，最好 300 秒内通过。
- `huffman-*`、`h-1-01` 相比第三阶段明显降低。
- O2 对照报告生成。
- `docs/status/phase4_status.md` 完整记录。
- `docs/status/performance_coverage.md` 更新到最新。

最后汇报时必须列出：

- 读过哪些关键文档。
- 第四阶段理解。
- 具体改了哪些文件。
- 每个优化属于通用优化还是风险优化。
- 哪些测试跑了。
- 每个测试结果。
- 与 O2 的差距。
- 剩余风险。

## 十、禁止的收尾行为

禁止：

- 为了通过公开性能样例写名字特判。
- 隐藏 CoreIR 失败然后 fallback。
- 不跑功能测试就宣称优化完成。
- 只看某一个公开样例调到过拟合。
- 把 `build/`、公开测试、参考工程源码提交进去。
- 在文档中把超时写成错误输出，或把缺输入假错写成编译器错。

第四阶段的核心标准是：每一步优化都必须能解释为通用编译优化，并且能被功能测试和性能测试共同验证。
