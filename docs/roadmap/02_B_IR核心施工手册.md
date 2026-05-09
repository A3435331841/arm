# 02 B_IR核心施工手册

> B 负责 IR 方向。Phase 1 不引入真正 IR，但必须把 AST 到后端的契约写清楚，避免 ARM 后端和未来 CoreIR 方向冲突。

---

## 一、Phase 1 决策

Phase 1 不实现 CoreIR。

理由：

- 当前首要目标是功能 AC。
- 现有 RISC-V 工程已经证明 AST 直出能跑通功能测试。
- AArch64 ABI、栈帧、地址生成本身已经有足够风险，不能同时引入新 IR。

Phase 1 架构：

```text
AST -> AArch64CodeGen
```

---

## 二、B 在 Phase 1 要定义的契约

### 2.1 值类别

后端表达式生成统一返回 `BaseType`：

- `Int`：结果在 `w0`，地址/指针在 `x0`
- `Float`：结果在 `s0`
- `Void`：不产生值

数组名或部分下标数组访问按指针处理，放在 `x0`。

### 2.2 内存对象

变量分为：

- 全局变量：`.bss` 或 `.data`
- const 标量：编译期内联，不一定分配存储
- 局部标量：栈帧内 4 字节槽
- 局部数组：栈帧内连续 4 字节元素
- 数组参数：8 字节指针槽

### 2.3 控制流

AST 结构化控制流直接降到标签：

- `if`：cond label + else label + end label
- `while`：cond label + end label
- `break`：跳当前循环 end
- `continue`：跳当前循环 cond
- `return`：跳统一 epilogue

---

## 三、CoreIR 预留设计

Phase 2 建议引入：

```text
Module
  Function
    BasicBlock
      Instruction
        Value / Use
```

最小指令集：

- `alloca/load/store`
- `add/sub/mul/sdiv/srem`
- `fadd/fsub/fmul/fdiv`
- `icmp/fcmp`
- `br/cond_br/ret`
- `call`
- `gep`
- `phi`

---

## 四、Phase 1 验收

B 不交付复杂代码，但要确保：

- 文档中的值类别与后端实现一致
- 后端不偷偷依赖未实现的 Sema 标注
- 未来 CoreIR 能复用相同类型和 ABI 约定
- 每次功能回归失败能定位到“前端 AST 问题”还是“后端降码问题”

