# 📚 MLIR 中文学习路径规划（最小可实现版本）

> 目标：从零开始，用中文资源系统性掌握 MLIR 框架，最终能够独立开发 Dialect / Pass / Lowering，并对接真实编译器后端。

---

## 总览

| 阶段 | 主题 | 核心产出 | 建议周期 |
|------|------|----------|----------|
| 一 | 环境搭建 | 编译 MLIR、跑通第一个示例 | 1–2 天 |
| 二 | 理论基础 | 理解 MLIR 架构、Dialect、Operation、Pass | 3–5 天 |
| 三 | 动手实战 | 完成 OpenMLIR 教程 ex1–ex7 | 5–7 天 |
| 四 | 对照官方 | 通读 Toy 教程，理解 Lowering 全流程 | 5–7 天 |
| 五 | 进阶技能 | Pass 管理、DRR 重写、代码生成 | 5–7 天 |
| 六 | 实战案例 | 阅读/运行 TPU-MLIR / Buddy-MLIR / IREE | 7+ 天 |

---

## 阶段一：环境搭建

> **目标**：在本机编译一个可用的 MLIR 工具链，跑通 `mlir-opt`、`mlir-translate` 等基础命令。

### 1.1 安装 LLVM/MLIR 源码

```bash
git clone https://github.com/llvm/llvm-project.git
cd llvm-project
git checkout llvmorg-19.1.0  # 建议使用稳定版本
```

### 1.2 编译 MLIR（最小配置）

```bash
mkdir build && cd build
cmake -G Ninja ../llvm \
  -DLLVM_ENABLE_PROJECTS=mlir \
  -DLLVM_BUILD_EXAMPLES=ON \
  -DLLVM_TARGETS_TO_BUILD="Native" \
  -DCMAKE_BUILD_TYPE=Release \
  -DLLVM_ENABLE_ASSERTIONS=ON
ninja -j$(nproc)
```

> **Windows 用户**：用 `-G "Visual Studio 17 2022"` 代替 Ninja，后续用 MSBuild。

### 1.3 验证安装

```bash
./bin/mlir-opt --version
./bin/mlir-translate --version
```

> **产出物**：一个可用的 MLIR 二进制工具链。

---

## 阶段二：理论基础

> **目标**：建立 MLIR 核心概念的心智模型，理解 IR 层级、Dialect、Operation、Pass 的含义与关系。

### 2.1 读书（核心通路）

**《MLIR编译器原理与实践》— 吴建明、吴一昊，清华大学出版社，2025**

| 章节 | 内容 | 重点 | 阅读建议 |
|------|------|------|----------|
| 第1章 | MLIR 概述 | 编译基础设施演化、MLIR 定位 | 快速通读 |
| 第2章 | MLIR 核心概念 | Dialect、Operation、Region、Block | **精读 + 做笔记** |
| 第3章 | Dialect 设计与开发 | TableGen、ODS、自定义 Dialect | **精读 + 跟写代码** |
| 第4章 | Pass 与转换 | Pass 体系、Lowering 流程 | **精读 + 跟写代码** |

### 2.2 补充阅读

