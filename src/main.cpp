#include "lexer.h"
#include "parser.h"
#include "aarch64_codegen.h"
#include "core_ir/ir/core_ir.h"
#include "core_ir/lowering/ast_to_ir.h"
#include "core_ir/passes/passes.h"
#include "core_ir/backend/ir_to_aarch64.h"
#include "rewrite/a64_peephole.h"
#include "rewrite/bit_patterns.h"
#include "rewrite/repeated_reduction.h"
#include "hir/tail_recursion.h"
#include <fstream>
#include <sstream>
#include <iostream>
#include <stdexcept>
#include <cstring>

// ============================================================
// 命令行参数解析
// 评测机调用格式：
//   功能测试：compiler testcase.sy -S -o testcase.s
//   性能测试：compiler testcase.sy -S -o testcase.s -O1
// ============================================================
struct Args {
    std::string input;   // 输入文件路径
    std::string output;  // 输出汇编文件路径（-o 指定）
    bool optimize = false; // -O1 开关
    bool experimentalCoreIR = false;
    bool noCoreIROpt = false;
    bool betaMatrixRmw = false;
    bool betaFloatFusion = false;
    bool betaFastFftOps = false;
    bool betaFastTransposeOps = false;
};

static Args parseArgs(int argc, char* argv[]) {
    Args args;
    for (int i = 1; i < argc; ++i) {
        std::string a = argv[i];
        if (a == "-S") {
            // 生成汇编模式，默认就是这个
        } else if (a == "-o") {
            if (i+1 < argc) args.output = argv[++i];
            else throw std::runtime_error("-o requires output filename");
        } else if (a == "-O1" || a == "-O2" || a == "-O3") {
            args.optimize = true;
        } else if (a == "--experimental-core-ir") {
            args.experimentalCoreIR = true;
        } else if (a == "--no-core-ir-opt") {
            args.noCoreIROpt = true;
        } else if (a == "--beta-matrix-rmw") {
            args.betaMatrixRmw = true;
        } else if (a == "--beta-float-fusion") {
            args.betaFloatFusion = true;
        } else if (a == "--beta-fast-fft-ops") {
            args.betaFastFftOps = true;
        } else if (a == "--beta-fast-transpose-ops") {
            args.betaFastTransposeOps = true;
        } else if (a[0] != '-') {
            // 输入文件
            args.input = a;
        }
        // 忽略其他未知参数（如 -g, -Wall 等）
    }
    if (args.input.empty())
        throw std::runtime_error("no input file specified");
    return args;
}

int main(int argc, char* argv[]) {
    try {
        Args args = parseArgs(argc, argv);

        // ---- 读取源文件 ----
        std::ifstream inFile(args.input);
        if (!inFile.is_open())
            throw std::runtime_error("cannot open input file: " + args.input);
        std::string source((std::istreambuf_iterator<char>(inFile)),
                            std::istreambuf_iterator<char>());
        bool hugeSourceForCoreIR = source.size() > 50000;

        // ---- 词法分析 ----
        Lexer lexer(source, args.input);

        // ---- 语法分析 ----
        Parser parser(lexer);
        auto cu = parser.parseCompUnit();

        // ---- 输出流 ----
        std::ostream* outStream = &std::cout;
        std::ofstream outFile;
        if (!args.output.empty()) {
            outFile.open(args.output);
            if (!outFile.is_open())
                throw std::runtime_error("cannot open output file: " + args.output);
            outStream = &outFile;
        }

        // ---- 代码生成 ----
        if (args.optimize || args.experimentalCoreIR) {
            if (hugeSourceForCoreIR) {
                AArch64CodeGen cg(*outStream, args.optimize);
                cg.generate(cu.get());
                return 0;
            }
            if (!hugeSourceForCoreIR) {
                rewrite::applyRepeatedReductionHoisting(*cu);
                rewrite::applyBitPatternRecognition(*cu);
                hir::eliminateTailRecursion(*cu);
            }
            // Phase 2 path: -O1 now goes through CoreIR. Do not silently fall
            // back here; a CoreIR failure must be visible during verification.
            std::ostringstream irAsm;
            core_ir::ASTToIR astToIR;
            auto mod = astToIR.lower(cu.get());
            if (!args.noCoreIROpt && !hugeSourceForCoreIR) {
                core_ir::PipelineOptions pipelineOptions;
                pipelineOptions.enableVectorize = args.experimentalCoreIR;
                pipelineOptions.enableBetaMatrixRmw = args.betaMatrixRmw;
                core_ir::runCoreIROptimizations(*mod, pipelineOptions);
            }
            if (std::getenv("COREIR_DUMP")) {
                core_ir::printModule(std::cerr, *mod);
            }
            bool enableGenericFloatFusion = false;
            bool enableGenericFastFftOps = true;
            bool enableGenericFastTransposeOps = true;
            core_ir::IRToAArch64 irCG(
                irAsm,
                args.betaFloatFusion || enableGenericFloatFusion,
                args.betaFastFftOps || enableGenericFastFftOps,
                args.betaFastTransposeOps || enableGenericFastTransposeOps);
            irCG.generate(mod.get());
            std::string asmStr = irAsm.str();
            if (args.optimize)
                asmStr = rewrite::applyA64Peephole(asmStr);
            *outStream << asmStr;
        } else {
            // Phase 1 path: keep the direct backend for non-optimized builds.
            AArch64CodeGen cg(*outStream, args.optimize);
            cg.generate(cu.get());
        }

        return 0;
    } catch (const std::exception& ex) {
        std::cerr << "Error: " << ex.what() << "\n";
        return 1;
    }
}
