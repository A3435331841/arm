# 给 AI 编码代理的详细执行 Prompt

你是一个资深编译器工程师。请在当前工作区的 `compiler2026-arm/` 内完成 Phase 1：实现一个 SysY2022 -> AArch64 ARMv8-A 汇编的朴素直出编译器。不要修改 `compiler2026-riscv/`，它是 RISC-V 参考基线。

## 一、背景

当前工作区已有 RISC-V 基线工程：

```text
compiler2026-riscv/
```

它的实际架构是：

```text
SysY source -> Lexer -> Parser -> AST -> RISC-V CodeGen -> .s
```

请复用其前端思想和文件结构，但新工程必须输出 AArch64 汇编。

ARM 赛道题面要求：

```bash
compiler -S -o testcase.s testcase.sy
compiler -S -o testcase.s testcase.sy -O1
```

目标汇编：

- 64-bit AArch64
- ARMv8-A
- Linux ABI

公开测试位置：

```text
reference/方案探讨/2026初赛ARM赛道功能用例
reference/方案探讨/2026初赛ARM赛道性能用例
```

功能用例 140 个，性能用例 60 个。Phase 1 只要求功能用例全过。

## 二、总体目标

在 `compiler2026-arm/` 内建立可构建项目，生成 `compiler` 可执行文件。

Phase 1 验收：

- `compiler -S -o out.s in.sy` 正常输出 AArch64 汇编
- `compiler -S -o out.s in.sy -O1` 正常接受参数
- 生成的 `.s` 可被 `aarch64-linux-gnu-gcc` 链接
- 链接后的程序可在 `qemu-aarch64` 或 ARMv8-A Linux 硬件运行
- 140 个公开 ARM 功能用例无 `-O1` 全部通过
- 140 个公开 ARM 功能用例带 `-O1` 全部通过

## 三、强约束

1. 禁止按测试名、函数名、输入输出答案做特判。
2. 不要读取 `.out` 文件生成答案。
3. 不要修改 `compiler2026-riscv/`。
4. 不要把 `archive/`、`reference/`、旧 `build/` 放进提交工程。
5. 项目最终只能有一个 `main` 函数。
6. AArch64 的 `sp` 必须在函数调用边界保持 16 字节对齐。
7. 优先正确性，不要在 Phase 1 做复杂优化。

## 四、建议文件结构

在 `compiler2026-arm/` 内建立：

```text
src/
  main.cpp
  frontend/
    ast.h
    lexer.h
    lexer.cpp
    parser.h
    parser.cpp
  backend/
    aarch64_codegen.h
    aarch64_codegen.cpp
lib/
  sysy_runtime.c
tests/
  run_functional.py
CMakeLists.txt
README.md
```

可以从 `compiler2026-riscv/` 复制：

- `src/main.cpp`，然后改成调用 ARM 后端
- `src/frontend/*`
- `lib/sysy_runtime.c`
- `tests/run_functional.py`，然后把工具链改成 ARM

不要复制 RISC-V `src/backend/codegen.cpp` 后只改寄存器名。应新写 `aarch64_codegen.*`。

## 五、AArch64 后端实现规则

### 5.1 基本返回约定

表达式生成函数返回 `BaseType`：

- int 结果放 `w0`
- 指针/地址放 `x0`
- float 结果放 `s0`
- void 不产生值

### 5.2 栈帧

每个函数预扫描局部变量和参数，计算 `frameSize`，向 16 字节对齐。

建议 prologue：

```asm
sub sp, sp, #FRAME_SIZE
stp x29, x30, [sp, #FRAME_SIZE - 16]
add x29, sp, #FRAME_SIZE
```

建议 epilogue：

```asm
ldp x29, x30, [sp, #FRAME_SIZE - 16]
add sp, sp, #FRAME_SIZE
ret
```

如果 `FRAME_SIZE` 超过 AArch64 立即数范围，要使用临时寄存器中转。

### 5.3 局部变量

沿用 RISC-V 后端的朴素策略：

- 每个局部变量有 `fpOffset`
- 标量 int/float 占 4 字节
- 数组占 `totalElems * 4`
- 数组参数是 8 字节指针
- const 标量可编译期内联

