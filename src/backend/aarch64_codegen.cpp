#include "aarch64_codegen.h"

#include <algorithm>
#include <cstring>
#include <stdexcept>

static uint32_t floatBits(float value) {
    uint32_t bits = 0;
    std::memcpy(&bits, &value, sizeof(bits));
    return bits;
}

AArch64CodeGen::AArch64CodeGen(std::ostream& out, bool optimize)
    : out_(out), optimize_(optimize) {}

void AArch64CodeGen::pushScope() { scopes_.push_back({}); }

void AArch64CodeGen::popScope() { scopes_.pop_back(); }

Symbol* AArch64CodeGen::lookupSym(const std::string& name) {
    for (int i = static_cast<int>(scopes_.size()) - 1; i >= 0; --i) {
        auto it = scopes_[i].find(name);
        if (it != scopes_[i].end()) return &it->second;
    }
    auto it = globals_.find(name);
    if (it != globals_.end()) return &it->second;
    return nullptr;
}

void AArch64CodeGen::addSym(Symbol sym) {
    if (scopes_.empty()) globals_[sym.name] = std::move(sym);
    else scopes_.back()[sym.name] = std::move(sym);
}

std::string AArch64CodeGen::newLabel(const std::string& prefix) {
    return prefix + std::to_string(labelCnt_++);
}

void AArch64CodeGen::emit(const std::string& s) {
    out_ << "  " << s << "\n";
}

void AArch64CodeGen::emitLabel(const std::string& label) {
    out_ << label << ":\n";
}

int AArch64CodeGen::alignTo(int value, int align) {
    if (align <= 1) return value;
    int rem = value % align;
    return rem == 0 ? value : value + (align - rem);
}

int AArch64CodeGen::allocLocal(int bytes, int align) {
    nextOffset_ -= bytes;
    int rem = (-nextOffset_) % align;
    if (rem != 0) nextOffset_ -= align - rem;
    return nextOffset_;
}

int AArch64CodeGen::allocSizeForType(const SysType& type, bool asParam) const {
    if (asParam && type.isArray()) return 8;
    if (type.isArray()) return type.totalElems() * 4;
    return 4;
}

int AArch64CodeGen::allocAlignForType(const SysType& type, bool asParam) const {
    return (asParam && type.isArray()) ? 8 : 4;
}

void AArch64CodeGen::loadImm(const std::string& reg, int64_t value) {
    if (value >= 0 && value <= 65535) {
        emit("mov " + reg + ", #" + std::to_string(value));
    } else {
        emit("ldr " + reg + ", =" + std::to_string(value));
    }
}

void AArch64CodeGen::emitAddrAdd(const std::string& dst,
                                 const std::string& base,
                                 int offset) {
    if (offset == 0) {
        if (dst != base) emit("mov " + dst + ", " + base);
        return;
    }
    if (offset > 0 && offset <= 4095) {
        emit("add " + dst + ", " + base + ", #" + std::to_string(offset));
        return;
    }
    if (offset < 0 && -offset <= 4095) {
        emit("sub " + dst + ", " + base + ", #" + std::to_string(-offset));
        return;
    }
    loadImm("x17", offset < 0 ? -static_cast<int64_t>(offset) : offset);
    emit(std::string(offset < 0 ? "sub " : "add ") + dst + ", " + base + ", x17");
}

void AArch64CodeGen::emitLoadGlobalAddr(const std::string& reg,
                                        const std::string& sym) {
    emit("adrp " + reg + ", " + sym);
    emit("add  " + reg + ", " + reg + ", :lo12:" + sym);
}

void AArch64CodeGen::emitLdr32(const std::string& reg,
                               const std::string& base,
                               int offset) {
    emitAddrAdd("x16", base, offset);
    emit("ldr " + reg + ", [x16]");
}

void AArch64CodeGen::emitStr32(const std::string& reg,
                               const std::string& base,
                               int offset) {
    emitAddrAdd("x16", base, offset);
    emit("str " + reg + ", [x16]");
}

void AArch64CodeGen::emitLdr64(const std::string& reg,
                               const std::string& base,
                               int offset) {
    emitAddrAdd("x16", base, offset);
    emit("ldr " + reg + ", [x16]");
}

void AArch64CodeGen::emitStr64(const std::string& reg,
                               const std::string& base,
                               int offset) {
    emitAddrAdd("x16", base, offset);
    emit("str " + reg + ", [x16]");
}

void AArch64CodeGen::emitLdrFloat(const std::string& reg,
                                  const std::string& base,
                                  int offset) {
    emitAddrAdd("x16", base, offset);
    emit("ldr " + reg + ", [x16]");
}

void AArch64CodeGen::emitStrFloat(const std::string& reg,
                                  const std::string& base,
                                  int offset) {
    emitAddrAdd("x16", base, offset);
    emit("str " + reg + ", [x16]");
}

void AArch64CodeGen::normalizeCond(BaseType type) {
    if (type == BaseType::Float) {
        emit("fcmp s0, #0.0");
        emit("cset w0, ne");
    } else if (type == BaseType::Int) {
        emit("cmp  w0, #0");
        emit("cset w0, ne");
    } else {
        throw std::runtime_error("void expression cannot be used as condition");
    }
}

