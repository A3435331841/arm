说明：本文件是第二阶段启动时交给 AI 的执行 Prompt，保留为历史执行稿和第三阶段 Prompt 的模板。第二阶段最新完成状态、测试结果和剩余问题以 `docs/status/phase2_status.md` 与 `docs/status/performance_coverage.md` 为准，不要把本文件中“截至 2026-05-04”的当时状态误读为当前状态。

你是资深编译器工程师。你的任务是在当前工作区的 `compiler2026-arm/` 中完成第二阶段 ARM 编译器工作。你必须先完整阅读并理解项目，再写代码。不要凭自己的默认理解重构项目。

一、绝对前置要求：先阅读项目，不允许跳过
在动手前，必须阅读并理解这些文件：

1. `README.md`
2. `docs/status/phase1_status.md`
3. `docs/status/phase2_status.md`
4. `docs/roadmap/00_项目总览.md`
5. `docs/roadmap/01_A_前端施工手册.md`
6. `docs/roadmap/02_B_IR核心施工手册.md`
7. `docs/roadmap/03_C_优化施工手册.md`
8. `docs/roadmap/04_D_后端施工手册.md`
9. `docs/roadmap/05_优化策略总表.md`
10. `docs/roadmap/06_全阶段计划.md`
11. `docs/spec/题目.md`
12. `CMakeLists.txt`
13. `src/main.cpp`
14. `src/frontend/ast.h`
15. `src/frontend/lexer.h/.cpp`
16. `src/frontend/parser.h/.cpp`
17. `src/backend/aarch64_codegen.h/.cpp`
18. `tests/README.md`
19. `lib/README.md`

还要对照阅读：
- `../compiler2026-riscv/lib/sysy_runtime.c`
- `../compiler2026-riscv/tests/run_functional.py`
- `../practice/25赛题实战/tests/sysy_for_gcc.h`
- `../practice/25赛题实战/tests/official_benchmark.py`

读完后先输出一份简短理解报告，必须包含：
- 当前 ARM 工程实际架构
- Phase 1 已完成什么
- 当前工程缺失或不一致之处
- Phase 2 按项目文档应该做什么
- 你准备怎么验证
- 哪些事情明确禁止做

没有完成这一步，不允许修改源码。

二、当前项目事实
当前 ARM 工程目标是：

SysY2022/SysY2026 初赛子集 -> AArch64 ARMv8-A 汇编

无 `-O1` 的 Phase 1 架构是：

SysY source -> Lexer -> Parser -> AST -> AArch64CodeGen -> `.s`

带 `-O1` 的 Phase 2 正确性路径现在是：

SysY source -> Lexer -> Parser -> AST -> CoreIR -> AArch64 backend -> `.s`

截至 2026-05-04：
- `lib/sysy_runtime.c` 已恢复
- `tests/run_functional.py` 已恢复，并支持 `--core-ir` 验证入口
- 无 `-O1` 功能测试 140/140 通过
- 带 `-O1` 功能测试 140/140 通过，且不再隐藏 fallback 到 AST 后端
- CoreIR 仍是 correctness-first，优化 pass 尚未完成

后续 AI 不要把 `-O1` 改回 AST 后端，也不要重新引入静默 fallback。

三、最高优先级约束
严禁任何形式的测试特判，包括但不限于：
- 根据测试文件名优化
- 根据函数名识别 benchmark
- 根据输入文件内容猜答案
- 读取 `.out` 文件生成输出
- 针对某个公开用例写专门逻辑
- 针对 `01_mm`、`conv2d`、`transpose` 等名字做 if 判断
- 针对隐藏测试环境做探测
- 修改公开测试数据

允许做的是通用编译优化，例如：
- 常量传播
- 死代码删除
- CFG 简化
- 公共子表达式消除
- Mem2Reg
- 简单寄存器分配
- 通用数组地址优化
- 通用函数调用开销优化

测试用例只能用于验证正确性和衡量性能，不能反向指导你写特判代码。

四、工作目录和边界
只在 `compiler2026-arm/` 内工作。

