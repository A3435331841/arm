# 方案三：强折中方案详解

## 1. 方案定位

它不是最保守的方案，也不是最激进的方案，而是：

> 在“可落地的经典分层编译器”与“追求结构最优的高级优化系统”之间，选择一个兼顾上限、实现成本、协作难度和演化稳定性的强折中方案。

这个“折中”不是简单平均，而是有明确取舍的：

- 保留经典主线，因为它清晰、稳定、好组织
- 引入更高级的骨架，因为后期一定会堆很多优化，不能让系统失控

本方案的目标非常明确：

- 前期能快速形成合理架构
- 中期能顺利加大量高收益 Pass
- 后期不会退化成“分层之后堆 Pass 的大工厂”

***

## 2. 方案一句话概括

> 使用 `Typed AST + Structured HIR + SSA Core IR + Machine IR` 作为纵向主线，并引入 `Shared Analysis + Effect System + Rewrite Engine + Hint-Preserving Lowering` 四个横向骨架，构建一套既可工程落地、又具有长期扩展优势的编译器结构。

***

## 3. 为什么需要这个方案

如果只看三种方案的两端：

- 方案一的问题是：结构很稳，但后期可能变成传统 Pass Pipeline
- 方案二的问题是：结构上限很高，但抽象和实现门槛都太高

所以团队更现实的问题不是“哪套理论最漂亮”，而是：

> 有没有一套结构，既能保证主线清晰、可实现，又能从一开始埋下足够强的骨架，让以后堆很多 Pass 时仍然优雅？

方案三就是对此的回答。

***

## 4. 方案总图

本方案推荐的数据流如下：

```text
SysY Source
-> Lexer / Parser
-> AST
-> Typed AST
-> Structured HIR
-> HIR Canonicalization + Semantic Analysis
-> Lowering to SSA Core IR
-> Scalar / Loop / Memory Optimization
-> Lowering to Machine IR
-> Machine Optimization
-> RISC-V Assembly
```

它的完整系统结构应理解为：

```text
             +----------------------+
             | Shared Analysis      |
             +----------------------+
                       |
Typed AST -> Structured HIR -> SSA Core IR -> Machine IR -> Assembly
               |               |              |
               +---------------+--------------+
                       |
             +----------------------+
             | Effect System        |
             +----------------------+
                       |
             +----------------------+
             | Rewrite Engine       |
             +----------------------+
```

这说明本方案不是“只有纵向流水线”，而是“纵向主线 + 横向骨架”。

***

## 5. 结构主线

## 5.1 纵向四层

### 5.1.1 Typed AST

职责：

- 解决语言语义

### 5.1.2 Structured HIR

职责：

- 保留结构化控制流
- 挂接高层语义信息
- 作为后续优化和 Lowering 的高层缓冲层

### 5.1.3 SSA Core IR

职责：

- 成为主要优化层
- 承载控制流、值流、标量优化、循环优化

### 5.1.4 Machine IR

职责：

- 处理目标机相关问题

## 5.2 横向四骨架

### 5.2.1 Shared Analysis

所有重要分析统一管理。

### 5.2.2 Effect System

所有关键 op/inst 显式记录副作用语义。

### 5.2.3 Rewrite Engine

局部重写统一规则化。

### 5.2.4 Hint-Preserving Lowering

在 HIR -> SSA 的 lowering 中保留 loop/access/purity 等信息。

***

## 6. 这个方案与另外两个方案的本质区别

### 6.1 与方案一相比

方案三不是单纯的经典 pipeline，因为：

- analysis 被提升为系统级基础设施
- effect 被显式建模
- rewriting 被独立出来
- HIR 到 SSA 的 lowering 不是单纯信息丢弃，而是带 hint 迁移

### 6.2 与方案二相比

方案三不追求：

- 全局延迟 lowering
- 全局 affine / island
- 过重的多级语义结构

而是选择：

- 保留高价值 hint
- 用轻量结构承接 loop/array 语义
- 让高级骨架服务标准主线

***

## 7. 四层 IR 具体怎么做

## 7.1 Typed AST

这一层很明确，只负责语义闭包。

### 应完成内容

- 符号绑定
- 类型检查
- const 求值
- 数组维度求值
- 函数签名绑定
- 内置函数语义绑定
- 隐式 cast 插入

### 不应做的事

- 不直接考虑寄存器
- 不直接做目标相关 lowering
- 不在这里做复杂 CFG 优化

***

## 7.2 Structured HIR

这是方案三最重要的一层。

它的目标不是像方案二那样成为非常重的语义平台，而是：

