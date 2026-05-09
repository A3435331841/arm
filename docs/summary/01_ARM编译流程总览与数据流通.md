# ARM 编译流程总览与数据流通

> 编译器：compiler2026-arm | 源语言：SysY2022 | 目标：AArch64 (ARMv8-A) | 日期：2026-05-08

---

## 一、整体架构概览

```
┌─────────────┐
│  SysY 源码   │  (.sy)
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────────────────────────────────┐
│                       前端 (Frontend)                        │
│  src/frontend/lexer.cpp   → 词法分析 (Token Stream)          │
│  src/frontend/parser.cpp  → 语法分析 (AST)                   │
│  src/frontend/ast.h       → AST 节点定义                      │
└──────┬──────────────────────────────────────────────────────┘
       │
       ├─── -O0 路径 ──────────────────────────────────────┐
       │                                                     │
       │   ┌──────────────────────────────────────────┐     │
       │   │  旧 AArch64 后端 (Phase 1)                 │     │
       │   │  src/backend/aarch64_codegen.cpp          │     │
       │   │  AST → 直接出 AArch64 汇编                 │     │
       │   └──────────────────┬───────────────────────┘     │
       │                      │                              │
       │                      ▼                              │
       │               AArch64 Assembly (.s)                 │
       │                                                     │
       └─── -O1 路径 ──────────────────────────────────────┐│
                                                           ││
   ┌───────────────────────────────────────────────┐       ││
   │  AST 级重写 (Pre-IR)                           │       ││
   │  src/rewrite/repeated_reduction.cpp            │       ││
   │  src/rewrite/bit_patterns.cpp                  │       ││
   │  src/hir/tail_recursion.cpp                    │       ││
   └──────┬────────────────────────────────────────┘       ││
          │                                                 ││
          ▼                                                 ││
   ┌───────────────────────────────────────────────┐       ││
   │  AST→IR 降级                                   │       ││
   │  src/core_ir/lowering/ast_to_ir.cpp            │       ││
   └──────┬────────────────────────────────────────┘       ││
          │                                                 ││
          ▼                                                 ││
   ┌───────────────────────────────────────────────┐       ││
   │  CoreIR 中端优化管线 (Phase 2/3)               │       ││
   │  src/core_ir/passes/passes.cpp                 │       ││
   │  src/rewrite/ir_rewrite.cpp                    │       ││
   │  src/hir/vectorize.cpp  (Phase 4)              │       ││
   └──────┬────────────────────────────────────────┘       ││
          │                                                 ││
          ▼                                                 ││
   ┌───────────────────────────────────────────────┐       ││
   │  CoreIR→AArch64 后端 (Phase 2/3/4)             │       ││
   │  src/core_ir/backend/ir_to_aarch64.cpp         │       ││
   └──────┬────────────────────────────────────────┘       ││
          │                                                 ││
          ▼                                                 ││
   ┌───────────────────────────────────────────────┐       ││
   │  AArch64 汇编 Peephole (后置)                  │       ││
   │  src/rewrite/a64_peephole.cpp                  │       ││
   └──────┬────────────────────────────────────────┘       ││
          │                                                 ││
          ▼                                                 ││
      AArch64 Assembly (.s)                                 ││
                                                            ││
      ┌─ 链接 ─────────────────────────────────────┐       ││
      │  aarch64-linux-gnu-gcc + libsysy_runtime.a  │       ││
      └──────┬──────────────────────────────────────┘       ││
             │                                                ││
             ▼                                                ││
      ARM 可执行文件 → qemu-aarch64 运行                       ││
```

---

## 二、两条编译路径详解

### 2.1 非优化路径 (`-O0`)：AST 直出模式

```
SysY → Lexer → TokenStream → Parser → AST → AArch64CodeGen → .s
```

- 入口：`src/main.cpp:140-141`
- 后端：`src/backend/aarch64_codegen.cpp`
- 特点：栈式变量分配，无寄存器优化，每个操作直接生成对应指令
- 用途：功能正确性基准线，O1优化后回归对照

### 2.2 优化路径 (`-O1`)：IR 管线模式

```
SysY → Lexer → TokenStream → Parser → AST
  → AST重写(重复归约外提/位运算识别/尾递归消除)
  → AST→IR降级
  → CoreIR优化管线(6轮迭代)
  → CoreIR→AArch64后端(含寄存器分配/强度削减/Phi保留)
  → A64 peephole(冗余mov消除/str-ldr合并/stp配对)
  → .s
```

