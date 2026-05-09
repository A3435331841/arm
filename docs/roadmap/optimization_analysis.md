# `src` 项目整体优化分析报告

## 1. 结论先行

这份 `src` 代码不是一个“从前端到成熟后端都已经稳定”的编译器，而是一个**正在从 AST 直出后端迁移到 CoreIR + AArch64 后端**的系统。

当前项目里，最值得做、而且最有把握真正带来收益的优化，不是平均发力，而是分层推进：

| 优化项 | 能不能优化当前编译器 | 主要优化对象 | 建议优先级 | 结论 |
|---|---|---:|---:|---|
| Cache 优化 | 能 | 生成代码性能、部分编译器运行时 | 高 | 值得做，但重点应放在地址递推、块布局、寄存器/访存局部性，不是泛泛“加缓存” |
| 全函数向量化 | 部分能 | 生成代码性能 | 中高 | 现有基础不错，但“全函数向量化”应落到“循环向量化 + SLP 向量化”，不能直接按字面理解 |
| 代码体积优化 | 能 | 生成代码体积、编译器二进制体积 | 中高 | 值得做，但 `Machine Outliner` 直接上手条件不够，先做 size-aware pass 和后端收缩更现实 |
| 归纳变量优化 | 很能 | 生成代码性能 | 很高 | 这是当前项目最该补强的优化之一，现有实现已经有雏形，但精度和稳定性明显不够 |
| 函数重排 | 能 | I-cache、分支命中、编译器二进制布局 | 中 | 可以做，但最好配合静态调用图或 PGO，否则收益有限 |
| 指令重排 | 能 | AArch64 生成代码性能 | 高 | 当前后端几乎没有真正的调度，补一个局部 scheduler 会很有价值 |
| 多线程优化 | 部分能 | 编译器自身编译速度 | 中 | 适合“按函数并行优化/生成代码”；不适合现在就做自动并行化用户程序 |
| LTO | 部分能 | 编译器自身性能/体积 | 中高 | 对“编译器可执行文件本身”很值得；对“用户程序”暂时不成立，因为项目还不支持多模块链接优化 |
| 反馈类优化（PGO 等） | 能 | 编译器自身、将来的生成代码 | 中高 | 对编译器本身很值得；对生成代码也值得，但工程量明显更大 |

如果只按 ROI 排序，我建议当前版本优先做：

1. 归纳变量优化 / 地址递推修复与增强  
2. 指令重排 / 简单机器级调度  
3. Cache 相关的块布局与访存局部性优化  
4. 代码体积优化中的 size-aware inline / peephole / epilogue merging  
5. 让向量化从 `experimental` 走向 `O2/O3` 可控启用  
6. 编译器自身的 PGO + LTO  

---

## 2. 项目整体结构与当前状态

### 2.1 项目分层

这个 `src` 目录的结构非常清晰，基本可以分成 6 层：

| 层次 | 目录 | 作用 |
|---|---|---|
| 前端 | `frontend/` | 词法、语法、AST |
| AST 级改写 | `rewrite/`、`hir/` 的一部分 | 在 AST 或较高层 IR 上做模式优化 |
| CoreIR 降级 | `core_ir/lowering/` | AST -> CoreIR |
| CoreIR 优化 | `core_ir/passes/`、`analysis/` | 标量优化、CFG 简化、mem2reg、LICM、内联等 |
| CoreIR AArch64 后端 | `core_ir/backend/` | CoreIR -> AArch64 汇编 |
| 旧后端 | `backend/` | AST 直出 AArch64，主要用于非优化路径 |

从入口看，`-O1/-O2/-O3` 现在都进入同一条“优化路径”，而不是分层次的优化等级；未优化时仍走旧后端。[main.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/main.cpp:24) [main.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/main.cpp:87)

### 2.2 当前已经有的优化能力

CoreIR 优化管线已经具备不少基础设施：

- 局部 load forwarding、单块 mem2reg、全局标量 mem2reg
- 常量折叠
- 代数化简
- 基本块 CSE 与支配树 CSE
- CFG 简化、线性块合并、DCE
- 小函数内联
- LICM
- Phi 降级到边存储