void AArch64CodeGen::intToFloat() {
    emit("scvtf s0, w0");
}

void AArch64CodeGen::floatToInt() {
    emit("fcvtzs w0, s0");
}

void AArch64CodeGen::loadFloatConst(float value) {
    loadImm("w0", static_cast<uint32_t>(floatBits(value)));
    emit("fmov s0, w0");
}

int32_t AArch64CodeGen::evalConstInt(Expr* e) {
    if (auto* x = dynamic_cast<IntLitExpr*>(e)) return x->val;
    if (auto* x = dynamic_cast<FloatLitExpr*>(e)) return static_cast<int32_t>(x->val);
    if (auto* x = dynamic_cast<UnaryExpr*>(e)) {
        int32_t v = evalConstInt(x->operand.get());
        if (x->op == '-') return -v;
        if (x->op == '!') return !v;
        return v;
    }
    if (auto* x = dynamic_cast<BinaryExpr*>(e)) {
        int32_t l = evalConstInt(x->lhs.get());
        int32_t r = evalConstInt(x->rhs.get());
        if (x->op == "+") return l + r;
        if (x->op == "-") return l - r;
        if (x->op == "*") return l * r;
        if (x->op == "/") return r ? l / r : 0;
        if (x->op == "%") return r ? l % r : 0;
        if (x->op == "<") return l < r;
        if (x->op == "<=") return l <= r;
        if (x->op == ">") return l > r;
        if (x->op == ">=") return l >= r;
        if (x->op == "==") return l == r;
        if (x->op == "!=") return l != r;
        if (x->op == "&&") return l && r;
        if (x->op == "||") return l || r;
    }
    if (auto* x = dynamic_cast<LValExpr*>(e)) {
        Symbol* sym = lookupSym(x->name);
        if (sym && sym->isConst) {
            if (x->indices.empty() && sym->constInt.has_value()) return *sym->constInt;
            if (!x->indices.empty() && !sym->constIntArr.empty()) {
                int idx = evalConstInt(x->indices[0].get());
                if (idx >= 0 && idx < static_cast<int>(sym->constIntArr.size()))
                    return sym->constIntArr[idx];
            }
        }
    }
    throw std::runtime_error("not a compile-time integer constant");
}

float AArch64CodeGen::evalConstFloat(Expr* e) {
    if (auto* x = dynamic_cast<FloatLitExpr*>(e)) return x->val;
    if (auto* x = dynamic_cast<IntLitExpr*>(e)) return static_cast<float>(x->val);
    if (auto* x = dynamic_cast<UnaryExpr*>(e)) {
        float v = evalConstFloat(x->operand.get());
        return x->op == '-' ? -v : v;
    }
    if (auto* x = dynamic_cast<BinaryExpr*>(e)) {
        float l = evalConstFloat(x->lhs.get());
        float r = evalConstFloat(x->rhs.get());
        if (x->op == "+") return l + r;
        if (x->op == "-") return l - r;
        if (x->op == "*") return l * r;
        if (x->op == "/") return l / r;
    }
    if (auto* x = dynamic_cast<LValExpr*>(e)) {
        Symbol* sym = lookupSym(x->name);
        if (sym && sym->isConst && sym->constFloat.has_value() && x->indices.empty())
            return *sym->constFloat;
    }
    return static_cast<float>(evalConstInt(e));
}

void AArch64CodeGen::emitIntBinop(const std::string& op) {
    if (op == "+") emit("add w0, w1, w0");
    else if (op == "-") emit("sub w0, w1, w0");
    else if (op == "*") emit("mul w0, w1, w0");
    else if (op == "/") emit("sdiv w0, w1, w0");
    else if (op == "%") {
        emit("sdiv w2, w1, w0");
        emit("msub w0, w2, w0, w1");
    } else {
        throw std::runtime_error("unknown integer binary op: " + op);
    }
}

void AArch64CodeGen::emitFloatBinop(const std::string& op) {
    if (op == "+") emit("fadd s0, s1, s0");
    else if (op == "-") emit("fsub s0, s1, s0");
    else if (op == "*") emit("fmul s0, s1, s0");
    else if (op == "/") emit("fdiv s0, s1, s0");
    else throw std::runtime_error("unknown float binary op: " + op);
}

void AArch64CodeGen::emitIntCmp(const std::string& op) {
    emit("cmp  w1, w0");
    if (op == "==") emit("cset w0, eq");
    else if (op == "!=") emit("cset w0, ne");
    else if (op == "<") emit("cset w0, lt");
    else if (op == "<=") emit("cset w0, le");
    else if (op == ">") emit("cset w0, gt");
    else if (op == ">=") emit("cset w0, ge");
    else throw std::runtime_error("unknown integer compare op: " + op);
}

