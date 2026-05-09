#pragma once

#include "../ir/core_ir.h"

namespace core_ir {

struct PipelineOptions {
  bool enableVectorize = false;
  bool enableBetaMatrixRmw = false;
};

void verifyModule(const Module& mod);
bool runCoreIROptimizations(
    Module& mod,
    const PipelineOptions& options = {});

} // namespace core_ir