这些 pass 都已经串进 `runCoreIROptimizations()`。[core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1851)

项目还已经具备向量 IR 类型和 AArch64 NEON 指令发射能力：`v4i32` / `v4f32`、`VLoad/VStore/VAdd/VMul/...` 都已经定义并能生成汇编。[core_ir/ir/core_ir.h](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/ir/core_ir.h:13) [core_ir/ir/core_ir.h](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/ir/core_ir.h:151) [core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:995)

后端也已经有一些“轻量寄存器分配/缓存”：

- 把热点标量 alloca 绑定到 `x19-x28` / `w19-w28`
- 把热点参数和值固定到这些 callee-saved 寄存器
- 给全局地址做 `x10-x12` 缓存

这说明项目已经不是“完全没有后端优化”的状态。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:403) [core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:643)

### 2.3 当前最关键的限制

当前架构也有几个很明显的短板，这些短板会直接决定哪些优化现在适合做、哪些不适合硬上：

- `-O1/-O2/-O3` 语义没有区分，目前只是同一开关。[main.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/main.cpp:41)
- 向量化只在 `--experimental-core-ir` 下启用，不是稳定的 `O2/O3` 能力。[main.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/main.cpp:43) [main.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/main.cpp:97)
- CoreIR 后端仍以“栈槽物化 + 少量固定寄存器缓存”为主，不是真正的机器寄存器分配器。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:860)
- 指令顺序基本就是 IR 顺序，`genBlock()` 直接按原顺序输出，没有机器级调度。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:987)
- 数组地址递推和尾递归优化在 CoreIR 管线里被明确关闭，因为已经观测到回退。这个信号很重要：说明**优化方向是对的，但实现质量还不够**。[core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1927)
- 已有活跃性与 live interval 分析，但还没接成真正的线性扫描或图着色寄存器分配器。[analysis/liveness.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/analysis/liveness.cpp:18) [analysis/liveness.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/analysis/liveness.cpp:97)

---

## 3. 对“优化目前的编译器”这句话的准确拆解

这组优化其实分成两条完全不同的目标：

### 3.1 优化“编译器生成的代码”

这条线关注的是：用户输入 SysY 程序后，你的编译器产出的 AArch64 汇编是否更快、更小。

下面这些主要属于这一类：

- Cache 优化
- 全函数向量化
- 代码体积优化
- 归纳变量优化
- 函数重排
- 指令重排

### 3.2 优化“编译器这个可执行程序本身”

这条线关注的是：你的编译器自己跑得更快、更省空间，尤其是在评测机或批量编译时更稳定。

下面这些主要属于这一类：

- 多线程优化
- LTO
- PGO
- 一部分函数重排
- 一部分 cache / 代码体积优化

下面我会按这两条线交叉说明，但每个优化我都会明确“主要优化谁”。

---

## 4. Cache 优化

## 4.1 结论

**能优化，而且值得做。**  
但这里最有价值的不是“给编译器内部加哈希缓存”，而是：

- 对生成代码做**数据局部性**优化
- 对后端做**寄存器 / 访存局部性**优化
- 对函数 / 基本块布局做**I-cache 友好**优化

### 4.2 当前项目里已经有的基础

当前项目已经有一些 cache/locality 相关的前置条件：

- CoreIR 里数组访问最终都会变成 `GEP(base, byteOffset)`，地址表达式已经被显式化，这对后续做地址递推很关键。[core_ir/lowering/ast_to_ir.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/lowering/ast_to_ir.cpp:656)
- CoreIR 后端已经在做热点值的寄存器固定和全局地址缓存。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:403) [core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:654)
- 线性块合并、CFG 简化已经在做，这能减少不必要的控制流跳转，对 I-cache 也有帮助。[core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1732)

### 4.3 当前瓶颈

当前最大的 cache 相关浪费在两类位置：