void AArch64CodeGen::emitFloatCmp(const std::string& op) {
    emit("fcmp s1, s0");
    if (op == "==") emit("cset w0, eq");
    else if (op == "!=") emit("cset w0, ne");
    else if (op == "<") emit("cset w0, lt");
    else if (op == "<=") emit("cset w0, le");
    else if (op == ">") emit("cset w0, gt");
    else if (op == ">=") emit("cset w0, ge");
    else throw std::runtime_error("unknown float compare op: " + op);
}

void AArch64CodeGen::generate(CompUnit* cu) {
    out_ << "  .arch armv8-a\n";
    out_ << "  .file \"program.sy\"\n\n";

    auto addBuiltin = [&](const std::string& name, BaseType ret,
                          std::vector<ParamInfo> params = {}) {
        funcRetTypes_[name] = ret;
        funcParamTypes_[name] = std::move(params);
    };
    addBuiltin("getint", BaseType::Int);
    addBuiltin("getch", BaseType::Int);
    addBuiltin("getarray", BaseType::Int, {{BaseType::Int, true}});
    addBuiltin("putint", BaseType::Void, {{BaseType::Int, false}});
    addBuiltin("putch", BaseType::Void, {{BaseType::Int, false}});
    addBuiltin("putarray", BaseType::Void, {{BaseType::Int, false}, {BaseType::Int, true}});
    addBuiltin("getfloat", BaseType::Float);
    addBuiltin("getfarray", BaseType::Int, {{BaseType::Float, true}});
    addBuiltin("putfloat", BaseType::Void, {{BaseType::Float, false}});
    addBuiltin("putfarray", BaseType::Void, {{BaseType::Int, false}, {BaseType::Float, true}});

    for (auto& item : cu->items) {
        if (item.kind != CompUnit::Item::Kind::FuncDef) continue;
        funcRetTypes_[item.func->name] = item.func->retType.base;
        std::vector<ParamInfo> params;
        for (auto& p : item.func->params)
            params.push_back({p->type.base, p->type.isArray()});
        funcParamTypes_[item.func->name] = std::move(params);
    }

    for (auto& item : cu->items)
        if (item.kind == CompUnit::Item::Kind::GlobalDecl)
            genGlobal(item.decl.get());

    out_ << "\n  .text\n";
    for (auto& item : cu->items)
        if (item.kind == CompUnit::Item::Kind::FuncDef)
            genFunc(item.func.get());
}

void AArch64CodeGen::genGlobal(DeclStmt* decl) {
    for (auto& def : decl->defs) {
        Symbol sym;
        sym.name = def->name;
        sym.type = def->type;
        sym.type.base = decl->baseType;
        sym.isConst = decl->isConst;
        sym.isGlobal = true;

        if (decl->isConst && !def->type.isArray()) {
            auto* sc = dynamic_cast<ScalarInit*>(def->initVal.get());
            if (decl->baseType == BaseType::Int)
                sym.constInt = evalConstInt(sc->expr.get());
            else
                sym.constFloat = evalConstFloat(sc->expr.get());
            globals_[sym.name] = sym;
            continue;
        }

        int totalElems = def->type.isArray() ? def->type.totalElems() : 1;
        int bytes = totalElems * 4;

        bool emptyAggregateInit = false;
        if (auto* agg = dynamic_cast<AggregateInit*>(def->initVal.get()))
            emptyAggregateInit = agg->items.empty();

        if (!def->initVal || emptyAggregateInit) {
            out_ << "\n  .bss\n  .global " << def->name << "\n";
            out_ << "  .align 2\n" << def->name << ":\n";
            out_ << "  .zero " << bytes << "\n";
        } else {
            out_ << "\n  .data\n  .global " << def->name << "\n";
            out_ << "  .align 2\n" << def->name << ":\n";
            int idx = 0;
            emitGlobalData(sym, def->initVal.get(), idx, totalElems, 0);
            while (idx < totalElems) {
                out_ << "  .word 0\n";
                ++idx;
            }
        }
        globals_[sym.name] = sym;
    }
}

void AArch64CodeGen::emitGlobalData(const Symbol& sym,
                                    InitVal* init,
                                    int& idx,
                                    int total,
                                    int depth) {
    if (auto* sc = dynamic_cast<ScalarInit*>(init)) {
        if (idx >= total) return;
        if (sym.type.base == BaseType::Float) {
            float value = 0.0f;
            try { value = evalConstFloat(sc->expr.get()); } catch (...) {}
            out_ << "  .word " << floatBits(value) << "\n";
        } else {
            int32_t value = 0;
            try { value = evalConstInt(sc->expr.get()); } catch (...) {}
            out_ << "  .word " << value << "\n";
        }
        ++idx;
        return;
    }

    if (auto* agg = dynamic_cast<AggregateInit*>(init)) {
        const auto& dims = sym.type.dims;
        int subSize = 1;
        for (int d = depth + 1; d < static_cast<int>(dims.size()); ++d)
            if (dims[d] > 0) subSize *= dims[d];

        for (auto& item : agg->items) {
            if (auto* nested = dynamic_cast<AggregateInit*>(item.get())) {
                if (subSize > 1 && idx % subSize != 0) {
                    int alignedIdx = (idx / subSize + 1) * subSize;
                    while (idx < alignedIdx && idx < total) {
                        out_ << "  .word 0\n";
                        ++idx;
                    }
                }
                int baseIdx = idx;
                emitGlobalData(sym, nested, idx, total, depth + 1);
                if (subSize > 1) {
                    int endIdx = baseIdx / subSize * subSize + subSize;
                    while (idx < endIdx && idx < total) {
                        out_ << "  .word 0\n";
                        ++idx;
                    }
                    if (idx < endIdx) idx = endIdx;
                }
            } else {
                emitGlobalData(sym, item.get(), idx, total, depth + 1);
            }
        }
    }
}

