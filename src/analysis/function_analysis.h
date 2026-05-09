#pragma once

#include "../core_ir/ir/core_ir.h"
#include "dominators.h"
#include "loop_info.h"
#include <unordered_set>
#include <vector>

namespace analysis {

class FunctionAnalysisCache {
public:
  explicit FunctionAnalysisCache(core_ir::Function* func);

  core_ir::Function* function() const { return func_; }

  void invalidateCFG();

  const std::vector<core_ir::BasicBlock*>& blocks();
  const std::unordered_set<core_ir::BasicBlock*>& reachable();
  const DomSet& dominators();
  const std::vector<NaturalLoop>& loops();
  int instructionCount();

private:
  void ensureBlocksAndReachable();
  void ensureDominators();
  void ensureLoops();

  core_ir::Function* func_ = nullptr;

  bool blocksReady_ = false;
  bool domsReady_ = false;
  bool loopsReady_ = false;
  bool instructionCountReady_ = false;

  std::vector<core_ir::BasicBlock*> blocks_;
  std::unordered_set<core_ir::BasicBlock*> reachable_;
  DomSet doms_;
  std::vector<NaturalLoop> loops_;
  int instructionCount_ = 0;
};

} // namespace analysis
