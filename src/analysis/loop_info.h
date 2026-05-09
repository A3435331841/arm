#pragma once
#include "../core_ir/ir/core_ir.h"
#include "dominators.h"
#include <unordered_set>
#include <vector>

namespace analysis {

struct NaturalLoop {
  core_ir::BasicBlock* header = nullptr;
  std::unordered_set<core_ir::BasicBlock*> blocks;
  std::vector<core_ir::BasicBlock*> latches;
};

// Collect all natural loops in a function.
std::vector<NaturalLoop> collectNaturalLoops(
    const std::vector<core_ir::BasicBlock*>& blocks, const DomSet& doms,
    const std::unordered_set<core_ir::BasicBlock*>& reachable);

// Return the dedicated preheader of a loop, or nullptr if none.
core_ir::BasicBlock* dedicatedPreheader(const NaturalLoop& loop);

} // namespace analysis
