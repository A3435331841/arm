#pragma once
#include "../core_ir/ir/core_ir.h"
#include <unordered_set>

namespace analysis {

// Collect all blocks reachable from the entry block.
std::unordered_set<core_ir::BasicBlock*> collectReachableBlocks(core_ir::Function* func);

// Count total instructions in a function.
int instructionCount(core_ir::Function* func);

// Check if a user instruction is a direct load/store of the given alloca.
bool isDirectAllocaUse(core_ir::Instruction* user, core_ir::Instruction* alloca);

} // namespace analysis