void AArch64CodeGen::genFunc(FuncDef* func) {
    curRetType_ = func->retType;
    breakLabel_.clear();
    continueLabel_.clear();
    nextOffset_ = 0;

    pushScope();
    std::vector<Symbol> paramSyms;
    for (auto& p : func->params) {
        Symbol sym;
        sym.name = p->name;
        sym.type = p->type;
        sym.isParam = true;
        sym.fpOffset = allocLocal(allocSizeForType(p->type, true),
                                  allocAlignForType(p->type, true));
        paramSyms.push_back(sym);
    }

    int savedNextOff = nextOffset_;
    scanDecls(func->body.get(), nextOffset_);
    frameLocalSize_ = alignTo(-nextOffset_, 16);
    nextOffset_ = savedNextOff;

    for (auto& sym : paramSyms) addSym(sym);

    out_ << "\n  .global " << func->name << "\n";
    out_ << "  .type " << func->name << ", %function\n";
    emitLabel(func->name);

    emit("stp x29, x30, [sp, #-16]!");
    emit("mov x29, sp");
    if (frameLocalSize_ > 0) {
        if (frameLocalSize_ <= 4095)
            emit("sub sp, sp, #" + std::to_string(frameLocalSize_));
        else {
            loadImm("x16", frameLocalSize_);
            emit("sub sp, sp, x16");
        }
    }

    int intArgReg = 0;
    int floatArgReg = 0;
    int extraSlot = 0;
    for (auto& p : func->params) {
        Symbol* psym = lookupSym(p->name);
        bool isFloatParam = !p->type.isArray() && p->type.base == BaseType::Float;
        bool isExtra = isFloatParam ? (floatArgReg >= 8) : (intArgReg >= 8);

        if (!isExtra) {
            if (p->type.isArray()) {
                emitStr64("x" + std::to_string(intArgReg++), "x29", psym->fpOffset);
            } else if (isFloatParam) {
                emitStrFloat("s" + std::to_string(floatArgReg++), "x29", psym->fpOffset);
            } else {
                emitStr32("w" + std::to_string(intArgReg++), "x29", psym->fpOffset);
            }
        } else {
            int stackOff = 16 + extraSlot * 8;
            if (p->type.isArray()) {
                emitLdr64("x9", "x29", stackOff);
                emitStr64("x9", "x29", psym->fpOffset);
            } else if (isFloatParam) {
                emitLdrFloat("s16", "x29", stackOff);
                emitStrFloat("s16", "x29", psym->fpOffset);
            } else {
                emitLdr32("w9", "x29", stackOff);
                emitStr32("w9", "x29", psym->fpOffset);
            }
            ++extraSlot;
        }
    }

    curRetLabel_ = newLabel(".Lret_" + func->name + "_");
    genBlock(func->body.get());

    if (func->retType.base == BaseType::Float) {
        emit("fmov s0, wzr");
    } else if (func->retType.base == BaseType::Int) {
        emit("mov w0, #0");
    }

    emitLabel(curRetLabel_);
    emit("mov sp, x29");
    emit("ldp x29, x30, [sp], #16");
    emit("ret");
    out_ << "  .size " << func->name << ", .-" << func->name << "\n";

    popScope();
}

void AArch64CodeGen::scanDecls(BlockStmt* block, int& offset) {
    for (auto& item : block->items) {
        if (item.kind == BlockStmt::Item::Kind::Decl) {
            for (auto& def : item.decl->defs) {
                if (item.decl->isConst && !def->type.isArray()) continue;
                int size = allocSizeForType(def->type, false);
                int align = allocAlignForType(def->type, false);
                offset -= size;
                int rem = (-offset) % align;
                if (rem != 0) offset -= align - rem;
            }
        } else {
            scanStmt(item.stmt.get(), offset);
        }
    }
}

void AArch64CodeGen::scanStmt(Stmt* stmt, int& offset) {
    if (auto* b = dynamic_cast<BlockStmt*>(stmt)) {
        scanDecls(b, offset);
    } else if (auto* ifs = dynamic_cast<IfStmt*>(stmt)) {
        scanStmt(ifs->thenBranch.get(), offset);
        if (ifs->elseBranch) scanStmt(ifs->elseBranch.get(), offset);
    } else if (auto* ws = dynamic_cast<WhileStmt*>(stmt)) {
        scanStmt(ws->body.get(), offset);
    }
}