1. 数组地址在前端降 IR 时，经常被生成为 `mul + add + gep` 链，循环里重复算偏移。[core_ir/lowering/ast_to_ir.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/lowering/ast_to_ir.cpp:667)
2. 数组地址递推 pass 虽然已经存在，但步长计算几乎是“近似返回 4”，精度明显不够，而且整个 pass 已被总管线禁用。[hir/array_recurrence.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/array_recurrence.cpp:24) [core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1933)

### 4.4 应该怎么做

建议分 4 步落地：

1. 修复地址递推 pass  
落点：
[analysis/induction_var.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/analysis/induction_var.cpp:68)  
[hir/array_recurrence.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/array_recurrence.cpp:27)

具体改法：

- 不要把 stride 写死成 `4`
- 按 `elem_size * trailing_dims_product` 精确计算字节步长
- 支持 `iv * c + k`、`base + iv * stride` 这类派生地址形式
- 只对“单一基址、单一访问步长、无 loop-carried store/load 冲突”的访问启用

2. 给地址递推加寄存器压力模型  
现在这个 pass 之所以会在 `huffman`、`matrix` 上回退，根因大概率不是“地址递推思想错误”，而是**递推后多占了长期存活寄存器，反而增加 spill 或破坏调度**。  
因此必须给它加：

- 只在循环体较小、活跃值数量不高时启用
- 只对被多次使用的地址表达式启用
- 对多 latch、多出口循环保守处理

3. 做静态块布局  
当前 `genFunction()` 是按 `func->blocks()` 的顺序直接输出基本块。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:982)  
建议在输出前做一次简单布局：

- 让最可能 fall-through 的 successor 紧跟当前块
- 把冷分支块尽量后置
- 先做静态启发式：循环回边尽量近、错误路径尽量远

4. 再考虑软件预取和 loop blocking  
这一步不是现在的第一优先级。  
在这个项目当前成熟度下，先把地址递推、寄存器压力、块布局做好，收益会比“盲上预取”高得多。

### 4.5 是否推荐

**强烈推荐。**  
但推荐的不是“泛化 cache 优化”，而是**归纳变量 + 地址递推 + 块布局**这三件事情一起做。

---

## 5. 全函数向量化

## 5.1 结论

**部分能做，而且已经有非常明确的雏形。**  
但“全函数向量化”这个说法在工程上要改写成两类能力：

- 循环向量化（Loop Vectorization）
- 基本块/表达式树向量化（SLP Vectorization）

当前项目已经有第一类的一部分，没有第二类。

### 5.2 当前实现到了哪一步

项目已经具备了相当完整的 NEON IR 和后端发射链路：

- IR 类型支持 `v4i32` / `v4f32`。[core_ir/ir/core_ir.h](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/ir/core_ir.h:13)
- IR 指令支持 `VLoad/VStore/VAdd/VSub/VMul/VFMA/...`。[core_ir/ir/core_ir.h](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/ir/core_ir.h:151)
- 后端能发出 `ld1/st1/fadd/fmul/dup` 等 NEON 指令。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:1770)
- 已有循环向量化 pass，会生成 vector loop + remainder loop。[hir/vectorize.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/vectorize.cpp:248)

### 5.3 现在为什么还不能叫“全函数向量化”

因为当前向量化的合法化条件非常保守：

- 只接受步长为 1 的归纳变量。[hir/vectorize.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/vectorize.cpp:260)
- 只接受 `i < bound` 风格退出条件。[hir/vectorize.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/vectorize.cpp:271)
- 循环体里不能有调用。[hir/vectorize.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/vectorize.cpp:280)
- store 必须通过 GEP
- 若 load 访问的数组同时在循环里被写，则直接放弃。[hir/vectorize.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/vectorize.cpp:295)
- 不支持依赖 IV 的 store 值
- 本质上只覆盖“规则数组循环 + 纯算术 + 可直线映射到 4-lane NEON”的情况

此外，更关键的一点是：这个 pass 目前仍然是 `experimental`，并没有成为正常 `-O2/-O3` 的一部分。[main.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/main.cpp:97) [core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1905)

