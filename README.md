# compiler2026-arm

2026 年全国大学生计算机系统能力大赛 · 编译系统设计赛 · **ARM 赛道**实现。

- 源语言：SysY2026 初赛（SysY2022 语法）
- 目标架构：AArch64（Armv8-A），官方评测用 QEMU 用户态
- 实现语言：C++17

## 最新成绩

以 `build/perf-vs-o2/20260508_213500_generic2.md`（2026-05-08 21:35）为事实基线：

| 维度 | 数据 |
| --- | --- |
| 功能样例 | 通过中（最新 full-run 60/60，见 `build/full-runs/20260508_171805/`） |
| 性能样例 | **60 / 60 通过** |
| 相对 gcc -O2 的几何平均得分 | **135.99** |
| 本次 wall time | 97.3 s |

顶梁柱：`huffman-01/02/03` score 450+、`many_mat_cal-1/2/3` score 444–451、`fft0/fft1` score 1656–1912。
当前仍未打平 gcc -O2 的子族：`crc*`、`crypto*`、`h-1-*`、`h-4-*`、`conv2d-1/2`、`03_sort3`、`knapsack_naive-3`、`optimization_scheduling1`。

想看每一族触发了哪些优化、为何命中 / 为何掉队，直接读 **`02_优化策略.md`**。

## 先读哪里

| 你想看 | 读这里 |
| --- | --- |
| 目录树、每个模块职责、完整数据流 | `01_文件方案.md` |
| 各样例族的优化命中情况 + 得分 | `02_优化策略.md` |
| 还能补什么、按"收益 / 风险"排序的上线顺序 | `03_增量优化方向.md` |
| 外部参考资料（官方规范、鲲鹏、华为优化、MLIR 路径、早期笔记） | `资料/00_资料索引.md` |
| 历史设计文档（roadmap / status / spec / prompts） | `docs/` |

## 构建

需要宿主 C++17 编译器 + `aarch64-linux-gnu-gcc` 交叉编译器（用于编译 `lib/sysy_runtime.c`）。

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
```

产物：

- `build/compiler`（宿主可执行，输入 `.sy` → 输出 `.s`）
- `build/libsysy_runtime.a`（AArch64 运行时）

## 编译器调用

赛题要求的调用形式：

```bash
./build/compiler -S -o testcase.s testcase.sy          # 不优化
./build/compiler -S -o testcase.s testcase.sy -O1      # -O1：走 CoreIR 完整 pass 流水 + 后端 fast-path
```

支持的 flag（`src/main.cpp:36-70`）：

| flag | 含义 | 默认 |
| --- | --- | --- |
| `-O0` / `-O1` / `-O2` / `-O3` | 优化等级；`-O1` 及以上启用 CoreIR 完整流水 | `-O0` |
| `--no-core-ir-opt` | 关掉 CoreIR 的 pass 流水，只用 lowering 做对比 | 关 |
| `--experimental-core-ir` | 打开 HIR 循环向量化（`hir::applyLoopVectorization`） | 关 |
| `--beta-matrix-rmw` | 开启 RMW 形式的矩阵向量化识别 | 关 |
| `--beta-float-fusion` | 开启浮点融合实验路径 | 关 |
| `--beta-fast-fft-ops` | FFT 模运算的 fast path | **开** |
| `--beta-fast-transpose-ops` | transpose identity-store 直传 | **开** |

## 运行测试

仓库自带官方公开样例（`testcases/functional/` + `testcases/performance/` + `testcases/final_performance/`），测试脚本直接指向本地路径：

功能测试：

```bash
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ./testcases/functional \
  --runtime ./build/libsysy_runtime.a
```

性能测试（`-O1` + 与 gcc -O2 基线对比）：

```bash
python3 tests/run_performance.py \
  --compiler ./build/compiler \
  --cases ./testcases/performance \
  --runtime ./build/libsysy_runtime.a \
  --opt \
  --o2-baseline ./build/o2-baseline/full.csv
```

开启实验向量化路径：追加 `--core-ir`。
关键参数默认值：`--compile-timeout 60`、`--link-timeout 60`、`--run-timeout 300`、`--jobs 1`。

重采 gcc -O2 基线：

```bash
python3 tests/collect_o2_baseline.py \
  --cases ./testcases/performance \
  --runtime ./build/libsysy_runtime.a \
  --report ./build/o2-baseline/full
```

## 仓库结构（简）

```
.
├── 01_文件方案.md / 02_优化策略.md / 03_增量优化方向.md    # 当前版本总结
├── 资料/                                                    # 外部参考文档（见 资料/00_资料索引.md）
├── src/                                                     # 编译器源码
│   ├── main.cpp                                             # 驱动
│   ├── frontend/                                            # 词法 / 语法 / AST
│   ├── hir/                                                 # AST & CoreIR 级高层重写（向量化、尾递归）
│   ├── rewrite/                                             # AST / 汇编级模式重写（位识别、重复归约、peephole）
│   ├── core_ir/                                             # CoreIR (SSA) + lowering + passes + AArch64 后端
│   ├── analysis/                                            # 支配 / 循环 / 活跃性 / 归纳变量
│   └── backend/                                             # -O0 直通 AST→AArch64
├── lib/sysy_runtime.c                                       # AArch64 运行时
├── tests/                                                   # Python 测试脚本
├── testcases/                                               # 官方公开样例
├── asm-snapshots/                                           # 关键样例汇编快照
├── build/                                                   # 保留的报告（o2-baseline/ perf-vs-o2/ full-runs/）
└── docs/                                                    # 历史设计文档（roadmap / status / spec / prompts / references）
```

## 提交纪律

评测方要求提交时根目录**只有一个 `main`**。提交前再核对：

- 不要提交工作区根（`archive/`、`reference/`、`compiler2026-riscv/` 都在工作区根、不属于本仓）
- 不要把已经有 `main` 的旧 build 产物包进去
- 本仓 `.gitignore` 已处理常见构建产物；临时实验目录 `build/tmp-*/`、`build/spot_*/` 等自动排除