局部变量访问：

```asm
ldr w0, [x29, #-offset]
str w0, [x29, #-offset]
ldr s0, [x29, #-offset]
str s0, [x29, #-offset]
```

偏移超范围时先用临时寄存器算地址。

### 5.4 全局变量

未初始化或 `{}`：

```asm
.bss
.global name
.align 2
name:
  .zero N
```

已初始化：

```asm
.data
.global name
.align 2
name:
  .word value
```

地址加载：

```asm
adrp x9, name
add  x9, x9, :lo12:name
```

### 5.5 整数运算

左操作数可保存到临时栈槽或 `w1`，右操作数在 `w0`。

映射：

```asm
add w0, w1, w0
sub w0, w1, w0
mul w0, w1, w0
sdiv w0, w1, w0
```

取模：

```asm
sdiv w2, w1, w0
msub w0, w2, w0, w1
```

比较：

```asm
cmp w1, w0
cset w0, eq/ne/lt/le/gt/ge
```

### 5.6 float 运算

左操作数放 `s1`，右操作数放 `s0`：

```asm
fadd s0, s1, s0
fsub s0, s1, s0
fmul s0, s1, s0
fdiv s0, s1, s0
```

类型转换：

```asm
scvtf  s0, w0
fcvtzs w0, s0
```

float 比较使用 `fcmp` + `cset`。实现 `< <= > >= == !=` 时要专门写小用例验证。

### 5.7 条件与短路

int 条件归一化：

```asm
cmp w0, #0
cset w0, ne
```

float 条件归一化：

```asm
fcmp s0, #0.0
cset w0, ne
```

短路逻辑必须用分支实现：

- `&&`：左假直接 false
- `||`：左真直接 true

### 5.8 数组地址

地址计算：

```text
base + sum(index[d] * stride[d] * 4)
```

局部数组 base 是 `x29 + fpOffset`。

全局数组 base 用 `adrp/add`。

数组参数 base 从参数指针槽 load：

```asm
ldr x0, [x29, #offset]
```

部分下标访问返回子数组地址，不 load 元素。

### 5.9 函数调用

参数规则：

- int 标量：`w0-w7`
- 指针/数组：`x0-x7`
- float 标量：`s0-s7`
- 超过 8 个对应类别的参数放栈

为简化 Phase 1，可先把所有实参逆序求值到临时参数区，再按 ABI 装载到寄存器和栈上传参区。

调用：

```asm
bl function_name
```

调用前必须保证 `sp` 16 字节对齐。

### 5.10 runtime

内置函数：

```text
getint getch getarray putint putch putarray
getfloat getfarray putfloat putfarray
starttime stoptime
```

`starttime()` 和 `stoptime()` 要翻译成带行号参数：

```asm
mov w0, #line
bl _sysy_starttime
```

## 六、实现顺序

严格按以下顺序：

1. 复制前端、main、runtime、测试脚本。
2. 改 CMake，生成 `compiler`，runtime 用 `aarch64-linux-gnu-gcc` 编译。
3. 写最小 AArch64 后端，只支持 `int main(){return 0;}`。
4. 跑单个 `00_main.sy`。
5. 加 int 表达式、变量、赋值。
6. 加 if/while/break/continue。
7. 加全局变量、局部数组、全局数组、初始化列表。
8. 加函数调用、递归、超额参数。
9. 加 float 字面量、运算、比较、参数、返回。
10. 跑 140 功能测试，无 `-O1`。
11. 跑 140 功能测试，带 `-O1`。
12. 更新 `docs/phase1_status.md`。

## 七、测试脚本要求

把 `tests/run_functional.py` 改成默认：

```text
--gcc aarch64-linux-gnu-gcc
--qemu qemu-aarch64
```

链接命令：

```bash
aarch64-linux-gnu-gcc testcase.s build/libsysy_runtime.a -o testcase.elf -static
```

如果本地没有工具链，先记录清楚，不能伪造测试结果。

## 八、最终输出

完成后报告：

- 修改了哪些文件
- 当前架构
- 已通过哪些测试
- 未通过哪些测试及原因
- 本地工具链状态
- 下一步性能优化建议

