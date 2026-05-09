#include "dominators.h"

namespace analysis {

DomSet computeDominators(core_ir::Function* func,
                         const std::vector<core_ir::BasicBlock*>& blocks,
                         const std::unordered_set<core_ir::BasicBlock*>& reachable) {
  DomSet doms;
  if (!func || !func->entryBlock()) return doms;
  core_ir::BasicBlock* entry = func->entryBlock();

  std::unordered_set<core_ir::BasicBlock*> all;
  for (auto* bb : blocks) all.insert(bb);

  for (auto* bb : blocks) {
    if (bb == entry) doms[bb] = {entry};
    else doms[bb] = all;
  }

  bool changed = true;
  while (changed) {
    changed = false;
    for (auto* bb : blocks) {
      if (bb == entry) continue;
      std::unordered_set<core_ir::BasicBlock*> newDom = all;
      bool hasPred = false;
      for (auto* pred : bb->preds()) {
        if (!pred || !reachable.count(pred)) continue;
        hasPred = true;
        std::unordered_set<core_ir::BasicBlock*> inter;
        for (auto* x : newDom) {
          if (doms[pred].count(x))
            inter.insert(x);
        }
        newDom.swap(inter);
      }
      if (!hasPred)
        newDom.clear();
      newDom.insert(bb);
      if (newDom != doms[bb]) {
        doms[bb].swap(newDom);
        changed = true;
      }
    }
  }
  return doms;
}

std::unordered_map<core_ir::BasicBlock*, core_ir::BasicBlock*> computeIDom(
    core_ir::Function* func, const std::vector<core_ir::BasicBlock*>& blocks, const DomSet& doms) {
  std::unordered_map<core_ir::BasicBlock*, core_ir::BasicBlock*> idom;
  if (!func || !func->entryBlock()) return idom;
  core_ir::BasicBlock* entry = func->entryBlock();
  idom[entry] = nullptr;

  for (auto* bb : blocks) {
    if (bb == entry) continue;
    std::vector<core_ir::BasicBlock*> strictDoms;
    for (auto* d : doms.at(bb)) {
      if (d != bb) strictDoms.push_back(d);
    }
    core_ir::BasicBlock* chosen = nullptr;
    for (auto* cand : strictDoms) {
      bool dominatedByAllOthers = true;
      for (auto* other : strictDoms) {
        if (other == cand) continue;
        auto it = doms.find(cand);
        if (it == doms.end() || !it->second.count(other)) {
          dominatedByAllOthers = false;
          break;
        }
      }
      if (dominatedByAllOthers) {
        chosen = cand;
        break;
      }
    }
    idom[bb] = chosen;
  }

  return idom;
}

std::unordered_map<core_ir::BasicBlock*, std::vector<core_ir::BasicBlock*>> buildDomTreeChildren(
    const std::vector<core_ir::BasicBlock*>& blocks,
    const std::unordered_map<core_ir::BasicBlock*, core_ir::BasicBlock*>& idom) {
  std::unordered_map<core_ir::BasicBlock*, std::vector<core_ir::BasicBlock*>> children;
  for (auto* bb : blocks) children[bb] = {};
  for (auto* bb : blocks) {
    auto it = idom.find(bb);
    if (it == idom.end()) continue;
    core_ir::BasicBlock* parent = it->second;
    if (parent) children[parent].push_back(bb);
  }
  return children;
}

std::unordered_map<core_ir::BasicBlock*, std::unordered_set<core_ir::BasicBlock*>> computeDomFrontier(
    const std::vector<core_ir::BasicBlock*>& blocks,
    const std::unordered_map<core_ir::BasicBlock*, core_ir::BasicBlock*>& idom,
    const std::unordered_set<core_ir::BasicBlock*>& reachable) {
  std::unordered_map<core_ir::BasicBlock*, std::unordered_set<core_ir::BasicBlock*>> df;
  for (auto* bb : blocks) df[bb] = {};

  for (auto* bb : blocks) {
    std::vector<core_ir::BasicBlock*> preds;
    for (auto* pred : bb->preds()) {
      if (pred && reachable.count(pred))
        preds.push_back(pred);
    }
    if (preds.size() < 2) continue;

    for (auto* pred : preds) {
      core_ir::BasicBlock* runner = pred;
      while (runner) {
        auto idIt = idom.find(bb);
        core_ir::BasicBlock* stop = (idIt == idom.end() ? nullptr : idIt->second);
        if (runner == stop) break;
        df[runner].insert(bb);
        auto runIdIt = idom.find(runner);
        if (runIdIt == idom.end())
          break;
        runner = runIdIt->second;
      }
    }
  }
  return df;
}

bool dominates(const DomSet& doms, core_ir::BasicBlock* a, core_ir::BasicBlock* b) {
  auto it = doms.find(b);
  return it != doms.end() && it->second.count(a);
}

} // namespace analysis