void AArch64CodeGen::genBlock(BlockStmt* block) {
    pushScope();
    for (auto& item : block->items) {
        if (item.kind == BlockStmt::Item::Kind::Decl)
            genDecl(item.decl.get());
        else
            genStmt(item.stmt.get());
    }
    popScope();
}

void AArch64CodeGen::genDecl(DeclStmt* decl) {
    for (auto& def : decl->defs) {
        Symbol sym;
        sym.name = def->name;
        sym.type = def->type;
        sym.type.base = decl->baseType;
        sym.isConst = decl->isConst;

        if (decl->isConst && !def->type.isArray()) {
            auto* sc = dynamic_cast<ScalarInit*>(def->initVal.get());
            if (decl->baseType == BaseType::Int)
                sym.constInt = evalConstInt(sc->expr.get());
            else
                sym.constFloat = evalConstFloat(sc->expr.get());
            addSym(sym);
            continue;
        }

        sym.fpOffset = allocLocal(allocSizeForType(sym.type, false),
                                  allocAlignForType(sym.type, false));
        addSym(sym);

        if (def->initVal) {
            Symbol* stored = lookupSym(def->name);
            genLocalInit(*stored, def->initVal.get());
        }
    }
}

void AArch64CodeGen::genLocalInit(Symbol& sym, InitVal* init) {
    if (!sym.type.isArray()) {
        auto* sc = dynamic_cast<ScalarInit*>(init);
        BaseType rt = genExpr(sc->expr.get());
        if (sym.type.base == BaseType::Float) {
            if (rt == BaseType::Int) intToFloat();
            emitStrFloat("s0", "x29", sym.fpOffset);
        } else {
            if (rt == BaseType::Float) floatToInt();
            emitStr32("w0", "x29", sym.fpOffset);
        }
        return;
    }

    int total = sym.type.totalElems();
    if (total <= 8) {
        for (int i = 0; i < total; ++i)
            emitStr32("wzr", "x29", sym.fpOffset + i * 4);
    } else {
        emitAddrAdd("x9", "x29", sym.fpOffset);
        loadImm("x10", static_cast<int64_t>(total) * 4);
        emit("add x10, x9, x10");
        std::string loop = newLabel(".Lzero_");
        emitLabel(loop);
        emit("str wzr, [x9], #4");
        emit("cmp x9, x10");
        emit("b.lt " + loop);
    }

    if (auto* agg = dynamic_cast<AggregateInit*>(init)) {
        int idx = 0;
        genArrayInit(sym, agg, idx, 0);
    }
}

void AArch64CodeGen::genArrayInit(Symbol& sym,
                                  AggregateInit* agg,
                                  int& elemIdx,
                                  int depth) {
    const auto& dims = sym.type.dims;
    int subSize = 1;
    for (int d = depth + 1; d < static_cast<int>(dims.size()); ++d)
        if (dims[d] > 0) subSize *= dims[d];

    for (auto& item : agg->items) {
        if (auto* nested = dynamic_cast<AggregateInit*>(item.get())) {
            if (subSize > 1 && elemIdx % subSize != 0)
                elemIdx = (elemIdx / subSize + 1) * subSize;
            int baseIdx = elemIdx;
            genArrayInit(sym, nested, elemIdx, depth + 1);
            if (subSize > 1)
                elemIdx = baseIdx / subSize * subSize + subSize;
        } else if (auto* sc = dynamic_cast<ScalarInit*>(item.get())) {
            int byteOff = sym.fpOffset + elemIdx * 4;
            BaseType rt = genExpr(sc->expr.get());
            if (sym.type.base == BaseType::Float) {
                if (rt == BaseType::Int) intToFloat();
                emitStrFloat("s0", "x29", byteOff);
            } else {
                if (rt == BaseType::Float) floatToInt();
                emitStr32("w0", "x29", byteOff);
            }
            ++elemIdx;
        }
    }
}