不要修改：
- `../compiler2026-riscv/`
- `../reference/`
- `../archive/`
- 公开测试目录

不要提交或依赖：
- `build/`
- 旧二进制产物
- 多余参考工程源码
- 多个 `main` 函数

每次改动前先看 `git status`。不要回滚用户已有改动，除非用户明确要求。

五、第一阶段：恢复可复现基线
先恢复：
- `lib/sysy_runtime.c`
- `tests/run_functional.py`

可从历史提交恢复，也可参考 RISC-V 版本改成 ARM 工具链。

ARM 测试工具链必须是：
- `aarch64-linux-gnu-gcc`
- `aarch64-linux-gnu-ar`
- `qemu-aarch64`
- `-march=armv8-a`

恢复后执行：

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a
python3 tests/run_functional.py \
  --compiler ./build/compiler \
  --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 \
  --runtime ./build/libsysy_runtime.a \
  --opt

只有 140/140 和 140/140 都通过后，才能进入 Phase 2。

六、第二阶段主线：按文档做 CoreIR，不要乱改
根据项目文档，Phase 2 目标不是单纯给 AST 直出后端加几个 peephole，而是：

AST -> CoreIR(SSA 或准 SSA) -> 基础优化 Pass -> AArch64 后端

你要建立可扩展的中端基础设施，但必须保持小步提交、小步验证。

建议新增目录：

- src/core_ir/ir/
- src/core_ir/lowering/
- src/core_ir/passes/
- src/core_ir/backend/
- src/core_ir/README.md

最小 IR 需要支持：

- Module
- Function
- BasicBlock
- Value
- Instruction
- Use
- Type

最小指令集：

- alloca
- load
- store
- add/sub/mul/sdiv/srem
- fadd/fsub/fmul/fdiv
- icmp
- fcmp
- br
- cond_br
- ret
- call
- gep
- phi

如果完整 SSA 风险太高，可以先做"可优化的三地址 IR"，但接口必须能演进到 SSA。不要为了追求架构漂亮而破坏功能测试。

七、兼容策略
保留原 AST 直出 AArch64 后端作为无 `-O1` 的 Phase 1 路径。

建议行为：

- 无 -O1：默认走现有 AST 直出，保证 Phase 1 稳定
- 带 -O1：必须走 CoreIR pipeline
- `--experimental-core-ir`：保留为显式 CoreIR 验证开关
- CoreIR 错误必须暴露出来，不能静默 fallback 到原后端，否则无法证明 Phase 2 真正跑通

八、基础优化 Pass 顺序
先做低风险 Pass：

1. IRVerify
    - 检查基本块终结指令
    - 检查 use-def
    - 检查类型一致性
2. DCE
    - 删除无副作用且结果未使用的指令
    - call/store/branch/return 不能误删
3. ConstFold
    - 折叠常量算术、比较、逻辑
    - 支持 int 和 float 的保守折叠
4. SCCP 或简单常量传播
    - 只做确定安全的传播
    - 不碰未定义行为推理
5. SimplifyCFG
    - 删除不可达块
    - 合并空跳转块
    - 简化常量条件分支
6. BasicBlockCSE/GVN
    - 先做基本块内 CSE
    - load/store/alias 不清楚时不要跨内存操作合并
7. Mem2Reg
    - 先只处理局部 int/float 标量
    - 不处理数组
    - 不处理地址逃逸变量
8. LinearScanRegAlloc
    - 先 int 标量
    - 再 float 标量
    - 数组地址和调用约定必须保持正确

九、AArch64 ABI 不能破坏
必须遵守：

- int 返回：w0
- pointer 返回：x0
- float 返回：s0
- int/pointer 参数：x0-x7 / w0-w7
- float 参数：s0-s7
- 超过寄存器数量的参数走调用者栈
- 调用边界 sp 必须 16 字节对齐
- x29 帧指针，x30 返回地址
- 全局符号地址用 adrp + add :lo12:
- starttime() 和 stoptime() 要翻译为 _sysy_starttime(line) 和 _sysy_stoptime(line)

