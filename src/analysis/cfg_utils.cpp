#include "cfg_utils.h"

namespace analysis {

std::unordered_set<core_ir::BasicBlock*> collectReachableBlocks(core_ir::Function* func) {
  std::unordered_set<core_ir::BasicBlock*> reachable;
  if (!func || !func->entryBlock()) return reachable;
  std::vector<core_ir::BasicBlock*> stack{func->entryBlock()};
  while (!stack.empty()) {
    core_ir::BasicBlock* bb = stack.back();
    stack.pop_back();
    if (!bb || reachable.count(bb)) continue;
    reachable.insert(bb);
    for (auto* succ : bb->succs())
      if (succ && !reachable.count(succ))
        stack.push_back(succ);
  }
  return reachable;
}

int instructionCount(core_ir::Function* func) {
  if (!func) return 0;
  int count = 0;
  for (auto& bb : func->blocks())
    count += static_cast<int>(bb->instructions().size());
  return count;
}

bool isDirectAllocaUse(core_ir::Instruction* user, core_ir::Instruction* alloca) {
  if (!user || !alloca) return false;
  if (user->opcode() == core_ir::Opcode::Load)
    return user->numOperands() == 1 && user->operand(0) == alloca;
  if (user->opcode() == core_ir::Opcode::Store)
    return user->numOperands() == 2 && user->operand(1) == alloca;
  return false;
}

} // namespace analysis