void AArch64CodeGen::genStmt(Stmt* stmt) {
    if (auto* b = dynamic_cast<BlockStmt*>(stmt)) {
        genBlock(b);
        return;
    }

    if (auto* as = dynamic_cast<AssignStmt*>(stmt)) {
        BaseType rt = genExpr(as->rhs.get());
        emit("sub sp, sp, #16");
        if (rt == BaseType::Float) emitStrFloat("s0", "sp", 0);
        else emitStr32("w0", "sp", 0);

        auto* lv = dynamic_cast<LValExpr*>(as->lval.get());
        Symbol* sym = lookupSym(lv->name);
        if (!sym) throw std::runtime_error("undefined: " + lv->name);

        bool hasIdx = !lv->indices.empty();
        if (hasIdx) {
            genLValAddr(lv);
            emit("mov x2, x0");
        }

        if (rt == BaseType::Float) {
            emitLdrFloat("s1", "sp", 0);
            emit("add sp, sp, #16");
            if (hasIdx) {
                if (sym->type.base == BaseType::Float) emitStrFloat("s1", "x2", 0);
                else {
                    emit("fcvtzs w9, s1");
                    emitStr32("w9", "x2", 0);
                }
            } else if (sym->isGlobal) {
                emitLoadGlobalAddr("x2", sym->name);
                if (sym->type.base == BaseType::Float) emitStrFloat("s1", "x2", 0);
                else {
                    emit("fcvtzs w9, s1");
                    emitStr32("w9", "x2", 0);
                }
            } else {
                if (sym->type.base == BaseType::Float) emitStrFloat("s1", "x29", sym->fpOffset);
                else {
                    emit("fcvtzs w9, s1");
                    emitStr32("w9", "x29", sym->fpOffset);
                }
            }
        } else {
            emitLdr32("w1", "sp", 0);
            emit("add sp, sp, #16");
            if (hasIdx) {
                if (sym->type.base == BaseType::Float) {
                    emit("scvtf s0, w1");
                    emitStrFloat("s0", "x2", 0);
                } else {
                    emitStr32("w1", "x2", 0);
                }
            } else if (sym->isGlobal) {
                emitLoadGlobalAddr("x2", sym->name);
                if (sym->type.base == BaseType::Float) {
                    emit("scvtf s0, w1");
                    emitStrFloat("s0", "x2", 0);
                } else {
                    emitStr32("w1", "x2", 0);
                }
            } else {
                if (sym->type.base == BaseType::Float) {
                    emit("scvtf s0, w1");
                    emitStrFloat("s0", "x29", sym->fpOffset);
                } else {
                    emitStr32("w1", "x29", sym->fpOffset);
                }
            }
        }
        return;
    }

    if (auto* es = dynamic_cast<ExprStmt*>(stmt)) {
        if (es->expr) genExpr(es->expr.get());
        return;
    }

    if (auto* ifs = dynamic_cast<IfStmt*>(stmt)) {
        std::string elseL = newLabel(".Lelse");
        std::string endL = newLabel(".Lend_if");
        BaseType condTy = genExpr(ifs->cond.get());
        normalizeCond(condTy);
        emit("cbz w0, " + elseL);
        genStmt(ifs->thenBranch.get());
        if (ifs->elseBranch) emit("b " + endL);
        emitLabel(elseL);
        if (ifs->elseBranch) {
            genStmt(ifs->elseBranch.get());
            emitLabel(endL);
        }
        return;
    }

    if (auto* ws = dynamic_cast<WhileStmt*>(stmt)) {
        std::string condL = newLabel(".Lwcond");
        std::string endL = newLabel(".Lwend");
        auto oldBreak = breakLabel_;
        auto oldContinue = continueLabel_;
        breakLabel_ = endL;
        continueLabel_ = condL;
        emitLabel(condL);
        BaseType condTy = genExpr(ws->cond.get());
        normalizeCond(condTy);
        emit("cbz w0, " + endL);
        genStmt(ws->body.get());
        emit("b " + condL);
        emitLabel(endL);
        breakLabel_ = oldBreak;
        continueLabel_ = oldContinue;
        return;
    }

    if (dynamic_cast<BreakStmt*>(stmt)) {
        if (breakLabel_.empty()) throw std::runtime_error("break outside loop");
        emit("b " + breakLabel_);
        return;
    }

    if (dynamic_cast<ContinueStmt*>(stmt)) {
        if (continueLabel_.empty()) throw std::runtime_error("continue outside loop");
        emit("b " + continueLabel_);
        return;
    }

    if (auto* ret = dynamic_cast<ReturnStmt*>(stmt)) {
        if (ret->val) {
            BaseType rt = genExpr(ret->val.get());
            if (curRetType_.base == BaseType::Float && rt == BaseType::Int) intToFloat();
            else if (curRetType_.base == BaseType::Int && rt == BaseType::Float) floatToInt();
        }
        emit("b " + curRetLabel_);
        return;
    }

    throw std::runtime_error("unknown statement type");
}

BaseType AArch64CodeGen::genExpr(Expr* expr) {
    if (auto* x = dynamic_cast<IntLitExpr*>(expr)) {
        loadImm("w0", x->val);
        return BaseType::Int;
    }
    if (auto* x = dynamic_cast<FloatLitExpr*>(expr)) {
        loadFloatConst(x->val);
        return BaseType::Float;
    }
    if (auto* x = dynamic_cast<LValExpr*>(expr)) return genLValLoad(x);
    if (auto* x = dynamic_cast<CallExpr*>(expr)) return genCall(x);
    if (auto* x = dynamic_cast<UnaryExpr*>(expr)) return genUnary(x);
    if (auto* x = dynamic_cast<BinaryExpr*>(expr)) return genBinary(x);
    if (auto* x = dynamic_cast<CastExpr*>(expr)) {
        BaseType rt = genExpr(x->operand.get());
        if (x->targetType.base == BaseType::Float && rt == BaseType::Int) intToFloat();
        else if (x->targetType.base == BaseType::Int && rt == BaseType::Float) floatToInt();
        return x->targetType.base;
    }
    throw std::runtime_error("unknown expression type");
}

