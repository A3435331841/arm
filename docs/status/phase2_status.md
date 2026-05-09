# 第二阶段状态汇总

日期：2026-05-05

## 总结论

第二阶段已经完成阶段性收尾：`-O1` 正式走 CoreIR 管线，公开功能测试全过，并建立了性能测试、并行性能测试和 O2 对照工具。

当前最新结论：

- 不带 `-O1`：保持 Phase 1 旧 AST 直出后端。
- 带 `-O1`：固定走 `AST -> CoreIR -> CoreIR 优化 -> AArch64 后端`。
- `-O1` 不允许静默 fallback 到旧 AST 后端。
- 最新完整功能回归：`140/140 passed in 246.5s`。
- 最新 300 秒并行性能回归：`54/60 passed in 713.8s`。
- `h-8-01/02/03` 在 ARM 性能目录中显示 `WRONG`，原因是公开 ARM 性能目录缺 `.in` 输入；换完整输入后全部 PASS。
- 真正仍未解决的是 `many_mat_cal-1/2/3` 300 秒超时。
- `huffman-*` 和 `h-1-*` 已能在 300 秒超时设置下通过，但运行时间仍明显偏慢。

第二阶段不是 O2 水平阶段。它完成的是正确的 CoreIR 中端骨架、基础优化、AArch64 CoreIR 后端和性能评测框架，为第三阶段的循环优化、全局 Mem2Reg、寄存器分配、内联和数组优化铺路。

## 当前编译管线

不带 `-O1`：

```text
SysY 源码 -> Lexer -> Parser -> AST -> 旧 AArch64 直出后端
```

带 `-O1`：

```text
SysY 源码 -> Lexer -> Parser -> AST -> CoreIR -> CoreIR 优化 -> AArch64 后端
```

保留的内部开关：

- `--experimental-core-ir`：显式启用 CoreIR 验证入口。
- `--no-core-ir-opt`：关闭 CoreIR 优化，用于对比优化效果。

## 已交付文件范围

第二阶段主要代码位于：

- `src/main.cpp`
- `src/core_ir/ir/core_ir.h`
- `src/core_ir/ir/core_ir.cpp`
- `src/core_ir/lowering/ast_to_ir.h`
- `src/core_ir/lowering/ast_to_ir.cpp`
- `src/core_ir/passes/passes.h`
- `src/core_ir/passes/passes.cpp`
- `src/core_ir/backend/ir_to_aarch64.h`
- `src/core_ir/backend/ir_to_aarch64.cpp`
- `src/core_ir/README.md`

本地辅助文件：

- `tests/run_performance.py`
- `tests/compare_o2.py`
- `tests/sysy_for_gcc.h`
- `docs/status/performance_coverage.md`

说明：提交远端时曾按要求只提交 `src` 范围；测试脚本和文档在本地用于记录和验证。

## 已完成的核心能力

### CoreIR 基础设施

已建立 `src/core_ir/`：

- `Module`
- `Function`
- `BasicBlock`
- `Value`
- `Instruction`
- `Type`
- `IRBuilder`
- 基本 use-def 维护

当前 IR 支持：

- 函数、参数、基本块
- 全局变量和常量
- `alloca/load/store`
- 整数和浮点算术
- 整数和浮点比较
- `neg/fneg`
- `sitofp/fptosi/bitcast`
- `call`
- `gep`
- `br/cond_br/ret`
- `phi` 数据结构预留

当前重要限制：

- `phi` 指令尚未真正参与后端生成。
- 后端 `genPhi` 仍为空。
- 因此第二阶段没有实现真正 SSA 和 Phi-based Mem2Reg。

### AST 到 CoreIR 降低

已修通：

- 局部变量和全局变量降低。
- 标量、数组、数组参数地址降低。
- 多维数组按字节偏移生成 GEP。
- 全局和局部聚合初始化。
- 空聚合全局变量放入 `.bss`。
- 局部大数组 `{}` 初始化使用 `memset`，再补显式元素写入。
- `starttime/stoptime` 降低到运行时函数。
- int/float 条件表达式归一化。
- 函数调用参数按 CoreIR 类型保留，交给 AArch64 后端按 ABI 放置。

### CoreIR 优化 Pass

已启用：

- `IRVerify`
- 常量折叠
- 简单代数化简
- 基本块内 load forwarding
- 基本块 CSE
- 保守标量 Mem2Reg
- 常量条件分支简化
- 不可达块删除
- DCE

保守 Mem2Reg 当前只处理：

- 同一基本块内的非逃逸标量 alloca。
- entry block 单次 store、后续只 load 的标量 alloca。

不处理：

- 需要 Phi 的循环变量。
- 地址逃逸变量。
- 数组。
- 跨复杂 CFG 的多 store 标量。

### CoreIR 到 AArch64 后端

已支持：

- 大栈帧。
- 参数和返回值。
- 局部变量、全局变量、数组地址。
- int/float/pointer load/store。
- int/float 算术和比较。
- 函数调用 ABI。
- 超额参数走调用者栈。
- 统一 epilogue。
- `adrp + add :lo12:` 全局地址。
- AArch64 直接内存偏移：
  - `ldr/str [base]`
  - scaled positive offset
  - `ldur/stur` small signed offset
- address-only GEP 不落栈。
- branch-only compare 直接生成 `cmp/fcmp + b.cond`。
- 同一基本块内轻量寄存器缓存。
- 常量整数乘除模的部分强度削减。

已尝试但最终禁用或回退：

- `selectRegisterAllocas` 标量 alloca 寄存器化：曾引入功能回归，当前已 early return 禁用。
- single-use 临时值不落栈：曾引入功能回归，当前已移除。
- store 后继续保留寄存器缓存：曾引入错误，当前 `genStore` 后恢复 `clearRegCache()`。

