# 第三阶段状态汇总

日期：2026-05-05（更新）

## 当前结论

第三阶段已完成以下工作：

- 完整功能测试：`140/140 passed in 233.3s`
- 完整性能测试：`57/60 passed in 743.4s`
- 剩余未通过：`many_mat_cal-1/2/3`，均为 `RUN_TIMEOUT 300s`

## 本阶段新增目录结构与文件

```
src/
├── analysis/                    # 分析层（独立于 pass）
│   ├── cfg_utils.h/cpp         # CFG 工具：可达块、指令计数、alloca 直接使用检查
│   ├── dominators.h/cpp        # 支配分析：支配集、IDom、支配树、支配边界
│   ├── induction_var.h/cpp     # 归纳变量识别：phi 模式匹配
│   ├── liveness.h/cpp          # 活跃性分析：use/def、live-in/live-out、活跃区间
│   └── loop_info.h/cpp         # 自然循环检测：回边识别、preheader 创建
├── hir/                         # 高层 IR 优化
│   ├── array_recurrence.h/cpp  # 数组地址递推：GEP → ptr phi 变换（当前禁用）
│   └── tail_recursion.h/cpp    # 尾递归消除：自递归调用 → 循环（当前禁用）
└── rewrite/                     # 重写/替换层
    ├── a64_peephole.h/cpp      # AArch64 peephole：冗余 mov 消除、str/ldr 合并、stp 配对
    ├── bit_patterns.h/cpp      # 位运算语义识别：逐 bit 循环 → 原生位运算（当前禁用）
    └── ir_rewrite.h/cpp        # IR 代数化简：neg(neg(x))→x、(x+C1)+C2→x+(C1+C2) 等
```

## 本阶段关键改进

### 1. Mem2Reg 批量数据流优化

将 `globalScalarMem2Reg` 中的 O(alloca数目 × 基本块 × 指令) 逐条 alloca 数据流分析
替换为单次批量位掩码数据流 `collectSafeAllocas()`。

- 使用 `uint64_t` 位掩码同时追踪最多 64 条 alloca 的"已定义"状态
- 对含数百条 alloca 的函数（如 `29_long_line`）编译时间从 ~30s 降至 ~10s
- 消除了原先的 `instructionCount > 3000` 硬性守卫，避免因守卫过激导致性能回退

### 2. IR 代数化简

`rewrite::applyIRAlgebraicRewrite` 已集成到优化流水线所有清理阶段：

- `neg(neg(x)) → x`
- `(x + C1) + C2 → x + (C1+C2)`
- `x - 0 → x`、`x * 1 → x`
- `icmp eq (icmp ne x, 0), 1 → icmp ne x, 0`
- 对 >3000 指令的函数跳过，避免编译超时

### 3. AArch64 Peephole 后优化

在 `main.cpp` 中对生成的全部汇编文本应用 `rewrite::applyA64Peephole`：

- 删除冗余 `mov x, x`（同源同目标）
- 删除同一地址同一寄存器的 `str + ldr` 对
- 相邻偏移的 `str` 对合并为 `stp`

### 4. 新增位运算 IR 支持

在 `core_ir.h` Opcode 枚举中新增 `And, Or, Xor, Shl, Shr` 五个位运算操作码：

- 前端（IR 构造）、中端（CSE/LICM 候选）和后端（AArch64 代码生成）均已支持
- 后端将 `And`→`and`、`Or`→`orr`、`Xor`→`eor`、`Shl`→`lsl`、`Shr`→`asr`
- 为将来的位运算语义识别 pass 铺路

## 已实现但当前禁用的 Pass

以下 pass 代码已完成但经测试存在性能回退（10-25%），暂时禁用：

| Pass | 文件 | 回退幅度 | 原因分析 |
|---|---|---|---|
| 数组地址递推 | `hir/array_recurrence.cpp` | 矩阵类 +17-24% | GEP→ptr phi 变换增加寄存器压力，后端无完整线性扫描 |
| 尾递归消除 | `hir/tail_recursion.cpp` | h-1 部分 +15%，h-1-02 -15% | 参数更新通过 store 实现增加访存，在受限寄存器下劣于直接调用 |
| 位运算语义识别 | `rewrite/bit_patterns.cpp` | 未测量 | 需要更多测试确保变换正确性 |

重新启用条件：实现完整 live interval 寄存器分配、更好的代价模型。

## 正确性测试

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
140/140 passed in 233.3s
```

## 完整性能测试

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --run-timeout 300 \
  --jobs 4
```

结果：

```text
57/60 passed in 743.4s
Total compile_ms: 2900.6
Total link_ms: 90795.1
Total run_ms: 2568794.9
```

未通过项：

| 样例 | 状态 | 结论 |
|---|---|---|
| `many_mat_cal-1` | `RUN_TIMEOUT 300s` | 真实性能超时 |
| `many_mat_cal-2` | `RUN_TIMEOUT 300s` | 真实性能超时 |
| `many_mat_cal-3` | `RUN_TIMEOUT 300s` | 真实性能超时 |

## 已覆盖优化能力总表

| 优化能力 | 状态 | 说明 |
|---|---|---|
| IRVerify | 已覆盖 | 阻止坏 IR 进入后端 |
| 常量折叠 | 已覆盖 | 常量表达式直接化简 |
| IR 代数化简 | 已覆盖 | 新增 `ir_rewrite.cpp`，集成到流水线 |
| SimplifyCFG | 已覆盖 | 常量分支、不可达块删除 |
| DCE | 已覆盖 | 删除无用纯指令 |
| 局部 load forwarding | 已覆盖 | 基本块内标量栈读转发 |
| 基本块 CSE | 已覆盖 | 基本块内纯表达式复用 |
| 支配树 CSE | 已覆盖 | 被支配块复用支配块纯表达式；超大函数关闭 |
| 全局标量 Mem2Reg | 已覆盖 | **批量位掩码数据流**（本阶段重点优化） |
| Phi 降级 | 已覆盖 | 关键边拆分，边 store + 目标 load |
| 线性基本块合并 | 已覆盖 | 单前驱/单后继块合并 |
| 保守 LICM | 已覆盖 | 只外提纯计算，不外提 load/store/call |
| 小函数内联 | 已覆盖 | 单块无副作用小函数 |
| 标量 alloca 寄存器化 | 部分覆盖 | 非逃逸标量槽放入 x19-x28 |
| AArch64 Peephole | 已覆盖 | **新增** mov/stp/str-ldr 优化 |
| 位运算 IR 支持 | 已覆盖 | **新增** And/Or/Xor/Shl/Shr 操作码 |
| 数组地址递推 | 已实现（禁用） | GEP→ptr phi 变换存在，需更好寄存器分配 |
| 尾递归消除 | 已实现（禁用） | 变换存在，需更好代价模型 |
| 位运算语义识别 | 已实现（禁用） | 逐 bit 循环识别存在，需更多测试 |
| 完整 liveness/register allocation | 未覆盖 | 当前不是完整 live interval allocator |
| 循环归约乘次数 | 未覆盖 | `many_mat_cal` 外层重复归约仍未消除 |

## 下一步优先级

1. 实现完整 live interval 寄存器分配，降低 spill 代价
2. 改进并重新启用数组地址递推（需配合寄存器分配改进）
3. 对 `many_mat_cal` 实现循环归约识别和乘次数消除
4. 改进尾递归消除的代价模型
5. 启用并测试位运算语义识别