- 足够表达结构
- 足够挂接信息
- 足够服务 Lowering 和高层规范化

### 7.2.1 建议的基本节点

- `ModuleOp`
- `FuncOp`
- `IfOp`
- `LoopOp`
- `CallOp`
- `ReturnOp`
- `LoadOp`
- `StoreOp`
- `GepOp`
- `CmpOp`
- `CastOp`
- `ConstOp`
- `BinaryOp`
- `UnaryOp`

### 7.2.2 为什么建议 `LoopOp`

我更倾向在这一层不要过分区分 `for` 和 `while`，而是统一成带属性的 `LoopOp`。

属性可以包括：

- init
- cond
- step
- preheader style
- canonicalized?

这样更适合后面挂 loop hint。

### 7.2.3 建议挂载的 HIR 属性

这是本方案的关键。

每个关键 op 可挂：

- `TypeInfo`
- `EffectKind`
- `PurityFlag`
- `LoopHint`
- `AccessPattern`
- `RangeHint`
- `ValueShape`

### 7.2.4 HIR 的关键价值

不是“又多一层 IR”，而是：

- 前端语义不直接砸进 SSA
- 高层结构可先统一整理
- loop / array / effect / purity 信息有地方挂

***

## 7.3 SSA Core IR

这是通用优化主层。

### 7.3.1 数据结构建议

- `Module`
- `Function`
- `BasicBlock`
- `Instruction`
- `Value`
- `Phi`

### 7.3.2 指令分类建议

- 算术指令
- 比较指令
- 控制流指令
- 内存指令
- 调用指令
- 转换指令
- 常量与 Phi

### 7.3.3 本方案对 SSA 层的特殊要求

不是做普通 SSA 就结束，而是：

- SSA 指令应可绑定 effect 信息
- SSA 层应能保留从 HIR 迁移来的 hint

例如：

- loop normalized?
- induction var candidate
- access stride
- contiguous load/store
- reduction candidate

这些可以作为 metadata、side table 或 analysis seed 存在。

***

## 7.4 Machine IR

### 7.4.1 推荐组件

- `MachineFunction`
- `MachineBlock`
- `MachineInst`
- `MachineOperand`
- `VirtualReg`
- `PhysicalReg`
- `StackSlot`

### 7.4.2 需要解决的问题

- 指令选择
- 调用约定
- 栈帧布局
- Phi 消除
- 寄存器分配
- 窥孔优化
- block layout

***

## 8. 横向骨架怎么做

## 8.1 Shared Analysis

方案三里，这个系统一定要比方案一更强，但又不需要像方案二那样过重。

### 8.1.1 最低配必须有

- CFG
- DominatorTree
- LoopInfo
- def-use
- EffectSummary
- PuritySummary

### 8.1.2 第二阶段建议补

- AliasLite
- ValueNumbering
- SCCP lattice
- AccessPatternSummary
- ReductionInfo

### 8.1.3 设计原则

- 先实现少量高收益分析
- 每个分析都设计清楚 invalidation
- 所有 Pass 通过统一接口获取分析

***

## 8.2 Effect System

这是方案三与方案一之间最关键的升级点之一。

### 8.2.1 最小 effect 分类

- `NoEffect`
- `ReadMem`
- `WriteMem`
- `ReadWriteMem`
- `ControlEffect`
- `CallUnknown`

### 8.2.2 函数级 summary

- `Pure`
- `ReadOnly`
- `Impure`

### 8.2.3 为什么这个系统很关键

它会直接简化：

- DCE
- GVN
- LICM
- motion
- Inline 判定
- machine scheduling / code motion 的合法性判断

### 8.2.4 为什么它适合做折中

因为它的收益非常高，但比完整 memory SSA、重型 alias framework 轻得多。

***

## 8.3 Rewrite Engine

### 8.3.1 设计原则

- 不引入过重 DSL
- 先用 C++ matcher + pattern registry
- 高层和中层分开维护规则集

### 8.3.2 规则分层

#### HIR Rules

- 简单控制流折叠
- cast 折叠
- 高层常量折叠
- 短路规范化

#### Core IR Rules

- 代数化简
- cmp / br 规范化
- load/store 简化
- strength-like 局部变换

#### Machine Rules

- peephole
- branch folding
- move 消除

### 8.3.3 这个引擎的意义

它能避免：

- 规则逻辑散落在很多 pass 中
- 一点小变换都写一个单独 pass

***

## 8.4 Hint-Preserving Lowering

这是方案三里我最看重的另一个点。

### 8.4.1 基本思想

当 HIR 降到 SSA 时：

