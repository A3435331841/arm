#pragma once
#include "../core_ir/ir/core_ir.h"
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace analysis {

struct LiveInterval {
  int vregId;       // Value::id()
  int start;        // earliest instruction index
  int end;          // latest instruction index
  bool isFloat;     // float vs int/ptr
  bool isPtr;       // pointer type (needs x-reg)
};

// Per-block liveness info.
struct BlockLiveness {
  std::unordered_set<int> use;   // used before defined in this block
  std::unordered_set<int> def;   // defined in this block
  std::unordered_set<int> liveIn;
  std::unordered_set<int> liveOut;
};

// Compute per-block liveness (use/def/liveIn/liveOut).
// Assigns a linear instruction index to every instruction in the function.
std::unordered_map<core_ir::BasicBlock*, BlockLiveness> computeLiveness(
    core_ir::Function* func);

// Build live intervals from block liveness and instruction ordering.
std::vector<LiveInterval> buildLiveIntervals(
    core_ir::Function* func,
    const std::unordered_map<core_ir::BasicBlock*, BlockLiveness>& liveness,
    const std::unordered_map<core_ir::Instruction*, int>& instIndex);

// Assign a sequential index to every instruction (for interval building).
std::unordered_map<core_ir::Instruction*, int> numberInstructions(core_ir::Function* func);

} // namespace analysis
