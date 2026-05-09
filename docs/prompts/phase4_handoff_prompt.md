# Phase 4 交接 Prompt — NEON SIMD 自动向量化继续开发

你是一名资深编译器工程师。你的任务是继续 `compiler2026-arm/` 工程中的 Phase 4 NEON SIMD 自动向量化开发。

## 绝对前置要求

在修改任何代码前，先阅读并理解以下文件：

1. `docs/status/phase4_status.md` — 本阶段最新状态
2. `docs/status/phase3_status.md` — 第三阶段基线
3. `docs/status/performance_coverage.md` — 性能覆盖表
4. `docs/prompts/phase4_ai_prompt.md` — 原始 Phase 4 计划
5. `docs/roadmap/06_全阶段计划.md` — 全阶段计划
6. `src/hir/vectorize.cpp` — 向量化核心实现（你的主要工作文件）
7. `src/hir/vectorize.h` — 向量化接口
8. `src/core_ir/passes/passes.cpp` — 优化流水线（向量化集成点 ~1820-1868）
9. `src/core_ir/backend/ir_to_aarch64.cpp` — NEON 代码生成
10. `src/main.cpp` — 入口，`--experimental-core-ir` 标志

读完后输出一份简短的状态确认，包括：当前有哪些 bug、你打算按什么顺序修。

## 工作目录

只在 `compiler2026-arm/` 内工作。不要修改 `../compiler2026-riscv/`、`../reference/` 等。

## 当前状态总结

### 已完成的

- NEON IR 指令完整（VAdd/VSub/VMul/VDiv/VFMA/VLoad/VStore/VSplat/VExtract）
- NEON 后端代码生成完整（`ir_to_aarch64.cpp` 中所有向量操作码 → AArch64 指令映射）
- 自动向量化分析框架（`src/hir/vectorize.cpp`）：IV 识别、步长检测、退出条件、GEP 模式匹配
- 循环向量化变换骨架（strip-mining + remainder loop + guard）
- **关键 bug 修复**: `computeIDom` 方向错误（`src/core_ir/passes/passes.cpp:702` 和 `src/analysis/dominators.cpp:67`），修复后功能测试从大量失败提升到 137/140

### 当前阻塞 bug

**向量循环体引用跨块标量 IV，导致后续 CFG 简化 pass 崩溃。**

现象：向量化后的 IR 中，`vsplat %36` 在 `vec_body` 块内引用了 `%36`，但 `%36` 是 remainder 循环头部 (`while.cond2`) 的 phi 节点，不在向量循环体可达范围内。`simplifyCFG` 和 `constFold` 处理后，整个向量循环体被误删，留下 malformed phi（只有 1 条 incoming），在 `printModule` 或 `lowerPhiToEdgeStores` 时 segfault。

根因文件：`src/hir/vectorize.cpp`，vectorize stores 代码段。

当前对 `a[i] = i` 模式的 IR 分析：
- 原标量 IR（mem2reg 后）：`store %36 %23` 其中 `%36` 是 IV phi，`%23` 是 `gep %8, mul(%36, 4)`
- `collectVecMemOps()` 正确识别了 store 为 "vec mem op"（因为 GEP 使用了 IV）
- 但存储值 `%36` 来自 header 块，不在 `s2v` 映射中（`s2v` 只映射循环体内的指令）
- 当前代码回退到 `builder.createVSplat(val, ...)` 直接引用标量 `%36` → 跨块引用 → 崩溃

### 存在但已修复的 bug

1. **computeIDom 方向错误** — 已修复。`doms.find(other).count(cand)` → `doms.find(cand).count(other)`
2. **isStride1GEP 不穿透字节偏移** — 已修复。添加了 `isIVOrScaledIV()` 和 `cloneOffsetForVector()` 函数
3. **createPhi nullptr 占位符** — 已修复。`nullptr` → `ivInit`
4. **无限重复向量化** — 已修复。添加 `processedHeaders` 集合

### 需要清理的 debug 输出

以下文件中存在大量 debug `std::cerr` 语句，应在向量化工作正常后清理：

- `src/core_ir/passes/passes.cpp`: 搜索 `[preds]`、`[doms]`、`[idom]`、`[domtree]`、`[mem2reg]`、`[rename]`、`[post-mem2reg]`、`[pre-vectorize]`、`[post-vectorize]`、`[pre-lowerPhi]`
- `src/main.cpp`: `[raw-ir] before optimization:`
- `src/hir/vectorize.cpp`: `phi %`、`IV incoming`、`[vectorize]` 等

## 立即要做的修复（按优先级）

### Fix 1: 修复 store 值跨块引用（阻塞性 crash）

**文件**: `src/hir/vectorize.cpp`，约在 vectorize stores 循环中（`val == ivPhi` 检查）

当前代码大致是：
```cpp
if (valInst && s2v.count(valInst)) {
    vecVal = s2v[valInst];
} else {
    // 问题：直接引用标量 val（可能是跨块的 IV phi）
    vecVal = builder.createVSplat(val, toVecType(val->type()));
}
```