- 入口：`src/main.cpp:100-137`
- 大文件保护：源码 > 50000 字节自动回退到 O0 路径

---

## 三、数据流通详情

### 3.1 前端数据流

```
源文件 (.sy)
    ↓
Lexer::scan() → vector<Token>
    ├── Token类型: 关键字/标识符/字面量/运算符/分隔符
    ├── Token附带: 行号、字符串值、整数值、浮点值
    └── 特殊处理: 注释跳过、多字符运算符识别(<=, >=, ==, !=, &&, ||)
    ↓
Parser::parseCompUnit() → CompUnit
    ├── 递归下降解析器
    ├── 产生AST节点: Expr(LVal, IntLit, FloatLit, Binary, Unary, Call, Cast)
    │                Stmt(Assign, If, While, Break, Continue, Return, Block)
    │                Decl(VarDecl, ConstDecl, FuncDef)
    └── CompUnit: decls + funcDefs 集合
```

### 3.2 CoreIR 数据结构

```
Module
  ├── Function[]          (函数列表)
  │     ├── BasicBlock[]  (基本块列表，SSA形式)
  │     │     ├── Instruction[] (指令列表)
  │     │     │     ├── Opcode: Br/CondBr/Ret/Alloca/Load/Store/
  │     │     │     │           Add/Sub/Mul/SDiv/SRem/And/Or/Xor/Shl/Shr/
  │     │     │     │           FAdd/FSub/FMul/FDiv/
  │     │     │     │           ICmp/FCmp/Call/GEP/Phi/Neg/FNeg/
  │     │     │     │           SIToFP/FPToSI/BitCast/Mov/
  │     │     │     │           VAdd/VSub/VMul/VDiv/VFMA/VLoad/VStore/
  │     │     │     │           VSplat/VExtract  (向量化)
  │     │     │     └── operands: Value*[] (SSA Use链)
  │     │     └── terminator (最后一条必须是跳转/返回)
  │     └── Argument[]    (函数参数，也是Value)
  ├── GlobalVar[]          (全局变量/数组)
  └── ConstInt/ConstFloat  (常量池，去重)
```

### 3.3 后端数据流 (IR → AArch64)

```
CoreIR Module
    ↓
IRToAArch64::generate()
    ↓ 逐函数处理
├── 寄存器分配策略:
│   ├── scratch: x0-x18 (调用者保存)
│   ├── callee-saved: x19-x28 (被调用者保存，用于热点标量寄存器化)
│   ├── frame pointer: x29 (fp)
│   ├── link register: x30 (lr)
│   ├── 向量寄存器: v0-v31 (NEON)
│   └── 特殊保留: x8-x18用于Phi解析
├── 指令选择:
│   ├── 算数: add/sub/mul/sdiv → AArch64 对应指令
│   ├── 常量乘法: 移位+加法组合 (emitMulByConst)
│   ├── 常量除法: 魔数乘法替代 (emitSignedDivByPositiveConst)
│   ├── 常量加法: add/sub immediate (emitAddConst)
│   ├── 地址加载: adrp+add (emitLoadGlobalAddr)
│   ├── 访存: ldr/str (w/x/s/d 宽度选择)
│   ├── GEP: 直接降为 [base, wIdx, sxtw] 索引寻址
│   ├── Phi: 在分支边上复制操作数
│   └── 向量: vadd/vsub/vmul/vdiv/vfma/ld1/st1 (NEON)
└── 汇编文本
```

---

## 四、优化 pipeline 完整调度序列

定义于 `src/core_ir/passes/passes.cpp:2082`，函数 `runCoreIROptimizations()`:

