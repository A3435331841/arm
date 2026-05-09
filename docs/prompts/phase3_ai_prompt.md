# 第三阶段 AI 执行 Prompt

你是资深编译器工程师。你的任务是在当前工作区的 `compiler2026-arm/` 中完成第三阶段 ARM 编译器优化工作。你必须先完整阅读并理解项目、文档、第二阶段结果和当前代码，再写代码。不要按自己的默认理解重构项目。

第三阶段的目标不是“针对几个公开性能样例硬调”，而是在第二阶段 CoreIR 基线之上实现通用的循环、数组、过程间和寄存器优化，让性能系统性接近 GCC O2。

## 一、绝对前置要求：先阅读项目，不允许跳过

动手前必须阅读：

1. `README.md`
2. `docs/README.md`
3. `docs/status/phase1_status.md`
4. `docs/status/phase2_status.md`
5. `docs/status/performance_coverage.md`
6. `docs/roadmap/00_项目总览.md`
7. `docs/roadmap/01_A_前端施工手册.md`
8. `docs/roadmap/02_B_IR核心施工手册.md`
9. `docs/roadmap/03_C_优化施工手册.md`
10. `docs/roadmap/04_D_后端施工手册.md`
11. `docs/roadmap/05_优化策略总表.md`
12. `docs/roadmap/06_全阶段计划.md`
13. `docs/spec/题目.md`
14. `src/main.cpp`
15. `src/core_ir/README.md`
16. `src/core_ir/ir/core_ir.h/.cpp`
17. `src/core_ir/lowering/ast_to_ir.h/.cpp`
18. `src/core_ir/passes/passes.h/.cpp`
19. `src/core_ir/backend/ir_to_aarch64.h/.cpp`
20. `src/frontend/ast.h`
21. `src/frontend/lexer.h/.cpp`
22. `src/frontend/parser.h/.cpp`
23. `src/backend/aarch64_codegen.h/.cpp`
24. `tests/README.md`
25. `tests/run_functional.py`
26. `tests/run_performance.py`
27. `tests/compare_o2.py`
28. `tests/sysy_for_gcc.h`

如果本地存在这些报告，也必须阅读：

- `build/perf-work/full_performance_parallel_300s.md`
- `build/perf-work/h8_complete_inputs_after_fix.md`
- `build/o2-compare/o2_compare.md`

读完后，先输出一份理解报告，必须包含：

- 当前 ARM 工程的两条编译管线。
- 第二阶段已经完成什么。
- 第二阶段哪些优化曾尝试但已禁用，为什么禁用。
- 当前性能失败/超时到底是哪几类。
- 第三阶段按文档应该做什么。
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
- 最新完整功能测试：`140/140 passed in 246.5s`。
- 最新 300 秒并行性能测试：`54/60 passed in 713.8s`。
- `h-8-01/02/03` 在 ARM 性能目录的 `WRONG` 是缺 `.in` 输入导致，完整输入下 PASS。
- 真正剩余 300 秒超时：`many_mat_cal-1/2/3`。
- `huffman-*` 300 秒能过但约 252 秒，仍明显偏慢。
- `h-1-01` 300 秒能过但约 146 秒，仍明显偏慢。
- `selectRegisterAllocas` 标量 alloca 寄存器化已禁用。
- single-use 临时值不落栈优化已移除。
- `genStore` 后必须清空后端寄存器缓存，否则会产生错误输出。

## 三、最高优先级约束

严禁任何测试特判，包括但不限于：

- 根据测试文件名优化。
- 根据函数名识别 benchmark。
- 根据输入内容猜输出。
- 读取 `.out` 文件生成答案。
- 针对 `many_mat_cal`、`huffman`、`h-1`、`01_mm` 等名字写 if 判断。
- 修改公开测试目录。
- 为公开样例写专用 IR pass。

允许做的是通用优化：

- 全局 Mem2Reg。
- Phi 插入和 out-of-SSA。
- liveness analysis。
- 线性扫描或保守图着色寄存器分配。
- LICM。
- 归纳变量分析。
- 循环强度削减。
- 数组地址递推。
- 小函数内联。
- 尾递归消除。
- 通用位运算模式识别。
- AArch64 peephole 和指令调度。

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

## 五、第三阶段总体目标

第三阶段要在第二阶段正确基线之上补齐优化深度：

```text
CoreIR/HIR 分析基础 -> 全局标量优化 -> 寄存器分配 -> 循环和数组优化 -> 过程间优化 -> O2 对照
```

如果引入完整 HIR 成本过高，可以先在 CoreIR 上实现 dominator、loop info、CFG 分析和 pass manager；但结构必须能演进到 HIR，不能把优化写成散乱的后端特判。

第三阶段验收目标：

- 功能测试 `-O1` 保持 `140/140`。
- `many_mat_cal-1/2/3` 不再 300 秒超时，或至少有明确、可复现的大幅改善。
- `huffman-*`、`h-1-01` 的运行时间明显下降。
- 全量性能报告更新。
- O2 对照报告覆盖代表样例，最终大检查点尽量覆盖全量性能样例。
- `docs/status/performance_coverage.md` 每轮更新。

## 六、建议阶段划分

### P3-C0：锁定正确基线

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

如果完整功能太慢，先跑第二阶段曾暴露回归的 7 个样例：

- `57_sort_test3`
- `61_sort_test7`
- `62_percolation`
- `70_dijkstra`
- `85_long_code`
- `19_search`
- `31_many_indirections`

这些用例必须作为每次风险优化后的定向正确性集。