BaseType AArch64CodeGen::genBinary(BinaryExpr* expr) {
    if (expr->op == "&&") return genLogicalAnd(expr);
    if (expr->op == "||") return genLogicalOr(expr);

    BaseType lt = genExpr(expr->lhs.get());
    emit("sub sp, sp, #16");
    if (lt == BaseType::Float) emitStrFloat("s0", "sp", 0);
    else emitStr32("w0", "sp", 0);

    BaseType rt = genExpr(expr->rhs.get());
    bool isFloat = (lt == BaseType::Float || rt == BaseType::Float);

    if (isFloat) {
        if (rt == BaseType::Int) intToFloat();
        if (lt == BaseType::Float) {
            emitLdrFloat("s1", "sp", 0);
        } else {
            emitLdr32("w1", "sp", 0);
            emit("scvtf s1, w1");
        }
        emit("add sp, sp, #16");
        if (expr->op == "+" || expr->op == "-" || expr->op == "*" || expr->op == "/") {
            emitFloatBinop(expr->op);
            return BaseType::Float;
        }
        emitFloatCmp(expr->op);
        return BaseType::Int;
    }

    emitLdr32("w1", "sp", 0);
    emit("add sp, sp, #16");
    if (expr->op == "+" || expr->op == "-" || expr->op == "*" ||
        expr->op == "/" || expr->op == "%") {
        emitIntBinop(expr->op);
        return BaseType::Int;
    }
    emitIntCmp(expr->op);
    return BaseType::Int;
}

BaseType AArch64CodeGen::genLogicalAnd(BinaryExpr* expr) {
    std::string falseL = newLabel(".Land_f");
    std::string endL = newLabel(".Land_e");
    BaseType lt = genExpr(expr->lhs.get());
    normalizeCond(lt);
    emit("cbz w0, " + falseL);
    BaseType rt = genExpr(expr->rhs.get());
    normalizeCond(rt);
    emit("cbz w0, " + falseL);
    emit("mov w0, #1");
    emit("b " + endL);
    emitLabel(falseL);
    emit("mov w0, #0");
    emitLabel(endL);
    return BaseType::Int;
}

BaseType AArch64CodeGen::genLogicalOr(BinaryExpr* expr) {
    std::string trueL = newLabel(".Lor_t");
    std::string endL = newLabel(".Lor_e");
    BaseType lt = genExpr(expr->lhs.get());
    normalizeCond(lt);
    emit("cbnz w0, " + trueL);
    BaseType rt = genExpr(expr->rhs.get());
    normalizeCond(rt);
    emit("cbnz w0, " + trueL);
    emit("mov w0, #0");
    emit("b " + endL);
    emitLabel(trueL);
    emit("mov w0, #1");
    emitLabel(endL);
    return BaseType::Int;
}

BaseType AArch64CodeGen::genUnary(UnaryExpr* expr) {
    BaseType type = genExpr(expr->operand.get());
    if (expr->op == '+') return type;
    if (expr->op == '-') {
        if (type == BaseType::Float) emit("fneg s0, s0");
        else emit("neg w0, w0");
        return type;
    }
    if (expr->op == '!') {
        normalizeCond(type);
        emit("eor w0, w0, #1");
        return BaseType::Int;
    }
    return type;
}

BaseType AArch64CodeGen::genLValAddr(LValExpr* lv) {
    Symbol* sym = lookupSym(lv->name);
    if (!sym) throw std::runtime_error("undefined: " + lv->name);

    if (lv->indices.empty()) {
        if (sym->isGlobal) emitLoadGlobalAddr("x0", sym->name);
        else if (sym->isParam && sym->type.isArray()) emitLdr64("x0", "x29", sym->fpOffset);
        else emitAddrAdd("x0", "x29", sym->fpOffset);
        return sym->type.base;
    }

    if (sym->isGlobal) emitLoadGlobalAddr("x0", sym->name);
    else if (sym->isParam && sym->type.isArray()) emitLdr64("x0", "x29", sym->fpOffset);
    else emitAddrAdd("x0", "x29", sym->fpOffset);

    const auto& dims = sym->type.dims;
    int ndim = static_cast<int>(lv->indices.size());
    for (int d = 0; d < ndim; ++d) {
        int stride = 4;
        for (int k = d + 1; k < static_cast<int>(dims.size()); ++k)
            if (dims[k] > 0) stride *= dims[k];

        emit("sub sp, sp, #16");
        emitStr64("x0", "sp", 0);

        genExpr(lv->indices[d].get());
        emit("sxtw x0, w0");
        if (stride != 1) {
            loadImm("x9", stride);
            emit("mul x0, x0, x9");
        }

        emitLdr64("x1", "sp", 0);
        emit("add sp, sp, #16");
        emit("add x0, x1, x0");
    }
    return sym->type.base;
}

