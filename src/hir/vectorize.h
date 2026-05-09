#pragma once
#include "../core_ir/ir/core_ir.h"

namespace hir {

struct LoopVectorizeOptions {
  bool allowReadModifyWrite = false;
  bool enableFusedMultiplyAdd = false;
};

bool applyLoopVectorization(
    core_ir::Module& mod,
    const LoopVectorizeOptions& options = {});

} // namespace hir