- [strint 动手学MLIR](http://strint.github.io/220220-mlir/220220-mlir.html) — 安装 → Toy → ODS → Pass → DRR → Lowering，全程中文
- [MLIR 官方 LangRef](https://mlir.llvm.org/docs/LangRef/) — 遇到概念模糊时查

> **产出物**：一份 1–2 页的核心概念笔记（Dialect / Operation / Pass / Lowering 定义与关系图）。

---

## 阶段三：动手实战（核心）

> **目标**：完成 [OpenMLIR/mlir-tutorial](https://github.com/OpenMLIR/mlir-tutorial) 全部练习，建立动手肌肉记忆。

### 3.1 克隆教程仓库

```bash
git clone https://github.com/OpenMLIR/mlir-tutorial.git
cd mlir-tutorial
```

### 3.2 顺序完成各练习

| 练习 | 内容 | 关键技能 | 完成标准 |
|------|------|----------|----------|
| ex1-io | 编译环境搭建，首个 MLIR 程序 | 构建系统、头文件路径 | 成功编译运行 |
| ex2-hello | Operation 创建与基本 IR 操作 | Builder、Context、Op 创建 | 能打印 MLIR IR |
| ex3-dialect | 自定义 Dialect 定义（TableGen） | `.td` 文件编写、ODS 框架 | Dialect 注册成功 |
| ex4-beautiful-dialect | Dialect 完善（属性、类型） | Type/Attr 定义、Verifier | 带类型检查的 Dialect |
| ex5-pass | Pass 编写 | Pass 基类、遍历 IR | 自定义 Pass 运行成功 |
| ex6-pattern | 模式重写（Pattern Rewrite） | RewritePattern、PatternBenefit | 模式匹配 + 替换正确 |
| ex7-convert | Dialect 间转换（Lowering） | ConversionPattern、TypeConverter | 高层→低层转换正确 |

> **配套中文解读**：[博客详解](https://blog.gitcode.com/e3a8077d557e5f99235db068e5b3bf12.html) — 每一步都有中文说明。

> **产出物**：7 个完整编译通过的练习项目，每个都能独立运行验证。

---

## 阶段四：对照官方 Toy 教程

> **目标**：通过官方 Toy 教程理解一个完整编译器的 Lowering 全流程。

### 4.1 资源

- [官方 Toy Tutorial](https://mlir.llvm.org/docs/Tutorials/Toy/)
- 中文解读：知乎专栏逐章翻译 / strint博客对照

### 4.2 学习路径

| 步骤 | 章节 | 要点 |
|------|------|------|
| 1 | Ch1: Toy 语言 AST | 自定义语言前端 |
| 2 | Ch2: 生成 MLIR | AST → MLIR，自定义 Toy Dialect |
| 3 | Ch3: 高级优化 | 使用内建 Pass 优化 |
| 4 | Ch4: 形状推断 | 自定义 Pass，形状推断逻辑 |
| 5 | Ch5: 部分 Lowering | Toy → Affine Dialect |
| 6 | Ch6: 完全 Lowering | Toy → Affine → LLVM Dialect |
| 7 | Ch7: JIT 编译 | 编译到可执行代码 |

### 4.3 做法

每章做两遍：
1. **第一遍**：读代码 + 运行，理解每个步骤做了什么
2. **第二遍**：自己手敲一遍关键代码（不复制粘贴），加深记忆

> **产出物**：完整跑通的 Toy 编译器，从 Toy 源码编译到可执行文件。

---

## 阶段五：进阶技能

> **目标**：深入掌握 Pass 管理、DRR 声明式重写、代码生成管线。

### 5.1 Pass 体系深入

- Pass 类型：OperationPass / ModulePass / FunctionPass
- Pass 依赖与 Pipeline
- Pass 选项（Options）配置
- 动态 Pass 注册

**参考**：[官方 Pass 文档](https://mlir.llvm.org/docs/PassManagement/) + 《MLIR编译器原理与实践》第4章

### 5.2 DRR（声明式重写规则）

- TableGen 中的 `dag` 模式定义
- Pattern 与 Benefit
- 复杂匹配条件（NativeCodeCall）

**参考**：[官方 DRR 文档](https://mlir.llvm.org/docs/DeclarativeRewrites/)

### 5.3 代码生成

- Dialect Lowering 管线设计
- TypeConverter 使用
- LLVM Dialect 转换与 JIT

**参考**：《MLIR编译器原理与实践》第5–6章

> **产出物**：自建一个简单的 Lowering 管线（自创 Dialect → Builtin → LLVM）。

---

## 阶段六：实战案例

> **目标**：阅读真实 MLIR 编译器项目的源码，理解工业级实现。

### 6.1 推荐项目

| 项目 | 地址 | 适合场景 |
|------|------|----------|
| TPU-MLIR | [GitHub](https://github.com/sophgo/tpu-mlir) | 芯片 AI 编译器，有大量 Dialect 转换 |
| Buddy-MLIR | [GitHub](https://github.com/buddy-compiler/buddy-mlir) | 通用 MLIR 编译器，中文社区活跃 |
| IREE | [GitHub](https://github.com/iree-org/iree) | Google 的 MLIR 端到端编译器 |

### 6.2 阅读方法

1. 先看 README 和架构文档，理解编译管线
2. 找到 `Dialect/` 目录，看看定义了哪些 Dialect
3. 找到 `Pass/` 或 `Conversion/` 目录，看 Lowering 流程
4. 挑一个最简的 Dialect Lowering，跟一遍完整流程
5. 尝试加一个小优化 Pass 并跑通测试

> **产出物**：一份阅读笔记 + 一个自编的小 Pass patch。

---

## 📋 推荐节奏

```
第1周：阶段一（环境）+ 阶段二前半（读第1-2章）
第2周：阶段二后半（读第3-4章）+ 阶段三 ex1-ex3
第3周：阶段三 ex4-ex7
第4周：阶段四 Toy Ch1-Ch4
第5周：阶段四 Toy Ch5-Ch7
第6周：阶段五（Pass/DRR/代码生成）
第7周+：阶段六（实战案例）
```

---

## 🔗 资源速查

| 类型 | 名称 | 地址 |
|------|------|------|
| 书籍 | 《MLIR编译器原理与实践》 | 清华大学出版社，2025 |
| 教程 | OpenMLIR/mlir-tutorial | https://github.com/OpenMLIR/mlir-tutorial |
| 中文解读 | mlir-tutorial 博客详解 | https://blog.gitcode.com/e3a8077d557e5f99235db068e5b3bf12.html |
| 教程 | strint 动手学MLIR | http://strint.github.io/220220-mlir/220220-mlir.html |
| 笔记 | CSDN 系列 | https://blog.csdn.net/weixin_47573556/article/details/139276682 |
| 官方 | Toy Tutorial | https://mlir.llvm.org/docs/Tutorials/Toy/ |
| 官方 | MLIR 文档 | https://mlir.llvm.org/docs/ |
| 社区 | 知乎 MLIR 话题 | 搜索「MLIR」 |
| 视频 | B站 MLIR 相关 | 搜索「MLIR编译器原理与实践」 |
| 实战 | TPU-MLIR | https://github.com/sophgo/tpu-mlir |
| 实战 | Buddy-MLIR | https://github.com/buddy-compiler/buddy-mlir |
| 实战 | IREE | https://github.com/iree-org/iree |

---

> **最后更新**：2026-04-27
