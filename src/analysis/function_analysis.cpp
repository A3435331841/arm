#include "function_analysis.h"
#include "cfg_utils.h"

namespace analysis {

FunctionAnalysisCache::FunctionAnalysisCache(core_ir::Function* func)
    : func_(func) {}

void FunctionAnalysisCache::invalidateCFG() {
  blocksReady_ = false;
  domsReady_ = false;
  loopsReady_ = false;
  instructionCountReady_ = false;
  blocks_.clear();
  reachable_.clear();
  doms_.clear();
  loops_.clear();
  instructionCount_ = 0;
}

const std::vector<core_ir::BasicBlock*>& FunctionAnalysisCache::blocks() {
  ensureBlocksAndReachable();
  return blocks_;
}

const std::unordered_set<core_ir::BasicBlock*>&
FunctionAnalysisCache::reachable() {
  ensureBlocksAndReachable();
  return reachable_;
}

const DomSet& FunctionAnalysisCache::dominators() {
  ensureDominators();
  return doms_;
}

const std::vector<NaturalLoop>& FunctionAnalysisCache::loops() {
  ensureLoops();
  return loops_;
}

int FunctionAnalysisCache::instructionCount() {
  if (!instructionCountReady_) {
    ensureBlocksAndReachable();
    instructionCount_ = 0;
    for (auto* bb : blocks_) {
      instructionCount_ += static_cast<int>(bb->instructions().size());
    }
    instructionCountReady_ = true;
  }
  return instructionCount_;
}

void FunctionAnalysisCache::ensureBlocksAndReachable() {
  if (blocksReady_) {
    return;
  }
  blocks_.clear();
  if (func_) {
    for (auto& bb : func_->blocks()) {
      blocks_.push_back(bb.get());
    }
    reachable_ = collectReachableBlocks(func_);
  } else {
    reachable_.clear();
  }
  blocksReady_ = true;
}

void FunctionAnalysisCache::ensureDominators() {
  if (domsReady_) {
    return;
  }
  ensureBlocksAndReachable();
  doms_ = computeDominators(func_, blocks_, reachable_);
  domsReady_ = true;
}

void FunctionAnalysisCache::ensureLoops() {
  if (loopsReady_) {
    return;
  }
  ensureDominators();
  loops_ = collectNaturalLoops(blocks_, doms_, reachable_);
  loopsReady_ = true;
}

} // namespace analysis