- 结构控制流会被展平
- 但不能把所有高层信息一起丢掉

### 8.4.2 要保留哪些 hint

- loop normalized?
- induction var
- loop bound / step
- access stride
- contiguous access
- reduction candidate
- function purity
- side effect summary

### 8.4.3 为什么这很重要

因为后面：

- LICM
- StrengthReduction
- LoopSimplify
- cache-oriented loop transform

都会受益。

### 8.4.4 这是折中方案的精髓

它不像方案二那样保留完整高级结构到最后，
但也不像方案一那样较早让高层信息全部散失。

***

## 9. 详细数据流

## 9.1 源码到 Typed AST

和传统方案一致：

- 词法
- 语法
- 语义

这里的关键是把语言语义一次性封口。

## 9.2 Typed AST 到 Structured HIR

这里是第一次重要转换。

变化：

- 语法节点变成结构化操作
- `if/while/call/load/store/cast/gep` 变成统一 IR 形式
- 语义被压缩到 IR 属性上

## 9.3 HIR 规范化与语义分析

变化：

- 结构被整理
- loop/access/purity/effect 信息被显式标注

## 9.4 HIR 到 SSA Core

变化：

- 结构化控制流被展平为 CFG
- 标量变量进入 SSA
- hint 迁移到 metadata / side table / analysis seed

## 9.5 SSA Core 到 Machine IR

变化：

- 目标机约束引入
- 抽象值流转为寄存器/栈槽/立即数/标签

## 9.6 Machine IR 到汇编

变化：

- 最终机器组织变成汇编文本

***

## 10. 详细 Pass 组织

## 10.1 Phase A：Front-End Semantic Closure

处理：

- `SymbolResolution`
- `TypeCheck`
- `ConstEval`
- `InsertImplicitCast`
- `BuiltinBinding`

## 10.2 Phase B：AST -> Structured HIR

处理：

- `ASTToHIR`
- `NormalizeShortCircuit`
- `NormalizeLValue`
- `EarlyConstFold`

## 10.3 Phase C：HIR Canonicalization + Semantic Inference

处理：

- `CanonicalizeHIR`
- `SimplifyStructuredCFG`
- `InferEffect`
- `InferPurity`
- `InferLoopHint`
- `InferAccessPattern`
- `DetectReduction`
- `NormalizeLoopForm`

这一阶段是方案三的核心高层整理阶段。

## 10.4 Phase D：Lowering to SSA Core

处理：

- `FlattenCFG`
- `BuildCFG`
- `BuildDomTree`
- `Mem2Reg`
- `AttachHintMetadata`
- `VerifySSA`

## 10.5 Phase E：Scalar Optimization Fixed Point

处理：

- `SCCP`
- `CanonicalizeCoreIR`
- `DCE`
- `SimplifyCFG`
- `GVN/CSE`
- `DCE`
- `SimplifyCFG`

## 10.6 Phase F：Loop / Memory / Interprocedural Optimization

处理：

- `LoopSimplify`
- `LICM`
- `IndVarSimplifyLite`
- `StrengthReduction`
- `SmallInline`
- `TRE`
- `GVN`
- `DCE`

## 10.7 Phase G：Backend

处理：

- `ISel`
- `CallLowering`
- `FrameLowering`
- `PhiElim`
- `RegAlloc`
- `MachinePeephole`
- `BlockLayout`
- `AsmPrinter`

***

## 11. 如果选择这个方案，代码协作怎么组织

这是方案三最现实的一部分。

## 11.1 推荐目录结构

```text
src/
  frontend/
    lexer/
    parser/
    sema/
    ast/
  hir/
    ir/
    builder/
    attrs/
    passes/
  analysis/
    control/
    value/
    memory/
    semantic/
  rewrite/
    hir/
    core/
    machine/
  core_ir/
    ir/
    lowering/
    passes/
  backend/
    machine_ir/
    isel/
    frame/
    regalloc/
    peephole/
    printer/
  support/
    diagnostics/
    utils/
    testing/
```

## 11.2 推荐团队分工

### A：前端负责人

负责：

- Lexer / Parser / AST / Sema

### B：HIR 与语义属性负责人

负责：

- Structured HIR
- HIR Builder
- effect/purity/loop/access 属性

### C：分析与中端负责人

负责：

- Analysis Manager
- Mem2Reg
- SCCP / DCE / GVN / LICM

### D：后端负责人

负责：

- Machine IR
- ISel
- ABI
- Frame
- RegAlloc
- Peephole

### E：基础设施与评测负责人

负责：

- 测试框架
- regression
- benchmark
- dump / compare 工具

