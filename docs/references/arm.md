# 2026 全国大学生计算机系统能力大赛 · 编译系统设计赛 · ARM 赛道

> **版本**: v3.0-详细优化版
> **赛道**: ARM 后端
> **竞赛官网**: <https://compiler.educg.net/#/index?TYPE=26COM>
> **官方仓库**: <https://gitlab.eduxiji.net/csc1/nscscc/compiler2026/-/tree/main/>
> **源语言**: SysY2022
> **目标平台**: AArch64 (ARMv8-A)

***

## 目录

- [第一部分：竞赛背景与目标分析](#第一部分竞赛背景与目标分析)
- [第二部分：硬件平台深度建模](#第二部分硬件平台深度建模)
- [第三部分：前端完整设计](#第三部分前端完整设计)
- [第四部分：三层 IR 体系](#第四部分三层-ir-体系)
- [第五部分：分析基础设施](#第五部分分析基础设施)
- [第六部分：中端标量优化](#第六部分中端标量优化)
- [第七部分：函数间优化](#第七部分函数间优化)
- [第八部分：循环优化](#第八部分循环优化)
- [第九部分：NEON 向量化](#第九部分neon-向量化)
- [第十部分：AArch64 后端](#第十部分aarch64-后端)
- [第十一部分：性能测试全覆盖](#第十一部分性能测试全覆盖)
- [第十二部分：工程管理与排期](#第十二部分工程管理与排期)

***

# 第一部分：竞赛背景与目标分析

## 1.1 竞赛规则要点

编译系统设计赛要求参赛队伍实现一个能将 SysY2022 语言编译到目标平台汇编/可执行文件的编译器。评测分为两大维度：

| 维度          | 权重（参考往年）  | 核心要求                         |
| ----------- | --------- | ---------------------------- |
| **功能正确性**   | 约 40%-50% | 通过所有功能测试样例，输出正确的 stdout 和返回值 |
| **性能**      | 约 30%-40% | 生成代码在目标平台上的运行时间，与参考编译器对比     |
| **技术文档与答辩** | 约 10%-20% | 设计方案清晰度、工程能力、创新性             |

**关键策略**：

1. **功能分不能丢** — 任何一个功能测试失败都是直接扣分，性能优化带来的增益远不如功能失败的损失。
2. **性能分按相对排名** — 不必击败 GCC -O3，但要在参赛队中领先。
3. **答辩加分项** — 双后端、可验证 Pipeline、硬件感知优化都是亮点。

## 1.2 评测环境推测与适配

根据往年经验和官方仓库信息：

```text
评测流程：
1. 编译器编译 SysY 源文件生成 .s 汇编
2. 评测环境用 gcc/as/ld 将 .s 与 runtime 链接成可执行文件
3. 在目标硬件/QEMU 上运行，比对 stdout 和 return code
4. 性能测试重复运行取最优/中位数时间
```

必须适配：

- 汇编输出格式：GNU as 兼容的 AArch64 汇编
- runtime 函数签名：严格匹配官方 `libsysy.a` 或等价实现
- 命令行接口：`compiler -S -o output.s input.sy`（至少支持此形态）
- 无外部依赖：编译器本身不依赖 LLVM/GCC 库

## 1.3 SysY2022 语言特性清单

| 特性      | 细节                                                              | 编译器影响                       |
| ------- | --------------------------------------------------------------- | --------------------------- |
| 基本类型    | `int`(32-bit signed), `float`(IEEE 754 single)                  | 类型系统需处理隐式转换                 |
| `void`  | 仅用于函数返回类型                                                       | 无返回值检查                      |
| `const` | 编译期常量，数组维度必须 const                                              | const 折叠必须完整                |
| 一维/多维数组 | `int a[3][4]`、函数参数 `int a[][4]`                                 | GEP 计算、行主序、首维可缺省            |
| 初始化列表   | `{1, {2,3}, {4,5,6}}` 嵌套                                        | 规范化是高频错点                    |
| 全局变量    | 可 const/非 const，默认零初始化                                          | .data/.bss/.rodata 分段       |
| 控制流     | `if/else`, `while`, `break`, `continue`, `return`               | 无 `for`/`switch`/`do-while` |
| 运算符     | `+ - * / %`，关系、逻辑、单目 `! - +`                                    | `%` 对 float 不支持             |
| 短路求值    | `&&` `\|\|` 必须短路                                                | 不能直接按位运算                    |
| 函数      | 支持递归，参数传值，数组参数传指针                                               | 调用约定严格对齐 ABI                |
| 作用域     | 块作用域嵌套                                                          | 符号表栈式管理                     |
| 注释      | `//` 和 `/* */`                                                  | 嵌套注释需测试                     |
| 字面量     | 十进制/八进制/十六进制整数，十进制/十六进制浮点                                       | `0x1.2p3` 等需支持              |
| 运行时库    | `getint`/`putint`/`getfloat`/`putfloat`/`getarray`/`putarray` 等 | 副作用建模                       |

## 1.4 官方仓库结构分析

```text
compiler2026/
├── SysY2022语言定义/         # 语言规范文档
├── SysY运行时库/             # libsysy 源码和头文件
├── 功能测试用例/             # .sy 源文件 + .in 输入 + .out 期望输出
├── 性能测试用例/             # 性能测试 .sy 文件
└── README.md
```

必须做：

- 把官方功能测试全部纳入 CI，零容忍失败
- 性能测试逐个分析，建立优化 → 收益映射
- runtime 库接口精确匹配，包括 `_sysy_starttime`/`_sysy_stoptime` 的行号参数

***

# 第二部分：硬件平台深度建模

## 2.1 目标硬件：ARMv8-A / Cortex-A 系列

ARM 赛道评测板通常基于 Cortex-A53 或 Cortex-A72 级处理器。本方案以 **Cortex-A72** 为主、**Cortex-A53** 为兼容目标设计，两者均为 ARMv8-A，差异主要在微架构：

### Cortex-A72 关键参数

| 参数                | 数值                                    | 对编译器的意义               |
| ----------------- | ------------------------------------- | --------------------- |
| 架构                | ARMv8-A AArch64                       | 完整 64-bit 指令集         |
| 流水线               | 3-wide decode, out-of-order, 15-stage | OoO 可隐藏部分延迟，但好的调度仍有帮助 |
| L1I Cache         | 48 KB, 3-way                          | 代码膨胀有上限               |
| L1D Cache         | 32 KB, 2-way                          | 数组 tiling 参考此大小       |
| L2 Cache          | 512KB-4MB (配置相关)                      | 大矩阵工作集参考              |
| NEON              | 128-bit, 2 pipelines                  | 4×i32 / 4×f32 每周期可双发  |
| 整数 ALU            | 2 pipelines                           | 简单运算 1 cycle          |
| 整数 MUL            | `mul/madd` 3-4 cycles latency         | MADD/MSUB 值得使用        |
| 整数 DIV            | `sdiv` 4-20 cycles                    | 常量除法必须替换              |
| FP ADD/MUL        | 4 cycles latency, 可 pipeline          | FMA 通常同延迟             |
| FP DIV            | 6-18 cycles                           | 尽量避免或用倒数              |
| Load L1 hit       | 4 cycles                              | load 后需填充独立指令         |
| Store             | 1 cycle dispatch                      | store 较便宜             |
| Branch mispredict | \~15 cycles                           | 可预测分支低成本，不可预测高代价      |

### Cortex-A53 关键差异

| 参数     | A53                              | 影响             |
| ------ | -------------------------------- | -------------- |
| 流水线    | 2-wide decode, in-order, 8-stage | 调度更重要，OoO 无法帮忙 |
| L1I    | 32 KB                            | 代码大小更敏感        |
| L1D    | 32 KB                            | 同上             |
| 整数 MUL | 3 cycles                         | 类似             |
| NEON   | 128-bit, 1 pipeline              | 向量化收益仍在但吞吐减半   |

### 2.2 TargetInfo 数据结构

```cpp
struct AArch64TargetInfo : public TargetInfo {
    // === 基本 ISA ===
    Arch arch = AArch64;
    int xlen = 64;
    int intBits = 32;
    int floatBits = 32;
    int ptrBits = 64;

    // === 微架构 ===
    std::string cpu = "cortex-a72"; // 或 "cortex-a53"
    bool isOutOfOrder = true;       // A72=true, A53=false
    int issueWidth = 3;             // A72=3, A53=2
    int robSize = 128;              // A72 ROB 近似

    // === 缓存模型 ===
    int l1dBytes     = 32 * 1024;
    int l1iBytes     = 48 * 1024;   // A72=48K, A53=32K
    int l2Bytes      = 1024 * 1024;
    int cacheLineBytes = 64;

    // === SIMD ===
    bool hasNEON     = true;
    int vectorBits   = 128;
    int vectorLanes_i32 = 4;
    int vectorLanes_f32 = 4;

    // === 指令延迟模型 ===
    int latency_alu      = 1;
    int latency_mul      = 3;
    int latency_madd     = 4;
    int latency_sdiv_min = 4;
    int latency_sdiv_max = 20;
    int latency_load_l1  = 4;
    int latency_fadd     = 4;
    int latency_fmul     = 4;
    int latency_fmadd    = 4;
    int latency_fdiv_min = 6;
    int latency_fdiv_max = 18;
    int penalty_branch_mispredict = 15;

    // === 地址模式 ===
    bool hasScaledRegOffset   = true;  // [base, idx, lsl #2]
    bool hasPrePostIndex      = true;  // [base, #imm]!  /  [base], #imm
    bool hasLoadStorePair     = true;  // ldp/stp
    int  loadStoreImmBits     = 12;    // unsigned scaled
    int  addSubImmBits        = 12;    // add/sub immediate

    // === 条件执行 ===
    bool hasConditionFlags = true;
    bool hasCSEL           = true;
    bool hasCSINC          = true;
    bool hasCBZ_CBNZ       = true;

    // === 乘加 ===
    bool hasMADD_MSUB      = true;
    bool hasFMADD_FMSUB    = true;
};
```

## 2.3 指令延迟与吞吐表（供调度器和成本模型使用）

```text
指令类别               | 延迟(cycles) | 吞吐(per cycle) | 执行端口(A72)
-----------------------|-------------|-----------------|-------------
ADD/SUB/AND/ORR/EOR    | 1           | 2               | I0, I1
MOV/MOVZ/MOVK          | 1           | 2               | I0, I1
SHIFT (LSL/LSR/ASR)    | 1           | 2               | I0, I1
CMP/CMN/TST            | 1           | 2               | I0, I1
CSEL/CSINC/CSET        | 1           | 2               | I0, I1
CBZ/CBNZ/B.cc          | 1 (taken)   | 1               | Branch
MUL                    | 3           | 1               | M
MADD/MSUB              | 4           | 1               | M
SMULL/UMULL            | 3           | 1               | M
SDIV (32-bit)          | 4-20        | blocked          | Div
LDR (L1 hit)           | 4           | 1-2             | L
LDP (L1 hit)           | 4           | 1               | L
STR                    | 1 dispatch  | 1-2             | S
STP                    | 1 dispatch  | 1               | S
FADD.S                 | 4           | 1               | FP
FMUL.S                 | 4           | 1               | FP
FMADD.S                | 4           | 1               | FP
FDIV.S                 | 6-18        | blocked          | FP Div
FCVT (int↔fp)          | 4           | 1               | FP
LD1 {v.4s}             | 4           | 1               | L+NEON
ST1 {v.4s}             | 1           | 1               | S+NEON
ADD v.4s               | 3           | 1-2             | NEON
MUL v.4s               | 4           | 1               | NEON
FMLA v.4s              | 4           | 1               | NEON
```

## 2.4 AArch64 寄存器文件详细映射

### 通用寄存器 (31 个 64-bit + SP/ZR)

| ABI 名 | 编号      | 64-bit  | 32-bit  | 分类                     | 编译器策略              |
| ----- | ------- | ------- | ------- | ---------------------- | ------------------ |
| -     | x0/w0   | x0      | w0      | 参数1/返回 caller-saved    | 参数传递首选，短活跃         |
| -     | x1-x7   | x1-x7   | w1-w7   | 参数2-8 caller-saved     | 参数传递               |
| -     | x8      | x8      | w8      | indirect result (rare) | 可作临时               |
| -     | x9-x15  | x9-x15  | w9-w15  | 临时 caller-saved        | 热临时首选              |
| IP0   | x16     | x16     | w16     | intra-procedure call   | linker veneer，尽量不用 |
| IP1   | x17     | x17     | w17     | intra-procedure call   | 同上                 |
| PR    | x18     | x18     | w18     | platform register      | **永不使用**           |
| -     | x19-x28 | x19-x28 | w19-w28 | callee-saved           | 循环 IV、长活跃变量        |
| FP    | x29     | x29     | w29     | frame pointer          | 可选使用               |
| LR    | x30     | x30     | w30     | link register          | 非叶函数保存             |
| SP    | sp      | sp      | wsp     | stack pointer          | 16B 对齐             |
| ZR    | xzr     | xzr     | wzr     | zero register          | 只读零                |

**可分配整数寄存器** = {x0-x15, x19-x28} = 最多 26 个（去掉 x16-x18，保留 x29/x30 视情况）

### 浮点/NEON 寄存器 (32 个 128-bit)

| 编号      | 128-bit | 64-bit  | 32-bit  | 分类                  | 策略            |
| ------- | ------- | ------- | ------- | ------------------- | ------------- |
| v0-v7   | q0-q7   | d0-d7   | s0-s7   | 参数/返回 caller-saved  | f32 参数首选      |
| v8-v15  | q8-q15  | d8-d15  | s8-s15  | callee-saved (低64位) | 长活跃 float     |
| v16-v31 | q16-q31 | d16-d31 | s16-s31 | caller-saved        | 临时 float/NEON |

**注意**：callee-saved 只需保存 d8-d15（低 64 位），高 64 位不保证。如果用 128-bit NEON 向量且 callee-saved，需要完整保存 q8-q15。

***

# 第三部分：前端完整设计

## 3.1 Lexer 详细实现

### 3.1.1 Token 定义

```cpp
enum class TokenKind : uint8_t {
    // 关键字
    KW_const, KW_int, KW_float, KW_void,
    KW_if, KW_else, KW_while,
    KW_break, KW_continue, KW_return,

    // 标识符和字面量
    Ident,
    IntLiteral,       // 十进制/八进制/十六进制
    FloatLiteral,     // 十进制浮点/十六进制浮点/科学计数法
    StringLiteral,    // 仅用于 putf

    // 算术运算符
    Plus, Minus, Star, Slash, Percent,

    // 关系运算符
    Less, LessEq, Greater, GreaterEq, EqEq, BangEq,

    // 逻辑运算符
    AmpAmp, PipePipe, Bang,

    // 赋值
    Eq,

    // 分隔符
    LParen, RParen,
    LBracket, RBracket,
    LBrace, RBrace,
    Comma, Semicolon,

    // 特殊
    Eof, Error
};

struct SourceLoc {
    uint32_t line;
    uint32_t col;
    uint32_t fileID;   // 支持多文件（预留）
};

struct SourceRange {
    SourceLoc begin;
    SourceLoc end;
};

struct Token {
    TokenKind kind;
    SourceRange range;
    std::string_view text;   // 指向源码的 view

    // 解析后的值（避免重复解析）
    union {
        int64_t intVal;
        float   floatVal;
    };
    bool hasValue = false;
};
```

### 3.1.2 数值字面量解析

整数字面量：

```text
十进制: [1-9][0-9]* 或 0
八进制: 0[0-7]+
十六进制: 0[xX][0-9a-fA-F]+
```

**坑点**：

- `0` 是十进制 0，不是八进制
- `08` 不合法，但有些测试可能出现 → 报错
- 溢出检测：`INT32_MAX = 2147483647`，负数用 `-` 一元运算符处理
- `0x80000000` 作为 unsigned 值可能需要注意，但 SysY int 是 signed

浮点字面量：

```text
十进制浮点: [0-9]*.[0-9]+ 或 [0-9]+.[0-9]*
科学计数法: <十进制浮点>[eE][+-]?[0-9]+
十六进制浮点: 0[xX][0-9a-fA-F]*.[0-9a-fA-F]+[pP][+-]?[0-9]+
             或 0[xX][0-9a-fA-F]+[pP][+-]?[0-9]+
```

**实现建议**：

```cpp
Token Lexer::scanNumber() {
    SourceLoc start = currentLoc();
    const char* numStart = cursor;

    if (*cursor == '0' && (cursor[1] == 'x' || cursor[1] == 'X')) {
        cursor += 2;
        // 十六进制整数或十六进制浮点
        while (isHexDigit(*cursor)) cursor++;
        if (*cursor == '.' || *cursor == 'p' || *cursor == 'P') {
            return scanHexFloat(numStart, start);
        }
        return makeIntToken(numStart, start, 16);
    }
    if (*cursor == '0' && isOctDigit(cursor[1])) {
        // 八进制
        while (isOctDigit(*cursor)) cursor++;
        return makeIntToken(numStart, start, 8);
    }
    // 十进制整数或浮点
    while (isDigit(*cursor)) cursor++;
    if (*cursor == '.' || *cursor == 'e' || *cursor == 'E') {
        return scanDecFloat(numStart, start);
    }
    return makeIntToken(numStart, start, 10);
}
```

**单测必须覆盖**：

```text
0, 1, 2147483647, 0777, 0xFF, 0x0, 0xDEAD
1.0, .5, 3., 1e10, 1.5e-3, 0x1.0p0, 0x1.8p1
边界: 0x7FFFFFFF, 0x80000000（作为字面量可能超 int32 范围）
```

### 3.1.3 注释处理

```cpp
void Lexer::skipWhitespaceAndComments() {
    while (true) {
        skipWhitespace();
        if (cursor[0] == '/' && cursor[1] == '/') {
            // 单行注释
            while (*cursor && *cursor != '\n') cursor++;
            continue;
        }
        if (cursor[0] == '/' && cursor[1] == '*') {
            // 多行注释（不嵌套）
            cursor += 2;
            while (*cursor && !(cursor[0] == '*' && cursor[1] == '/')) {
                if (*cursor == '\n') line++;
                cursor++;
            }
            if (*cursor) cursor += 2; // skip */
            else reportError("unterminated block comment");
            continue;
        }
        break;
    }
}
```

## 3.2 Parser 详细实现

### 3.2.1 文法产生式（简化 EBNF）

```text
CompUnit     → {Decl | FuncDef}
Decl         → ConstDecl | VarDecl
ConstDecl    → 'const' BType ConstDef {',' ConstDef} ';'
VarDecl      → BType VarDef {',' VarDef} ';'
BType        → 'int' | 'float'
ConstDef     → Ident {'[' ConstExp ']'} '=' ConstInitVal
VarDef       → Ident {'[' ConstExp ']'} ['=' InitVal]
ConstInitVal → ConstExp | '{' [ConstInitVal {',' ConstInitVal}] '}'
InitVal      → Exp | '{' [InitVal {',' InitVal}] '}'
FuncDef      → FuncType Ident '(' [FuncFParams] ')' Block
FuncType     → 'void' | 'int' | 'float'
FuncFParams  → FuncFParam {',' FuncFParam}
FuncFParam   → BType Ident ['[' ']' {'[' ConstExp ']'}]
Block        → '{' {BlockItem} '}'
BlockItem    → Decl | Stmt
Stmt         → LVal '=' Exp ';'
             | [Exp] ';'
             | Block
             | 'if' '(' Cond ')' Stmt ['else' Stmt]
             | 'while' '(' Cond ')' Stmt
             | 'break' ';'
             | 'continue' ';'
             | 'return' [Exp] ';'
Exp          → AddExp
Cond         → LOrExp
LVal         → Ident {'[' Exp ']'}
PrimaryExp   → '(' Exp ')' | LVal | Number
UnaryExp     → PrimaryExp | Ident '(' [FuncRParams] ')' | UnaryOp UnaryExp
FuncRParams  → Exp {',' Exp}
UnaryOp      → '+' | '-' | '!'
MulExp       → UnaryExp {('*' | '/' | '%') UnaryExp}
AddExp       → MulExp {('+' | '-') MulExp}
RelExp       → AddExp {('<' | '>' | '<=' | '>=') AddExp}
EqExp        → RelExp {('==' | '!=') RelExp}
LAndExp      → EqExp {'&&' EqExp}
LOrExp       → LAndExp {'||' LAndExp}
ConstExp     → AddExp （语义要求编译期可求值）
```

### 3.2.2 赋值语句与表达式语句的二义性解决

核心问题：`Ident` 开头可能是 LVal 赋值也可能是表达式语句（函数调用等）。

```cpp
std::unique_ptr<Stmt> Parser::parseStmt() {
    if (peek().kind == TokenKind::KW_if)       return parseIfStmt();
    if (peek().kind == TokenKind::KW_while)    return parseWhileStmt();
    if (peek().kind == TokenKind::KW_break)    return parseBreakStmt();
    if (peek().kind == TokenKind::KW_continue) return parseContinueStmt();
    if (peek().kind == TokenKind::KW_return)   return parseReturnStmt();
    if (peek().kind == TokenKind::LBrace)      return parseBlock();
    if (peek().kind == TokenKind::Semicolon)   { advance(); return makeEmptyStmt(); }

    // 可能是赋值或表达式语句
    // 策略：先记录位置，解析表达式，如果下一个是 '=' 且表达式是 LVal 则按赋值处理
    auto savedPos = save();
    auto expr = parseExp();

    if (peek().kind == TokenKind::Eq && isLVal(expr.get())) {
        expect(TokenKind::Eq);
        auto rhs = parseExp();
        expect(TokenKind::Semicolon);
        return makeAssignStmt(std::move(expr), std::move(rhs));
    }
    // 否则是表达式语句
    expect(TokenKind::Semicolon);
    return makeExprStmt(std::move(expr));
}
```

### 3.2.3 表达式解析：Precedence Climbing

```cpp
std::unique_ptr<Expr> Parser::parseExpr(int minPrec) {
    auto lhs = parseUnary();
    while (true) {
        int prec = getBinOpPrec(peek().kind);
        if (prec < minPrec) break;
        auto op = advance();
        auto rhs = parseExpr(prec + 1); // left-associative
        lhs = makeBinaryExpr(op, std::move(lhs), std::move(rhs));
    }
    return lhs;
}
```

运算符优先级：

```text
1: ||
2: &&
3: == !=
4: < > <= >=
5: + -
6: * / %
7: 一元 + - !
```

### 3.2.4 短路求值的 CFG 生成

`&&` 和 `||` 必须短路，不能作为普通二元运算。

```text
a && b:
  eval a
  if a == 0 goto false_label      // 短路：a 为假则 b 不求值
  eval b
  result = (b != 0)
  goto end_label
false_label:
  result = 0
end_label:

a || b:
  eval a
  if a != 0 goto true_label       // 短路：a 为真则 b 不求值
  eval b
  result = (b != 0)
  goto end_label
true_label:
  result = 1
end_label:
```

在 HIR→MIR lowering 阶段生成此控制流。

## 3.3 语义分析

### 3.3.1 符号表

```cpp
struct Symbol {
    std::string name;
    enum Kind { Var, Const, Func, Param } kind;
    Type* type;
    int scopeDepth;
    bool isGlobal;

    // const 值
    std::optional<ConstValue> constVal;
    // 数组维度信息
    std::vector<int> dims;
    // 函数专用
    std::vector<Type*> paramTypes;
    Type* returnType;
};

class SymbolTable {
    std::vector<std::unordered_map<std::string, Symbol*>> scopes;
public:
    void enterScope();
    void exitScope();
    Symbol* lookup(const std::string& name);   // 从内向外查找
    Symbol* lookupCurrent(const std::string& name); // 仅当前作用域
    void insert(Symbol* sym);
};
```

### 3.3.2 隐式类型转换规则

```text
int → float:  当二元运算两边类型不同时，int 提升为 float
float → int:  仅在 return int func 内返回 float 值、赋值给 int 变量、传参给 int 形参时
bool → int:   条件表达式结果作为 int 使用时（icmp/fcmp → zext i1 to i32）
int → bool:   条件位置的 int（if/while/&&/||），隐式 != 0
float → bool: 同上，fcmp != 0.0
```

必须在 HIR 或 MIR 中显式插入转换节点，不要让后端猜：

```cpp
enum class CastOp {
    IntToFloat,    // sitofp i32 → f32
    FloatToInt,    // fptosi f32 → i32
    IntToBool,     // icmp ne i32, 0 → i1
    FloatToBool,   // fcmp une f32, 0.0 → i1
    BoolToInt,     // zext i1 → i32
};
```

### 3.3.3 编译期常量求值

`ConstExp` 要求编译期可求值。递归求值器：

```cpp
struct ConstValue {
    enum { Int, Float } kind;
    int32_t intVal;
    float floatVal;
};

std::optional<ConstValue> constEval(HIRNode* node) {
    switch (node->kind) {
    case IntLiteral: return ConstValue{Int, node->intVal};
    case FloatLiteral: return ConstValue{Float, node->floatVal};
    case BinaryOp: {
        auto l = constEval(node->lhs);
        auto r = constEval(node->rhs);
        if (!l || !r) return std::nullopt;
        return evalBinOp(node->op, *l, *r);
    }
    case UnaryOp: ...
    case Ident: {
        auto sym = symbolTable.lookup(node->name);
        if (sym->kind == Symbol::Const) return sym->constVal;
        return std::nullopt;
    }
    default: return std::nullopt;
    }
}
```

**边界单测**：

- `const int a = 2147483647; const int b = a + 1;` → 溢出行为
- `const float x = 1.0 / 3.0;` → 浮点精度
- `const int c = 0x7FFFFFFF;`

### 3.3.4 初始化列表规范化（高频错点！）

这是功能测试中最常出错的地方。必须有独立的 normalizer 和全面单测。

```cpp
// 规范化算法
class InitListNormalizer {
    std::vector<int> dims;      // 例如 [2][3][4]
    int totalElems;             // 24
    std::vector<Constant*> flat; // 展平结果，长度 = totalElems，默认 0

    void normalize(InitNode* node, int depth, int& cursor) {
        if (node->isScalar()) {
            // 标量值
            if (cursor < totalElems) {
                flat[cursor++] = evalConst(node->expr);
            }
        } else {
            // 花括号列表
            // 对齐到当前维度的边界
            int subSize = 1;
            for (int d = depth + 1; d < dims.size(); d++)
                subSize *= dims[d];
            int alignBase = (cursor / subSize) * subSize;
            if (cursor != alignBase) {
                cursor = alignBase + subSize; // 跳到下一个对齐边界？
                // 实际规则更复杂，参见 C11 标准 6.7.9
            }

            for (auto& child : node->children) {
                normalize(child, depth + 1, cursor);
            }
            // 填充到对齐边界
            int nextAlign = ((cursor + subSize - 1) / subSize) * subSize;
            cursor = nextAlign;
        }
    }
};
```

**关键规则**：

1. `{}` 空列表 → 全零
2. 缺失元素补零
3. 嵌套 `{}` 按维度边界对齐
4. 全局变量不初始化 → 全零（`.bss`）
5. 局部数组不初始化 → 不保证值（但竞赛中通常也按零处理）
6. `const` 数组所有元素必须编译期可求值

**必须通过的单测**：

```sysy
int a[2][3] = {{1,2,3},{4,5,6}};           // 标准
int b[2][3] = {{1,2},{3}};                   // b = {1,2,0,3,0,0}
int c[2][3] = {1,2,3,4,5,6};                 // 完全展平
int d[2][3] = {1,2,3,4};                     // d = {1,2,3,4,0,0}
int e[2][3] = {};                             // 全零
int f[2][3] = {{},{1}};                       // f = {0,0,0,1,0,0}
float g[3] = {1, 2.0, 3};                    // 隐式转换
```

## 3.4 Runtime 函数建模

```cpp
void registerRuntimeFunctions(Module& module) {
    // 输入
    module.declareFunction("getint",    {}, Type::I32);
    module.declareFunction("getch",     {}, Type::I32);
    module.declareFunction("getfloat",  {}, Type::F32);
    module.declareFunction("getarray",  {Type::PtrI32}, Type::I32);
    module.declareFunction("getfarray", {Type::PtrF32}, Type::I32);

    // 输出
    module.declareFunction("putint",    {Type::I32}, Type::Void);
    module.declareFunction("putch",     {Type::I32}, Type::Void);
    module.declareFunction("putfloat",  {Type::F32}, Type::Void);
    module.declareFunction("putarray",  {Type::I32, Type::PtrI32}, Type::Void);
    module.declareFunction("putfarray", {Type::I32, Type::PtrF32}, Type::Void);

    // 计时（官方可能要求传行号）
    module.declareFunction("_sysy_starttime", {Type::I32}, Type::Void);
    module.declareFunction("_sysy_stoptime",  {Type::I32}, Type::Void);

    // 可变参数
    module.declareFunction("putf", {Type::PtrI8}, Type::Void, /*isVarArg=*/true);
}
```

副作用标注：

```cpp
struct FunctionEffect {
    bool readsMemory;    // 读任意内存
    bool writesMemory;   // 写任意内存
    bool hasIO;          // 有 I/O 副作用
    bool noReturn;       // 不会返回
    bool noThrow;        // 不会异常
    std::set<Value*> readSet;   // 精确读集合
    std::set<Value*> writeSet;  // 精确写集合
};

// runtime 函数效果
getint:    { reads=false, writes=false, hasIO=true  }
putint:    { reads=false, writes=false, hasIO=true  }
getarray:  { reads=false, writes=true(param[0]), hasIO=true }
putarray:  { reads=true(param[1]), writes=false, hasIO=true }
starttime: { reads=false, writes=false, hasIO=true  }
```

### 3.4.1 完整 Runtime 函数清单与调用约定

```text
所有 SysY runtime 函数及其 AArch64 AAPCS64 调用约定:

int getint()       → bl getint; 返回在 w0 (32-bit)
int getch()        → bl getch; 返回在 w0 (32-bit, ASCII 字符)
float getfloat()   → bl getfloat; 返回在 s0 (32-bit float)
int getarray(int a[])       → x0 = &a[0]; bl getarray; 返回在 w0 (读入元素个数)
int getfarray(float a[])    → x0 = &a[0]; bl getfarray; 返回在 w0

void putint(int)    → w0 = value; bl putint
void putch(int)     → w0 = char_ascii; bl putch
void putfloat(float)→ s0 = value; bl putfloat
void putarray(int n, int a[])       → w0 = n, x1 = &a[0]; bl putarray
void putfarray(int n, float a[])    → w0 = n, x1 = &a[0]; bl putfarray

void _sysy_starttime(int lineno) → w0 = lineno; bl _sysy_starttime
void _sysy_stoptime(int lineno)  → w0 = lineno; bl _sysy_stoptime
```

### 3.4.2 putf 变参处理的 AAPCS64 规则（重要！）

`putf` 是 SysY 中唯一的变参函数，AAPCS64 变参规则与固定参数不同：

```text
putf(char* fmt, ...) 的 AAPCS64 变参传递:

1. 格式字符串: x0

2. 变参部分（关键规则）:
   - int 变参: 走 x1-x7 (GPR)，正常传递
   - float 变参: 也必须复制到 x-reg (GPR)！
     → AAPCS64 变参规则要求浮点值同时放在 s-reg 和对应的 x-reg 中
     → 例如: putf("...", 42, 3.14f)
       x0 = fmt_str
       x1 = 42              // int
       x2 = 0x4048f5c3      // 3.14f 的 IEEE 754 位模式 (必须走 GPR!)
       s0 = 3.14f           // 同时也放在 s0 (非变参规则才走这里)

3. 超过 8 个参数 (第 9 个起) → 栈，每 8 字节对齐

实现策略:
  对 int 变参:    mov wN, value
  对 float 变参:  fmov wN, sM   // 将 float 的位模式复制到 GPR
  栈参数:         str [sp, #offset]

示例: putf("sum=%d, avg=%.2f\n", total, average)
  adrp x0, .Lfmt_str
  add  x0, x0, :lo12:.Lfmt_str
  mov  w1, w_total            // int → w1
  fmov w2, s_average          // float → w2 (注意: 是 w2 不是 s1!)
  bl   putf
```

### 3.4.3 getch/putch 字符 I/O 函数

```text
getch():
  读取单个字符 (含空白字符)
  返回 int，值为读入字符的 ASCII 码 (0-255) 或 EOF (-1)
  副作用: hasIO=true, writes=none, reads=none

putch(int):
  输出单个字符
  参数: w0 = ASCII 码
  副作用: hasIO=true, writes=none, reads=none

注意: getch 和 getint 的区别
  - getint 会跳过前导空白字符 (空格、换行、制表) 再读数字
  - getch 读取任意字符，不跳过空白
  - 因此 getch 和 getint 不可互换或消除
```

### 3.4.4 负数取模语义 `a % b`

```text
SysY 遵循 C 标准 (C99+) truncate-toward-zero:
  a % b 的结果符号与 a 相同

  a = 7,  b = 3  →  1
  a = -7, b = 3  → -1
  a = 7,  b = -3 →  1
  a = -7, b = -3 → -1

AArch64 sdiv 行为:
  sdiv 指令: truncate toward zero (÷)
  sdiv + msub 序列: r = a - q * d 自动产生正确结果的符号

  // x % 7 用 magic: quotient 的修正步(add fixup + sign fixup)保证正确
  // 单测必须覆盖正被除数、负被除数、正除数、负除数四种组合

除零行为:
  AArch64 sdiv wD, wA, #0 (或 wB=0):
    → 结果 = 0，不 trap
  编译器策略:
    → 不插入运行时除零检查
    → 与 GCC -O2 行为保持一致
```

***

# 第四部分：三层 IR 体系

## 4.1 总体 IR 层次

```text
源码 → HIR (typed AST) → MIR (SSA, 目标无关) → LIR (AArch64 MachineIR)
```

### HIR：保留语义结构

- 保留 if/while/block 结构化控制流
- 保留多维数组维度
- 保留初始化列表树结构
- 保留 const 标记
- 保留源码位置
- 隐式转换已显式化

### MIR：优化主战场

- SSA 形式
- 显式 CFG（BasicBlock + 前后继）
- 强类型（i1, i32, f32, ptr, array, function）
- 显式内存操作（alloca, load, store, GEP）
- 显式 Phi 节点
- def-use 链完整
- 支持 RAUW (Replace All Uses With)
- 不含任何目标机器信息

### LIR：目标代码生成

- AArch64 虚拟寄存器 + 物理寄存器
- AArch64 指令（MachineInstr）
- 栈帧抽象（FrameIndex）
- 全局地址（GlobalAddress）
- 调用约定已降级

## 4.2 MIR 类型系统

```cpp
class Type {
public:
    enum Kind {
        Void,       // void
        I1,         // boolean
        I8,         // char (for string)
        I32,        // SysY int
        F32,        // SysY float
        Ptr,        // pointer
        Array,      // [N x ElemType]
        Function,   // (params) -> ret
        Label,      // basic block label
    };

    Kind kind;

    // Array specific
    Type* elemType = nullptr;
    int numElems = 0;

    // Pointer specific
    Type* pointeeType = nullptr;

    // Function specific
    Type* returnType = nullptr;
    std::vector<Type*> paramTypes;

    // 大小与对齐
    int sizeInBytes() const;
    int alignInBytes() const;

    // 工厂方法
    static Type* getVoid();
    static Type* getI1();
    static Type* getI32();
    static Type* getF32();
    static Type* getPtr(Type* pointee);
    static Type* getArray(Type* elem, int n);
};
```

## 4.3 MIR 值与指令

```cpp
class Value {
protected:
    Type* type;
    std::string name;
    std::vector<Use*> useList;  // 谁用了这个值

public:
    Type* getType() const { return type; }
    bool hasName() const { return !name.empty(); }

    // RAUW
    void replaceAllUsesWith(Value* newVal);

    // Use 遍历
    using use_iterator = std::vector<Use*>::iterator;
    use_iterator use_begin() { return useList.begin(); }
    use_iterator use_end()   { return useList.end(); }
    int useCount() const { return useList.size(); }
    bool hasNoUses() const { return useList.empty(); }
};

struct Use {
    Value* value;       // 被使用的值
    User* user;         // 使用者
    int operandIndex;   // 在使用者中的第几个操作数
};

class User : public Value {
protected:
    std::vector<Value*> operands;
public:
    void setOperand(int i, Value* v);
    Value* getOperand(int i) const;
    int getNumOperands() const;
};
```

指令操作码：

```cpp
enum class Opcode : uint16_t {
    // === 整数算术 ===
    Add, Sub, Mul, SDiv, SRem,
    UDiv, URem,  // 可能不需要，SysY 只有 signed
    Neg,         // 一元取负

    // === 位运算 ===
    And, Or, Xor, Shl, AShr, LShr, Not,

    // === 浮点 ===
    FAdd, FSub, FMul, FDiv, FNeg, FAbs,

    // === 比较 ===
    ICmp,    // 整数比较，配合 Predicate
    FCmp,    // 浮点比较

    // === 类型转换 ===
    SIToFP,  // i32 → f32
    FPToSI,  // f32 → i32
    ZExt,    // i1 → i32 (zero extend)
    SExt,    // sign extend
    Trunc,   // i32 → i1
    Bitcast, // 类型重解释

    // === 内存 ===
    Alloca,  // 栈分配
    Load,    // 从地址加载
    Store,   // 存储到地址
    GEP,     // Get Element Pointer

    // === 控制流 ===
    Br,       // 无条件跳转
    CondBr,   // 条件跳转
    Ret,      // 返回
    Unreachable,

    // === SSA ===
    Phi,
    Select,   // select cond, trueVal, falseVal

    // === 调用 ===
    Call,

    // === 中端 Intrinsic ===
    Intrinsic,  // 配合 IntrinsicID 使用
};

enum class ICmpPred : uint8_t {
    EQ, NE, SLT, SLE, SGT, SGE,
    ULT, ULE, UGT, UGE  // SysY 不需要，但 IR 可保留
};

enum class FCmpPred : uint8_t {
    OEQ, ONE, OLT, OLE, OGT, OGE,
    UEQ, UNE, ULT, ULE, UGT, UGE,
    ORD, UNO
};
```

指令类：

```cpp
class Instruction : public User {
    Opcode opcode;
    BasicBlock* parent;

    // 比较指令专用
    ICmpPred icmpPred;
    FCmpPred fcmpPred;

    // 内存属性
    int alignment = 0;
    bool isVolatile = false;

    // Alloca 专用
    Type* allocatedType = nullptr;
    int arraySize = 1;

    // GEP 专用
    bool inBounds = true;

    // Call 专用
    Function* callee = nullptr;

    // Intrinsic 专用
    IntrinsicID intrinsicID;

    // 副作用标注
    MemoryEffect memEffect;

public:
    bool mayReadMemory() const;
    bool mayWriteMemory() const;
    bool hasSideEffects() const;
    bool isTerminator() const;
    bool isPhi() const { return opcode == Opcode::Phi; }
    bool isCommutative() const;
    bool isAssociative() const;

    // 在基本块中的位置
    Instruction* getNext();
    Instruction* getPrev();
    void insertBefore(Instruction* pos);
    void insertAfter(Instruction* pos);
    void eraseFromParent();
    void moveBefore(Instruction* pos);
};
```

## 4.4 BasicBlock 与 Function

```cpp
class BasicBlock : public Value {
    Function* parent;
    std::list<Instruction*> instructions;
    std::vector<BasicBlock*> predecessors;
    std::vector<BasicBlock*> successors;

public:
    Instruction* getTerminator();
    Instruction* getFirstNonPhi();

    // 遍历
    using iterator = std::list<Instruction*>::iterator;
    iterator begin() { return instructions.begin(); }
    iterator end()   { return instructions.end(); }

    // Phi 遍历
    auto phis() { return make_range(phi_begin(), phi_end()); }

    // 前后继
    void addSuccessor(BasicBlock* succ);
    void removeSuccessor(BasicBlock* succ);
    void replacePredecessor(BasicBlock* oldPred, BasicBlock* newPred);
};

class Function : public Value {
    std::string name;
    Type* funcType;
    std::vector<Argument*> args;
    std::list<BasicBlock*> blocks;
    Module* parent;

    // 属性
    bool isDeclaration;      // runtime 函数只有声明
    FunctionAttrs attrs;

public:
    BasicBlock* getEntryBlock();
    int getInstructionCount();

    // 遍历
    auto& getBlocks() { return blocks; }
    auto& getArgs() { return args; }
};

class Module {
    std::vector<GlobalVariable*> globals;
    std::vector<Function*> functions;
    std::vector<StringConstant*> strings;
    TargetInfo* target;
};
```

## 4.5 IRBuilder：简化 IR 构造

```cpp
class IRBuilder {
    BasicBlock* insertBlock;
    Instruction* insertPoint;

public:
    void setInsertPoint(BasicBlock* bb);
    void setInsertPoint(Instruction* inst);
    void setInsertPointAfter(Instruction* inst);

    // 算术
    Value* createAdd(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createSub(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createMul(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createSDiv(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createSRem(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createNeg(Value* v, const std::string& name = "");

    // 浮点
    Value* createFAdd(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createFSub(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createFMul(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createFDiv(Value* lhs, Value* rhs, const std::string& name = "");
    Value* createFNeg(Value* v, const std::string& name = "");

    // 比较
    Value* createICmp(ICmpPred pred, Value* lhs, Value* rhs, const std::string& name = "");
    Value* createFCmp(FCmpPred pred, Value* lhs, Value* rhs, const std::string& name = "");

    // 转换
    Value* createSIToFP(Value* v, const std::string& name = "");
    Value* createFPToSI(Value* v, const std::string& name = "");
    Value* createZExt(Value* v, Type* destTy, const std::string& name = "");
    Value* createTrunc(Value* v, Type* destTy, const std::string& name = "");

    // 内存
    Value* createAlloca(Type* ty, int arraySize = 1, const std::string& name = "");
    Value* createLoad(Type* ty, Value* ptr, const std::string& name = "");
    void   createStore(Value* val, Value* ptr);
    Value* createGEP(Type* elemTy, Value* base, ArrayRef<Value*> indices, const std::string& name = "");

    // 控制流
    void createBr(BasicBlock* dest);
    void createCondBr(Value* cond, BasicBlock* ifTrue, BasicBlock* ifFalse);
    void createRet(Value* val = nullptr);

    // SSA
    Value* createPhi(Type* ty, int numIncoming, const std::string& name = "");
    Value* createSelect(Value* cond, Value* trueVal, Value* falseVal, const std::string& name = "");

    // 调用
    Value* createCall(Function* callee, ArrayRef<Value*> args, const std::string& name = "");
};
```

## 4.6 IR Verifier

每个 Pass 后运行 Verifier，确保 IR 一致性：

```cpp
class IRVerifier {
public:
    bool verify(Module& M);
    bool verify(Function& F);

private:
    // 检查项
    void verifyDominance(Function& F);              // def 支配 use
    void verifyPhiNodes(Function& F);               // phi incoming 完整
    void verifyTerminators(Function& F);             // 每个 BB 以 terminator 结束
    void verifyTypes(Function& F);                   // 类型匹配
    void verifyUseList(Function& F);                 // use-list 双向一致
    void verifyCFG(Function& F);                     // pred/succ 双向一致
    void verifyUnreachable(Function& F);             // 无不可达块（或标记清理）
    void verifyEntryBlock(Function& F);              // entry 无前驱
    void verifyCallSites(Function& F);               // 参数类型匹配
    void verifyMemoryOps(Function& F);               // load/store 类型与 ptr 匹配
    void verifyNoCriticalEdges(Function& F);         // SSA 变换后可选
    void verifyNoPhiInEntryBlock(Function& F);       // 可选（entry phi 理论可能）
};
```

## 4.7 HIR → MIR Lowering

关键变换：

1. **结构化控制流 → CFG**：if/while → BasicBlock + CondBr/Br
2. **变量声明 → Alloca + Store**：局部变量在 entry block 创建 alloca
3. **数组声明 → Alloca of array type + 初始化 store**
4. **全局变量 → GlobalVariable**
5. **短路逻辑 → 控制流**
6. **while 循环 → header/body/latch/exit 结构**
7. **break/continue → Br to exit/header**

While 循环 lowering：

```text
// while (cond) body

preheader:
    br header
header:
    eval cond
    condbr cond, body, exit
body:
    ... body code ...
    br latch
latch:
    br header
exit:
    ...

// break → br exit
// continue → br latch (or header)
```

If-else lowering：

```text
// if (cond) then_body else else_body

    eval cond
    condbr cond, then_bb, else_bb
then_bb:
    ... then code ...
    br merge
else_bb:
    ... else code ...
    br merge
merge:
    ...
```

***

"""

out = Path('/mnt/data')
arm\_file = out / 'SysY2022\_AArch64\_ARM赛道详细设计方案\_v3.md'
arm\_file.write\_text(arm\_part1.strip() + '\n', encoding='utf-8')
print(f'\[OK] ARM Part 1 written: {arm\_file.stat().st\_size} bytes, ', end='')
print(f'{arm\_part1.count(chr(10))} lines')

````

</details>

<details>
<summary>第 2 批：ARM 文档中间部分（分析 + 标量优化 + 函数间优化）</summary>

```python
from pathlib import Path

arm_part2 = r"""

# 第五部分：分析基础设施

## 5.1 分析框架总览

所有优化 Pass 依赖的分析结果通过 AnalysisManager 按需计算和缓存：

```cpp
class AnalysisManager {
    std::unordered_map<AnalysisKey, std::unique_ptr<AnalysisResult>> cache;
    bool invalidated[MAX_ANALYSIS];

public:
    template <typename AnalysisT>
    typename AnalysisT::Result& getResult(Function& F) {
        auto key = AnalysisT::key();
        if (!cache.count(key) || invalidated[key]) {
            cache[key] = AnalysisT::run(F, *this);
            invalidated[key] = false;
        }
        return *static_cast<typename AnalysisT::Result*>(cache[key].get());
    }

    void invalidate(AnalysisKey key) { invalidated[key] = true; }
    void invalidateAll() { for (auto& [k,v] : cache) invalidated[k] = true; }
};
````

分析依赖图：

```text
LoopInfo ← DominatorTree
ScalarEvolution ← LoopInfo, DominatorTree
MemorySSA ← DominatorTree, AliasAnalysis
AliasAnalysis ← (standalone)
BlockFrequency ← LoopInfo
LivenessAnalysis ← CFG
CallGraph ← Module
SideEffectAnalysis ← CallGraph, AliasAnalysis
```

## 5.2 Dominator Tree

### 5.2.1 迭代式算法（推荐初版）

```python
# 伪代码
dom[entry] = {entry}
for each block b != entry:
    dom[b] = all_blocks

changed = True
while changed:
    changed = False
    for each block b in RPO (except entry):
        new_dom = intersection(dom[p] for p in preds(b))
        new_dom.add(b)
        if new_dom != dom[b]:
            dom[b] = new_dom
            changed = True

idom[b] = dom[b] - {b} 中最近的支配者
```

### 5.2.2 Dominance Frontier

```python
for each block b:
    if len(preds(b)) >= 2:
        for each pred p of b:
            runner = p
            while runner != idom(b):
                DF[runner].add(b)
                runner = idom(runner)
```

用于 Mem2Reg 的 Phi 插入。

### 5.2.3 支配关系查询

```cpp
class DominatorTree {
    std::unordered_map<BasicBlock*, BasicBlock*> idom;
    std::unordered_map<BasicBlock*, std::vector<BasicBlock*>> children;
    std::unordered_map<BasicBlock*, std::set<BasicBlock*>> domFrontier;

    // DFS 序号用于 O(1) 支配查询
    std::unordered_map<BasicBlock*, int> dfsIn, dfsOut;

public:
    bool dominates(BasicBlock* a, BasicBlock* b) {
        return dfsIn[a] <= dfsIn[b] && dfsOut[a] >= dfsOut[b];
    }

    bool dominates(Instruction* def, Instruction* use);

    BasicBlock* getIDom(BasicBlock* b) { return idom[b]; }
    auto& getDomFrontier(BasicBlock* b) { return domFrontier[b]; }

    // DFS 遍历支配树
    void dfs(BasicBlock* root, std::function<void(BasicBlock*)> visitor);
};
```

## 5.3 LoopInfo

### 5.3.1 循环检测算法

基于支配树的自然循环检测：

```python
for each edge (tail → header) in CFG:
    if header dominates tail:
        # 这是回边，(header, tail) 构成自然循环
        loop_blocks = {header}
        worklist = [tail]
        while worklist:
            b = worklist.pop()
            if b not in loop_blocks:
                loop_blocks.add(b)
                worklist.extend(preds(b))
        register_loop(header, loop_blocks)
```

### 5.3.2 LoopInfo 数据结构

```cpp
struct Loop {
    BasicBlock* header;
    BasicBlock* preheader;          // 唯一前驱（不在循环内）
    SmallVector<BasicBlock*, 2> latches;     // 回边源
    SmallVector<BasicBlock*, 2> exitBlocks;  // 循环外后继
    SmallVector<BasicBlock*, 2> exitingBlocks; // 有循环外后继的块
    SmallPtrSet<BasicBlock*> blocks;
    Loop* parentLoop;
    SmallVector<Loop*, 4> subLoops;
    int depth;                      // 嵌套深度
    bool isSimplified = false;      // 有 preheader, single latch, dedicated exits

    bool contains(BasicBlock* bb) const { return blocks.count(bb); }
    bool isInnermost() const { return subLoops.empty(); }

    // trip count (由 ScalarEvolution 计算)
    std::optional<int64_t> constantTripCount;
    Value* dynamicTripCount = nullptr;
};

class LoopInfo {
    std::vector<Loop*> topLevelLoops;

public:
    Loop* getLoopFor(BasicBlock* bb);
    int getLoopDepth(BasicBlock* bb);
    auto& getTopLevelLoops() { return topLevelLoops; }

    // 迭代所有循环（由外到内或由内到外）
    void forEachLoop(std::function<void(Loop*)> fn);
    void forEachInnerLoop(std::function<void(Loop*)> fn);
};
```

## 5.4 ScalarEvolution（简化版）

### 5.4.1 SCEV 表达式

```cpp
enum class SCEVKind {
    Unknown,      // 无法分析
    Constant,     // 常量
    Value,        // 非循环变量
    AddRec,       // {start, +, step}<loop>
    Add,          // scev + scev
    Mul,          // scev * scev
    ZExt, SExt, Trunc,
};

struct SCEV {
    SCEVKind kind;
    int64_t constant;
    Value* value;
    Loop* loop;
    std::vector<SCEV*> operands;

    // AddRec: operands[0] = start, operands[1] = step
    SCEV* getStart() { return operands[0]; }
    SCEV* getStep()  { return operands[1]; }
};
```

### 5.4.2 用途

1. **Trip count 计算**：

```text
for (i = start; i < end; i += step)
  trip_count = (end - start + step - 1) / step   // unsigned
```

1. **数组地址分析**：`a[i]` → GEP base, {start+step\*iv, ...}
2. **归纳变量识别**：`phi(init, iv+step)` → AddRec
3. **归约变量识别**：`phi(init, phi op val)` where `op` is associative+commutative

## 5.5 AliasAnalysis

### 5.5.1 别名关系

```cpp
enum class AliasResult { NoAlias, MayAlias, MustAlias };
```

### 5.5.2 竞赛版规则

```cpp
AliasResult alias(Value* p1, int size1, Value* p2, int size2) {
    // 规则 1：不同 alloca → NoAlias
    if (isAlloca(p1) && isAlloca(p2) && p1 != p2)
        return NoAlias;

    // 规则 2：alloca 与 global → NoAlias
    if ((isAlloca(p1) && isGlobal(p2)) || (isGlobal(p1) && isAlloca(p2)))
        return NoAlias;

    // 规则 3：不同 global → NoAlias
    if (isGlobal(p1) && isGlobal(p2) && p1 != p2)
        return NoAlias;

    // 规则 4：同一 base + 不重叠常量 offset → NoAlias
    auto [base1, off1] = stripOffset(p1);
    auto [base2, off2] = stripOffset(p2);
    if (base1 == base2 && off1.has_value() && off2.has_value()) {
        int64_t lo1 = *off1, hi1 = *off1 + size1;
        int64_t lo2 = *off2, hi2 = *off2 + size2;
        if (hi1 <= lo2 || hi2 <= lo1) return NoAlias;
    }

    // 规则 5：alloca 不逃逸 + call 不读写该 alloca → NoAlias
    if (isNonEscapingAlloca(p1) && isCallInst(p2))
        return NoAlias;

    // 规则 6：const global → ReadOnly
    // (体现在 MemorySSA 中，不影响 alias 结果)

    // 默认保守
    return MayAlias;
}
```

### 5.5.3 地址归一化

```cpp
struct BaseOffset {
    Value* base;
    std::optional<int64_t> constByteOffset;
    // 如果 GEP indices 全部常量，可以计算出 constByteOffset
    // 否则 constByteOffset = nullopt，保守 MayAlias
};

BaseOffset stripToBaseOffset(Value* ptr) {
    int64_t offset = 0;
    Value* cur = ptr;
    while (auto* gep = dyn_cast<GEPInst>(cur)) {
        if (gep->allIndicesConstant()) {
            offset += gep->computeByteOffset();
            cur = gep->getBase();
        } else {
            return {cur, std::nullopt};
        }
    }
    return {cur, offset};
}
```

## 5.6 MemorySSA（简化版）

### 5.6.1 概念

MemorySSA 为内存操作建立 SSA 形式的 def-use 链：

```cpp
struct MemoryAccess {
    enum Kind { LiveOnEntry, Def, Use, Phi } kind;
    Instruction* inst;          // 对应的 load/store/call
    BasicBlock* block;
    MemoryAccess* definingAccess; // 此 use/def 看到的最近 memory def
    SmallVector<MemoryAccess*> incomingAccesses; // Phi 的 incoming
};
```

### 5.6.2 用途

- **GVN Load 消除**：如果两个 load 之间没有 MemoryDef，可以消除。
- **DSE**：如果两个 store 之间没有 MemoryUse，可以消除前一个。
- **LICM**：如果 load 不被循环内 MemoryDef 影响，可以外提。

### 5.6.3 竞赛实现策略

初版简化：

1. 不建完整 MemorySSA，而是按需查询：

```cpp
bool mayClobber(Instruction* memInst, Instruction* between_start, Instruction* between_end) {
    // 检查 [start, end) 之间是否有可能 clobber memInst 的地址的 store/call
    for (auto* inst = between_start; inst != between_end; inst = inst->getNext()) {
        if (auto* store = dyn_cast<StoreInst>(inst)) {
            if (alias(store->getPointer(), memInst->getPointer()) != NoAlias)
                return true;
        }
        if (auto* call = dyn_cast<CallInst>(inst)) {
            if (call->mayWriteMemory()) {
                // 精确判断：call 是否可能写 memInst 的地址
                if (callMayClobber(call, memInst->getPointer()))
                    return true;
            }
        }
    }
    return false;
}
```

1. 第二版按支配树维护最近 def map。

## 5.7 SideEffectAnalysis

```cpp
class SideEffectAnalysis {
    CallGraph& CG;
    AliasAnalysis& AA;

    std::unordered_map<Function*, FunctionEffect> effects;

public:
    void run(Module& M) {
        // 1. 先标注 runtime 函数效果（硬编码）
        // 2. 从叶函数开始，自底向上分析
        // 3. 递归函数保守标记 readsMemory + writesMemory

        auto& scc = CG.getSCCs(); // 按拓扑逆序
        for (auto& component : scc) {
            if (component.size() == 1 && !component[0]->isRecursive()) {
                analyzeFunction(*component[0]);
            } else {
                // SCC 中有递归，保守标记
                for (auto* F : component) {
                    effects[F] = {true, true, true, false, true};
                }
            }
        }
    }

    bool isPure(Function* F) { return !effects[F].writesMemory && !effects[F].hasIO; }
    bool isReadNone(Function* F) { return !effects[F].readsMemory && isPure(F); }
    bool isReadOnly(Function* F) { return !effects[F].writesMemory; }
};
```

## 5.8 BlockFrequency 静态模型

```cpp
class BlockFrequency {
    std::unordered_map<BasicBlock*, double> freq;

public:
    void compute(Function& F, LoopInfo& LI) {
        freq[F.getEntryBlock()] = 1.0;

        for (auto* bb : RPO(F)) {
            double f = freq[bb];

            Loop* loop = LI.getLoopFor(bb);
            if (loop && loop->header == bb) {
                f *= 10.0; // 循环体频率假设 ×10
            }

            auto* term = bb->getTerminator();
            if (auto* condBr = dyn_cast<CondBrInst>(term)) {
                // 启发式分支概率
                double trueProb = 0.5;
                // 回边高概率
                if (LI.getLoopFor(condBr->getTrueTarget()) &&
                    LI.getLoopFor(condBr->getTrueTarget())->header == condBr->getTrueTarget()) {
                    trueProb = 0.9;
                }
                freq[condBr->getTrueTarget()] += f * trueProb;
                freq[condBr->getFalseTarget()] += f * (1.0 - trueProb);
            } else if (auto* br = dyn_cast<BrInst>(term)) {
                freq[br->getTarget()] += f;
            }
        }
    }

    double getFreq(BasicBlock* bb) { return freq[bb]; }
    bool isHot(BasicBlock* bb) { return freq[bb] > 5.0; }
    bool isCold(BasicBlock* bb) { return freq[bb] < 0.1; }
};
```

***

# 第六部分：中端标量优化

## 6.1 Pass Manager 与 Pipeline

```cpp
class PassManager {
    std::vector<std::unique_ptr<Pass>> passes;
    AnalysisManager& AM;
    bool verifyAfterEach = true;

public:
    void addPass(std::unique_ptr<Pass> pass) { passes.push_back(std::move(pass)); }

    void run(Module& M) {
        for (auto& pass : passes) {
            bool changed = pass->run(M, AM);
            if (changed && verifyAfterEach) {
                IRVerifier verifier;
                if (!verifier.verify(M)) {
                    dumpIR(M);
                    reportError("IR verification failed after pass: " + pass->name());
                }
            }
            if (changed) {
                AM.invalidate(pass->getInvalidatedAnalyses());
            }
        }
    }
};
```

### Pipeline 配置

```cpp
void buildOptPipeline(PassManager& PM, OptLevel level) {
    if (level >= O0) {
        PM.addPass(Mem2Reg);
        PM.addPass(SimplifyCFG);
        PM.addPass(DCE);
    }
    if (level >= O1) {
        PM.addPass(SCCP);
        PM.addPass(InstCombine);
        PM.addPass(SimplifyCFG);
        PM.addPass(EarlyCSE);
        PM.addPass(ADCE);
        PM.addPass(InlineSmall);
        PM.addPass(GVN);
        PM.addPass(DSE);
        PM.addPass(ADCE);
        PM.addPass(MulDivOpt);
    }
    if (level >= O2) {
        // 函数间
        PM.addPass(GlobalOpt);
        PM.addPass(FunctionAttrs);
        PM.addPass(AggressiveInline);
        PM.addPass(IPSCCP);
        PM.addPass(DeadArgElim);

        // 反复净化
        for (int i = 0; i < 3; i++) {
            PM.addPass(InstCombine);
            PM.addPass(GVN);
            PM.addPass(DSE);
            PM.addPass(SCCP);
            PM.addPass(ADCE);
            PM.addPass(SimplifyCFG);
        }

        // 循环
        PM.addPass(LoopSimplify);
        PM.addPass(LCSSA);
        PM.addPass(LICM);
        PM.addPass(IndVarSimplify);
        PM.addPass(LoopRotate);
        PM.addPass(LSR);
        PM.addPass(LoopUnswitch);
        PM.addPass(LoopUnroll);
        PM.addPass(LoopPeel);
        PM.addPass(MemIdiom);

        // 向量化
        PM.addPass(LoopVectorize);
        PM.addPass(SLPVectorize);

        // 后净化
        PM.addPass(GVN);
        PM.addPass(DSE);
        PM.addPass(ADCE);
        PM.addPass(SimplifyCFG);

        // 特殊
        PM.addPass(TailRecElim);
        PM.addPass(GlobalCodeMotion);
    }
}
```

## 6.2 Mem2Reg

将标量 alloca 提升为 SSA 寄存器值。

### 6.2.1 可提升条件

```cpp
bool isPromotable(AllocaInst* AI) {
    // 1. 分配类型是标量 i32/f32/i1
    if (!AI->getAllocatedType()->isScalar()) return false;

    // 2. 所有 use 要么是 load 要么是 store（且 store 的目标就是这个 alloca）
    for (auto* use : AI->uses()) {
        if (auto* load = dyn_cast<LoadInst>(use->user)) {
            if (load->getPointer() != AI) return false;
        } else if (auto* store = dyn_cast<StoreInst>(use->user)) {
            if (store->getPointer() != AI) return false;
            if (store->getValue() == AI) return false; // 存自身地址？
        } else {
            return false; // GEP、Call 等 → 不提升
        }
    }
    return true;
}
```

### 6.2.2 算法

```text
1. 收集所有可提升的 alloca
2. 对每个 alloca：
   a. 找到所有 store 所在的 block → defBlocks
   b. 用 dominance frontier 计算需要插入 phi 的 block
   c. 插入 phi 节点
   d. 用支配树 DFS 重命名：
      - 维护每个 alloca 的"当前定义"栈
      - load → 替换为栈顶值
      - store → push 新值
      - phi → 设置 incoming 值
      - 退出支配子树时 pop
3. 删除所有 alloca、load、store
```

### 6.2.3 收益

- 消除大量 load/store → 后续 SCCP/GVN 更有效
- 建立 SSA def-use 链
- **必须第一个做**

## 6.3 SCCP（Sparse Conditional Constant Propagation）

### 6.3.1 Lattice

```cpp
enum class LatticeState { Top, Constant, Bottom };

struct LatticeValue {
    LatticeState state;
    Constant* constVal;

    static LatticeValue top()    { return {Top, nullptr}; }
    static LatticeValue bottom() { return {Bottom, nullptr}; }
    static LatticeValue constant(Constant* c) { return {Constant, c}; }

    LatticeValue meet(LatticeValue other) {
        if (state == Top) return other;
        if (other.state == Top) return *this;
        if (state == Constant && other.state == Constant && constVal == other.constVal)
            return *this;
        return bottom();
    }
};
```

### 6.3.2 算法

```text
初始化：
  所有 SSA value → Top
  所有 block → 不可达（除 entry）
  worklist = {entry}

迭代：
  从 worklist 取 block/value：
    如果 block 新变可达：
      eval 所有指令
      对 phi：所有可达前驱的 incoming meet
    如果 value 更新（向 Bottom 降低）：
      唤醒所有 use 所在的指令重新 eval
    对 condbr：
      如果条件为常量 → 只标记 taken target 可达
      如果条件为 Bottom → 标记两个 target 可达

终止后：
  所有仍为 Constant 的 value → 替换为常量
  所有不可达 block → 删除（或替换为 unreachable）
```

### 6.3.3 收益场景

```sysy
const int N = 10;
if (N > 100) { ... }  // 死代码
```

内联后参数变常量：

```sysy
int foo(int flag) { if (flag) A; else B; }
foo(0);  // A 变死代码
```

## 6.4 InstCombine

### 6.4.1 代数恒等

```text
x + 0 → x                  x - 0 → x
x * 1 → x                  x * 0 → 0
x / 1 → x                  x % 1 → 0
x & 0 → 0                  x & -1 → x
x | 0 → x                  x | -1 → -1
x ^ 0 → x                  x ^ x → 0
x - x → 0                  x & x → x
x | x → x                  x << 0 → x
x >> 0 → x
```

### 6.4.2 强度削减

```text
x * 2 → x << 1
x * 4 → x << 2
x * 2^k → x << k
x * (2^k + 1) → (x << k) + x
x * (2^k - 1) → (x << k) - x
x / 2^k → (x + (x >> 31)) >> k  (signed)
x % 2^k → x - ((x >> 31 + x) >> k << k)  (signed)
```

### 6.4.3 比较简化

```text
icmp eq x, x → true
icmp ne x, x → false
icmp slt x, INT_MIN → false
icmp sgt x, INT_MAX → false
icmp slt (x + 1), y → icmp sle x, y (if no overflow)
```

### 6.4.4 Select 简化

```text
select true, a, b → a
select false, a, b → b
select cond, a, a → a
select cond, true, false → cond (if i1)
```

### 6.4.5 乘加识别（为 ARM MADD/MSUB 准备）

```text
add(mul(a, b), c) → 标记为 madd_candidate
sub(c, mul(a, b)) → 标记为 msub_candidate
```

中端不生成 MADD 指令，但可以保留模式，避免 GVN/CSE 破坏。

### 6.4.6 浮点简化

```text
fadd x, 0.0 → x (if no NaN concern)
fmul x, 1.0 → x
fmul x, 0.0 → 0.0 (only if -Ofast)
fneg(fneg(x)) → x
fsub x, 0.0 → x
fdiv x, 1.0 → x
```

## 6.5 GVN（Global Value Numbering）

### 6.5.1 表达式编号

```cpp
struct ExprKey {
    Opcode op;
    Type* type;
    SmallVector<uint32_t, 4> operandValueNumbers;
    ICmpPred icmpPred;  // for ICmp
    FCmpPred fcmpPred;  // for FCmp

    bool operator==(const ExprKey& other) const;
};
```

### 6.5.2 可交换操作规范化

```text
add(vn_3, vn_1) → add(vn_1, vn_3)    // 小编号在前
mul(vn_5, vn_2) → mul(vn_2, vn_5)
icmp sgt vn_a, vn_b → icmp slt vn_b, vn_a
```

### 6.5.3 Load GVN

如果两个 load 之间无 clobber（通过 MemorySSA 或 walkback），则可消除：

```text
store v, ptr
... (no write to ptr)
w = load ptr
→ w 替换为 v
```

```text
v1 = load ptr
... (no write to ptr)
v2 = load ptr
→ v2 替换为 v1
```

### 6.5.4 算法

按支配树 RPO 遍历，维护 value number → leader map：

```text
for each block B in dominatorTree DFS preorder:
    for each instruction I in B:
        if I is Load and canDoLoadGVN(I):
            find available value → replace
        compute expr key for I
        look up value number
        if (found existing leader L that dominates I):
            replace I with L
        else:
            assign new value number, I is leader
```

## 6.6 ADCE（Aggressive Dead Code Elimination）

### 6.6.1 算法

```text
1. 标记"根活指令"：
   - return / condbr / br（对控制有影响的 terminator）
   - store（写内存）
   - call（有副作用的）
   - volatile load

2. 从根活指令反向传播：
   worklist = all live instructions
   while worklist not empty:
       I = worklist.pop()
       for each operand V of I:
           if V is instruction and not marked live:
               mark V live
               worklist.push(V)
       // 控制依赖：如果 I 在 block B，B 的所有控制依赖 block 的 terminator 也活
       for each block C in control_dependence(B):
           mark C's terminator live

3. 删除所有未标记为 live 的指令
4. 简化变成不可达的 CFG
```

### 6.6.2 与 DCE 的区别

| DCE               | ADCE        |
| ----------------- | ----------- |
| 只删除无 use 且无副作用的指令 | 从副作用根出发反向标记 |
| 不处理控制依赖           | 处理控制依赖      |
| 一轮                | 一轮          |
| 安全但弱              | 更激进但安全      |

## 6.7 DSE（Dead Store Elimination）

### 6.7.1 规则

```text
规则 1：store 后面紧跟同地址 store，中间无 load/alias-read → 删前一个
规则 2：store 到仅写不读的局部变量 → 如果变量不逃逸且后续无 load → 删除
规则 3：函数返回前对局部变量的 store → 如果变量不逃逸 → 删除
```

### 6.7.2 实现

```text
for each store S (reverse order in block):
    find next instruction that may read S's pointer:
        - load from same/alias address → S is needed
        - call that may read → S is needed
        - another store to same address → S is dead
        - end of block → check successors
```

## 6.8 SimplifyCFG

### 6.8.1 变换列表

```text
1. 删除空块：只有 br 到唯一后继 → 合并到前驱
2. 合并线性块：A→B 且 B 只有 A 一个前驱 → 合并
3. 删除不可达块
4. 简化 condbr 到同一目标：condbr cond, L, L → br L
5. 常量 condbr：condbr true, A, B → br A
6. 提升小 if-diamond 到 select
7. 删除空循环（循环体无副作用且结果未使用）
8. 简化 phi：只有一个 incoming → 替换为该值
9. 合并只有 phi 的块
10. 翻转分支条件（如果改善 fall-through）
```

### 6.8.2 If-to-Select 变换

```text
  condbr cond, then, else
then:
  v1 = ...  (单条指令，无副作用)
  br merge
else:
  v2 = ...  (单条指令，无副作用)
  br merge
merge:
  r = phi(v1 from then, v2 from else)

→

  v1 = ...
  v2 = ...
  r = select cond, v1, v2
```

条件：

- then/else 各只有 1-2 条指令
- 无 store/call/load（或 load 安全可推测执行）
- 不是明显可预测分支（否则保留分支更好）

## 6.9 EarlyCSE / LocalCSE

在单基本块内做公共子表达式消除：

```text
for each instruction I in block B (forward):
    if I is pure computation:
        key = (opcode, type, operand1, operand2, ...)
        if key in seen_map and seen_map[key] dominates I:
            replace I with seen_map[key]
        else:
            seen_map[key] = I
    if I is store/call:
        invalidate relevant entries
```

## 6.10 整数乘除法优化（MulDivOpt）

### 6.10.1 常量乘法

```text
// 2 的幂
x * 2   → shl x, 1
x * 4   → shl x, 2
x * 8   → shl x, 3

// 2^k ± 1
x * 3   → (shl x, 1) + x       // 或 ARM: add wd, wn, wn, lsl #1
x * 5   → (shl x, 2) + x
x * 7   → (shl x, 3) - x
x * 9   → (shl x, 3) + x
x * 15  → (shl x, 4) - x
x * 17  → (shl x, 4) + x

// 组合
x * 6   → (x * 3) << 1 = ((shl x, 1) + x) << 1
x * 10  → (x * 5) << 1
x * 12  → (x * 3) << 2
x * 100 → (x * 25) << 2 = ((shl x, 4) + (shl x, 3) + x) << 2
          或 → (x << 6) + (x << 5) + (x << 2)
```

### 6.10.2 常量除法 (Magic Number)

基于 Hacker's Delight 算法。对 `x / d`（d > 0）：

```text
1. 计算 magic multiplier M 和 shift amount S
2. q = mulhi(x, M)
3. 如果需要 fixup: q = q + x 或 q = q - x
4. q = q >> S
5. q = q + (q >> 31)  // 如果 x 为负的 fixup
```

AArch64 实现：

```asm
// x / 7 示例
movz    wTmp, #magic_lo
movk    wTmp, #magic_hi, lsl #16
smull   xTmp, wX, wTmp          // 64-bit signed multiply
asr     xTmp, xTmp, #34         // 取高位并右移
add     wResult, wTmp, wTmp, lsr #31  // 负数修正
```

### 6.10.3 常量取模

```text
x % d = x - (x / d) * d
```

使用 magic division + mul + sub。AArch64 可用 MSUB：

```asm
// 先用 magic 得到 quotient
msub    wResult, wQ, wD, wX     // result = x - q * d
```

### 6.10.4 单测覆盖

```text
被除数: INT_MIN, INT_MIN+1, -1000000, -1, 0, 1, 1000000, INT_MAX
除数: 2, 3, 5, 7, 10, 31, 100, 998244353, 1000000007, 2^k, -(以上)
验证: quotient 和 remainder 全部正确
```

### 6.10.5 负数取模与除零处理

**取模负数语义**：

```text
SysY 遵循 C 标准 truncate-toward-zero:
  a % b 结果符号与被除数 a 相同

magic 除法取模:
  r = x - q * d
  其中 q = magic_div(x, d)
  msub wResult, wQ, wD, wX  → 自动产生正确结果

验证要点:
  INT_MIN % d (d 为各种除数): 验证符号正确
  x % 1 = 0 (任意 x)
  x % d 其中 |x| < |d|: x 本身
  x % (-d) == x % d: 符号同被除数
```

**除零行为**：

```text
AArch64 硬件行为:
  sdiv wD, wA, wB (wB=0或wA/wB溢出INT_MIN/-1):
    → 结果 = 0，不 trap，不设置 flag

编译器策略:
  1. 不插入运行时除零检查（与 GCC -O2 行为一致）
  2. 如果官方测试要求特定行为 → 跟随官方 runtime 实现
  3. 在 debug 模式 (--check-div-zero) 下可选插入检查分支

  // 可选除零检查 (debug only):
  cbz   wDivisor, .Ldiv_zero_handler
  sdiv  wResult, wDividend, wDivisor
```

**负除数处理**：

```text
magic division 算法要求除数为正数 (d > 0):
  对 x / (-d): 计算 magic_div(x, |d|)，然后 neg result
  
const 折叠阶段的负除法:
  编译期: 5 / -3 → -1  (直接折叠)
  运行期: sdiv wR, wX, wY 自动处理负除数 (硬件支持)
```

**单测补充**：

```text
补充测试用例:
  被除数: INT_MIN, -7, -5, -3, -2, -1, 0, 1, 2, 3, 5, 7, INT_MAX
  除数: 1, 2, 3, 5, 7, 10, 100, -1, -2, -3, -5, -7, -10, -100
  特殊: INT_MIN % -1 → 0 (硬件返回0)
  浮点: 1.0 / 0.0 → 不折叠，运行时产生 Inf
```

***

# 第七部分：函数间优化

## 7.1 CallGraph 构建

```cpp
class CallGraph {
    std::unordered_map<Function*, std::set<Function*>> callees;
    std::unordered_map<Function*, std::set<Function*>> callers;

public:
    void build(Module& M) {
        for (auto* F : M.functions()) {
            for (auto* BB : F->blocks()) {
                for (auto* I : *BB) {
                    if (auto* call = dyn_cast<CallInst>(I)) {
                        callees[F].insert(call->getCallee());
                        callers[call->getCallee()].insert(F);
                    }
                }
            }
        }
    }

    // SCC 计算（Tarjan）
    std::vector<std::vector<Function*>> computeSCCs();

    // 拓扑排序（自底向上）
    std::vector<Function*> bottomUpOrder();
};
```

## 7.2 FunctionAttrs

自底向上分析每个函数属性：

```cpp
struct FunctionAttrs {
    bool readNone = true;     // 不读写任何内存
    bool readOnly = true;     // 只读不写
    bool writeOnly = true;    // 只写不读
    bool noRecurse = true;    // 不递归
    bool isLeaf = true;       // 不调用其他函数
    bool noIO = true;         // 无 I/O
    bool willReturn = true;   // 一定返回
    int instCount = 0;
    int callSites = 0;
};
```

## 7.3 Inlining 策略

### 7.3.1 收益-成本模型

```cpp
struct InlineCost {
    int benefit;
    int cost;

    static InlineCost compute(CallInst* call, Function* callee,
                              BlockFrequency& BF, FunctionAttrs& attrs) {
        int benefit = 0;
        int cost = 0;

        // 基础调用开销节省
        benefit += 20;

        // 热点调用加成
        double hotness = BF.getFreq(call->getParent());
        benefit += (int)(hotness * 10);

        // 常量参数：可能触发 SCCP
        for (int i = 0; i < call->getNumArgs(); i++) {
            if (isa<ConstantInt>(call->getArg(i)) || isa<ConstantFP>(call->getArg(i))) {
                benefit += 15;
            }
        }

        // 循环内调用
        if (BF.getFreq(call->getParent()) > 5.0) {
            benefit += 30;
        }

        // 代码大小成本
        cost += attrs.instCount;

        // 多调用点膨胀
        cost += (attrs.callSites - 1) * attrs.instCount / 3;

        // 寄存器压力估算
        cost += std::max(0, attrs.instCount / 10 - 5);

        return {benefit, cost};
    }
};
```

### 7.3.2 决策规则

```text
总是内联:
  - callee.instCount <= 5
  - 只有一个调用点且非递归

强烈内联:
  - callee.instCount <= 30
  - 循环内调用 且 callee.instCount <= 120

条件内联:
  - benefit > cost

永不内联:
  - 递归调用（除尾递归）
  - runtime I/O 函数
  - callee.instCount > 500
```

## 7.4 IPSCCP

跨函数的 SCCP：

```text
1. 从 main 入口开始
2. 对每个 call site，用实参的 lattice 值传入 callee
3. 在 callee 内做 SCCP
4. 将 return 的 lattice 值传回 call site
5. 迭代直到稳定
```

收益：内联后常量传播效果增强。

## 7.5 DeadArgElimination

如果函数参数在函数体内从未使用，且所有调用点传递的参数无副作用：

```text
void foo(int a, int b, int c) {
    // c 从未使用
    return a + b;
}
→ 修改签名，删除 c 参数
→ 所有调用点删除对应实参
```

条件：

- 函数非 external（runtime 函数不能改签名）
- 参数无 side-effect use

## 7.6 TailRecursion → Loop

### 7.6.1 识别条件

```text
函数 F 中 return F(args...) 且：
1. return 后无其他操作（或仅 return）
2. 调用是直接递归
3. 无需在递归调用后访问栈上数据
```

扩展：累加器变换：

```sysy
int fact(int n) {
    if (n <= 1) return 1;
    return n * fact(n - 1);
}
```

变换为：

```sysy
int fact_iter(int n, int acc) {
    while (n > 1) { acc *= n; n--; }
    return acc;
}
```

### 7.6.2 MIR 变换

```text
Before:
entry:
  if n <= 1 br base else br recurse
base:
  ret 1
recurse:
  n1 = sub n, 1
  r = call fact(n1)
  result = mul n, r
  ret result

After (with accumulator):
entry:
  br loop
loop:
  n.phi = phi(n from entry, n1 from loop)
  acc.phi = phi(1 from entry, acc_new from loop)
  if n.phi <= 1 br exit else br body
body:
  acc_new = mul acc.phi, n.phi
  n1 = sub n.phi, 1
  br loop
exit:
  ret acc.phi
```

## 7.7 GlobalOpt

### 7.7.1 全局变量优化规则

```text
1. const 全局标量 → 替换所有 load 为常量值，放 .rodata
2. const 全局数组 → 放 .rodata，load 可折叠
3. 仅在 main 中使用的全局标量 → 降为局部变量
4. 仅被写不被读的全局 → 删除 stores 和变量
5. 只初始化一次且不变的全局 → const 化
6. 全局数组仅在单函数使用且不逃逸 → 可考虑局部化
   （但要注意栈空间限制，大数组 > 4KB 不局部化）
7. 全零全局数组 → .bss 段，不输出初始化数据
```

### 7.7.2 全局地址 CSE

全局变量的地址计算（`adrp + add`）可以 hoist 到循环外：

```text
.Lloop:
    adrp x0, arr
    add  x0, x0, :lo12:arr     // 每次迭代重复计算！
    ldr  w1, [x0, x2, lsl #2]
→
    adrp x0, arr
    add  x0, x0, :lo12:arr     // 提到循环外
.Lloop:
    ldr  w1, [x0, x2, lsl #2]
```

***

"""

out = Path('/mnt/data')
arm\_file = out / 'SysY2022\_AArch64\_ARM赛道详细设计方案\_v3.md'
with open(arm\_file, 'a', encoding='utf-8') as f:
f.write(arm\_part2)
print(f'\[OK] ARM Part 2 appended: total {arm\_file.stat().st\_size} bytes')

````

</details>

<details>
<summary>第 3 批：ARM 文档后半部分（循环优化 + NEON + 后端 + 性能覆盖 + 排期）</summary>

```python
from pathlib import Path

arm_part3 = r"""

# 第八部分：循环优化

## 8.1 LoopSimplify + LCSSA

### 8.1.1 LoopSimplify 保证

| 保证 | 含义 | 用途 |
|---|---|---|
| Preheader | header 有一个不在循环内的唯一前驱 | LICM 外提目标 |
| Single latch | 只有一条回边 | IndVar/Unroll 简化 |
| Dedicated exits | exit block 的前驱都在循环内 | LCSSA 正确性 |

变换：

```text
如果 header 有多个循环外前驱 → 插入 preheader block
如果有多个 latch → 合并为单 latch（插入 join block）
如果 exit block 有循环外前驱 → 插入 dedicated exit block
````

### 8.1.2 LCSSA

循环内定义、循环外使用的值，在 exit block 插入 Phi：

```text
loop:
  v = ...
  br cond, loop, exit
exit:
  use(v)      // v 定义在循环内

→

loop:
  v = ...
  br cond, loop, exit
exit:
  v.lcssa = phi(v from loop)
  use(v.lcssa)
```

收益：循环变换不影响循环外 use-def 链。

## 8.2 LICM（Loop Invariant Code Motion）

### 8.2.1 可外提条件

```cpp
bool canHoist(Instruction* I, Loop* L) {
    // 1. 所有操作数在循环外定义或是常量
    for (auto* op : I->operands()) {
        if (auto* inst = dyn_cast<Instruction>(op)) {
            if (L->contains(inst->getParent()))
                return false;  // 操作数在循环内
        }
    }

    // 2. 无副作用
    if (I->mayWriteMemory()) return false;
    if (I->mayThrow()) return false;

    // 3. Load 特殊处理
    if (auto* load = dyn_cast<LoadInst>(I)) {
        // 地址循环不变
        // 循环内无可能写该地址的 store/call
        return isLoopInvariant(load->getPointer(), L) &&
               !loopMayWriteTo(L, load->getPointer());
    }

    // 4. 不能是 terminator/phi
    if (I->isTerminator() || I->isPhi()) return false;

    // 5. 安全可推测执行（不会导致新的除零/越界）
    if (I->mayDivideByZero() && !isGuaranteedToExecute(I, L))
        return false;

    return true;
}
```

### 8.2.2 Store sinking（可选）

循环内对循环不变地址的 store，如果在循环的所有退出路径上都会执行，可以 sink 到 exit：

```text
loop:
  ... compute v ...
  store v, ptr     // ptr 循环不变，每次迭代都写
  br cond, loop, exit

→

loop:
  ... compute v ...
  br cond, loop, exit
exit:
  store v.lcssa, ptr  // 只写一次
```

## 8.3 IndVarSimplify

### 8.3.1 目标

将循环归纳变量标准化为最简形式：

```text
Before:
  i = phi(0, i+2)       // step=2
  j = i * 4 + base      // derived IV
  k = i / 2             // derived

After:
  i = phi(0, i+1)       // canonical step=1
  j = phi(base, j+8)    // strength reduced
  // k eliminated if possible
  exit condition: i < N/2  (adjusted)
```

### 8.3.2 算法

```text
1. 识别所有归纳变量（通过 SCEV）
2. 选择主 IV（最简单的 addRec）
3. 将其他 IV 表达为主 IV 的函数
4. 替换退出条件为主 IV 比较
5. 删除冗余 IV
```

## 8.4 LSR（Loop Strength Reduction）

### 8.4.1 AArch64 地址模式成本

```cpp
int AArch64AddressCost(AddressExpr addr) {
    if (addr.isBasePlusSmallUnsignedImm())
        return 0;  // [xBase, #imm] 完美
    if (addr.isBasePlusScaledReg())
        return 0;  // [xBase, xIdx, lsl #2] 完美
    if (addr.isBasePlusReg())
        return 1;  // [xBase, xOff] 需要额外加法
    if (addr.isRegPlusLargeImm())
        return 2;  // 需要 movz+movk+add
    return 3;       // 复杂地址
}
```

### 8.4.2 变换策略

| 场景                  | 变换                                  | AArch64 收益                       |
| ------------------- | ----------------------------------- | -------------------------------- |
| `a[i]` 单一数组         | 保持 `base + i*4`，用 scaled addressing | `[xBase, wI, sxtw #2]` 零额外       |
| `a[i]` + `b[i]` 多数组 | 维护两个指针递推                            | 省去每次 slli+add                    |
| `a[i*stride]` 非单位步长 | 维护指针递推                              | 减少乘法                             |
| 内层循环固定偏移            | base + const offset                 | `[xBase, #off]`                  |
| unroll 后多偏移         | 一个 base + 多个 const offset           | `ldr w0,[x0,#0]; ldr w1,[x0,#4]` |

### 8.4.3 示例

```sysy
for (int i = 0; i < n; i = i + 1) {
    sum = sum + a[i] * b[i];
}
```

变换后：

```text
pA = &a[0]
pB = &b[0]
for (int i = 0; i < n; i++) {
    sum += *pA * *pB;
    pA += 4; pB += 4;
}
```

AArch64 汇编：

```asm
.Lloop:
    ldr     w2, [x0], #4      // post-index
    ldr     w3, [x1], #4
    madd    w4, w2, w3, w4     // sum += a*b
    subs    w5, w5, #1
    b.gt    .Lloop
```

## 8.5 LoopUnroll

### 8.5.1 决策表

| 条件                                | 完全展开 | 部分展开 factor | 不展开 |
| --------------------------------- | ---- | ----------- | --- |
| trip\_count <= 4 且 bodyInst <= 50 | ✓    | -           | -   |
| trip\_count <= 8 且 bodyInst <= 30 | ✓    | -           | -   |
| trip\_count \* bodyInst <= 400    | ✓    | -           | -   |
| trip\_count 未知，bodyInst <= 40     | -    | 4           | -   |
| trip\_count 未知，bodyInst <= 80     | -    | 2           | -   |
| bodyInst > 100                    | -    | -           | ✓   |
| NEON 循环                           | -    | 4 (对齐 lane) | -   |
| 寄存器压力高（估算 live > 20）              | -    | 降到 2        | ✓   |

### 8.5.2 完全展开

```text
for (i=0; i<4; i++) body(i)
→
body(0); body(1); body(2); body(3);
```

### 8.5.3 部分展开 + remainder

```text
for (i=0; i<n; i++) body(i)
→ factor=4:
for (i=0; i<n-3; i+=4) { body(i); body(i+1); body(i+2); body(i+3); }
for (; i<n; i++) body(i);
```

## 8.6 LoopPeeling

剥离前几次迭代：

```text
for (i=0; i<n; i++) { if (i==0) special; body(i); }
→
if (n>0) { special; body(0); }
for (i=1; i<n; i++) body(i);
```

用途：

- 消除循环内常量 0 相关分支
- 对齐到 16 字节边界（NEON）
- 暴露首次迭代特殊逻辑

## 8.7 LoopUnswitching

```sysy
for (i=0;i<n;i++) {
    if (flag) a[i] = b[i] + 1;
    else a[i] = b[i] - 1;
}
```

→

```sysy
if (flag) {
    for (i=0;i<n;i++) a[i] = b[i] + 1;
} else {
    for (i=0;i<n;i++) a[i] = b[i] - 1;
}
```

条件：`flag` 循环不变，代码膨胀可控。

## 8.8 MemIdiom（内存操作模式识别）

### 8.8.1 识别模式

| 模式                       | 识别条件                                | 降级                  |
| ------------------------ | ----------------------------------- | ------------------- |
| `for i: a[i]=0`          | store 0, unit stride, no other use  | memset 或 NEON zero  |
| `for i: a[i]=C`          | store const, unit stride            | NEON broadcast fill |
| `for i: a[i]=b[i]`       | load+store, same stride, no overlap | memcpy 或 NEON copy  |
| `for i: a[i]+=b[i]*c[i]` | reduction + multiply                | 识别 → 向量化 candidate  |

### 8.8.2 AArch64 降级

memset(0, N)：

```asm
// 小（<=128B）: STP 展开
stp     xzr, xzr, [x0]
stp     xzr, xzr, [x0, #16]
...

// 大: NEON 循环
movi    v0.4s, #0
.Lzero:
    str     q0, [x0], #16
    subs    x1, x1, #16
    b.gt    .Lzero
```

***

# 第九部分：NEON 向量化

## 9.1 LoopVectorizer 完整流程

```text
1. 检查循环形态：
   - LoopSimplify 已执行
   - 单基本块循环体（或简单 diamond）
   - 有已知或可计算的 trip count

2. 收集 load/store：
   - 要求 unit stride（base + i*4）
   - 通过 SCEV 分析步长

3. 依赖分析：
   - 同一数组的 read-after-write / write-after-read / write-after-write
   - 不同数组的 alias check

4. 识别归约：
   - phi(init, phi op val) where op is +, *, min, max
   - 验证 associativity/commutativity

5. 生成向量循环：
   VF = 4 (128-bit / 32-bit)
   vec_count = trip_count / VF
   remainder = trip_count % VF

   vector.ph:
     vec_end = n & ~3
   vector.body:
     iv = phi(0, iv+VF)
     vA = vload4_i32(pA + iv)
     vB = vload4_i32(pB + iv)
     vC = vadd4_i32(vA, vB)
     vstore4_i32(pC + iv, vC)
     iv.next = iv + VF
     if iv.next < vec_end: loop
   scalar.ph:
     ...remainder loop...

6. 后清理：
   - GVN 消除冗余
   - ADCE 删除死代码
```

## 9.2 NEON 指令映射表

| 中端 Intrinsic            | AArch64 NEON 指令                  | 说明                       |
| ----------------------- | -------------------------------- | ------------------------ |
| `vload4_i32(ptr)`       | `ld1 {v.4s}, [x]` 或 `ldr q, [x]` | 128-bit load             |
| `vstore4_i32(ptr, v)`   | `st1 {v.4s}, [x]` 或 `str q, [x]` | 128-bit store            |
| `vadd4_i32(a, b)`       | `add v.4s, v.4s, v.4s`           | 4×i32 加                  |
| `vsub4_i32(a, b)`       | `sub v.4s, v.4s, v.4s`           | 4×i32 减                  |
| `vmul4_i32(a, b)`       | `mul v.4s, v.4s, v.4s`           | 4×i32 乘                  |
| `vfadd4_f32(a, b)`      | `fadd v.4s, v.4s, v.4s`          | 4×f32 加                  |
| `vfmul4_f32(a, b)`      | `fmul v.4s, v.4s, v.4s`          | 4×f32 乘                  |
| `vfmla4_f32(acc, a, b)` | `fmla v.4s, v.4s, v.4s`          | 4×f32 fused multiply-add |
| `vdup4_i32(scalar)`     | `dup v.4s, w`                    | broadcast                |
| `vdup4_f32(scalar)`     | `dup v.4s, s`                    | broadcast                |
| `vreduce_add_i32(v)`    | `addv s, v.4s`                   | horizontal add           |
| `vreduce_add_f32(v)`    | `faddp` 两次或自定义                   | horizontal fadd          |
| `vmovi_zero()`          | `movi v.4s, #0`                  | 零向量                      |

## 9.3 Reduction 向量化详细

### 9.3.1 整数归约

```sysy
int sum = 0;
for (int i = 0; i < n; i = i + 1) sum = sum + a[i];
```

NEON：

```asm
    movi    v0.4s, #0               // vec_sum = {0,0,0,0}
    asr     x2, x1, #2             // vec_count = n >> 2
    cbz     x2, .Lscalar
.Lvec:
    ld1     {v1.4s}, [x0], #16     // load 4 elements
    add     v0.4s, v0.4s, v1.4s    // vec_sum += vec
    subs    x2, x2, #1
    b.gt    .Lvec
    // horizontal reduce
    addv    s2, v0.4s               // s2 = sum of 4 lanes
    fmov    w3, s2                  // move to GPR
    // scalar remainder
.Lscalar:
    and     x2, x1, #3             // remainder = n & 3
    cbz     x2, .Ldone
.Lrem:
    ldr     w4, [x0], #4
    add     w3, w3, w4
    subs    x2, x2, #1
    b.gt    .Lrem
.Ldone:
    // w3 = final sum
```

### 9.3.2 浮点归约

注意：浮点加法不结合。默认 `-O2` 可能不做浮点向量化归约。`-Ofast` 时允许：

```asm
    fmov    s0, wzr                 // 或 movi v0.4s, #0
.Lvec:
    ld1     {v1.4s}, [x0], #16
    fadd    v0.4s, v0.4s, v1.4s
    ...
    // reduce
    faddp   v0.4s, v0.4s, v0.4s    // pairwise add
    faddp   s0, v0.2s
```

## 9.4 SLP Vectorizer

识别基本块内连续标量操作：

```sysy
a[0] = b[0] + c[0];
a[1] = b[1] + c[1];
a[2] = b[2] + c[2];
a[3] = b[3] + c[3];
```

→ 合并为一条向量操作：

```asm
ld1     {v0.4s}, [xB]
ld1     {v1.4s}, [xC]
add     v2.4s, v0.4s, v1.4s
st1     {v2.4s}, [xA]
```

条件：

- 连续地址
- 相同操作
- 无交叉依赖

## 9.5 矩阵乘法专项

### 9.5.1 标准 ijk 循环

```sysy
for (i=0;i<N;i=i+1)
  for (j=0;j<N;j=j+1)
    for (k=0;k<N;k=k+1)
      C[i][j] = C[i][j] + A[i][k] * B[k][j];
```

### 9.5.2 优化路径

```text
Step 1: 循环交换 → ikj 顺序
  for i
    for k
      aik = A[i][k]
      for j: C[i][j] += aik * B[k][j]

Step 2: j 维向量化 (VF=4)
  for i
    for k
      vaik = dup aik
      for j in step 4:
        vC = vload C[i][j:j+4]
        vB = vload B[k][j:j+4]
        vC = vfmla vC, vaik, vB
        vstore C[i][j:j+4], vC

Step 3: k 维 unroll 2-4
  for i
    for k in step 4:
      vaik0 = dup A[i][k]
      vaik1 = dup A[i][k+1]
      vaik2 = dup A[i][k+2]
      vaik3 = dup A[i][k+3]
      for j in step 4:
        vC = vload C[i][j:j+4]
        vC = vfmla vC, vaik0, vload B[k][j:j+4]
        vC = vfmla vC, vaik1, vload B[k+1][j:j+4]
        vC = vfmla vC, vaik2, vload B[k+2][j:j+4]
        vC = vfmla vC, vaik3, vload B[k+3][j:j+4]
        vstore vC

Step 4: Tiling (if N > 32)
  tile_size = 32 (fit in L1D)
  for ii in step tile_size
    for kk in step tile_size
      for jj in step tile_size
        micro_kernel(ii..ii+tile, kk..kk+tile, jj..jj+tile)
```

AArch64 示例汇编（micro kernel, 4×4 block）：

```asm
// C[i][j:j+4] += A[i][k] * B[k][j:j+4], k unrolled 4
ld1     {v4.4s}, [xC]                // load C row
ldr     s16, [xA]                     // A[i][k]
ld1     {v0.4s}, [xB]                // B[k][j:j+4]
fmla    v4.4s, v0.4s, v16.s[0]
ldr     s17, [xA, #4]                // A[i][k+1]
ld1     {v1.4s}, [xB, #offset1]     // B[k+1][j:j+4]
fmla    v4.4s, v1.4s, v17.s[0]
ldr     s18, [xA, #8]
ld1     {v2.4s}, [xB, #offset2]
fmla    v4.4s, v2.4s, v18.s[0]
ldr     s19, [xA, #12]
ld1     {v3.4s}, [xB, #offset3]
fmla    v4.4s, v3.4s, v19.s[0]
st1     {v4.4s}, [xC]
```

***

# 第十部分：AArch64 后端

## 10.1 ISel 关键模式完整映射表

### 10.1.1 算术

| MIR                 | AArch64               | 备注                |
| ------------------- | --------------------- | ----------------- |
| `add i32 a, b`      | `add wD, wA, wB`      | <br />            |
| `add i32 a, imm12`  | `add wD, wA, #imm`    | <br />            |
| `sub i32 a, b`      | `sub wD, wA, wB`      | <br />            |
| `mul i32 a, b`      | `mul wD, wA, wB`      | <br />            |
| `add(mul(a,b), c)`  | `madd wD, wA, wB, wC` | 融合                |
| `sub(c, mul(a,b))`  | `msub wD, wA, wB, wC` | 融合                |
| `sdiv i32 a, b`     | `sdiv wD, wA, wB`     | 动态除法              |
| `sdiv i32 a, const` | magic multiply        | 见 6.10            |
| `srem i32 a, b`     | `sdiv+msub`           | `r = a - q*b`     |
| `neg i32 a`         | `neg wD, wA`          | `sub wD, wzr, wA` |
| `shl i32 a, k`      | `lsl wD, wA, #k`      | <br />            |
| `ashr i32 a, k`     | `asr wD, wA, #k`      | <br />            |

### 10.1.2 比较与分支

| MIR                       | AArch64                    | 备注     |
| ------------------------- | -------------------------- | ------ |
| `icmp eq a, 0; condbr`    | `cbz wA, label`            | 融合     |
| `icmp ne a, 0; condbr`    | `cbnz wA, label`           | 融合     |
| `icmp slt a, b; condbr`   | `cmp wA, wB; b.lt label`   | <br /> |
| `icmp eq a, b` (as value) | `cmp wA, wB; cset wD, eq`  | <br /> |
| `select cond, a, b`       | `cmp; csel wD, wA, wB, cc` | <br /> |

### 10.1.3 浮点

| MIR                  | AArch64                |
| -------------------- | ---------------------- |
| `fadd f32`           | `fadd sD, sA, sB`      |
| `fsub f32`           | `fsub sD, sA, sB`      |
| `fmul f32`           | `fmul sD, sA, sB`      |
| `fdiv f32`           | `fdiv sD, sA, sB`      |
| `fneg f32`           | `fneg sD, sA`          |
| `fadd(fmul(a,b), c)` | `fmadd sD, sA, sB, sC` |
| `sitofp i32`         | `scvtf sD, wA`         |
| `fptosi f32`         | `fcvtzs wD, sA`        |
| `fcmp olt a, b`      | `fcmp sA, sB; b.lt`    |

### 10.1.4 地址模式

| 地址计算                        | AArch64 寻址                            |
| --------------------------- | ------------------------------------- |
| `base + small_imm`          | `[xBase, #imm]` (unsigned scaled)     |
| `base + reg*4`              | `[xBase, wIdx, sxtw #2]`              |
| `base + reg*4` (64-bit idx) | `[xBase, xIdx, lsl #2]`               |
| 全局变量                        | `adrp xT, sym; add xT, xT, :lo12:sym` |
| 栈帧                          | `[sp, #offset]`                       |

## 10.2 寄存器分配

### 10.2.1 两阶段策略

**阶段一：线性扫描（稳定优先）**

```text
1. 计算所有虚拟寄存器的活跃区间 [start, end]
2. 按 start 排序
3. 对每个区间，分配最早可用的物理寄存器
4. 若无可用寄存器，spill 权重最小的
```

**阶段二：图着色 / Greedy（性能优先）**

```text
1. 构建干涉图
2. 计算 spill weight
3. 简化：度数 < k 的节点入栈
4. 着色：出栈分配颜色
5. 无法着色 → spill + 重新构建
```

### 10.2.2 Spill Weight 公式

```text
weight(v) = Σ (frequency(block) × use_count_in_block) / live_range_length
```

加权因子：

- 循环内 use: ×10^depth
- rematerializable: ÷2
- 跨 call: 如果在 caller-saved 则 ×2（因为 call 要保存恢复）
- IV: ×1.5

### 10.2.3 AArch64 分配偏好

```text
叶函数短活跃:  w0-w15 (caller-saved, 不需 prologue 保存)
跨 call 长活跃: w19-w28 (callee-saved, prologue 保存一次)
参数:          coalesce 到 w0-w7
返回值:        coalesce 到 w0
FP 短临时:     s0-s7, s16-s31
FP 长活跃:     s8-s15
```

## 10.3 Post-RA Scheduling

列表调度，按临界路径长度和延迟优先：

```cpp
int priority(MachineInstr* MI) {
    int cp = criticalPathLength(MI);
    int lat = getLatency(MI);
    int bonus = 0;

    // load 优先提前发射
    if (MI->isLoad()) bonus += 5;
    // mul/madd 优先提前
    if (MI->isMul()) bonus += 3;
    // 避免连续依赖链
    if (dependsOnPrevious(MI)) bonus -= 2;

    return cp + lat + bonus;
}
```

## 10.4 Peephole 优化完整规则

```text
// 冗余消除
mov wD, wD                              → 删除
add wD, wN, #0                          → mov wD, wN (或删除如果 D==N)
sub wD, wN, #0                          → mov wD, wN
mul wD, wN, #1                          → mov wD, wN
and wD, wN, #-1                         → mov wD, wN
orr wD, wN, #0                          → mov wD, wN

// 比较-分支融合
cmp wN, #0; b.eq L                      → cbz wN, L
cmp wN, #0; b.ne L                      → cbnz wN, L
cset wT, cc; cbnz wT, L                 → b.cc L
cset wT, cc; cbz wT, L                  → b.!cc L

// Load/Store 合并
str wA, [sp, #off]; str wB, [sp, #off+4]   → stp wA, wB, [sp, #off]
ldr wA, [sp, #off]; ldr wB, [sp, #off+4]   → ldp wA, wB, [sp, #off]
str xA, [sp, #off]; str xB, [sp, #off+8]   → stp xA, xB, [sp, #off]
str sA, [sp, #off]; str sB, [sp, #off+4]   → stp sA, sB, [sp, #off]
str qA, [x0]; str qB, [x0, #16]            → stp qA, qB, [x0]

// MADD/MSUB 融合
mul wT, wA, wB; add wD, wT, wC             → madd wD, wA, wB, wC  (if wT dead)
mul wT, wA, wB; sub wD, wC, wT             → msub wD, wA, wB, wC  (if wT dead)
fmul sT, sA, sB; fadd sD, sT, sC           → fmadd sD, sA, sB, sC
fmul sT, sA, sB; fsub sD, sC, sT           → fmsub sD, sA, sB, sC
fmul sT, sA, sB; fsub sD, sT, sC           → fnmadd sD, sA, sB, sC

// Shift-ALU 融合
lsl wT, wN, #k; add wD, wM, wT             → add wD, wM, wN, lsl #k  (if wT dead)
lsl wT, wN, #k; sub wD, wM, wT             → sub wD, wM, wN, lsl #k
lsl wT, wN, #k; cmp wM, wT                 → cmp wM, wN, lsl #k
lsl wT, wN, #2; ldr wD, [xBase, xT]        → ldr wD, [xBase, wN, sxtw #2]

// 立即数优化
movz wD, #small; add wR, wX, wD             → add wR, wX, #small
movz wD, #0                                  → mov wD, wzr

// 条件选择优化
cmp wA, wB; csel wD, wA, wB, gt            → cmp wA, wB; csel wD, wA, wB, gt  (保留，但用 max 语义标注)
cmp wA, wB; csinc wD, wzr, wzr, ne         → cmp wA, wB; cset wD, eq

// 冗余 flag 设置
cmp wA, wB; ... (不用 flag); cmp wA, wB    → 删除前一个 cmp
subs wD, wA, wB; ... (不用 wD, 只用 flag)   → cmp wA, wB  (如果 wD 可删)

// 地址计算合并
adrp xT, sym; add xT, xT, :lo12:sym;
  ldr wD, [xT]                              → adrp xT, sym; ldr wD, [xT, :lo12:sym]
  str wS, [xT]                              → adrp xT, sym; str wS, [xT, :lo12:sym]
```

## 10.5 栈帧布局

### 10.5.1 AArch64 栈帧结构

```text
高地址 (调用者的 SP)
┌─────────────────────────┐
│ 传入参数（第 9 个起）      │  ← 调用者分配
├─────────────────────────┤
│ LR (x30) 保存             │  ← callee-saved
│ FP (x29) 保存             │
│ callee-saved GPRs         │  x19-x28 按需
│ callee-saved FP regs      │  d8-d15 按需
├─────────────────────────┤
│ 局部变量 (alloca)          │
│   - 标量 spill slots      │
│   - 数组                   │
├─────────────────────────┤
│ 对齐填充                   │  ← 保证 16B 对齐
├─────────────────────────┤
│ 传出参数区域               │  ← 如果有 call
└─────────────────────────┘ ← SP (16B aligned)
```

### 10.5.2 Prologue / Epilogue 生成

**非叶函数标准 prologue**：

```asm
    stp     x29, x30, [sp, #-frame_size]!  // 保存 FP+LR，分配栈帧
    mov     x29, sp                          // 设置 FP
    // 保存 callee-saved
    stp     x19, x20, [sp, #off1]
    stp     x21, x22, [sp, #off2]
    stp     d8, d9, [sp, #off3]
    ...
```

**叶函数无 call 优化 prologue**：

```asm
    // 不需要保存 LR
    sub     sp, sp, #frame_size
    // 如果没用 callee-saved 寄存器，更简单
```

**小帧叶函数（无 alloca，无 spill）**：

```asm
    // 无 prologue / epilogue
    // 所有操作直接用寄存器
    ret
```

**Epilogue**：

```asm
    // 恢复 callee-saved
    ldp     x19, x20, [sp, #off1]
    ldp     x21, x22, [sp, #off2]
    ldp     d8, d9, [sp, #off3]
    ldp     x29, x30, [sp], #frame_size    // 恢复 FP+LR，释放栈
    ret
```

### 10.5.3 栈帧大小计算

```cpp
int computeFrameSize(Function& F) {
    int size = 0;

    // 1. Callee-saved 寄存器空间
    int csSize = numCalleeSavedGPR * 8 + numCalleeSavedFP * 8;
    size += csSize;

    // 2. 局部变量（alloca）
    for (auto& slot : stackSlots) {
        size += alignTo(slot.size, slot.align);
    }

    // 3. Spill slots
    size += numSpillSlots * 8;

    // 4. 传出参数空间
    size += maxOutgoingArgBytes;

    // 5. 16 字节对齐
    size = alignTo(size, 16);

    return size;
}
```

## 10.6 ABI 调用约定详细

### 10.6.1 参数传递规则

```text
整数参数:
  arg[0..7] → w0-w7 (32-bit) 或 x0-x7 (64-bit pointer)
  arg[8+]   → 栈 [sp+0], [sp+8], ... (8 字节对齐)

浮点参数:
  farg[0..7] → s0-s7
  farg[8+]   → 栈

混合参数:
  整数和浮点独立编号！
  void foo(int a, float b, int c, float d)
    a → w0, b → s0, c → w1, d → s1  (不是 w0,w1,w2,w3)

返回值:
  int  → w0
  float → s0
  void → 无

数组参数 (SysY: int a[][N]):
  传指针 → x0-x7

可变参数 (putf):
  按 AAPCS64 标准，整数/浮点分别走 x/s 寄存器
  但竞赛中 putf 可能只传字符串格式 + int/float args
  需严格匹配官方 runtime 实现
```

### 10.6.2 Caller-saved / Callee-saved 完整表

```text
Caller-saved (volatile, 调用后不保证):
  x0-x15, x16, x17 (intra-procedure scratch)
  s0-s7, s16-s31, q16-q31
  NZCV flags

Callee-saved (non-volatile, 调用后保证):
  x19-x28
  d8-d15 (只有低 64 位；使用 q8-q15 的高位不保证)
  SP

Special:
  x18: platform register, NEVER TOUCH
  x29: frame pointer (如果使用)
  x30: link register
  SP: stack pointer
```

## 10.7 全局变量 AArch64 汇编输出

### 10.7.1 分段策略

```text
const 初始化    → .section .rodata
非 const 初始化 → .section .data
未初始化 / 全零 → .section .bss
```

### 10.7.2 数据生成

```asm
// 全局 int 初始化
    .section .data
    .globl  g_var
    .align  2           // 4 字节对齐
g_var:
    .word   42

// 全局 float 初始化
    .section .data
    .globl  g_fvar
    .align  2
g_fvar:
    .word   0x42280000  // IEEE 754 encoding of 42.0f

// 全局数组 部分初始化
    .section .data
    .globl  g_arr
    .align  3           // 8 字节对齐 (或 4 字节)
g_arr:
    .word   1, 2, 3
    .zero   36          // 剩余 9 个元素为 0 (12 elements total - 3 = 9)

// 全局数组 全零
    .section .bss
    .globl  g_zero_arr
    .align  3
g_zero_arr:
    .zero   400         // int[100]

// const 数组
    .section .rodata
    .globl  g_const_arr
    .align  2
g_const_arr:
    .word   1, 1, 2, 3, 5, 8, 13

// 浮点常量池（比较、转换用）
    .section .rodata
    .align  2
.LCPI_float_0:
    .word   0x00000000  // 0.0f
.LCPI_float_1:
    .word   0x3f800000  // 1.0f
```

### 10.7.3 全局变量访问代码

```asm
// 读全局 int
    adrp    x8, g_var
    ldr     w0, [x8, :lo12:g_var]

// 写全局 int
    adrp    x8, g_var
    str     w0, [x8, :lo12:g_var]

// 读全局数组元素 a[i]
    adrp    x8, g_arr
    add     x8, x8, :lo12:g_arr
    ldr     w0, [x8, w1, sxtw #2]     // w1 = index

// 读全局 float
    adrp    x8, g_fvar
    ldr     s0, [x8, :lo12:g_fvar]

// 浮点立即数加载
    adrp    x8, .LCPI_float_1
    ldr     s1, [x8, :lo12:.LCPI_float_1]
    // 或者 fmov s1, #1.0 (如果 assembler 支持)
```

## 10.8 汇编输出完整框架

```asm
    .text
    .arch armv8-a

// ===== 函数 =====
    .globl  main
    .type   main, %function
    .align  2
main:
    // prologue
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    str     x21, [sp, #32]

    // body
    ...

    // epilogue
    ldr     x21, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret
    .size   main, .-main

// ===== 全局数据 =====
    .section .data
    .globl  g_var
    .align  2
g_var:
    .word   0

    .section .bss
    .globl  g_arr
    .align  3
g_arr:
    .zero   4000

    .section .rodata
    .align  2
.LCPI0:
    .word   0x3f800000
```

***

# 第十一部分：性能测试全覆盖

## 11.1 性能测试分类与优化映射

### 11.1.1 总览表

| 测试类别   | 典型测试             | 关键优化                | 预期加速比    | 难度   |
| ------ | ---------------- | ------------------- | -------- | ---- |
| 整数算术   | 大量 `+` `-` `*`   | InstCombine, Unroll | 1.2-1.5× | ★    |
| 整数除法   | 循环内 `/ %`        | Magic Division      | 3-5×     | ★★   |
| 数组遍历   | `sum += a[i]`    | NEON 向量化            | 3-4×     | ★★★  |
| 数组复制   | `a[i] = b[i]`    | NEON, memcpy idiom  | 3-4×     | ★★   |
| 矩阵运算   | 矩阵乘法/加法          | NEON+Tiling+FMA     | 4-10×    | ★★★★ |
| 排序     | 各种排序算法           | Inline, CSEL        | 1.3-2×   | ★★   |
| 搜索/递归  | BFS/DFS/递归       | Inline, TailRec     | 1.3-2×   | ★★   |
| 分支密集   | 大量 if-else       | CSEL, 分支布局          | 1.2-1.5× | ★★   |
| 浮点运算   | 浮点循环             | NEON, FMADD         | 3-4×     | ★★★  |
| I/O 密集 | 大量 getint/putint | I/O 不可优化，减少围绕开销     | 1.1×     | ★    |
| 混合     | 综合测试             | 全部协同                | 2-3×     | ★★★  |

### 11.1.2 整数除法密集型测试

**问题**：`sdiv` 在 A72 上 4-20 cycles，A53 上类似。循环中的常量除法是最容易获得大收益的优化。

**策略**：

```text
Step 1: 识别 sdiv/srem 的除数是否编译期常量
Step 2: 用 magic number 替换（见 6.10）
Step 3: srem 用 sdiv + msub 组合
Step 4: 除以 2^k → asr + fixup

示例：
  x / 7  (magic: multiply by 0x24924925, shift 34, add fixup)
  → 3 条指令 vs 原来 sdiv 可能 20 cycles
  → 循环加速 5-10×
```

**必须覆盖的除数值**：

```text
2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 15, 16, 31, 32,
60, 100, 128, 255, 256, 1000, 1024,
998244353, 1000000007
```

### 11.1.3 数组求和

```sysy
int sum = 0;
for (int i = 0; i < n; i = i + 1) sum = sum + a[i];
return sum;
```

**优化路径**：

```text
Level 1 (O1): 强度削减 + 指针递推
  → 每次迭代: ldr + add + add(ptr) + cmp + bne = 5 条

Level 2 (O2): NEON 向量化
  → 每 4 次迭代: ld1 + add(v) + add(ptr) + cmp + bne = 5 条处理 4 个
  → 加 horizontal reduce
  → 3.5-4× 加速

Level 3: Unroll×4 + NEON
  → 每 16 个元素: 4×ld1 + 4×add(v) + 指针 + cmp + bne
  → 隐藏 load latency
  → ~4× 加速
```

### 11.1.4 矩阵乘法

**baseline** (naive ijk):

```text
每次内层迭代: 2 load + 1 mul + 1 add + 1 store + loop overhead
N=64: ~26M ops, ~50M cycles (A72 estimated)
```

**优化后** (ikj + NEON + unroll4 + tiling):

```text
每次微核心: 1 broadcast + 4 vload + 4 vfmla + 1 vstore = ~10 insn for 16 elements
N=64 int: ~4M ops, ~6M cycles → ~8× speedup
N=64 float: vfmla pipeline → similar or better
```

### 11.1.5 递归与搜索

**fibonacci 递归**：

```text
优化 1: 尾递归 + 累加器变换 → O(n) 循环
优化 2: 内联 + 常量折叠（小 n）
```

**八皇后/N 皇后**：

```text
优化 1: 内联小函数（check、place）
优化 2: 分支预测友好的布局
优化 3: 位运算优化（如果代码用 bit 表示列/对角线）
```

**快速排序**：

```text
优化 1: 内联 swap
优化 2: 尾递归 → 循环
优化 3: 比较用 csel 无分支
优化 4: 小数组 (n<16) 插入排序
```

### 11.1.6 浮点密集型

**牛顿迭代 / 数值计算**：

```text
优化 1: FMADD 融合
优化 2: 常量浮点 fold
优化 3: 循环展开隐藏 FP latency (4 cycles)
优化 4: 如果独立迭代 → NEON 向量化
```

### 11.1.7 分支密集型

```text
优化 1: if-diamond → csel（消除分支）
优化 2: 循环不变条件 → loop unswitching
优化 3: 热路径 fall-through 布局
优化 4: 条件传播简化
```

## 11.2 逐样例分析模板

对每个性能测试样例，建立如下分析卡：

```text
┌──────────────────────────────────────────┐
│ 测试名: matmul_64                        │
│ 类别: 矩阵乘法                           │
│ 热点模式: 三层循环 + 数组间接访问          │
│ 关键瓶颈: 内存访问模式, 乘法吞吐          │
├──────────────────────────────────────────┤
│ 应用优化 (按顺序):                       │
│   1. Inline + SCCP                       │
│   2. 循环交换 ijk → ikj                  │
│   3. LICM: 外提 A[i][k]                 │
│   4. 内层 NEON 向量化 (VF=4)             │
│   5. k 维 Unroll×4                       │
│   6. 如果 N≥64: Tiling (32×32)           │
│   7. FMADD 融合                          │
│   8. LSR: 指针递推                        │
│   9. Post-RA scheduling: 交错 ld/fmla    │
├──────────────────────────────────────────┤
│ 预期结果:                                │
│   baseline: ~800ms (A72, N=256)          │
│   优化后:   ~100ms (8× speedup)          │
│ 单测验证: 结果矩阵逐元素比对              │
└──────────────────────────────────────────┘
```

## 11.3 持续性能回归测试

```text
scripts/
├── run_perf_tests.sh          # 运行所有性能测试
├── compare_baseline.py        # 与基线比较
├── perf_dashboard.html        # 可视化仪表盘
└── perf_config.json           # 测试列表和阈值

CI 流程:
  1. 编译编译器
  2. 编译所有功能测试 → 运行 → 100% pass 才继续
  3. 编译所有性能测试
  4. 在 QEMU/开发板上运行
  5. 记录时间，与上一次 commit 比较
  6. 如果任何测试变慢超过 5% → 红色告警
  7. 输出每个测试的优化归因（哪个 pass 贡献多少）
```

## 11.4 优化 Pass 归因方法

```text
对每个性能测试 T:
  time[O0] = 编译 T 在 -O0 下运行时间
  time[O0 + Pass_i] = 只启用 Pass_i 的时间
  time[O2] = 全部优化的时间

  单 Pass 收益:
    gain_i = time[O0] - time[O0 + Pass_i]

  边际收益（更准确）:
    time[O2 - Pass_i] = 全部优化去掉 Pass_i 的时间
    marginal_gain_i = time[O2 - Pass_i] - time[O2]

输出表格:
  | Pass | matmul | sort | array_sum | fib | divmod | ... |
  |------|--------|------|-----------|-----|--------|-----|
  | NEON |  -60%  |  0%  |   -70%    |  0% |   0%   | ... |
  | MagicDiv| 0%  |  0%  |    0%     |  0% |  -80%  | ... |
  | Inline | -5%  | -30% |    0%     |-40% |   0%   | ... |
  | ...  |        |      |           |     |        |     |
```

***

# 第十二部分：工程管理与排期

## 12.1 推荐项目结构

```text
sysy-compiler/
├── CMakeLists.txt
├── src/
│   ├── main.cpp                    # 入口, 参数解析
│   ├── driver/
│   │   └── Driver.cpp              # 编译 pipeline 控制
│   ├── frontend/
│   │   ├── Lexer.h / Lexer.cpp
│   │   ├── Parser.h / Parser.cpp
│   │   ├── Sema.h / Sema.cpp       # 语义分析
│   │   ├── ConstEval.cpp           # 常量求值
│   │   └── HIRBuilder.cpp          # AST → HIR
│   ├── ir/
│   │   ├── Type.h / Type.cpp
│   │   ├── Value.h / Value.cpp
│   │   ├── Instruction.h
│   │   ├── BasicBlock.h
│   │   ├── Function.h
│   │   ├── Module.h
│   │   ├── IRBuilder.h
│   │   ├── IRPrinter.cpp           # 文本 IR 输出
│   │   └── IRVerifier.cpp
│   ├── analysis/
│   │   ├── DomTree.cpp
│   │   ├── LoopInfo.cpp
│   │   ├── AliasAnalysis.cpp
│   │   ├── ScalarEvolution.cpp
│   │   ├── SideEffectAnalysis.cpp
│   │   ├── CallGraph.cpp
│   │   └── BlockFrequency.cpp
│   ├── transform/
│   │   ├── PassManager.h
│   │   ├── Mem2Reg.cpp
│   │   ├── SCCP.cpp
│   │   ├── GVN.cpp
│   │   ├── ADCE.cpp
│   │   ├── DSE.cpp
│   │   ├── InstCombine.cpp
│   │   ├── SimplifyCFG.cpp
│   │   ├── Inline.cpp
│   │   ├── LICM.cpp
│   │   ├── LoopUnroll.cpp
│   │   ├── LoopSimplify.cpp
│   │   ├── IndVarSimplify.cpp
│   │   ├── LSR.cpp
│   │   ├── LoopVectorize.cpp
│   │   ├── SLPVectorize.cpp
│   │   ├── MemIdiom.cpp
│   │   ├── TailRecElim.cpp
│   │   ├── MulDivOpt.cpp
│   │   ├── GlobalOpt.cpp
│   │   └── IPSCCP.cpp
│   ├── target/
│   │   ├── TargetInfo.h
│   │   ├── aarch64/
│   │   │   ├── AArch64TargetInfo.cpp
│   │   │   ├── AArch64InstrInfo.h
│   │   │   ├── AArch64ISel.cpp       # 指令选择
│   │   │   ├── AArch64RegAlloc.cpp    # 寄存器分配
│   │   │   ├── AArch64FrameLayout.cpp # 栈帧
│   │   │   ├── AArch64AsmEmitter.cpp  # 汇编输出
│   │   │   ├── AArch64Peephole.cpp    # 后端窥孔
│   │   │   └── AArch64Scheduler.cpp   # 指令调度
│   │   └── riscv/
│   │       ├── ... (同构)
│   └── utils/
│       ├── ADT.h                      # 自定义数据结构
│       ├── Debug.h                     # 调试输出
│       └── Timer.h                     # 编译时间统计
├── test/
│   ├── functional/                     # 官方功能测试 (git submodule)
│   ├── performance/                    # 官方性能测试
│   ├── unit/                           # 单元测试
│   │   ├── lexer_test.cpp
│   │   ├── parser_test.cpp
│   │   ├── sema_test.cpp
│   │   ├── pass_test.cpp
│   │   └── backend_test.cpp
│   └── regression/                     # 回归测试
├── scripts/
│   ├── run_tests.sh
│   ├── run_perf.sh
│   └── diff_output.py
└── docs/
    ├── design.md
    └── slides/
```

## 12.2 开发排期

### 阶段一：基础功能（第 1-3 周）

| 周  | 任务                   | 交付物         | 验收标准                         |
| -- | -------------------- | ----------- | ---------------------------- |
| W1 | Lexer + Parser + AST | 能解析所有官方 .sy | Parser 输出 AST dump，100% 语法正确 |
| W1 | 语义分析框架               | 符号表 + 类型检查  | 检测出错误样例中的语义错误                |
| W2 | HIR → MIR lowering   | SSA IR 输出   | 手动检查 IR 正确性                  |
| W2 | MIR → 简单 AArch64     | 能出汇编        | `main() return 0` 可运行        |
| W3 | 完善后端 + 所有功能          | 通过功能测试      | 60%+ 功能测试 pass               |
| W3 | 修复 bug               | 持续 CI       | 提升到 90%+                     |

### 阶段二：功能完善（第 4-5 周）

| 周  | 任务                    | 验收标准            |
| -- | --------------------- | --------------- |
| W4 | 初始化列表、多维数组完善          | 100% 功能测试       |
| W4 | 浮点全路径                 | float 相关测试 pass |
| W5 | 边界修复 + Verifier       | 稳定 100% pass    |
| W5 | Mem2Reg + SimplifyCFG | IR 质量可视化验证      |

### 阶段三：核心优化（第 6-8 周）

| 周  | 任务                              | 预期加速      |
| -- | ------------------------------- | --------- |
| W6 | SCCP + InstCombine + DCE + ADCE | 1.2×      |
| W6 | MulDivOpt (magic division)      | 特定样例 3-5× |
| W7 | GVN + DSE + LICM                | 1.3× 累计   |
| W7 | Inline (conservative)           | 1.2×      |
| W8 | LoopUnroll + IndVarSimplify     | 1.3×      |
| W8 | ISel 融合 (MADD/CSEL/CBZ)         | 1.1×      |

### 阶段四：高级优化（第 9-11 周）

| 周   | 任务                       | 预期加速         |
| --- | ------------------------ | ------------ |
| W9  | NEON 循环向量化               | 数组测试 3-4×    |
| W9  | 矩阵乘法专项                   | matmul 8-10× |
| W10 | LSR + 指针递推               | 访存测试 1.2×    |
| W10 | SLP 向量化                  | 展开后标量 → NEON |
| W11 | Post-RA Scheduling       | 1.1×         |
| W11 | Peephole (LDP/STP, fuse) | 1.1×         |

### 阶段五：打磨冲刺（第 12-14 周）

| 周   | 任务                |
| --- | ----------------- |
| W12 | 性能逐样例分析和针对性优化     |
| W12 | 热点函数手写参考汇编对比      |
| W13 | RISC-V 后端适配（如双赛道） |
| W13 | 回归测试全绿            |
| W14 | 文档完善、答辩准备         |

## 12.3 风险控制

| 风险        | 概率 | 影响 | 缓解措施                   |
| --------- | -- | -- | ---------------------- |
| 功能测试失败    | 中  | 致命 | 每日 CI 全跑，功能优先          |
| 优化引入 bug  | 高  | 高  | 每 Pass 后 verify，-O0 保底 |
| NEON 对齐错误 | 中  | 高  | 保守用 LD1/ST1 不假设对齐      |
| 栈帧计算错误    | 中  | 高  | Frame dump + QEMU 单步   |
| 评测板与预设不符  | 低  | 中  | TargetInfo 可替换         |
| 性能不如预期    | 中  | 中  | 优先做收益最高的 pass          |
| 时间不够      | 高  | 高  | 阶段二结束即可参赛，后续增量         |

## 12.4 调试工具链

```text
1. IR Printer: 每个 Pass 前后 dump MIR 到文件
   --dump-ir-before=GVN --dump-ir-after=GVN

2. IR Verifier: 默认开启
   --no-verify 仅在性能测试时关闭

3. 汇编差分: 与 clang 输出对比
   diff <(clang -S -O2 test.c) <(./compiler -S test.sy)

4. QEMU 单步: 出错时用 GDB
   qemu-aarch64 -g 1234 ./a.out &
   gdb-multiarch -ex "target remote :1234"

5. Perf stat (开发板):
   perf stat -e cycles,instructions,cache-misses ./a.out

6. IR 可视化: 导出 dot 格式 CFG
   --dump-cfg=func_name
```

***

# 第十三部分：专项测试优化策略

## 13.1 大整数运算 (bigintadd/bigintmul/bigintsub)

L2 测试包含多精度大整数运算。关键在正确使用进位位，AArch64 有专门的 adds/adcs/sbcs 链式指令。

### 多字加法 (adds + adcs 链)

```asm
// 128-bit 加法: res = a + b (a, b, res 各为 4×int32)
// x0 = &a, x1 = &b, x2 = &res
    ldp     w3, w4, [x0]        // a_lo, a_hi
    ldp     w5, w6, [x1]        // b_lo, b_hi
    adds    w7, w3, w5           // res_lo = a_lo + b_lo, set C flag
    adcs    w8, w4, w6           // res_hi = a_hi + b_hi + carry
    stp     w7, w8, [x2]

// 多字通用循环 (N 个 32-bit word)
    mov     w10, wzr             // carry = 0 (初始)
    mov     w11, #N
.Lbigadd:
    ldr     w3, [x0], #4
    ldr     w5, [x1], #4
    adds    w7, w3, w5           // sum_without_carry
    cinc    w9, w10, cs          // carry_temp = old_carry + (sum出了carry?1:0)? 错误做法
    // 正确做法: 直接用 adcs
    adcs    w7, w3, w10          // res = a + 0 + old_carry  (第一次迭代carry=0)
    cset    w10, cs              // new_carry = carry out
    str     w7, [x2], #4
    subs    w11, w11, #1
    b.gt    .Lbigadd
    // w10 = final carry (可忽略或存储为额外word)
```

### 多字减法 (subs + sbcs)

```asm
// 128-bit 减法: res = a - b
    ldp     w3, w4, [x0]
    ldp     w5, w6, [x1]
    subs    w7, w3, w5           // res_lo = a_lo - b_lo, set C (borrow = !C)
    sbcs    w8, w4, w6           // res_hi = a_hi - b_hi - borrow
    stp     w7, w8, [x2]
```

### 多字乘法 (umull + 累加)

```asm
// 64-bit × 64-bit → 128-bit (4个32-bit word)
// 字乘: umull xD, wA, wB → 64-bit result in xD
    umull   x3, w_a0, w_b0       // lo*lo
    umull   x4, w_a0, w_b1       // lo*hi
    umull   x5, w_a1, w_b0       // hi*lo
    umull   x6, w_a1, w_b1       // hi*hi
    adds    x4, x4, x5           // mid 部分相加
    cinc    x6, x6, cs           // 进位上溢到最高位
    // 组装: 低64位来自 x3 的低32位 + x4 的低32位移位
    // 高64位来自 x6 + x4的高32位 + x3的高32位
    // 用 extr/bfi 或多次移位+or来组装
```

### 大整数单测验证

```text
必须覆盖:
  加法: 0+0, 0+MAX, MAX+1 → carry
  减法: 0-0, 0-1 → borrow, MIN-1 → underflow
  乘法: 1×1, MAX×MAX, INT_MIN×INT_MIN
  符号: 正+正、正+负、负+正、负+负
```

## 13.2 Stencil 计算优化

L3 性能测试中的模板计算 (stencil) 典型形式：

```sysy
for (i=1; i<N-1; i=i+1)
  for (j=1; j<N-1; j=j+1)
    out[i][j] = (in[i-1][j] + in[i+1][j] + in[i][j-1] + in[i][j+1]) / 4;
```

### AArch64 NEON 滑动窗口优化

```asm
// 1D stencil: out[i] = (in[i-1] + in[i] + in[i+1]) * 0.3333f
// x0 = in, x1 = out, w2 = N
    movi    v4.4s, #0
    ld1     {v0.4s}, [x0]        // load in[0..3]
    add     x0, x0, #16
    sub     w2, w2, #4
    // 预加载 1/3 常量向量
    movz    w3, #0x3EAA, lsl #16  // 或从常量池加载
    movk    w3, #0x7FAB
    dup     v5.4s, w3             // v5 = {1/3, 1/3, 1/3, 1/3}
.Lstencil:
    ld1     {v1.4s}, [x0]        // load in[4..7]
    ext     v2.16b, v0.16b, v1.16b, #4    // in[1..4] = {in[1],in[2],in[3],in[4]}
    add     v3.4s, v0.4s, v1.4s           // in[i-1] + in[i+1] (窗口左右)
    add     v3.4s, v3.4s, v2.4s           // + in[i] (窗口中心)
    fmul    v3.4s, v3.4s, v5.4s           // / 3
    st1     {v3.4s}, [x1], #16
    mov     v0.16b, v1.16b                // slide window
    add     x0, x0, #16
    subs    w2, w2, #4
    b.gt    .Lstencil
```

### 2D Stencil Tiling 策略

```text
Step 1: Tiling → tile = 32×32 (fit L1D 32KB)
  每次处理 32×32 块，重用相邻行的数据

Step 2: 行缓冲
  在寄存器中保持 3 行 × 4 列的窗口
  → 减少 66% 的重复 load

Step 3: NEON 列方向:
  用 ld1 (连续) + ins (插入) 构造列向量
  或用 ld4 (结构体加载) 直接加载交错数据

Step 4: 期望加速
  朴素: ~4N² 次 load
  tiling + 窗口复用: ~N² 次 load
  加上 NEON: 4× 加速
  综合: 8-12× vs 朴素标量
```

## 13.3 稀疏矩阵向量乘 (SPMV)

L3 性能测试采用 CSR (Compressed Sparse Row) 格式：

```sysy
// CSR: val[] = 非零值, col[] = 列索引, row_ptr[] = 行指针
for (i=0; i<M; i=i+1)
  for (j=row_ptr[i]; j<row_ptr[i+1]; j=j+1)
    y[i] = y[i] + val[j] * x[col[j]];
```

### AArch64 优化策略

```text
策略 1: 外提 + 标量融合 (适用所有 ARMv8)
  → 外提 row_ptr[i] 起始/结束地址
  → y[i] 累加在 s-reg 中最后写回
  → 内层每次: ldr col; ldr val; sxtw+slli+ldr x[col]; fmadd; str y[i]
  → 减少重复 load 和 store

策略 2: ARMv8.2+ SVE gather (如果有)
  → ld1w {z0.s}, p0/z, [xColPtr, z1.s, sxtw #2]  // gather x[col[]]
  → 一次加载多个 x 值

策略 3: 展开外层循环
  → 同时处理 2-4 行的 y 累加
  → 减少 row_ptr 的重复 load
```

### AArch64 标量优化代码

```asm
// SPMV inner loop (标量)
// xCol = &col[j], xVal = &val[j], xBase = &x[0], sYacc = y[i]累加
.Lspmv_inner:
    ldr     w3, [xCol], #4       // col_idx = col[j++]
    ldr     s4, [xVal], #4       // val_j = val[j++]
    lsl     x5, x3, #2           // col_idx * 4
    ldr     s5, [xBase, x5]      // x[col_idx]
    fmadd   s0, s4, s5, s0       // y[i] += val_j * x[col_idx]
    subs    wN, wN, #1
    b.gt    .Lspmv_inner
```

## 13.4 L4 压力测试

L4 压力测试特征：大计算量、大数组 (> L1D/L2 Cache)、可能超栈。

### 检查清单

```text
□ 栈帧不超 8KB (否则可能 segfault)
   → 编译器检测: local_array_size > 8192 → 警告
   → 如果全零: GlobalOpt 降级为 .bss (不占栈空间)
   
□ 全局数组 > 64KB 放 .bss 而非 .data
   → 避免 .data 段膨胀导致链接时间过长
   → .zero 指令在一行内指定填充量

□ 矩阵 tiling 对 N > 128 自动启用
   → tile_size = sqrt(L1D / sizeof(element) / num_arrays)
   → 对 float[3]: tile = sqrt(32K / 4 / 3) ≈ 52 → 取 32

□ 循环展开不导致指令缓存 (L1I 32-48KB)
   → 展开后每循环体 ≤ 128 条指令 (512 bytes)
   → 热循环完全 fit in L1I

□ 递归深度监控
   → SysY 通常允许到 1000 层
   → 每层 ~48 bytes (LR + FP + 局部变量)
   → 1000 × 48 ≈ 48KB < 8MB 栈 → 安全
   → 但尾递归应优化为循环避免栈累积

□ 大常量数组初始化
   → .zero 用于全零填充 (而非重复 .word 0)
   → 部分初始化: .word + .zero 组合
```

### L4 预期测试类型

| 类型 | 规模 | 策略 |
|---|---|---|
| 大矩阵乘法 | N ≥ 256 | Tiling 32×32 + NEON |
| 大数组排序 | N ≥ 100000 | 无递归快速排序 + 内联 swap |
| 大数组求和 | N ≥ 1000000 | NEON reduce + unroll×8 |
| 深层递归 | depth ≥ 500 | TailRecElim 或显式循环 |
| 大全局数组 | ≥ 1MB | .bss 段 + 不设初始值 |
| 多函数调用 | ≥ 50 functions | Inline 热度阈值 + 代码膨胀控制 |
| 混合运算 | 综合 | 全 Pass Pipeline 协同 |

***

# 附录

## A. 常量除法 Magic Number 完整查表

| 除数 d       | magic M (32-bit unsigned) | shift S | 需要 add | 备注        |
| ---------- | ------------------------- | ------- | ------ | --------- |
| 3          | 0x55555556                | 0       | no     | 最常见       |
| 5          | 0x66666667                | 1       | no     | <br />    |
| 7          | 0x24924925                | 1       | yes    | 需要 add 修正 |
| 9          | 0x38E38E39                | 1       | no     | <br />    |
| 10         | 0x66666667                | 2       | no     | <br />    |
| 100        | 0x51EB851F                | 5       | no     | <br />    |
| 1000       | 0x10624DD3                | 6       | no     | <br />    |
| 1000000007 | 需要运行时计算                   | <br />  | <br /> | <br />    |

## B. AArch64 立即数编码规则

```text
ADD/SUB immediate:
  12-bit unsigned, optionally shifted left by 12
  → 可表示: 0..4095 或 0..4095<<12 (即 0..16773120，步长 4096)

MOV immediate (MOVZ/MOVN/MOVK):
  16-bit value, shifted by 0/16/32/48
  → 构造任意 64-bit 需要最多 4 条 MOVZ+MOVK

Logical immediate (AND/ORR/EOR):
  编码为 bitmask: N:imms:immr
  → 可表示某些重复 bit 模式，不是所有 12-bit 值
  → 0, -1 不可作为 logical immediate

LDR/STR unsigned offset:
  12-bit unsigned, scaled by access size
  → LDR W: [base, #0..16380] (步长 4)
  → LDR X: [base, #0..32760] (步长 8)
  → LDR S: [base, #0..16380] (步长 4)
  → LDR Q: [base, #0..65520] (步长 16)

LDR/STR signed unscaled:
  9-bit signed: -256..255

Pre/Post-index:
  9-bit signed offset: -256..255
  STP/LDP: 7-bit signed, scaled by access size
```

## C. 关键性能测试参考汇编

### C.1 数组求和 (NEON, unrolled)

```asm
// int array_sum(int a[], int n)
// x0 = a, w1 = n
    .globl  array_sum
    .type   array_sum, %function
array_sum:
    movi    v0.4s, #0
    movi    v1.4s, #0
    lsr     w2, w1, #3          // n / 8
    cbz     w2, .Lscalar_init
.Lvec8:
    ld1     {v2.4s, v3.4s}, [x0], #32
    add     v0.4s, v0.4s, v2.4s
    add     v1.4s, v1.4s, v3.4s
    subs    w2, w2, #1
    b.gt    .Lvec8
    add     v0.4s, v0.4s, v1.4s
.Lscalar_init:
    addv    s4, v0.4s
    fmov    w0, s4
    and     w2, w1, #7
    cbz     w2, .Ldone
.Lscalar:
    ldr     w3, [x0], #4
    add     w0, w0, w3
    subs    w2, w2, #1
    b.gt    .Lscalar
.Ldone:
    ret
```

### C.2 矩阵乘法 4×4 微核心 (float, NEON)

```asm
// 计算 C[4][4] += A[4][K] * B[K][4]
// x0 = C base, x1 = A base, x2 = B base, w3 = K
// C is [4][4] row-major float
matmul_4x4_kernel:
    // 加载 C (4 行各 4 个 float)
    ld1     {v16.4s}, [x0]
    add     x4, x0, #64          // stride = 4*4*4 = 64? 假设 N=4: stride=16
    // 假设 C stride = N*4 bytes, 此处简化为 4*4=16 bytes per row
    ld1     {v17.4s}, [x0, #16]
    ld1     {v18.4s}, [x0, #32]
    ld1     {v19.4s}, [x0, #48]
    mov     w4, w3
.Lk_loop:
    // 加载 A[0..3][k] (4 个标量)
    ldr     s0, [x1], #4          // A[0][k]
    ldr     s1, [x1, #12]         // A[1][k] (offset = N*4-4+4 = 简化)
    // ... 需要按实际 stride 调整
    // 加载 B[k][0..3]
    ld1     {v4.4s}, [x2], #16
    fmla    v16.4s, v4.4s, v0.s[0]
    fmla    v17.4s, v4.4s, v1.s[0]
    // ...
    subs    w4, w4, #1
    b.gt    .Lk_loop
    // 存回 C
    st1     {v16.4s}, [x0]
    st1     {v17.4s}, [x0, #16]
    st1     {v18.4s}, [x0, #32]
    st1     {v19.4s}, [x0, #48]
    ret
```

### C.3 常量除法 (x / 7)

```asm
// w0 = x / 7
div_by_7:
    mov     w1, #0x4925
    movk    w1, #0x2492, lsl #16    // w1 = 0x24924925
    smull   x2, w0, w1              // 64-bit signed multiply
    asr     x2, x2, #33            // 取高 32 位并右移 1
    add     w2, w2, w0              // fixup for negative dividend
    asr     w3, w2, #2             // shift by ceil(log2(7))-1
    add     w0, w3, w3, lsr #31    // if negative, add 1
    ret
```

## D. 边界与未定义行为处理

### D.1 整数溢出

```text
SysY int 是 32-bit signed，溢出是 undefined behavior (C 标准)。

AArch64 硬件行为:
  add/sub 指令: wrap around (同 C unsigned arithmetic)
  signed overflow 不 trap、不设置 flag
  INT_MAX + 1 → INT_MIN (硬件 wrap)

编译器策略:
  - O0/O1: 不利用 UB 做优化，保留原始语义
  - O2: 可利用溢出 UB 做优化:
    例如: x + 1 > x 可优化为 true (如果 x 不是 INT_MAX)
  - 安全起见，O2 也不做基于溢出 UB 的激进变换
```

### D.2 浮点特殊值 (NaN, Inf, -0.0)

```text
SysY float 遵循 IEEE 754 single precision。

特殊值生成:
  0.0f / 0.0f → NaN (任何信号 NaN)
  1.0f / 0.0f → +Inf
  -1.0f / 0.0f → -Inf
  0.0f * Inf → NaN
  Inf - Inf → NaN

ARM fcmp 对 NaN 行为:
  fcmp s0, s1 (任一为 NaN):
    → VC = 0 (unordered)
      条件: b.vs (VS=1) → 检测到 NaN
      条件分支: b.lt/b.eq/... 当任一为 NaN 时 → false

  这符合 SysY 语义:
    NaN == NaN → false (≠)
    NaN != NaN → true  (≠)
    NaN < 0   → false
    NaN >= 0  → false

编译器策略:
  - 常量折叠: 0.0/0.0 → 不折叠，保留到运行时
  - NaN 与任何值比较 → 保留运行时语义
```

### D.3 整数字面量溢出

```text
uint32_t 范围内的十六进制值:
  0x80000000 → unsigned 2147483648，超出 int32_t
  C 标准: unsuffixed 十六进制常量尝试 fit: int → unsigned → long → unsigned long
  SysY 只有 int 和 float，所以 0x80000000 在此语义不明确

  编译器策略:
    - 前端的 constEval: 如果超出 signed 32-bit，报错 (语义错误)
    - 或者: 允许但在 MIR 中标记为 special constant

八进制/十进制:
  077777777777 → 超出 int32，报错
  2147483648 → 超出 INT_MAX，报错
```

### D.4 大栈帧与栈溢出风险

```text
SysY 局部大数组可能撑爆栈:
  int huge[1000000];  // 4MB!

编译器策略:
  1. 检测: 总局部数组大小 > 64KB → emit 警告
  2. 全零全局数组: GlobalOpt 降级为 .bss (不占栈)
  3. 竞赛评测环境: 通常 ≥ 8MB 栈空间
  4. 安全阈值: 局部数组 ≤ 8KB 默认放栈，> 8KB 发出警告

栈帧上限:
  单函数栈帧 ≤ 1MB (保守)
  Prologue 在栈帧超过 4095 (12-bit offset) 时需分步分配
```

### D.5 赋值语句与表达式语句的二义性补充

```text
边界情况:
  x = y = 5;      → 不支持链式赋值 (SysY 不支持)
  f() = 5;        → 错误: 函数调用不是 LVal
  ++x; --x;       → 不支持自增自减 (SysY 无此运算符)
  a ? b : c;      → 不支持三元运算符 (SysY 无)

必须在 Parser 中显式拒绝这些语法并给出清晰错误信息。
```

