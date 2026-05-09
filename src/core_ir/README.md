# CoreIR

CoreIR 是第二阶段 `-O1` 路径使用的中间表示，也是第三阶段继续做全局优化的基础。

当前管线：

```text
AST -> CoreIR -> CoreIR 优化 -> AArch64 后端
```

当前支持：

- 函数、参数、基本块
- 常量、全局变量
- `alloca/load/store`
- 整数和浮点算术
- 整数和浮点比较
- 类型转换
- `call`
- `gep` 字节地址
- `br/cond_br/ret`

第二阶段已启用的低风险优化：

- IRVerify
- 常量折叠和简单代数化简
- 常量分支和不可达块的 SimplifyCFG
- DCE
- 基本块内局部标量 load forwarding
- 基本块 CSE
- 保守标量 Mem2Reg
- address-only GEP 不落栈
- AArch64 直接内存偏移
- branch-only compare 直接降低
- 轻量后端寄存器缓存
- 常量整数乘除模的后端强度削减

第二阶段尝试但已禁用：

- 非逃逸 i32/ptr 标量 alloca 使用 callee-saved 寄存器
- single-use 临时值不落栈

禁用原因是这些优化曾导致功能回归。当前正确基线要求 `genStore` 后清空寄存器缓存，且 `selectRegisterAllocas` 保持关闭。

当前没有实现，留给第三阶段：

- Phi-based 全局 Mem2Reg
- 真正 liveness/register allocation
- LICM
- 循环强度削减
- 数组地址递推
- 函数内联
- 尾递归消除
- 通用位运算模式识别
- 指令调度

第二阶段状态和性能覆盖记录见：

- `docs/status/phase2_status.md`
- `docs/status/performance_coverage.md`

第三阶段执行 Prompt 见：

- `docs/prompts/phase3_ai_prompt.md`