### 5.4 具体如何应用

建议分三层推进：

1. 先把当前 loop vectorizer 稳定化  
要补的不是“新花样”，而是合法化与成本模型：

- reduction 识别：求和、点积、min/max
- 更稳的 alias / dependence 判定
- 尾处理策略：当前是 remainder loop，未来可加 predication 或更优 epilogue
- 向量化收益阈值：小 trip count 循环不要向量化

2. 新增 SLP 向量化  
落点建议放在 CoreIR pass 层，而不是 AST 层。  
理由很简单：SLP 更依赖 SSA 风格的数据流，而不是 AST 语法树。

可以先支持这两种模式：

- 连续 4 个对相邻地址的 load/store
- 4 个同构算术表达式（例如 `a[i]+b[i]`, `a[i+1]+b[i+1]`, ...）

3. 重新定义优化等级  
建议：

- `-O1`：不开向量化
- `-O2`：默认开稳定的 loop vectorization
- `-O3`：再开更激进的 SLP / 更高 inline 阈值 / 可选 unroll

### 5.5 是否推荐

**推荐，但不要追求“全函数向量化”这个名字本身。**  
这个项目应该追求的是：**把已存在的 loop vectorizer 做稳，再补一个简单 SLP**。

---

## 6. 代码体积优化

## 6.1 结论

**能做，而且应该做。**  
但直接照搬 LLVM 的 `Machine Outliner` 思路，不是这个项目当前最合适的第一步。

### 6.2 当前状态

当前和 code size 相关的能力主要有：

- 线性块合并、CFG 简化、DCE、CSE，能减少一部分冗余 IR。[core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1854)
- 汇编级 peephole 只有 3 类小改写：删自拷贝 `mov`、消 `str+ldr`、合并相邻 `str` 为 `stp`。[rewrite/a64_peephole.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/rewrite/a64_peephole.cpp:97)
- 有小函数内联，但没有 size-aware 阈值，也没有 `Os/Oz` 策略。[core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1360)

### 6.3 `Machine Outliner` 现在能不能直接上

**不能直接按 LLVM 的方式上。**

原因不是“这个优化没价值”，而是**当前架构缺少 Machine IR 层**：

- 现在 CoreIR 后端是边读 IR 边直接发字符串汇编
- 没有一个稳定的“已选择指令但尚未输出”的机器指令序列
- 没有机器基本块层面的寄存器活跃信息、call clobber 信息、可重入边界

在这种结构下，真正像 LLVM 那样做 outliner，成本会很高，而且很难保证正确性。

### 6.4 更现实的体积优化路线

建议按下面顺序做：

1. 增加 `-Os` / `-Oz` 风格的 pass 配置  
当前 `-O1/-O2/-O3` 没区别，这是明显缺口。[main.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/main.cpp:41)

建议：

- `-Os`：禁用激进内联、禁用向量化、保守 LICM
- `-Oz`：进一步压低 inline 阈值，偏向 CFG 合并、尾合并

2. 做 size-aware inline  
当前 `inlineSmallFunctions()` 只看函数是否小，不看 callsite 数量、代码膨胀比例、是否在循环里。[core_ir/passes/passes.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/passes/passes.cpp:1285)

应该增加：

- `estimated_growth = callee_inst_count * call_count_delta`
- 在 `Os/Oz` 下只有单次调用、单块、单返回、无浮点扩张时才内联

3. 做尾合并和共享结尾块  
你已经有统一 `retBlock_` 的思路在 ASTToIR 里存在。[core_ir/lowering/ast_to_ir.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/lowering/ast_to_ir.cpp:245)  
可以进一步做：

- identical tail block merging
- cold error path merge
- branch inversion + fallthrough 布局

4. 扩展汇编 peephole  
当前 peephole 太弱，可以继续加：

- `add/sub #0` 消除
- `cmp reg, #0` + `cset` 的短模式收缩
- 连续 `movz/movk` 的常量物化复用
- `ldr/str` 地址模式收缩
- prologue/epilogue 中更多 `stp/ldp` 组合