需要改为：
```cpp
if (valInst && s2v.count(valInst)) {
    vecVal = s2v[valInst];
} else if (val == ivPhi) {
    vecVal = builder.createVSplat(vecIV, toVecType(val->type()));
} else {
    vecVal = builder.createVSplat(val, toVecType(val->type()));
}
```

### Fix 2: 向量化语义正确性（`a[i] = i` 模式）

即使 Fix 1 修好，`a[i] = i` 的向量版本只存 `[vecIV, vecIV, vecIV, vecIV]`，不是正确的 `[vecIV, vecIV+1, vecIV+2, vecIV+3]`。

修复方向：在 vec_body 中为 `val == ivPhi` 的 store 生成 step vector：
```
%step = vsplat 0         // [0, 0, 0, 0]  ← 但这样不行…
```
更正确的做法：
```
%base = vsplat vecIV     // [vecIV, vecIV, vecIV, vecIV]
// 需要创建 [0, 1, 2, 3] 常向量，或者用 ins 逐 lane 构造
// 简单方案：如果 0,1,2,3 可以表示为立即数向量，直接用
%step = ...              // [0, 1, 2, 3]
%result = vadd %base %step  // [vecIV, vecIV+1, vecIV+2, vecIV+3]
```

最简单的实现：用 4 次 scalar add + VSplat 构造（性能不是最优但正确）。

### Fix 3: 验证管道

修复后验证步骤：
```bash
# 1. 构建
cd build && cmake .. && make -j$(nproc)

# 2. 用简单向量化程序测试（不应崩溃）
echo 'int main() { int i; i = 0; int a[100]; while (i < 100) { a[i] = i; i = i + 1; } return a[0]; }' > /tmp/test_vec.sy
./build/compiler /tmp/test_vec.sy -S -o /tmp/test_vec.s --experimental-core-ir

# 3. 检查生成的汇编是否包含向量指令（ld1/st1/dup/add v）
grep -E 'ld1|st1|dup|v\.4s|add v' /tmp/test_vec.s

# 4. 编译运行测试
aarch64-linux-gnu-gcc -static /tmp/test_vec.s -o /tmp/test_vec
qemu-aarch64 /tmp/test_vec
echo "exit code: $?"  # 应为 0

# 5. 跑完整功能测试（至少跑一次确认不回归）
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --run-timeout 90
```

## 构建系统

项目使用 CMake，build 目录为 `build/`。构建命令：
```bash
cd /mnt/c/Users/34353/Desktop/编译设计实现赛/compiler2026-arm/build
cmake .. -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
```

如果需要 debug 构建（带 ASan）：
```bash
cmake .. -DCMAKE_BUILD_TYPE=Debug -DCMAKE_CXX_FLAGS="-fsanitize=address -g"
make -j$(nproc)
```

## 编译流水线

```
SysY source → Lexer → Parser → AST → (if -O1 or --experimental-core-ir) ASTToIR → CoreIR → runCoreIROptimizations → IRToAArch64 → .s
                                                                                    ↓
                                                                         mem2reg → CSE → LICM → ... → vectorize → DCE → simplifyCFG → lowerPhiToEdgeStores → ...
```

向量化在 `passes.cpp:1823` 行附近被调用，位于 mem2reg/CSE/LICM 等 pass 之后、最终 cleanup 和 phi 消除之前。

## 关键文件速查

| 文件 | 用途 |
|------|------|
| `src/hir/vectorize.cpp` | 向量化主实现（分析 + 变换） |
| `src/hir/vectorize.h` | `applyLoopVectorization(Module&)` 接口 |
| `src/core_ir/ir/core_ir.h` | IR 类型/指令/IRBuilder（行 336-401 是向量 create* 方法） |
| `src/core_ir/ir/core_ir.cpp` | IR 实现 |
| `src/core_ir/passes/passes.cpp` | 优化流水线（~1820 行是向量化集成点） |
| `src/core_ir/backend/ir_to_aarch64.cpp` | AArch64 代码生成（含 NEON） |
| `src/analysis/dominators.cpp` | 支配者分析 |
| `src/analysis/loop_info.cpp` | 自然循环检测 |
| `src/analysis/induction_var.cpp` | 归纳变量分析 |
| `src/main.cpp` | 入口，`--experimental-core-ir` 和 `-O1` 都会触发向量化 |

## 严禁事项

- 根据测试文件名做特判优化
- 根据函数名识别 benchmark
- 修改公开测试目录
- 回滚用户已有改动（除非明确需要）
- 静默 fallback 到非 CoreIR 路径

## 完成标准

- 构建不崩溃
- 简单向量化程序（`a[i] = i`）生成正确 NEON 汇编并通过 qemu 运行
- 功能测试 140/140
- 矩阵乘类样例有可测量加速
- 更新 `docs/status/phase4_status.md`