这些回退是必要的。第二阶段最终选择正确性优先，保留已经验证安全的优化。

## 分阶段记录

### C0：CoreIR 正确性

目标：让 `-O1` 真正走 CoreIR，并跑通功能测试。

结果：

- CoreIR 路径接入 `src/main.cpp`。
- `-O1` 不再回退 AST 后端。
- 公开功能测试曾达到 `140/140`。

### C1：局部标量清理

实现：

- IRVerify
- 常量折叠
- 简单代数化简
- DCE
- SimplifyCFG
- 基本块内 load forwarding

作用：

- 删除常量条件和不可达块。
- 减少短表达式、短路表达式和局部标量的重复栈读写。

### C2：基本块 CSE

实现：

- 对纯表达式做 basic-block CSE。
- 对完全相同 operand 的 GEP 做局部复用。

限制：

- 不跨基本块。
- 不跨不清楚的内存操作合并 load。
- 不做全局 GVN。

### C3：保守 Mem2Reg

实现：

- 单基本块标量 alloca 提升。
- entry 单 store 标量 alloca 提升。

效果：

- `90_many_locals`、`92_register_alloc` 等标量压力功能样例明显受益。

限制：

- 没有 Phi。
- 循环变量仍然大量落栈。

### C4：数组地址和分支后端质量

实现：

- GEP 只作为 load/store 地址时不再单独落栈。
- load/store 直接使用 AArch64 地址偏移形式。
- 比较只用于条件分支时直接生成条件跳转。

效果：

- 数组、矩阵、转置类样例汇编体积下降。
- `transpose0`、`03_sort1`、`shuffle0` 定向性能通过。

### C5：轻量后端缓存

实现：

- 同一基本块内值寄存器缓存。
- 基本块边界清空缓存。
- 函数调用后清空缓存。
- store 后清空缓存。

说明：

- 这是短生命周期缓存，不是真正寄存器分配。
- 不做 liveness。
- 不跨基本块保持。

### C6：阶段检查点

最新完整功能：

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --run-timeout 90
```

结果：

```text
140/140 passed in 246.5s
```

最新完整性能：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --run-timeout 300 \
  --jobs 4 \
  --report ./build/perf-work/full_performance_parallel_300s
```

结果：

```text
54/60 passed in 713.8s
Total compile_ms: 2326.5
Total link_ms: 80296.8
Total run_ms: 2466205.9
```

未通过项：

- `h-8-01/02/03`：ARM 性能目录缺 `.in`，导致假 `WRONG`。
- `many_mat_cal-1/2/3`：300 秒运行超时。

`h-8` 完整输入复测：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../compiler2026-riscv/testcases/performance/performance \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --filter h-8- \
  --run-timeout 120 \
  --jobs 3 \
  --report ./build/perf-work/h8_complete_inputs_after_fix
```

结果：

- `h-8-01`：PASS，`872.9ms`
- `h-8-02`：PASS，`867.9ms`
- `h-8-03`：PASS，`876.7ms`

## O2 对照状态

工具已建立：

- `tests/compare_o2.py`
- `tests/sysy_for_gcc.h`

已做过代表样例对照：

- `shuffle0`：我们的运行时间约 `13189.2ms`，GCC O2 约 `2752.1ms`，约慢 `4.79x`。

尚未完成全量 O2 对照。原因是第二阶段仍有 `many_mat_cal-*` 300 秒超时，全量 O2 对照更适合作为第三阶段大检查点执行。

## 错误与超时分类

### 已确认不是编译器错误

`h-8-01/02/03`：

- ARM 性能目录缺 `.in`。
- 测试脚本在无输入下运行程序，输出自然和 `.out` 不一致。
- 使用完整输入后全部 PASS。

### 已确认是性能慢

`many_mat_cal-1/2/3`：

- 300 秒仍超时。
- 主要考察多轮矩阵计算、三重循环、数组地址和循环变量优化。
- 当前缺全局 Mem2Reg、寄存器分配、LICM、归纳变量强度削减和数组地址递推。

`huffman-01/02/03`：

- 300 秒能通过，但约 `252s-254s`。
- 主要瓶颈是高频 helper、模拟位运算和分支。
- 当前缺函数内联、位运算模式识别和更强寄存器分配。

`h-1-01`：

- 300 秒能通过，约 `146.6s`。
- 主要瓶颈是递归和函数调用开销。
- 当前缺尾递归消除和小函数内联。

## 尚未完成的优化

第三阶段应优先补齐：

- Phi-based 全局 Mem2Reg。
- liveness analysis。
- 线性扫描或图着色寄存器分配。
- LICM。
- 循环归纳变量分析。
- 循环强度削减。
- 数组地址递推优化。
- 小函数内联。
- 尾递归消除。
- 通用位运算模式识别。
- AArch64 peephole 和指令调度。

## 第二阶段最终判断

第二阶段完成了：

- CoreIR 中端骨架。
- `-O1` 正确管线。
- 基础优化 Pass。
- CoreIR AArch64 后端。
- 功能测试全量正确性。
- 性能测试和 O2 对照工具。
- 性能问题分类文档。

第二阶段没有完成：

- 公开性能全 PASS。
- O2 水平性能。
- 真正 SSA。
- 真正寄存器分配。
- 循环级和过程间优化。

合理结论：

```text
功能正确性：已达成。
性能正确性：大部分达成，h-8 为输入缺失假错。
性能水平：第二阶段基础优化有效，但 many_mat_cal 仍超时。
下一阶段：进入 Phase 3，按通用循环/数组/过程间优化继续推进。
```
