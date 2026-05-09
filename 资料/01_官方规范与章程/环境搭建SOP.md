# 开发环境搭建 SOP

> 以 RISC-V 赛道为主，参考评测机规格（Ubuntu 24.04 + Clang-18 + GCC 13.3）

---

## 目录
- [WSL2 Ubuntu 环境（Windows用户）](#wsl2-ubuntu-环境windows用户)
- [工具链安装](#工具链安装)
- [验证安装](#验证安装)
- [项目构建配置](#项目构建配置)
- [VS Code / Cursor 配置](#vs-code--cursor-配置)

---

## WSL2 Ubuntu 环境（Windows用户）

### 安装 WSL2
```powershell
# 以管理员身份运行 PowerShell
wsl --install -d Ubuntu-24.04

# 重启后完成 Ubuntu 初始化
# 设置用户名和密码

# 验证
wsl --list --verbose
```

### 与 Windows 文件系统互通
```bash
# 在 WSL2 中访问 Windows 文件
ls /mnt/c/Users/34353/Desktop/编译设计实现赛/

# 项目目录建议放在 WSL2 内部（速度更快）
# 而不是 /mnt/c/... 下
mkdir -p ~/projects/sysy-compiler
cd ~/projects/sysy-compiler
```

---

## 工具链安装

### 一键安装脚本（Ubuntu 24.04）
```bash
#!/bin/bash
# install_toolchain.sh
# 在 Ubuntu 24.04 中运行

set -e

echo "=== 更新包列表 ==="
sudo apt-get update -q

echo "=== 安装基础工具 ==="
sudo apt-get install -y \
    build-essential \
    cmake \
    ninja-build \
    git \
    python3 \
    python3-pip \
    wget \
    curl

echo "=== 安装 LLVM/Clang 17 ==="
wget https://apt.llvm.org/llvm.sh
chmod +x llvm.sh
sudo ./llvm.sh 17
sudo apt-get install -y clang-17 llvm-17 lld-17

# 创建不带版本号的软链接
sudo ln -sf /usr/bin/clang-17 /usr/local/bin/clang
sudo ln -sf /usr/bin/clang++-17 /usr/local/bin/clang++
sudo ln -sf /usr/bin/lli-17 /usr/local/bin/lli

echo "=== 安装 RISC-V 工具链 ==="
sudo apt-get install -y \
    gcc-riscv64-linux-gnu \
    g++-riscv64-linux-gnu \
    binutils-riscv64-linux-gnu

echo "=== 安装 QEMU（RISC-V 模拟器）==="
sudo apt-get install -y \
    qemu-user \
    qemu-user-static

echo "=== 安装 ARM 工具链（可选，选择ARM赛道才需要）==="
# sudo apt-get install -y gcc-aarch64-linux-gnu qemu-user-binfmt

echo "=== 安装 Python 测试工具 ==="
pip3 install pytest gcovr

echo "=== 验证安装 ==="
echo "RISC-V GCC: $(riscv64-linux-gnu-gcc --version | head -1)"
echo "Clang: $(clang --version | head -1)"
echo "QEMU RISCV: $(qemu-riscv64 --version | head -1)"
echo "CMake: $(cmake --version | head -1)"

echo "=== 安装完成！==="
```

### 手动安装步骤

#### 1. 基础工具
```bash
sudo apt-get update
sudo apt-get install -y build-essential cmake ninja-build git python3 python3-pip
```

#### 2. LLVM/Clang 17（评测机使用 Clang 18，本地用 17 兼容）
```bash
# 方法1：使用官方脚本
wget https://apt.llvm.org/llvm.sh && chmod +x llvm.sh && sudo ./llvm.sh 17

# 方法2：Ubuntu 24.04 直接安装
sudo apt-get install -y clang-17 llvm-17
```

#### 3. RISC-V 交叉编译工具链
```bash
sudo apt-get install -y gcc-riscv64-linux-gnu binutils-riscv64-linux-gnu

# 验证
riscv64-linux-gnu-gcc --version
# 输出类似: riscv64-linux-gnu-gcc (Ubuntu 13.x.x-...) 13.x.x
```

#### 4. QEMU 用户模式仿真
```bash
sudo apt-get install -y qemu-user qemu-user-static

# 验证
qemu-riscv64 --version
# 输出类似: qemu-riscv64 version 8.x.x
```

#### 5. 验证整个链路
```bash
# 写一个简单的 C 程序
cat > /tmp/hello.c << 'EOF'
#include <stdio.h>
int main() { printf("Hello RISC-V!\n"); return 0; }
EOF

# 交叉编译为 RISC-V
riscv64-linux-gnu-gcc -march=rv64gc /tmp/hello.c -o /tmp/hello -static

# 用 QEMU 运行
qemu-riscv64 /tmp/hello
# 应该输出: Hello RISC-V!
```

---

## 验证安装

### 完整验证脚本
```bash
#!/bin/bash
# verify_env.sh

check() {
    if $1 &>/dev/null; then
        echo "✅ $2"
    else
        echo "❌ $2 - 未安装或版本不对"
    fi
}

check "clang --version" "Clang"
check "clang++ --version" "Clang++"
check "riscv64-linux-gnu-gcc --version" "RISC-V GCC"
check "riscv64-linux-gnu-as --version" "RISC-V Assembler"
check "qemu-riscv64 --version" "QEMU RISC-V"
check "cmake --version" "CMake"
check "ninja --version" "Ninja"
check "python3 --version" "Python3"
check "lli --version" "LLVM Interpreter (lli)"

echo ""
echo "=== 版本信息 ==="
clang --version | head -1
riscv64-linux-gnu-gcc --version | head -1
qemu-riscv64 --version | head -1
cmake --version | head -1
```

---

## 项目构建配置

### CMakeLists.txt（标准模板）
```cmake
cmake_minimum_required(VERSION 3.20)
project(SysYCompiler CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 默认 Release 模式
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

# 编译器设置（与评测机对齐）
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    add_compile_options(-Wall -Wextra -O2)
endif()

# 源文件
file(GLOB_RECURSE SOURCES "src/*.cpp" "src/*.h")

# 可执行文件（名称必须是 compiler）
add_executable(compiler ${SOURCES})

# 如果使用 LLVM 库
# find_package(LLVM 17 REQUIRED CONFIG)
# target_link_libraries(compiler LLVM)
```

### 构建命令
```bash
# 配置（使用 Clang 和 Ninja）
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CXX_COMPILER=clang++

# 编译
cmake --build build --parallel $(nproc)

# 快速重新编译
cd build && ninja

# 清理重建
rm -rf build && cmake -S . -B build -G Ninja ...
```

---

## 运行时库编译

### 使用官方运行时库
```bash
# 从官方渠道获取 sysy_runtime.c 后
mkdir -p lib

# 编译 RISC-V 版本
riscv64-linux-gnu-gcc -march=rv64gc \
    -c sysy_runtime.c \
    -o lib/sysy_runtime_rv64.o

ar rcs lib/sysy_runtime_rv64.a lib/sysy_runtime_rv64.o
```

### 临时使用自己实现的运行时库
```bash
# 使用 sample_tests 目录中的简易实现
# 或者参考 SysY2022语言规范要点.md 中的实现
cp path/to/sysy_runtime.c .
riscv64-linux-gnu-gcc -march=rv64gc -c sysy_runtime.c -o lib/sysy_runtime.o
ar rcs lib/sysy_runtime.a lib/sysy_runtime.o
```

---

## 完整测试环境验证

```bash
# 1. 确认编译器能构建
cd ~/projects/sysy-compiler
cmake -S . -B build -G Ninja -DCMAKE_CXX_COMPILER=clang++
cmake --build build --parallel

# 2. 编译一个 SysY 测试用例
./build/compiler sample_tests/01_float_basic.sy -S -o /tmp/test.s

# 3. 汇编和链接
riscv64-linux-gnu-gcc -march=rv64gc /tmp/test.s lib/sysy_runtime.a \
    -o /tmp/test -static

# 4. 运行
qemu-riscv64 /tmp/test
# 期望输出: 3.140000

# 5. 运行完整测试套件
python3 run_tests.py sample_tests/ --compiler ./build/compiler
```

---

## VS Code / Cursor 配置

### .vscode/c_cpp_properties.json
```json
{
    "configurations": [
        {
            "name": "Linux",
            "includePath": [
                "${workspaceFolder}/src/**",
                "/usr/lib/llvm-17/include"
            ],
            "defines": [],
            "compilerPath": "/usr/bin/clang++-17",
            "cStandard": "c17",
            "cppStandard": "c++17",
            "intelliSenseMode": "linux-clang-x64"
        }
    ],
    "version": 4
}
```

### .vscode/tasks.json
```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Build Compiler",
            "type": "shell",
            "command": "cmake --build build --parallel",
            "group": {
                "kind": "build",
                "isDefault": true
            },
            "presentation": {
                "echo": true,
                "reveal": "always"
            }
        },
        {
            "label": "Run Tests",
            "type": "shell",
            "command": "python3 run_tests.py sample_tests/ --compiler ./build/compiler",
            "group": "test",
            "dependsOn": "Build Compiler"
        }
    ]
}
```

---

## 快速开始检查清单

```
□ WSL2 Ubuntu 24.04 安装并运行
□ Clang 17+ 安装：clang++ --version
□ RISC-V GCC 安装：riscv64-linux-gnu-gcc --version
□ QEMU 安装：qemu-riscv64 --version
□ CMake + Ninja 安装：cmake --version && ninja --version
□ 运行 verify_env.sh，所有检查通过
□ 从 hello.c 到 qemu-riscv64 整个链路走通
□ sysy_runtime.a 编译完成，放在 lib/ 目录
□ sample_tests/ 中的 00_hello_world 测试通过
```

---

*完成以上步骤后，参考 `测试方法与评测流程.md` 开始正式测试。*