5. 最后再考虑“简化版 outliner”  
如果确实要做，可以做**文本级或 MachineSeq 级 outliner**，但必须满足：

- 只提取长度明显大于 `bl + ret` 开销的重复序列
- 不能跨 label、call、分支、栈指针调整边界
- 只在 `Os/Oz` 下启用

### 6.5 是否推荐

**推荐。**  
但推荐顺序是：

`size-aware pass` > `peephole 扩展` > `tail merge` > `简化版 outliner`

而不是一上来就做 `Machine Outliner`。

---

## 7. 归纳变量优化

## 7.1 结论

**非常值得做，而且这是当前项目最关键的增强点之一。**

### 7.2 现有基础很好，但精度不够

项目已经有归纳变量识别：

- 能识别 `phi(init, i + c)` / `phi(init, i - c)` 这种 canonical IV。[analysis/induction_var.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/analysis/induction_var.cpp:6)
- 数组地址递推 pass 也已经基于 IV 去尝试把 `gep(base, iv * stride)` 变成指针 phi。[hir/array_recurrence.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/hir/array_recurrence.cpp:135)

但问题很明显：

- `findInductionVars()` 只支持很窄的 canonical 形式
- `computeGEPStride()` 基本是启发式返回 `4`
- `array_recurrence` 只处理 `step=1`
- 对多维数组、派生 IV、多个 latch、store/load 依赖、寄存器压力，处理都不完整

### 7.3 为什么这项优化优先级这么高

因为当前很多内层循环性能问题，本质上都能追溯到“地址/索引算多了”：

- `lowerLValAddr()` 会把每个索引都变成乘法和加法链。[core_ir/lowering/ast_to_ir.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/lowering/ast_to_ir.cpp:667)
- 这类表达式即使后面做常量折叠和 CSE，也不一定能彻底消掉
- AArch64 后端虽然有常量乘法特化，但对动态索引仍然要付出代价

归纳变量优化做好以后，会直接推动：

- Cache 局部性改善
- 指令数下降
- 向量化合法化更容易
- 后端更容易使用 post-increment 风格地址更新

### 7.4 应该怎么做

建议补成一个“简化版 SCEV / IVSimplify”体系：

1. 规范化循环入口  
在 Loop pass 前做：

- 唯一 preheader
- 唯一 latch（尽量）
- header 中 phi 规范化

2. 扩展 IV 识别  
除了 `i = phi(init, i + c)`，还要支持：

- `i = phi(init, i + step_expr)` 中 step_expr 为 loop-invariant 常量表达式
- 派生 IV：`j = i * c + k`
- 指针 IV：`p = phi(base, p + stride)`

3. 做 strength reduction  
把这类表达式从循环体里移出去：

- `base + i * stride`
- `i * elem_size`
- `i * dim_stride + j * elem_size`

4. 把 array recurrence 从“近似版”改成“可上线版”  
当前 pass 的雏形可以保留，但至少要补：

- 精确 stride
- 使用次数阈值
- 依赖检查
- 寄存器压力启发式
- 回退条件更严格

### 7.5 是否推荐

**强烈推荐，而且建议排在整个优化计划前二。**

---

## 8. 函数重排

## 8.1 结论

**能做，但属于中优先级。**

### 8.2 当前状态

当前模块输出顺序基本是：

- 先按模块顺序输出全局
- 再按 `Module::functions()` 的顺序输出函数

后端没有做任何函数布局优化。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:829)

### 8.3 为什么它不是最高优先级

因为在当前项目里，真正大的损耗更可能来自：

- 栈槽过多
- 地址计算过多
- 指令顺序差
- 向量化覆盖面低

函数重排当然会影响 I-cache，但它通常要配合**热度信息**才会明显有效。

### 8.4 具体怎么做

可以分成两类：

1. 静态函数重排  
基于调用图和简单启发式：

- `main` 放前
- 被频繁调用的小工具函数靠近调用者簇
- 冷路径函数后置
- 强连通递归组作为一个 cluster