```
=== Phase A: 基础清理 (最多4轮迭代至收敛) ===
Iter 0-3:
  1. localLoadForwarding         // 同块内 load-store 前向替换
  2. singleBlockScalarMem2Reg     // 单块内 allocas 提升为 SSA 值
  3. constFold                    // 常量折叠
  4. applyIRAlgebraicRewrite      // IR 代数化简 (neg(neg(x))→x 等)
  5. basicBlockCSE                // 基本块内公共子表达式消除
  6. mergeLinearBlocks            // 合并线性基本块链
  7. simplifyCFG                  // CFG 简化 (常量条件分支消除, 死块删除)
  8. dce                          // 死代码消除

=== Phase B: 全局 Mem2Reg + 二次清理 (最多2轮) ===
  9. globalScalarMem2Reg          // 完整 SSA 构造 (Phi插入 + 批量数据流分析)
  Iter 0-1 (仅当 Mem2Reg 有变更):
    localLoadForwarding, constFold, IRAlgebraicRewrite,
    basicBlockCSE, dominatorTreeCSE, mergeLinearBlocks,
    simplifyCFG, dce

=== Phase C: 标量优化 ===
 11. inlineSmallFunctions         // 小函数内联 (最大代价24, 总预算256内联)
 12. dominatorTreeCSE             // 支配树全局 CSE
 13. loopInvariantCodeMotion      // 循环不变量外提
  Iter 0-1 (清理):
    constFold, IRAlgebraicRewrite, basicBlockCSE,
    dominatorTreeCSE, mergeLinearBlocks, simplifyCFG, dce

=== Phase D: 可选向量化 (--experimental-core-ir) ===
 15. applyLoopVectorization       // NEON SIMD 循环向量化 (4x32-bit)
  清理: (1轮)

=== Phase E: 高优化 (当前禁用，需改进代价模型) ===
    applyArrayAddressRecurrence   // 地址递推/指针循环优化 (已禁用)
    eliminateTailRecursion        // 尾递归消除 (已禁用)
    applyBitPatternRecognition    // 位运算模式识别 (已禁用)
```

### 优化守卫条件

| 阈值 | 值 | 说明 |
|------|-----|------|
| 单函数最大指令数 | 4000 | 超过则跳过该函数优化 |
| 模块最大总指令数 | 12000 | 超过则跳过整个模块优化 |
| Mem2Reg 最大 alloca 数 | 64 | 超过则跳过该函数 Mem2Reg |
| DomTreeCSE 上限 | 3000 | 单函数指令数超过则跳过 |
| LICM 上限 | 5000 | 单函数指令数超过则跳过 |

---

## 五、文件职责速查表

| 模块 | 路径 | 职责 |
|------|------|------|
| 入口 | `src/main.cpp` | 参数解析、双路径调度 |
| 词法 | `src/frontend/lexer.h/.cpp` | Token 解析 |
| 语法/AST | `src/frontend/parser.h/.cpp`, `ast.h` | 递归下降解析、AST 定义 |
| O0 后端 | `src/backend/aarch64_codegen.h/.cpp` | AST 直出 AArch64 汇编 |
| IR 定义 | `src/core_ir/ir/core_ir.h/.cpp` | SSA IR、Value/Inst/BB/Func/Module |
| IR 降级 | `src/core_ir/lowering/ast_to_ir.h/.cpp` | AST → CoreIR |
| IR 优化 | `src/core_ir/passes/passes.h/.cpp` | 优化管线总控 + 各 Pass 实现 |
| O1 后端 | `src/core_ir/backend/ir_to_aarch64.h/.cpp` | CoreIR → AArch64 代码生成 |
| 支配分析 | `src/analysis/dominators.h/.cpp` | 支配树、IDom、支配边界 |
| 循环分析 | `src/analysis/loop_info.h/.cpp` | 自然循环检测、预头部创建 |
| 活跃性分析 | `src/analysis/liveness.h/.cpp` | use/def 分析、活跃区间 |
| 归纳变量 | `src/analysis/induction_var.h/.cpp` | 归纳变量识别、GEP 跨度计算 |
| CFG 工具 | `src/analysis/cfg_utils.h/.cpp` | 可达块、alloca 安全检查 |
| IR 代数重写 | `src/rewrite/ir_rewrite.h/.cpp` | IR 级代数化简 |
| 汇编 Peephole | `src/rewrite/a64_peephole.h/.cpp` | 汇编文本级 peephole |
| 重复归约 | `src/rewrite/repeated_reduction.h/.cpp` | AST 级重复归约外提 |
| 位运算识别 | `src/rewrite/bit_patterns.h/.cpp` | AST 级位运算模式替换 |
| 尾递归消除 | `src/hir/tail_recursion.h/.cpp` | AST 级尾递归→循环 |
| 向量化 | `src/hir/vectorize.h/.cpp` | NEON SIMD 循环向量化 |
| 数组递推 | `src/hir/array_recurrence.h/.cpp` | GEP→指针递推优化 |
| 运行时 | `lib/sysy_runtime.c` | putint/getint/putfloat/getfloat 等 |
| 测试脚本 | `tests/run_functional.py` | 功能测试: compiler + qemu-aarch64 |
| 性能测试 | `tests/run_performance.py` | 性能测试: 计时 + O2 对照 |