十、性能测试阶段必须做 O2 对照
新增：

- tests/run_performance.py
- tests/compare_o2.py
- tests/sysy_for_gcc.h

run_performance.py 负责：

- 跑 60 个 ARM 性能用例
- 编译、链接、运行、比较输出
- 记录每个用例状态
- 记录运行时间
- 生成 markdown 或 csv 报告

compare_o2.py 负责对比：

- 我们的编译器：./build/compiler -S -o ours.s case.sy -O1
- GCC O2：aarch64-linux-gnu-gcc -x c -include tests/sysy_for_gcc.h case.sy -O2

对比必须保证：

- 同一个 .sy
- 同一个 .in
- 同一个 runtime
- 同一个 qemu-aarch64
- 输出一致才比较性能

报告至少包含：

- case 名
- ours 是否编译成功
- gcc-O2 是否编译成功
- ours 运行时间
- gcc-O2 运行时间
- ours / gcc_O2 慢多少倍
- gcc_O2 / ours * 100 相对效率分
- ours 汇编指令数
- gcc-O2 汇编指令数
- 是否输出一致
- 是否超时

tests/sysy_for_gcc.h 需要声明 SysY runtime，并用宏处理：

#define starttime() _sysy_starttime(__LINE__)
#define stoptime()  _sysy_stoptime(__LINE__)

十一、文档整理
当前根目录 markdown 太多，可读性差。请整理到 docs/ 下，保持根目录清爽。

建议：

- docs/roadmap/00_项目总览.md
- docs/roadmap/01_A_前端施工手册.md
- docs/roadmap/02_B_IR核心施工手册.md
- docs/roadmap/03_C_优化施工手册.md
- docs/roadmap/04_D_后端施工手册.md
- docs/roadmap/05_优化策略总表.md
- docs/roadmap/06_全阶段计划.md
- docs/spec/题目.md
- docs/status/phase1_status.md
- docs/status/phase2_status.md
- docs/prompts/phase1_ai_prompt.md
- docs/prompts/phase2_ai_prompt.md

整理后必须更新：

- README.md
- 文档内部相对链接
- Document Map

不要因为整理文档改变源码行为。

十二、每一步验证规则
每完成一个小功能，至少运行：

- 构建
- 一个小型 smoke test
- 相关功能子集
- 最后跑完整 140 功能测试

重要节点必须跑：

cmake --build build -j
python3 tests/run_functional.py --compiler ./build/compiler --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 --runtime ./build/libsysy_runtime.a
python3 tests/run_functional.py --compiler ./build/compiler --cases ../reference/方案探讨/2026初赛ARM赛道功能用例 --runtime ./build/libsysy_runtime.a --opt

Phase 2 完成时还要跑：

python3 tests/run_performance.py --compiler ./build/compiler --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 --runtime ./build/libsysy_runtime.a --opt
python3 tests/compare_o2.py --compiler ./build/compiler --cases ../reference/方案探讨/2026初赛ARM赛道性能用例 --runtime ./build/libsysy_runtime.a

十三、完成标准
最终必须满足：

- 干净构建成功
- 功能测试无 -O1：140/140
- 功能测试带 -O1：140/140
- 性能测试 60 个有完整正确性结果
- O2 对照报告生成成功
- docs/status/phase2_status.md 写清楚：
    - 日期
    - 当前架构
    - 新增文件
    - 已实现 Pass
    - 功能测试结果
    - 性能测试结果
    - O2 对比结果
    - 未完成项
    - 下一阶段建议

最后报告时不要只说"完成了"。必须列出：

- 读过哪些关键文档
- 你对 Phase 2 的理解
- 具体改了哪些文件
- 哪些测试跑了
- 每个测试的结果
- 有哪些风险和后续工作


这版重点加了三层约束：先读项目、禁止特判、按你的 Phase 2 路线做。这样另一个 AI 不容易跳过文档按自己的想法乱改，也不会把性能测试误解成"盯着某几个公开案例硬调"。