2. PGO 驱动的函数重排  
如果将来有 profile：

- 按执行频率排序函数
- 按 call edge weight 聚类
- 热函数放同一页或相近页面，提升 I-cache/TLB 命中

### 8.5 应用点

最直接的落点是：

- 在 `genModule()` 里不要直接遍历 `mod->functions()`，而是在输出前做一个 reorder 结果表。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:829)

### 8.6 是否推荐

**推荐，但要放在 IV/调度之后。**  
没有 profile 的情况下，先做简单静态布局即可，不值得投入太复杂的算法。

---

## 9. 指令重排

## 9.1 结论

**能做，而且很值得做。**

### 9.2 当前状态

当前 CoreIR 后端输出非常直接：

- `genFunction()` 逐块输出
- `genBlock()` 清空寄存器缓存后，按 IR 中的指令顺序逐条发射

这意味着当前几乎没有真正的机器级指令调度。[core_ir/backend/ir_to_aarch64.cpp](/mnt/d/compiler2026-arm-addd-xjx/src/core_ir/backend/ir_to_aarch64.cpp:987)

### 9.3 为什么这里有真实收益

AArch64 上很常见的收益点包括：

- 提前发起 load，推迟使用 load 结果，隐藏 load-use latency
- 把地址生成与 ALU 指令交错，减少流水线停顿
- 让 `cmp` 更贴近对应分支，但又不阻塞前面的计算
- 提高 `stp/ldp`、`adrp+add`、`movz/movk` 等组合序列的局部性

而现在这个后端完全没有做这些事。

### 9.4 具体如何应用

建议按两步走：

1. 先建立“机器指令缓冲层”  
不要在 `genInstruction()` 里立刻输出字符串，而是先生成一个轻量 `MachineInst` 序列，再做局部调度，最后打印。

最小字段就够：

- opcode
- defs / uses
- latency class
- hasSideEffects
- mayLoad / mayStore / mayCall

2. 做 basic block 级 list scheduling  
不需要一开始就做全局调度，先做局部块内调度就够：

- 构建依赖 DAG
- 按 ready list 选可发射指令
- 优先提升：load、地址准备、长延迟指令
- 保守处理 store/call/branch

### 9.5 配套建议

指令重排要和以下两件事一起做，否则收益会被冲掉：

- 更好的寄存器分配
- 更好的地址递推 / IV strength reduction

否则你只是把一堆本来就很重的栈槽代码换个顺序。

### 9.6 是否推荐

**推荐，优先级高。**  
这是当前后端从“能跑”向“有性能竞争力”迈的一大步。

---

## 10. 多线程优化

## 10.1 结论

**部分能做，但要分清楚对象。**

### 10.2 如果是“自动并行化用户程序”

**当前不建议做。**

原因：

- 现有 IR / analysis 还没到自动并行化所需的依赖分析深度
- 没有线程运行时模型
- 没有并行 for、任务划分、同步原语、内存模型支持

这会把项目从“编译优化”直接拉到“并行编译器 + 运行时系统”，跨度太大。

### 10.3 如果是“让编译器本身并发工作”

**可以做，而且是合理方向。**

最适合并行的粒度是**按函数并行**：

- dominator / loop / liveness 等分析按函数独立
- CoreIR 标量优化大多数也可按函数独立跑
- AArch64 代码生成也可按函数写到独立字符串缓冲区，最后汇总

### 10.4 当前哪些地方适合并行

1. CoreIR 优化阶段  
前提：把涉及 `Module` 共享状态的地方拆开，尽量按 `Function` 纯局部处理。

2. AArch64 代码生成阶段  
`genFunction()` 天然可以并行，只要：

- 每个函数独立生成到 `std::string`
- 最后按预定顺序拼接

3. 统计与分析预处理  
比如 call graph、函数大小、loop 数量、候选热度，这些都适合并发收集。

### 10.5 当前的限制

现有实现里有不少共享可变状态，不适合直接并发：