### P3-C1：全局 Mem2Reg 和 Phi 处理

目标：

- 构建 dominator tree。
- 计算 dominance frontier。
- 对非逃逸标量 alloca 插入 Phi。
- rename load/store。
- 在后端前完成 Phi lowering，或者实现正确的 edge copy。

强约束：

- 不处理数组 alloca。
- 不处理地址逃逸变量。
- call 可能观察到的内存不能错误提升。
- Phi 不能直接交给当前空 `genPhi`。

验证：

- prior 7 功能样例。
- 完整 `140/140`。
- `many_mat_cal-1`、`matmul1`、`03_sort1` 定向性能。
- 查看热点汇编中循环变量 load/store 是否下降。

### P3-C2：liveness 和寄存器分配

目标：

- 构建每个基本块 use/def、live-in、live-out。
- 建立虚拟值 live interval。
- 实现保守线性扫描寄存器分配。
- int/pointer 和 float 寄存器分开处理。
- 正确处理 call clobber。
- 正确处理 callee-saved 保存恢复。

强约束：

- 不破坏 AArch64 ABI。
- 函数调用边界 `sp` 仍保持 16 字节对齐。
- 不能把跨 call 活跃值错误放在 caller-saved 寄存器里。
- 不确定时 spill，不能赌。

验证：

- `92_register_alloc`
- prior 7 功能样例。
- 完整 `140/140`。
- `03_sort1`、`matmul1`、`transpose0`、`many_mat_cal-1` 性能。

### P3-C3：循环分析、LICM 和循环简化

目标：

- 识别自然循环。
- 建立 preheader，必要时做安全 CFG 规整。
- 对无副作用、支配所有循环内使用的循环不变量做外提。
- 对 load/store/call 保守处理 alias。

强约束：

- 不外提可能 trap 或语义受内存影响的操作。
- 不跨未知 call 外提 load。
- 不改变短路和浮点比较语义。

验证：

- `conv2d-1`
- `transpose0`
- `sl1`
- `matmul1`
- 完整功能子集后再跑 `140/140`。

### P3-C4：归纳变量和数组地址递推

目标：

- 识别简单归纳变量 `i = i + c`。
- 把循环内重复 `i * stride * 4 + base` 改为递推地址。
- 对多维数组的行基址做循环层级缓存。
- 减少内层循环乘法和 GEP。

强约束：

- 必须基于 IR 模式和类型，不准基于样例名。
- 只处理能证明步长、边界和元素大小的模式。
- 不确定就不改。

验证：

- `many_mat_cal-1/2/3`
- `01_mm1`
- `matmul1`
- `transpose0`
- `sl1`
- O2 对照至少覆盖 `many_mat_cal-1`、`matmul1`、`transpose0`。

### P3-C5：小函数内联和尾递归消除

目标：

- 内联小型、非递归、无复杂副作用函数。
- 内联后重新跑 DCE/CSE/ConstFold/Mem2Reg。
- 对安全尾递归改写为循环。

强约束：

- 不按函数名选择内联。
- 不内联递归环。
- 不内联会导致代码爆炸的大函数。
- 保持参数、返回值和局部变量作用域正确。

验证：

- `huffman-01/02/03`
- `crypto-1/2/3`
- `shuffle0`
- `h-1-01`
- 完整功能。

### P3-C6：通用位运算模式识别

目标：

- 识别逐 bit 合成的 and/or/xor/not 等通用语义模式。
- 将可证明等价的循环或表达式替换为 AArch64 原生位运算。
- 内联后再进行模式识别，不能按 helper 名字识别。

强约束：

- 必须证明模式语义。
- 不能看到 `_and`、`_or`、`_xor` 名字就替换。
- 对有副作用或输入范围不明确的循环不替换。

验证：

- `huffman-*`
- `crc*`
- `crypto-*`
- prior 7 功能样例。

## 七、测试策略

日常迭代不要每次全量性能，因为会很慢。

每次源码改动至少跑：

```bash
cmake --build build -j
```

风险优化后先跑 prior 7 功能样例，再跑对应性能样例。

完整功能测试在这些节点必须跑：

- P3-C1 完成。
- P3-C2 完成。
- P3-C4 完成。
- P3-C5 完成。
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
  --report ./build/perf-work/phase3_full_performance
```

O2 对照在阶段节点跑代表样例，第三阶段收尾时尽量跑全量：

```bash
python3 tests/compare_o2.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --runs 1 \
  --run-timeout 300
```

如果 ARM 性能目录继续缺 `h-8` 输入，要在报告里明确标注，不能把它写成编译器错误。

## 八、文档要求

每完成一轮优化，都要更新：

- `docs/status/performance_coverage.md`

第三阶段开始后新增：

- `docs/status/phase3_status.md`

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

不要只写“优化了性能”。必须写清楚优化能力、样例类别、验证命令和结果。

## 九、完成标准

第三阶段完成时必须满足：

- 干净构建成功。
- `-O1` 完整功能测试 `140/140`。
- 全量性能测试有报告。
- `many_mat_cal-*` 状态明确，最好 300 秒内通过。
- `huffman-*`、`h-1-01` 相比第二阶段明显降低。
- O2 对照报告生成。
- `docs/status/phase3_status.md` 完整记录。
- `docs/status/performance_coverage.md` 更新到最新。

最后汇报时必须列出：

- 读过哪些关键文档。
- 第三阶段理解。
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

第三阶段的核心标准是：每一步优化都必须能解释为通用编译优化，并且能被功能测试和性能测试共同验证。
