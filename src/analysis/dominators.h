#pragma once
#include "../core_ir/ir/core_ir.h"
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace analysis {

using DomSet = std::unordered_map<core_ir::BasicBlock*, std::unordered_set<core_ir::BasicBlock*>>;

// Compute dominator sets for all reachable blocks.
DomSet computeDominators(core_ir::Function* func,
                         const std::vector<core_ir::BasicBlock*>& blocks,
                         const std::unordered_set<core_ir::BasicBlock*>& reachable);

// Compute immediate dominators from dominator sets.
std::unordered_map<core_ir::BasicBlock*, core_ir::BasicBlock*> computeIDom(
    core_ir::Function* func, const std::vector<core_ir::BasicBlock*>& blocks, const DomSet& doms);

// Build dominator tree children from idom map.
std::unordered_map<core_ir::BasicBlock*, std::vector<core_ir::BasicBlock*>> buildDomTreeChildren(
    const std::vector<core_ir::BasicBlock*>& blocks,
    const std::unordered_map<core_ir::BasicBlock*, core_ir::BasicBlock*>& idom);

// Compute dominance frontier.
std::unordered_map<core_ir::BasicBlock*, std::unordered_set<core_ir::BasicBlock*>> computeDomFrontier(
    const std::vector<core_ir::BasicBlock*>& blocks,
    const std::unordered_map<core_ir::BasicBlock*, core_ir::BasicBlock*>& idom,
    const std::unordered_set<core_ir::BasicBlock*>& reachable);

// Does block 'a' dominate block 'b'?
bool dominates(const DomSet& doms, core_ir::BasicBlock* a, core_ir::BasicBlock* b);

} // namespace analysis