- `Module` 常量池与函数容器
- `IRToAArch64` 的成员状态完全是对象内可变
- 某些 pass 会修改 CFG、block、phi、use-list

所以正确的路线不是“给现有代码外面套一个线程池”，而是：

- 先把 pass 改成 per-function 纯局部接口
- 明确共享只读 / 共享可写边界
- 再引入线程池

### 10.6 是否推荐

**中等推荐。**  
如果你的目标是“提升生成代码质量”，它不是最先做的。  
如果你的目标是“提升编译器吞吐量”，它很值得，但要放在 IR/后端稳定之后。

---

## 11. LTO 链接时优化

## 11.1 结论

**能做，但要分清对象。**

### 11.2 对“编译器这个程序本身”

**非常值得。**

这个项目已经拆成很多翻译单元：

- `frontend/*.cpp`
- `analysis/*.cpp`
- `rewrite/*.cpp`
- `hir/*.cpp`
- `core_ir/**/*.cpp`
- `backend/*.cpp`

这正是 LTO 能发挥作用的典型场景。  
它能帮助：

- 跨文件内联
- 死代码删除
- 常量传播
- 更好的函数布局
- 更小更快的编译器二进制

### 11.3 对“编译器生成的用户程序”

**当前基本不成立。**

原因很直接：

- 当前编译器输入看起来是单个 `.sy` 源文件
- 输出是 `.s` 汇编
- 项目里没有自己的 object 生成、模块合并、链接阶段 IR 保留机制

所以现在没法对“用户程序的多个翻译单元”做真正 LTO。

### 11.4 如何应用到当前项目

如果目标是优化编译器自身：

- 给项目补一个正式构建系统
- Release 构建增加 `-flto`
- 若担心构建速度，用 ThinLTO

建议默认策略：

- Debug：不开 LTO
- Release：开 ThinLTO
- Benchmark / Contest build：开 Full LTO + `-O3`

### 11.5 是否推荐

**对编译器本身：推荐。**  
**对生成代码：当前阶段不推荐把精力投在“做用户程序 LTO”上。**

---

## 12. 反馈类优化（PGO / Sample PGO 等）

## 12.1 结论

**值得做，而且对“编译器自身”比对“用户程序”更容易先见效。**

### 12.2 为什么 PGO 适合这个项目

这个项目现在最大的问题不是“完全没优化”，而是：

- 哪些优化该开、哪些不该开，缺少热度依据
- 哪些函数该内联、哪些块该前置，缺少真实执行分布
- 向量化、地址递推、函数重排，都缺少成本模型

PGO 正好提供这些依据。

### 12.3 先做哪一类 PGO

建议顺序：

1. 编译器自身 PGO  
这最现实，收益也最快。

做法：

- instrumented build 编译器
- 用一组 SysY 功能/性能测试集跑 profile
- 再用 profile 重新构建 release 编译器

收益点：

- 前端热点函数布局
- CoreIR pass 热路径内联
- 后端分支布局
- 整体 I-cache 改善

2. 生成代码的 profile-aware 优化  
这能做，但工程量明显更大。

你需要新增：

- 被编译程序的 profile 采样或插桩机制
- profile 文件格式
- profile 回灌到 CoreIR
- 用 edge weight / block frequency 驱动：
  - inline
  - block layout
  - vectorization
  - loop unroll
  - cold block sinking

### 12.4 和函数重排、指令重排的关系

这几项不是平行关系，而是上下游关系：

- 没有 PGO，函数重排只能靠静态启发式
- 没有 PGO，指令重排只能靠固定 latency 模型
- 没有 PGO，向量化和内联的阈值只能拍脑袋

所以从中长期看，PGO 是这些优化的“决策质量放大器”。

### 12.5 是否推荐

**推荐。**  
最现实的第一步是：**先给编译器自己做 PGO，而不是先做生成代码的 PGO。**

---

## 13. 这些优化在当前项目中的具体落点

下面给一个更工程化的映射表。

