cmake_minimum_required(VERSION 3.20)
project(Compiler2026ARM C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

add_compile_options(-Wall -Wextra -O2)

set(COMPILER_SOURCES
    src/main.cpp
    src/frontend/lexer.cpp
    src/frontend/parser.cpp
    src/backend/aarch64_codegen.cpp
    src/core_ir/ir/core_ir.cpp
    src/core_ir/lowering/ast_to_ir.cpp
    src/core_ir/passes/passes.cpp
    src/core_ir/backend/ir_to_aarch64.cpp
    # analysis/
    src/analysis/dominators.cpp
    src/analysis/loop_info.cpp
    src/analysis/cfg_utils.cpp
    src/analysis/function_analysis.cpp
    src/analysis/liveness.cpp
    src/analysis/induction_var.cpp
    # hir/
    src/hir/array_recurrence.cpp
    src/hir/tail_recursion.cpp
    src/hir/vectorize.cpp
    # rewrite/
    src/rewrite/ir_rewrite.cpp
    src/rewrite/bit_patterns.cpp
    src/rewrite/a64_peephole.cpp
    src/rewrite/repeated_reduction.cpp
)

add_executable(compiler ${COMPILER_SOURCES})
target_include_directories(compiler PRIVATE
    src
    src/frontend
    src/backend
)

find_program(AARCH64_GCC aarch64-linux-gnu-gcc REQUIRED)
find_program(AARCH64_AR aarch64-linux-gnu-ar REQUIRED)

set(RUNTIME_OBJ "${CMAKE_BINARY_DIR}/libsysy_runtime.o")
set(RUNTIME_LIB "${CMAKE_BINARY_DIR}/libsysy_runtime.a")

add_custom_command(
    OUTPUT "${RUNTIME_LIB}"
    BYPRODUCTS "${RUNTIME_OBJ}"
    COMMAND "${AARCH64_GCC}" -march=armv8-a
            -c "${CMAKE_CURRENT_SOURCE_DIR}/lib/sysy_runtime.c"
            -o "${RUNTIME_OBJ}"
    COMMAND "${AARCH64_AR}" rcs "${RUNTIME_LIB}" "${RUNTIME_OBJ}"
    DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/lib/sysy_runtime.c"
    VERBATIM
)

add_custom_target(sysy_runtime ALL DEPENDS "${RUNTIME_LIB}")
add_dependencies(compiler sysy_runtime)
