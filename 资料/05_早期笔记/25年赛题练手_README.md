# 2025年全国大学生计算机系统能力大赛·编译系统设计赛（华为毕昇杯）

## 练手指南总览

> 本目录整理了2025年赛题的完整信息，用于赛前热身练手。
> 所有信息来源于官方PDF（见 `../比赛相关信息/` 目录）及公开资料。

---

## 目录

- [赛题核心要求](#赛题核心要求)
- [2025年 vs 往届的关键变化](#2025年-vs-往届的关键变化)
- [SysY2022语言规格速览](#sysy2022语言规格速览)
- [评分机制详解](#评分机制详解)
- [测试与评测方法](#测试与评测方法)
- [官方测试用例获取](#官方测试用例获取)
- [练手步骤路线图](#练手步骤路线图)
- [评测环境规格](#评测环境规格)

---

## 赛题核心要求

**赛事全称**：2025年全国大学生计算机系统能力大赛 · 编译系统设计赛（华为毕昇杯）

**核心任务**：实现一个编译器，将 **SysY2022** 语言源程序编译为：
- **ARM 赛道**：ARMv8-A 64位汇编（在 Cortex-A53 上运行）
- **RISC-V 赛道**：RV64GC 汇编（在 BOOM v3 软核上运行）

**开发语言限制**：C、C++、Java 或 Rust

**重要限制**：
- ❌ 不得直接使用 GCC、LLVM 等现有编译器/框架的源代码
- ✅ 允许使用 Lex、YACC、Bison、ANTLR 等词法/语法工具生成部分代码
- ✅ 允许使用AI工具（但必须在文档/注释中声明使用情况）

---

## 2025年 vs 往届的关键变化

### 2025年最重要的变化：**SysY2022 新增 float 类型！**

| 特性 | 2024年（SysY2022基础） | 2025年（SysY2022完整版） |
|------|----------------------|------------------------|
| 数据类型 | int、int数组、void | **+float、float数组** |
| 浮点运算 | ❌ 不支持 | **✅ 全套浮点运算** |
| 类型转换 | ❌ 无 | **✅ int↔float隐式/显式转换** |
| FPU使用 | ❌ 不涉及 | **✅ 需要使用浮点寄存器** |
| RISC-V指令 | 仅整数指令 | **+F/D扩展浮点指令** |
| ARM指令 | 仅整数指令 | **+NEON/VFP浮点指令** |

### 2025年编译器命令格式
```bash
# 功能测试（无优化）
compiler testcase.sysy -S -o testcase.s

# 性能测试（开启优化）
compiler testcase.sysy -S -o testcase.s -O1
```

---

## SysY2022语言规格速览

### 基础数据类型
```
int     - 32位有符号整数
float   - 32位IEEE754单精度浮点（2025年新增！）
void    - 函数返回类型
数组    - int/float 的多维数组
```

### 运算符（与C语言优先级相同）
```
算术：  + - * / %
关系：  < <= > >= == !=
逻辑：  && || !（短路求值！）
位运算：& | ^ ~ << >>（int 专用）
```

### 控制流
```
if-else（注意 dangling else）
while（注意 break/continue）
return
```

### 特殊规则（容易踩坑！）
```
1. const 常量：必须编译期求值
2. 短路运算：&&/|| 左侧决定时右侧不执行
3. -2147483648：负号和字面量分开处理
4. 全局数组全零：放 bss 段
5. 数组参数第一维可省略（如 int a[][3]）
6. float字面量：可以是 1.5、1.5e-3 等形式
7. int↔float转换：函数调用参数类型不匹配时自动转换
```

### 运行时库函数
```c
// 整数 I/O
int getint();          void putint(int a);
int getch();           void putch(int a);
int getarray(int a[]); void putarray(int n, int a[]);

// 浮点 I/O（2025新增）
float getfloat();               void putfloat(float a);
int getfarray(float a[]);       void putfarray(int n, float a[]);

// 计时（用于性能测试）
void starttime(); void stoptime();
```

---

## 评分机制详解

### 初赛评分（总分100分）

| 分项 | 权重 | 说明 |
|------|------|------|
| 功能测试 | **50%** | 通过功能测试用例的比例，每通过1%得1分 |
| 性能测试 | **50%** | 以最快参赛队为100分，按时间比例计算 |

**性能得分公式**：
```
性能得分 = 100 / (自己的运行时间 / 该测例最短运行时间)
```

### 决赛评分（总分100分）

| 分项 | 权重 | 说明 |
|------|------|------|
| 功能测试 | **20%** | 同初赛 |
| 性能测试 | **70%** | 以GCC 11.2.0 -O2为基准，几何平均 |
| 团队协作/文档/答辩 | **10%** | 现场展示 |

**决赛性能得分公式**：
```
单用例得分 = 100 × (GCC -O2运行时间 / 参赛队运行时间)
总性能得分 = 所有用例得分的几何平均值
```

### 等级认定标准

| 等级 | 标准 |
|------|------|
| 一级（≈GCC-O2） | 必过功能用例全部通过 + 性能分 ≥ 90 |
| 二级 | 必过功能用例全部通过 + 40 ≤ 性能分 < 90 |
| 三级 | 功能分 ≥ 60 |
| 入门级 | 通过 ≥ 5 个功能用例 |

**国一目标路线**：功能通过率 ≥ 95% + 性能分远超90 + 出色的答辩表现

---

## 测试与评测方法

### 评测硬件规格

#### RISC-V 赛道评测机
- **CPU**：BOOM v3（Berkeley Out-of-Order Machine v3）
- **指令集**：RISC-V RV64GC（含浮点F/D扩展）
- **主频**：50MHz
- **架构**：乱序执行、双发射、超标量
- **内存**：2GB
- **汇编/链接**：`gcc -march=rv64gc`（GCC 13.3.0）

#### ARM 赛道评测机
- **CPU**：赛灵思 XCZU15EG Cortex-A53 MPCore，4核（2核用于评测）
- **L1缓存**：32KB数据 + 32KB指令
- **L2缓存**：1MB（共享）
- **内存**：4GB DDR4
- **OS**：Ubuntu 22.04（64位）
- **汇编/链接**：`gcc -march=armv8-a`（GCC 11.2.0）

### 编译器命令规范
```bash
# 编译器必须命名为 compiler
# 功能测试命令：
compiler testcase.sysy -S -o testcase.s

# 性能测试命令：
compiler testcase.sysy -S -o testcase.s -O1
```

### 完整评测流程
```
1. 汇编：gcc -march=rv64gc testcase.s -o testcase（或ARM等价命令）
2. 运行：./testcase < testcase.in > actual_out.txt
3. 比对：diff actual_out.txt testcase.out
   - 对于浮点输出，按IEEE754规则比较
```

---

## 官方测试用例获取

### 方式1：通过希冀平台（需要报名）
1. 访问 https://compiler.educg.net
2. 用大赛账号登录
3. 在竞赛页面下载：
   - SysY2022 语言规范文档
   - 功能测试用例（functional_test）
   - 性能基准测试（performance_test）
   - 运行时库（sysy_runtime.c / sysy_runtime.h）

### 方式2：官方GitLab（需要账号）
```bash
git clone https://gitlab.eduxiji.net/csc1/nscscc/compiler2025.git
```
包含目录结构（需登录查看）：
- `functional_test/` - 功能测试用例
- `performance_test/` - 性能测试用例
- `docs/` - 语言规范文档

### 方式3：参考往届开源项目获取样例
```bash
# OUCC2025 - 2025年参赛项目（包含自建测试用例）
git clone https://github.com/yangpluseven/OUCC2025.git

# NUDT 2024 国二项目（包含完整测试集）
git clone https://github.com/houhuawei23/nudt-sysyc-csc2024.git
```

### 方式4：使用本目录的示例测试用例（见 sample_tests/ 目录）
本目录提供了基于SysY2022规范手写的练手测试用例，覆盖所有关键特性。

---

## 练手步骤路线图

### 阶段零：热身（现在 → 赛题发布，约3-4周）

```
Week 1: 读懂SysY2022规范
  ✓ 重点：const规则、短路运算、数组传参、float特性
  ✓ 目标：能手写10个不同类型的SysY2022程序

Week 2: 搭建开发环境
  ✓ 安装 RISC-V 工具链 + QEMU
  ✓ 能够运行官方运行时库
  ✓ 写测试脚本框架

Week 3: 基于现有代码（toyc-compiler）理解架构
  ✓ 阅读现有编译器代码
  ✓ 跑通已有的测试用例
  ✓ 确认哪些模块需要新增/修改以支持float

Week 4: 开始实现float支持
  ✓ 词法：识别float字面量
  ✓ 语法：解析float变量声明
  ✓ 语义：类型检查与隐式转换
```

### 阶段一：float核心实现

```
Sprint 1: 前端 float 支持
  - 词法：识别 FLOAT_LIT（1.5, 1.5e-3, 0.5f 等）
  - 语法：float 变量声明、float 数组、float 参数
  - 语义：类型系统扩展（int/float 兼容规则）

Sprint 2: IR float 支持
  - IR中新增 float 类型（f32）
  - IRBuilder: 生成 fadd/fsub/fmul/fdiv 等浮点指令
  - 类型转换：sitofp（int→float）、fptosi（float→int）

Sprint 3: 后端 float 支持
  RISC-V:
    - 浮点寄存器（f0-f31）：fa0-fa7为参数/返回值
    - 浮点指令：fadd.s, fsub.s, fmul.s, fdiv.s
    - 内存：flw（加载）、fsw（存储）
    - 比较：feq.s, flt.s, fle.s
    - 转换：fcvt.w.s（float→int）、fcvt.s.w（int→float）
  
  ARM:
    - NEON/VFP寄存器（s0-s31，d0-d15）
    - 浮点指令：vadd.f32, vmul.f32 等
    - 调用约定：s0-s7 参数寄存器

Sprint 4: 运行时库集成
  - 实现 getfloat/putfloat/getfarray/putfarray
  - 与整数I/O函数兼容
```

### 关键学习资源

| 资源 | 链接 | 优先级 |
|------|------|--------|
| 北大PKU在线文档 | https://pku-minic.github.io/online-doc/ | **P0 必读** |
| 北航mini-SysY教程 | https://buaa-se-compiling.github.io/miniSysY-tutorial/ | P0 |
| RISC-V规范（特别是F扩展） | https://riscv.org/technical/specifications/ | P0（2025年必须） |
| OUCC2025参赛项目 | https://github.com/yangpluseven/OUCC2025 | P1 |
| Compiler Explorer | https://godbolt.org | 日常工具 |

---

## 评测环境规格

### 编译环境（评测服务器）
```
OS：Ubuntu 24.04（64位）
CPU：AMD64架构
内存：8GB

编译工具链（固定版本）：
  C/C++：clang 18，选项：clang++ --std=c++17 -O2 -lm
  Java：OpenJDK 24，主类名：Compiler.java
  Rust：rustc 1.85.0，选项：rustc -O2
```

### 本地开发推荐配置
```bash
# RISC-V 工具链
riscv64-unknown-linux-gnu-gcc（或 riscv64-linux-gnu-gcc）
qemu-riscv64（本地模拟，需要版本 ≥ 8.0）

# ARM 工具链（如选ARM赛道）
aarch64-linux-gnu-gcc
qemu-aarch64

# 构建工具
LLVM/Clang 17+
CMake 3.28+
Ninja

# 验证IR工具（调试神器）
lli（LLVM解释器，可直接运行 .ll 文件验证IR正确性）
```

### 本地测试脚本
参见 `../比赛相关信息/2026编译系统设计赛_完整保姆级指导手册.md` 中的 `14.3 本地测试脚本` 部分，已有完整Python测试脚本可用。

---

## 注意事项

### 关于合规
1. **使用AI工具必须声明**：在代码注释、文档中说明使用了哪些AI工具、生成了哪些内容
2. **第三方代码必须声明**：在源码头部明确注明引用来源
3. **不能针对特定测例优化**：不能识别测例名称后特殊处理
4. **代码重复率不能超过50%**：抄袭将取消参赛资格

### 技术平台
- 比赛官网：https://compiler.educg.net
- 希冀平台：https://course.educg.net
- 技术QQ群：700621252
- 官方邮箱：cscc-compiler@hz.cmpbook.com

---

*本文档整理自2025年官方赛题PDF（见 `../比赛相关信息/`），最后更新：2026年4月。*