| 优化项 | 首选落点 | 次级落点 | 不建议首选的地方 |
|---|---|---|---|
| Cache 优化 | `analysis/induction_var.cpp`、`hir/array_recurrence.cpp` | `core_ir/backend/ir_to_aarch64.cpp` 的块布局 | AST 层手工模式改写 |
| 全函数向量化 | `hir/vectorize.cpp` | 新增 `core_ir/passes/slp_vectorize.cpp` | 旧 `backend/` |
| 代码体积优化 | `core_ir/passes/passes.cpp`、`rewrite/a64_peephole.cpp` | `core_ir/backend/ir_to_aarch64.cpp` | 直接做复杂 Machine Outliner |
| 归纳变量优化 | `analysis/induction_var.cpp` | `hir/array_recurrence.cpp`、`core_ir/lowering/ast_to_ir.cpp` | 仅靠 peephole 修补 |
| 函数重排 | `core_ir/backend/ir_to_aarch64.cpp` 的 `genModule()` | 将来的链接阶段 | AST 层 |
| 指令重排 | `core_ir/backend/ir_to_aarch64.cpp` | 新增 machine instruction buffer | CoreIR 文本层 |
| 多线程优化 | CoreIR per-function pass driver | per-function codegen buffer | 前端 AST 递归代码里强行并行 |
| LTO | 构建系统 | Release 构建配置 | 编译器前后端源码本身 |
| 反馈优化 | 构建系统 + pass 参数 | block layout / inline / vector cost model | 先做复杂 profile 格式 |

---

## 14. 我建议的实施顺序

## Phase 1：先把现有优化“修到可信”

- 修复归纳变量和数组地址递推
- 为地址递推加寄存器压力/使用次数阈值
- 扩展 peephole
- 区分 `O1/O2/O3`

理由：  
这是当前收益最高、风险最低的一层，而且能直接解决你代码里已经暴露出的回退问题。

## Phase 2：把后端从“直接发字符串”升级到“可调度后端”

- 引入轻量 machine instruction buffer
- 做 basic block 局部调度
- 做 block layout / fallthrough layout
- 把 size-aware 策略补全

理由：  
没有这一步，指令重排、outliner、很多 code size 优化都只能做得很浅。

## Phase 3：把向量化从实验能力变成常规能力

- 稳定 loop vectorizer
- 加成本模型
- 补 reduction
- 再考虑 SLP

理由：  
你已经有 NEON IR 和后端了，基础投入已经花掉一大半，现在真正缺的是“能稳定上线”的合法化与收益模型。

## Phase 4：优化编译器自身

- 正式构建系统
- Release + LTO
- 编译器自身 PGO
- 视吞吐量需求再加 per-function 并行

理由：  
这些对工程质量和评测稳定性都好，但它们不是当前生成代码质量的首要瓶颈。

---

## 15. 逐项最终判断

### 15.1 最应该立即投入的

- 归纳变量优化
- 指令重排
- Cache 相关的地址递推与块布局

### 15.2 可以做，但要控制预期

- 全函数向量化
- 代码体积优化
- 函数重排

### 15.3 更适合放在编译器工程化阶段

- 多线程优化
- LTO
- PGO

### 15.4 不建议现在按字面硬上

- 直接做 LLVM 风格 `Machine Outliner`
- 自动并行化用户程序
- 面向用户程序的多模块 LTO

---

## 16. 最终建议

如果目标是**让这个编译器现在就更强**，我给出的最务实排序是：

1. 把 `induction variable + array recurrence` 做准、做稳  
2. 给后端补一个局部 instruction scheduler  
3. 补 block/function layout，改善 I-cache 与分支局部性  
4. 新增 `Os/Oz` 与 size-aware inline / peephole  
5. 让向量化从 `experimental` 变成受控的 `O2/O3` 能力  
6. 最后再做编译器自身的 PGO + LTO  

一句话概括：

**这个项目最缺的不是“再多加几个优化名词”，而是把已经有雏形的 CoreIR 中层优化和 AArch64 后端优化，沿着归纳变量、调度、布局这三条主线真正做扎实。**