BaseType AArch64CodeGen::genLValLoad(LValExpr* lv) {
    Symbol* sym = lookupSym(lv->name);
    if (!sym) throw std::runtime_error("undefined: " + lv->name);

    if (sym->isConst && lv->indices.empty()) {
        if (sym->constInt.has_value()) {
            loadImm("w0", *sym->constInt);
            return BaseType::Int;
        }
        if (sym->constFloat.has_value()) {
            loadFloatConst(*sym->constFloat);
            return BaseType::Float;
        }
    }

    if (lv->indices.empty() && sym->type.isArray()) {
        if (sym->isGlobal) emitLoadGlobalAddr("x0", sym->name);
        else if (sym->isParam && sym->type.isArray()) emitLdr64("x0", "x29", sym->fpOffset);
        else emitAddrAdd("x0", "x29", sym->fpOffset);
        return BaseType::Int;
    }

    if (!lv->indices.empty()) {
        genLValAddr(lv);
        int ndims = static_cast<int>(sym->type.dims.size());
        if (static_cast<int>(lv->indices.size()) < ndims) return BaseType::Int;
        if (sym->type.base == BaseType::Float) {
            emitLdrFloat("s0", "x0", 0);
            return BaseType::Float;
        }
        emitLdr32("w0", "x0", 0);
        return BaseType::Int;
    }

    if (sym->isGlobal) {
        emitLoadGlobalAddr("x9", sym->name);
        if (sym->type.base == BaseType::Float) {
            emitLdrFloat("s0", "x9", 0);
            return BaseType::Float;
        }
        emitLdr32("w0", "x9", 0);
        return BaseType::Int;
    }

    if (sym->type.base == BaseType::Float) {
        emitLdrFloat("s0", "x29", sym->fpOffset);
        return BaseType::Float;
    }
    emitLdr32("w0", "x29", sym->fpOffset);
    return BaseType::Int;
}

BaseType AArch64CodeGen::genCall(CallExpr* expr) {
    if (expr->name == "starttime" || expr->name == "stoptime") {
        std::string runtime = expr->name == "starttime" ? "_sysy_starttime" : "_sysy_stoptime";
        loadImm("w0", expr->line);
        emit("bl " + runtime);
        return BaseType::Void;
    }

    int nArgs = static_cast<int>(expr->args.size());
    auto paramIt = funcParamTypes_.find(expr->name);
    bool hasParamInfo = paramIt != funcParamTypes_.end();

    struct ArgLoc {
        bool isFloat = false;
        bool isPointer = false;
        bool onStack = false;
        int reg = -1;
        int stackIndex = -1;
    };

    std::vector<ArgLoc> locs(nArgs);

    for (int i = nArgs - 1; i >= 0; --i) {
        bool expectedArray = false;
        BaseType expected = BaseType::Int;
        if (hasParamInfo && i < static_cast<int>(paramIt->second.size())) {
            expectedArray = paramIt->second[i].isArray;
            expected = paramIt->second[i].base;
        }

        BaseType actual = genExpr(expr->args[i].get());
        if (!expectedArray && hasParamInfo && actual != expected) {
            if (expected == BaseType::Int && actual == BaseType::Float) floatToInt();
            else if (expected == BaseType::Float && actual == BaseType::Int) intToFloat();
            actual = expected;
        }

        locs[i].isFloat = (!expectedArray && actual == BaseType::Float);
        locs[i].isPointer = expectedArray;

        emit("sub sp, sp, #16");
        if (locs[i].isFloat) emitStrFloat("s0", "sp", 0);
        else if (locs[i].isPointer) emitStr64("x0", "sp", 0);
        else emitStr32("w0", "sp", 0);
    }

    int intReg = 0;
    int floatReg = 0;
    int extraCount = 0;
    for (int i = 0; i < nArgs; ++i) {
        if (locs[i].isFloat) {
            if (floatReg < 8) locs[i].reg = floatReg++;
            else {
                locs[i].onStack = true;
                locs[i].stackIndex = extraCount++;
            }
        } else {
            if (intReg < 8) locs[i].reg = intReg++;
            else {
                locs[i].onStack = true;
                locs[i].stackIndex = extraCount++;
            }
        }
    }

    for (int i = 0; i < nArgs; ++i) {
        if (locs[i].onStack) continue;
        int srcOff = i * 16;
        if (locs[i].isFloat) emitLdrFloat("s" + std::to_string(locs[i].reg), "sp", srcOff);
        else if (locs[i].isPointer) emitLdr64("x" + std::to_string(locs[i].reg), "sp", srcOff);
        else emitLdr32("w" + std::to_string(locs[i].reg), "sp", srcOff);
    }

    for (int i = 0; i < nArgs; ++i) {
        if (!locs[i].onStack) continue;
        int srcOff = i * 16;
        int dstOff = locs[i].stackIndex * 8;
        if (locs[i].isFloat) {
            emitLdrFloat("s16", "sp", srcOff);
            emitStrFloat("s16", "sp", dstOff);
        } else if (locs[i].isPointer) {
            emitLdr64("x9", "sp", srcOff);
            emitStr64("x9", "sp", dstOff);
        } else {
            emitLdr32("w9", "sp", srcOff);
            emitStr32("w9", "sp", dstOff);
        }
    }

    emit("bl " + expr->name);

    int cleanupBytes = nArgs * 16;
    if (cleanupBytes > 0) emitAddrAdd("sp", "sp", cleanupBytes);

    auto it = funcRetTypes_.find(expr->name);
    if (it != funcRetTypes_.end()) return it->second;
    return BaseType::Int;
}