## 11.3 协作边界

### 前端和 HIR 的边界

- 前端交付 Typed AST
- 不直接碰 HIR 内部重写逻辑

### HIR 和 SSA 的边界

- HIR 负责结构和 hint
- SSA 负责优化和数据流

### SSA 和 Backend 的边界

- Backend 不再补语言语义
- SSA 输出必须是语义正确、结构稳定的中端结果

***

## 12. 如果选择这个方案，建议开发顺序

## 12.1 第一阶段：打通主线

先实现：

- Typed AST
- Structured HIR
- HIR -> SSA
- SSA -> Machine IR
- 基本汇编输出

目标：

- 跑通最小主线

## 12.2 第二阶段：把骨架补齐

实现：

- Shared Analysis 基础版
- Effect System
- Rewrite Engine 基础版

目标：

- 让后续优化站在统一基础设施上

## 12.3 第三阶段：中端优化闭环

实现：

- `Mem2Reg`
- `SCCP`
- `DCE`
- `SimplifyCFG`
- `GVN/CSE`

目标：

- 建立第一轮强优化闭环

## 12.4 第四阶段：loop / memory 强化

实现：

- `LoopInfo`
- `InferLoopHint`
- `InferAccessPattern`
- `LICM`
- `IndVarSimplifyLite`
- `StrengthReduction`

## 12.5 第五阶段：后端强化

实现：

- 更好的 RegAlloc
- Machine Peephole
- Block Layout

***

## 13. 这个方案的优点

### 13.1 主线清晰

仍然是标准的四层主线，易于团队理解。

### 13.2 不会轻易退化成 pass pile

因为它从一开始就把：

- analysis
- effect
- rewriting
- hint-preserving lowering

独立成骨架。

### 13.3 loop / array / memory 优化上限更高

虽然不做重型 affine/island，但 hint 保留已经能显著提升后续优化质量。

### 13.4 实现门槛可控

比方案二简单很多，又比方案一更有长期结构优势。

### 13.5 非常适合“先做结构，再持续叠加优化”

这点和你们现在的讨论目标很契合。

***

## 14. 这个方案的缺点

### 14.1 抽象复杂度高于方案一

需要认真设计：

- HIR 属性系统
- Analysis Manager
- effect 定义
- hint lowering

### 14.2 如果设计不认真，容易变成“多一层 HIR 的方案一”

也就是说：

- 不是有 HIR 就算升级
- 关键是那四个横向骨架必须真的落地

### 14.3 中间状态可能比较多

在开发过程中，你们会遇到：

- HIR 正确
- 但 hint 不够稳定
- SSA 跑通
- 但 hint 利用不足

需要逐步补强，而不是一步到位。

***

## 15. 适合什么样的团队

特别适合：

- 想认真搭结构
- 又不想一开始走过重方案
- 后续确定会不断叠加优化
- 希望长期主线稳、但结构上又明显强于普通 pipeline

如果团队内部讨论结果是：

- 不追最保守
- 也不想直接上最高抽象难度

那这个方案通常会成为最有竞争力的选择。

***

## 16. 风险点

### 16.1 HIR 属性系统设计过粗

会导致后续 hint 毫无价值。

### 16.2 Analysis Manager 设计过重

会导致前期开发停滞。

### 16.3 effect 分类过粗或过细

过粗：

- 优化保守，收益低

过细：

- 实现复杂度大幅上升

### 16.4 Lowering 时 hint 丢失

这是方案三最需要防的风险。

***

## 17. 团队讨论时最值得问的几个问题

如果要决定是否选方案三，建议团队围绕下面几个问题讨论：

1. 我们是否愿意在一开始就单独设计 HIR 属性系统？
2. 我们是否愿意把 analysis 做成全局服务，而不是 Pass 私有工具？
3. 我们是否认可 effect system 的价值，并愿意维护它？
4. 我们是否要在 lowering 中显式保留 loop/access/purity hint？
5. 我们是否希望后续加很多 Pass 时仍保持结构整洁？

如果这些问题大多回答“是”，那方案三通常是最合理的。

***

## 18. 结论

方案三的本质不是“中间路线”，而是：

- 主线采用成熟工程结构
- 内核植入更高级的优化骨架

它最大的价值在于：

> 它既能让你们从今天开始搭系统，又能让未来不断叠加优化时不至于走向结构失控。

它最大的特点是：

> 不盲目追求最重抽象，但主动保留对长期上限最重要的部分。

因此，如果团队希望在“可落地”和“结构最优意识”之间找到一个真正强的平衡点，方案三通常是最值得优先考虑的方案。
