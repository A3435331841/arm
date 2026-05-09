# 接口设计我是指队友与...

*导出时间: 2026/5/5 16:34:07*

---

### User

我准备参加编译系统设计大赛并且目标是拿到特等奖，请你详细给我一个自制编译器的方案：需要十分借鉴LLVM和MLIR，图片上有什么借鉴方法用的上的都可以借鉴。我使用C++代码编译sysy2022到arm汇编，请你根据这些写一个十分十分详细的编译器设计方案，包括：每个PASS怎么设计，可以去哪里找资料；IR如何设计，又可以去哪里找资料；四个队员之间如何分工（两个人相邻阶段的代码接口如何设计这点很重要），加上硬件基础的考虑：
第26 条 大赛指定的 ARM 架构目标程序性能基准测评实验设备为
CG-FPGA15EG，主要参数如下：
1. CPU：赛灵思XCZU15EGARMCortex-A53MPCore，4核心（2个隔
离核用于测评），L1数据缓存大小为32KB，4路组相联，L1指令缓
存大小为32KB，2路组相联。L2缓存大小为1MB，由所有核心共享，
16 路组相联。支持ARMv8-A64位指令系统，支持NEON和单精度/
双精度浮点计算。
2. 内存：4GBDDR4。
3. 操作系统：64位，Ubuntu22.04。
4. 汇编和链接器：gccversion11.2.0（Ubuntu11.2.0-19ubuntu1），编译与
链接命令：gcc-march=armv8-a（用于汇编和链接参赛队编译系统输出
的汇编代码）。
5. 编译生成的参赛队编译器可执行文件统一命名为compiler，参数如下：
功能测试：compilertestcase.sysy-S-o testcase.s
性能测试：compilertestcase.sysy-S-o testcase.s-O1
6. 为提升性能测评的计时精度，采用了 Linux CPU 隔离技术
（isolcpus=2,3），目标程序运行在操作系统的核心2和核心3上。若参赛队编译器采用了多线程优化技术，请注意与此要求相匹配。请你生成你单次输出长度上限的编译器设计流程报告方案（不允许说废话）

---

### ChatGPT

SysY2022→AArch64 编译器设计方案（竞赛特等奖目标）

一、总体架构概览
采用 三层IR + 五阶段流水线 架构，借鉴 MLIR 的多层级渐进降级（Progressive Lowering）思想：
代码源码(.sy) → [前端] → HIR → [高层优化] → MIR(SSA) → [中层优化] → LIR → [后端优化] → AArch64 .s
层级名称对标核心特征HIRHigh-level IRMLIR 高层 Dialect保留数组维度、循环结构、类型语义MIRMid-level IRLLVM IRSSA 形式、强类型、显式 CFGLIRLow-level IRLLVM MachineIR虚拟寄存器、目标指令、栈帧信息
参考文献入口：


LLVM Language Reference Manual: https://llvm.org/docs/LangRef.html


MLIR 官方文档: https://mlir.llvm.org/docs/


Engineering a Compiler (Cooper & Torczon), 2nd/3rd Edition


SSA-based Compiler Design (Springer, 2022)


LLVM 源码 llvm/lib/IR/, llvm/lib/CodeGen/, mlir/lib/Dialect/



二、IR 详细设计
2.1 HIR（High-level IR）
设计哲学：保留源语言语义信息，便于高层变换。借鉴 MLIR 的 Region/Block/Operation 三级嵌套结构。
C++// ============ HIR 核心数据结构 ============// HIR 中的类型系统enum class HIRType { Int32, Float32, Void, Array, Pointer };struct HIRArrayType {    HIRType elementType;    std::vector<int> dimensions; // 保留多维信息，如 [3][4][5]};// HIR Operation —— 借鉴 MLIR Operation 概念class HIROp {public:    enum OpKind {        // 声明        FuncDef, GlobalVarDecl, LocalVarDecl,        // 控制流（保留结构化信息）        IfElse, While, Break, Continue, Return,        // 表达式        BinaryExpr, UnaryExpr, FuncCall, ArrayAccess,        // 内存        Alloca, Load, Store,        // 常量        IntLiteral, FloatLiteral,        // 初始化列表（SysY特色）        InitList    };    OpKind kind;    HIRType resultType;    std::vector<HIROp*> operands;    std::vector<HIROp*> body;      // Region 概念：IfElse/While 的子体    std::vector<HIROp*> elseBody;  // IfElse 的 else 分支    // 元信息    std::string name;    int intVal;    float floatVal;    SourceLocation loc; // 调试用};// HIR Moduleclass HIRModule {public:    std::vector<HIROp*> globalDecls;    std::vector<HIROp*> functions;    SymbolTable globalSymTab;};
HIR 要保留的关键信息：


数组完整维度信息：SysY 中 int a[3][4]，HIR 保留 dimensions={3,4}，不在此阶段展平


循环结构化信息：While 节点保留循环体为子Region，便于后续循环分析


初始化列表语义：SysY 的 int a[2][3] = {{1,2,3},{4,5,6}} 需完整保留


常量传播所需信息：const 标记、编译期可求值标记


资料：


MLIR Toy Tutorial（完整走一遍）：https://mlir.llvm.org/docs/Tutorials/Toy/


Clang AST 设计：clang/include/clang/AST/


2.2 MIR（Mid-level IR，核心 SSA IR）
这是优化的主战场，对标 LLVM IR，采用严格 SSA 形式。
C++// ============ MIR 类型系统 ============class MIRType {public:    enum Kind { I1, I32, F32, Ptr, Void, Label, Array, Function };    Kind kind;    MIRType* pointeeType;    // Ptr 时有效    MIRType* elementType;    // Array 时有效    int arraySize;           // Array 时有效（已展平为一维）    // 工厂方法    static MIRType* getI32();    static MIRType* getF32();    static MIRType* getPtr(MIRType* pointee);    static MIRType* getArray(MIRType* elem, int size);};// ============ MIR Value 系统 (SSA 核心) ============class Value {public:    int id;                  // 唯一编号 %0, %1, ...    MIRType* type;    std::string name;        // 可选，调试用    Instruction* defInst;    // 定义此 Value 的指令    std::list<Use*> useList; // 使用链（LLVM def-use chain）        void replaceAllUsesWith(Value* newVal); // RAUW —— 最关键的 SSA 操作};// ============ Use 链 ============class Use {public:    Value* value;    Instruction* user;    int operandIndex;};// ============ MIR 指令集 ============class Instruction : public Value {public:    enum OpCode {        // 算术        Add, Sub, Mul, SDiv, SRem,        FAdd, FSub, FMul, FDiv,        // 逻辑        And, Or, Xor, Shl, AShr, LShr,        // 比较        ICmp, FCmp,   // 带谓词: eq, ne, slt, sge, ...        // 类型转换        SiToFp, FpToSi, ZExt, SExt, Trunc, Bitcast,        // 内存        Alloca, Load, Store, GetElementPtr,        // 控制流        Br, CondBr, Ret,        // 函数调用        Call,        // SSA        Phi,        // 内置操作（SysY 运行时库对应）        // getint, getch, getfloat, getarray, getfarray        // putint, putch, putfloat, putarray, putfarray        // starttime, stoptime        // memset（优化中生成）    };        OpCode opcode;    std::vector<Value*> operands;    BasicBlock* parent;        // ICmp/FCmp 谓词    enum Predicate { EQ, NE, SLT, SLE, SGT, SGE, ULT, ULE, UGT, UGE,                     OEQ, ONE, OLT, OLE, OGT, OGE };    Predicate pred;        // Alloca 信息    MIRType* allocaType;    int allocaArraySize;    int alignment;};// ============ 基本块 ============class BasicBlock : public Value {public:    std::list<Instruction*> instructions;    std::list<Instruction*> phiNodes;  // phi 单独维护，便于遍历    Function* parent;        // CFG 信息    std::vector<BasicBlock*> predecessors;    std::vector<BasicBlock*> successors;        Instruction* getTerminator();};// ============ 函数 ============class Function {public:    std::string name;    MIRType* returnType;    std::vector<Value*> params;    std::list<BasicBlock*> basicBlocks;    BasicBlock* entryBlock;        // 函数属性（优化用）    bool hasSideEffect;    bool isRecursive;    bool isLeaf;           // 不调用其他函数    int callCount;         // 被调用次数（内联决策用）};// ============ MIR Module ============class MIRModule {public:    std::vector<GlobalVariable*> globals;    std::vector<Function*> functions;    std::map<std::string, Function*> funcMap;};// ============ 全局变量 ============class GlobalVariable : public Value {public:    MIRType* type;    Constant* initializer;  // 初始值    bool isConst;};
MIR 文本格式示例（仿 LLVM IR）：
代码@a = global [10 x i32] zeroinitializer@b = constant i32 42define i32 @factorial(i32 %n) {entry:    %cmp = icmp sle i32 %n, 1    condbr i1 %cmp, label %base, label %recursebase:    ret i32 1recurse:    %n1 = sub i32 %n, 1    %r = call i32 @factorial(i32 %n1)    %result = mul i32 %n, %r    ret i32 %result}
MIR 关键设计要点：


def-use chain 必须完整维护：每个 Value 知道谁定义它、谁使用它；replaceAllUsesWith 是最核心操作


GEP（GetElementPtr）指令：完全借鉴 LLVM 的 GEP 语义处理数组/指针偏移


Phi 节点：SSA 的核心，每个 BB 入口处合并不同前驱的值


内存模型：局部变量先 Alloca→Store/Load，后续 mem2reg Pass 提升到寄存器


资料：


LLVM LangRef 的 Instruction Reference：逐条理解每条指令语义


《SSA-based Compiler Design》第2-5章


LLVM 源码 llvm/include/llvm/IR/Instructions.h


2.3 LIR（Low-level IR / Machine IR）
对标 LLVM 的 MachineInstr，已选定目标指令但使用虚拟寄存器。
C++// ============ LIR 操作数 ============class MachineOperand {public:    enum Kind { VirtReg, PhysReg, Imm, FPImm, FrameIndex, GlobalAddr,                 BasicBlockLabel, CondCode };    Kind kind;    int virtRegId;          // 虚拟寄存器编号    AArch64Reg physReg;     // 物理寄存器    int64_t immVal;    float fpImmVal;    int frameIndex;    std::string globalName;    MachineBasicBlock* mbb;        bool isDef = false;     // 是定义还是使用};// ============ AArch64 物理寄存器 ============enum class AArch64Reg {    // 通用寄存器    X0, X1, X2, X3, X4, X5, X6, X7,    X8, X9, X10, X11, X12, X13, X14, X15,    X16, X17, X18, X19, X20, X21, X22, X23,    X24, X25, X26, X27, X28, X29, X30, SP, XZR,    // 32位别名    W0, W1, W2, W3, W4, W5, W6, W7, /* ... */ W30, WZR,    // SIMD/FP 寄存器    S0, S1, S2, S3, /* ... */ S31,   // 单精度    D0, D1, D2, D3, /* ... */ D31,   // 双精度    V0, V1, V2, V3, /* ... */ V31,   // NEON 128-bit    // 特殊    NZCV,  // 条件码寄存器    INVALID};// AArch64 调用约定// X0-X7: 参数传递 + 返回值(X0)// X8: indirect result// X9-X15: caller-saved temporaries// X16-X17: intra-procedure-call scratch (IP0, IP1)// X18: platform register (不用)// X19-X28: callee-saved// X29: frame pointer (FP)// X30: link register (LR)// SP: stack pointer// S0-S7/D0-D7: 浮点参数, S0/D0 返回值// S8-S15/D8-D15: callee-saved// S16-S31/D16-D31: caller-saved// ============ Machine Instruction ============class MachineInstr {public:    enum AArch64Opcode {        // 算术        ADDw, ADDx, SUBw, SUBx, MULw, SDIVw, MSUBw, // MSUB: rd = ra - rn*rm (取模用)        ADDwi, SUBwi,  // 立即数版本        MADDw,          // rd = ra + rn*rm        // 逻辑        ANDw, ORRw, EORw, LSLw, LSRw, ASRw,        // 浮点        FADDs, FSUBs, FMULs, FDIVs, FNEGs, FABSs,        FMADDs, FMSUBs, // FMA: rd = ra ± rn*rm        // 比较        CMPw, CMPwi, CMNw, FCMPs,        // 分支        B, Bcc, CBZ, CBNZ, BL, RET,        // 条件选择        CSELw, CSETw, CSINCw, CSINVw,        // 数据移动        MOVw, MOVwi, MOVKw, // MOVK: keep other bits        ADRP, ADDxi,        // PC相对寻址: ADRP+ADD        FMOVws, FMOVsw, SCVTFs, FCVTZSs,        // 内存        LDRw, LDRs, STRw, STRs,        LDRw_pre, LDRw_post,  // pre/post-index        STRw_pre, STRw_post,        LDPw, STPw, LDPs, STPs, // Load/Store pair        // 栈操作        STP_pre, LDP_post,   // 常用于 prologue/epilogue        // NEON (自动向量化)        NEON_LD1_4s, NEON_ST1_4s,        NEON_ADDv4i32, NEON_SUBv4i32, NEON_MULv4i32,        NEON_FADDv4f32, NEON_FSUBv4f32, NEON_FMULv4f32,        NEON_DUPv4i32, NEON_MOVIv4i32,        NEON_ADDVv4i32, // 向量归约求和        // 伪指令        PSEUDO_PHI, PSEUDO_COPY, PSEUDO_RET,        PSEUDO_CALL, PSEUDO_FRAME_SETUP, PSEUDO_FRAME_DESTROY    };        AArch64Opcode opcode;    std::vector<MachineOperand> operands;    MachineBasicBlock* parent;        // 条件码（Bcc 使用）    enum CondCode { EQ, NE, LT, LE, GT, GE, HS, LO, MI, PL, VS, VC, HI, LS, AL };    CondCode cc;};// ============ Machine Function ============class MachineFunction {public:    std::string name;    std::list<MachineBasicBlock*> blocks;        // 栈帧信息    struct StackFrame {        int localSize;          // 局部变量区大小        int spillSize;          // 溢出区大小        int calleeArgSize;      // 调用参数区大小        int totalSize;          // 总栈帧大小（16字节对齐）        std::vector<AArch64Reg> calleeSavedRegs; // 需要保存的 callee-saved 寄存器        std::map<int, int> frameIndexToOffset;   // FrameIndex → SP偏移    } frame;        int nextVirtReg = 0;    int allocateVirtReg() { return nextVirtReg++; }};
资料：


ARM Architecture Reference Manual ARMv8-A：https://developer.arm.com/documentation/ddi0487/


LLVM AArch64 后端源码：llvm/lib/Target/AArch64/


Cortex-A53 Software Optimization Guide：https://developer.arm.com/documentation/uan0015/



三、分析基础设施（Passes 依赖的分析）
在写优化 Pass 之前，必须先实现以下分析。这些是所有优化的基础。
3.1 支配树（Dominator Tree）
C++class DominatorTree {public:    void build(Function* F); // Lengauer-Tarjan 算法, O(n*α(n))        BasicBlock* getIDom(BasicBlock* BB);      // 直接支配者    bool dominates(BasicBlock* A, BasicBlock* B);    bool strictlyDominates(BasicBlock* A, BasicBlock* B);    std::vector<BasicBlock*> getDomFrontier(BasicBlock* BB); // 支配边界        // 支配边界用于 SSA Phi 节点放置（Cytron 算法）    std::map<BasicBlock*, std::set<BasicBlock*>> domFrontier;    void computeDomFrontier();    private:    std::map<BasicBlock*, BasicBlock*> idom;    std::map<BasicBlock*, std::vector<BasicBlock*>> domChildren;    // Lengauer-Tarjan 内部结构    std::map<BasicBlock*, int> dfn;    std::vector<BasicBlock*> vertex;};
算法来源：Cooper & Torczon Chapter 9; Lengauer & Tarjan 1979 论文；或使用 Cooper 等人的简单迭代算法（实现更简单，小规模 CFG 够用）。
3.2 循环分析（Loop Analysis）
C++struct Loop {    BasicBlock* header;                     // 循环头    BasicBlock* preheader;                  // 前驱块（若不存在需插入）    std::set<BasicBlock*> blocks;           // 循环体所有块    std::set<BasicBlock*> exitBlocks;       // 出口块    std::vector<BasicBlock*> latches;       // 回边的源块    Loop* parent;                           // 外层循环    std::vector<Loop*> subLoops;            // 内层循环        int depth;                              // 嵌套深度        // 归纳变量分析结果    struct InductionVar {        Value* phiNode;        Value* start;        Value* step;        Instruction::OpCode stepOp; // Add/Sub    };    std::vector<InductionVar> inductionVars;        // 循环次数（若可静态确定）    std::optional<int> tripCount;    Value* tripCountValue; // 动态trip count        bool isSimpleLoop();   // 单入口、单回边、单出口    bool isInnermost();};class LoopAnalysis {public:    void analyze(Function* F, DominatorTree& DT);    std::vector<Loop*> getLoopsInPreorder();  // 外到内    std::vector<Loop*> getLoopsInPostorder(); // 内到外（优化通常此序）    Loop* getLoopFor(BasicBlock* BB);    private:    std::vector<Loop*> topLevelLoops;    std::map<BasicBlock*, Loop*> blockToLoop;    // 使用 Tarjan SCC / 回边检测};
资料：Cooper & Torczon Chapter 8.4; LLVM LoopInfo 分析
3.3 别名分析（Alias Analysis）
C++class AliasAnalysis {public:    enum AliasResult { NoAlias, MayAlias, MustAlias };        AliasResult query(Value* ptrA, Value* ptrB);    bool pointsToGlobal(Value* ptr);    bool pointsToAlloca(Value* ptr);    bool isReadOnly(Function* F); // 函数无副作用        // SysY 简化：没有 malloc/free，指针仅来自数组参数和全局数组    // 因此别名分析可以相当精确：    // 1. 不同 Alloca 之间 NoAlias    // 2. 不同全局变量之间 NoAlias    // 3. Alloca 与全局变量 NoAlias    // 4. 数组函数参数之间 MayAlias（保守）    // 5. GEP 分析：同一 base + 不同常量 offset → NoAlias};
3.4 函数副作用分析
C++class SideEffectAnalysis {public:    void analyze(MIRModule* M);        bool isPure(Function* F);           // 无副作用+无读全局    bool isReadNone(Function* F);       // 不读不写内存    bool isReadOnly(Function* F);       // 只读内存    bool modifiesGlobal(Function* F, GlobalVariable* G);        // 调用图    std::map<Function*, std::set<Function*>> callGraph;    std::vector<std::vector<Function*>> sccs; // 强连通分量（处理递归）};
3.5 活跃变量分析（Liveness Analysis）
C++class LivenessAnalysis {public:    void analyze(Function* F);    // 用于寄存器分配    void analyzeMachine(MachineFunction* MF);        std::set<Value*> getLiveIn(BasicBlock* BB);    std::set<Value*> getLiveOut(BasicBlock* BB);        // 干涉图（Register Allocation 用）    struct InterferenceGraph {        std::set<std::pair<int,int>> edges;        bool interferes(int vreg1, int vreg2);    };    InterferenceGraph buildInterferenceGraph();    private:    std::map<BasicBlock*, std::set<Value*>> liveIn, liveOut;    // 数据流方程：后向分析    // LiveIn[B] = Use[B] ∪ (LiveOut[B] - Def[B])    // LiveOut[B] = ∪_{S∈succ(B)} LiveIn[S]};

四、前端设计（Pass 1-4）
Pass 1: 词法分析器（Lexer）
C++enum class TokenKind {    // 关键字    KW_const, KW_int, KW_float, KW_void, KW_if, KW_else, KW_while,    KW_break, KW_continue, KW_return,    // 字面量    IntLiteral, FloatLiteral, StringLiteral,    // 标识符    Identifier,    // 运算符    Plus, Minus, Star, Slash, Percent,    Less, LessEq, Greater, GreaterEq, EqEq, NotEq,    And, Or, Not,    Assign,    // 分隔符    LParen, RParen, LBracket, RBracket, LBrace, RBrace,    Comma, Semicolon,    // EOF    Eof};struct Token {    TokenKind kind;    std::string lexeme;    int intVal;    float floatVal;    int line, col;};class Lexer {public:    Lexer(const std::string& source);    Token nextToken();    Token peekToken();private:    // 注意 SysY 的数字格式：支持 0x/0X 十六进制、0 开头八进制    // 浮点数支持十六进制浮点: 0x1.2p3    Token scanNumber();    Token scanIdentOrKeyword();    void skipWhitespaceAndComments(); // 支持 // 和 /* */};
注意事项：


SysY 浮点字面量需支持十六进制浮点格式 0x1.fp10，使用 strtof 解析


八进制整数 0777


行号/列号记录（错误报告用）


Pass 2: 语法分析器（Parser）
采用递归下降（SysY 文法是 LL(k) 可解析的，递归下降最直观、易调试）。
C++class Parser {public:    Parser(Lexer& lex);    HIRModule* parse();    private:    Lexer& lexer;    Token curTok;        void advance() { curTok = lexer.nextToken(); }    Token expect(TokenKind kind); // 匹配并消费，否则报错        // SysY 2022 文法产生式 → 递归函数    HIRModule* parseCompUnit();        // CompUnit → {Decl | FuncDef}    HIROp* parseDecl();                // Decl → ConstDecl | VarDecl    HIROp* parseConstDecl();           // 'const' BType ConstDef {',' ConstDef} ';'    HIROp* parseVarDecl();             // BType VarDef {',' VarDef} ';'    HIROp* parseConstDef();    HIROp* parseVarDef();    HIROp* parseInitVal();             // InitVal → Exp | '{' [InitVal {',' InitVal}] '}'    HIROp* parseFuncDef();             // FuncType Ident '(' [FuncFParams] ')' Block    HIROp* parseFuncFParams();    HIROp* parseFuncFParam();          // BType Ident ['[' ']' {'[' ConstExp ']'}]    HIROp* parseBlock();               // '{' {BlockItem} '}'    HIROp* parseStmt();                // LVal '=' Exp ';' | ... | 'while' ...        // 表达式：用优先级攀登法（Pratt Parsing）或分层递归    HIROp* parseExp();    HIROp* parseLOrExp();              // LOrExp → LAndExp {'||' LAndExp}    HIROp* parseLAndExp();    HIROp* parseEqExp();    HIROp* parseRelExp();    HIROp* parseAddExp();    HIROp* parseMulExp();    HIROp* parseUnaryExp();    HIROp* parsePrimaryExp();    HIROp* parseLVal();    HIROp* parseFuncRParams();    HIROp* parseConstExp();            // 常量表达式编译期求值};
关键难点：


LVal '=' Exp 与 Exp ';' 的二义性：先尝试解析 LVal，如果下一个 token 是 = 则为赋值


数组初始化列表的自动补零和嵌套对齐：int a[4][2] = {1, 2, 3, {4, 5}} → 需按维度对齐


编译期常量求值：const int a = 3 + 5; 必须在解析阶段完成


Pass 3: 语义分析
C++class SemanticAnalyzer {public:    void analyze(HIRModule* module);    private:    // 多层符号表（作用域嵌套）    class ScopeStack {        struct Scope {            std::map<std::string, SymbolInfo> symbols;        };        std::vector<Scope> scopes;    public:        void enterScope();        void exitScope();        void declare(const std::string& name, SymbolInfo info);        SymbolInfo* lookup(const std::string& name); // 从内到外查找    } scopeStack;        // 注册 SysY 运行时库函数    void registerBuiltins();    // getint, getch, getfloat, getarray, getfarray    // putint, putch, putfloat, putarray, putfarray    // starttime, stoptime, _sysy_starttime, _sysy_stoptime        // 类型检查    HIRType checkExpr(HIROp* expr);    void checkStmt(HIROp* stmt);        // 隐式类型转换插入：int ↔ float    HIROp* insertImplicitCast(HIROp* expr, HIRType target);        // 常量折叠（编译期求值）    std::optional<int> evalConstInt(HIROp* expr);    std::optional<float> evalConstFloat(HIROp* expr);        // 数组初始化列表展平    void flattenInitList(HIROp* initList, const std::vector<int>& dims,                         std::vector<Constant*>& result);};
Pass 4: HIR → MIR 降级（Lowering）
C++class HIRToMIRLowering {public:    MIRModule* lower(HIRModule* hirModule);    private:    MIRModule* mirModule;    Function* currentFunc;    BasicBlock* currentBB;        // 符号 → MIR Value 映射    std::map<std::string, Value*> symbolMap;        // ---- 核心方法 ----        // 全局变量降级    void lowerGlobalDecl(HIROp* decl);        // 函数降级    Function* lowerFunction(HIROp* funcDef);        // 语句降级    void lowerStmt(HIROp* stmt);    void lowerIfElse(HIROp* ifElse);    // if-else → 分支: condbr cond, %then, %else; 三个BB    void lowerWhile(HIROp* whileStmt);    // while → 四个BB: preheader → cond → body → latch → (cond / exit)    void lowerReturn(HIROp* ret);        // 表达式降级 → 返回 SSA Value    Value* lowerExpr(HIROp* expr);    Value* lowerBinaryExpr(HIROp* expr);    Value* lowerArrayAccess(HIROp* expr);  // → GEP + Load    Value* lowerFuncCall(HIROp* expr);     // → Call        // 短路求值    Value* lowerLAndExpr(HIROp* expr); // a && b → branch chain    Value* lowerLOrExpr(HIROp* expr);        // 初始时所有局部变量使用 Alloca + Load/Store    // 后续 mem2reg Pass 提升到 SSA 寄存器    Value* lowerLocalVarDecl(HIROp* decl);        // 辅助    BasicBlock* createBB(const std::string& name);    void setInsertPoint(BasicBlock* bb);    Instruction* emit(Instruction::OpCode op, MIRType* type,                       std::vector<Value*> operands);};
短路求值的降级示例：
代码// SysY: if (a > 0 && b > 0)//// MIR:// %cmp1 = icmp sgt i32 %a, 0// condbr i1 %cmp1, label %and.rhs, label %and.false//// and.rhs:// %cmp2 = icmp sgt i32 %b, 0// condbr i1 %cmp2, label %and.true, label %and.false//// and.true:// br label %if.then//// and.false:// br label %if.else

五、中端优化 Pass 详细设计
Pass 5: Mem2Reg（核心 SSA 构建）
将 Alloca/Load/Store 模式提升为 SSA 寄存器 + Phi 节点。
C++class Mem2RegPass {public:    void run(Function* F, DominatorTree& DT);    private:    // 筛选可提升的 Alloca（标量、地址未逃逸）    bool isPromotable(Instruction* alloca);        // Cytron 算法：    // 1. 计算每个 Alloca 的 Store 所在 BB 集合    // 2. 使用支配边界迭代插入 Phi 节点    // 3. 重命名：DFS 支配树，用栈维护每个变量的当前版本        void insertPhiNodes(Instruction* alloca,                         DominatorTree& DT);    void rename(BasicBlock* BB,                 std::map<Instruction*, std::stack<Value*>>& varStack,                DominatorTree& DT);    void removeDeadAllocaAndStores();};
算法：Cytron et al. 1991 "Efficiently Computing Static Single Assignment Form and the Control Dependence Graph"
资料：LLVM 源码 llvm/lib/Transforms/Utils/PromoteMemoryToRegister.cpp
Pass 6: 稀疏条件常量传播（SCCP）
比简单的常量传播更强力，处理条件分支不可达路径。
C++class SCCPPass {public:    void run(Function* F);    private:    // 三值格: Undef < Constant < Overdefined    enum LatticeState { Undef, Constant, Overdefined };    struct LatticeValue {        LatticeState state;        int intVal;        float floatVal;                LatticeValue meet(const LatticeValue& other); // 格的交汇    };        std::map<Value*, LatticeValue> valueLattice;    std::set<BasicBlock*> executable;     // 可达BB集合    std::queue<BasicBlock*> bbWorklist;    std::queue<Value*> ssaWorklist;        void initialize(Function* F);    void visitInstruction(Instruction* I);    void visitPhi(Instruction* phi);    void visitBranch(Instruction* br);    // 当值从 Undef 变为 Constant 或 Overdefined 时，加入 worklist    void markOverdefined(Value* V);    void markConstant(Value* V, LatticeValue val);    void markBlockExecutable(BasicBlock* BB);};
效果：可以发现编译期可确定的分支，删除不可达代码，折叠常量。
资料：Wegman & Zadeck 1991 "Constant Propagation with Conditional Branches"；LLVM 源码 SCCP.cpp
Pass 7: 全局值编号（GVN）
消除冗余计算，包含冗余 Load 消除。
C++class GVNPass {public:    void run(Function* F, DominatorTree& DT);    private:    // 值编号表: Hash(opcode, operand1_VN, operand2_VN) → Value Number    struct Expression {        Instruction::OpCode opcode;        std::vector<uint32_t> operandVNs;        Instruction::Predicate pred; // for icmp/fcmp        bool operator==(const Expression& other) const;    };    struct ExprHash { size_t operator()(const Expression& e) const; };        std::unordered_map<Expression, uint32_t, ExprHash> exprToVN;    std::map<uint32_t, Value*> vnToLeader; // VN → 代表值    uint32_t nextVN = 0;        uint32_t lookupOrAdd(Instruction* I);        // 冗余 Load 消除    // 如果在支配路径上存在对同一地址的 Store/Load 且中间无可能修改的 Store    // 则当前 Load 可用之前的值替换    void eliminateRedundantLoads(Function* F, DominatorTree& DT,                                   AliasAnalysis& AA);        // 按支配树 RPO 遍历，确保先处理支配者    void processBlock(BasicBlock* BB, DominatorTree& DT);};
资料：LLVM 源码 GVN.cpp；Kildall 的值编号；或更简单的先实现 Local CSE
Pass 8: 激进死代码消除（ADCE）
C++class ADCEPass {public:    void run(Function* F, DominatorTree& DT);    private:    // 反向标记法：    // 1. 初始标记有副作用的指令为"活"：Store, Call, Ret, Br/CondBr    // 2. 工作队列：若指令活，则其所有操作数的定义指令也活    // 3. 删除所有未标记为活的指令    // 4. 简化 CFG：不可达 BB 删除        std::set<Instruction*> liveSet;    std::queue<Instruction*> worklist;        bool isCritical(Instruction* I); // Store, Call(有副作用), Ret, Br    void mark(Instruction* I);    void sweep(Function* F);};
Pass 9: 函数内联（Inlining）
C++class InliningPass {public:    void run(MIRModule* M);    private:    // 内联决策    struct InlineCost {        int instructionCount;        int callSites;          // 被调用次数        bool isRecursive;        bool hasSingleCallSite;        int loopDepth;          // 调用点所在循环深度    };        bool shouldInline(Function* callee, Instruction* callSite, InlineCost& cost);    // 决策规则（针对竞赛调优）：    // 1. 指令数 < 200 且非递归 → 内联    // 2. 只有一个调用点 → 必定内联    // 3. 在循环中被调用 + 指令数 < 500 → 内联（循环内函数调用开销大）    // 4. 被调用次数 > 5 且指令数 > 300 → 不内联（代码膨胀）        void inlineCallSite(Instruction* callInst, Function* callee);    // 实现：    // 1. Clone callee 的所有 BB 和指令    // 2. 实参替换形参（RAUW）    // 3. 处理返回值：若 callee 有多个 return，需合并到一个 BB，用 Phi    // 4. 调用点 BB 分裂：call 前的部分 + 内联体 + call 后的部分        // 递归内联展开（有限次）    void inlineRecursive(Function* F, int maxDepth);};
注意：SysY 竞赛中内联是性能关键 Pass，很多性能测试点函数调用频繁。
Pass 10: 循环不变代码外提（LICM）
C++class LICMPass {public:    void run(Function* F, LoopAnalysis& LA, DominatorTree& DT,              AliasAnalysis& AA);    private:    // 对每个循环（从内到外）：    // 1. 确保存在 preheader（不存在则插入）    // 2. 遍历循环内所有指令，检查是否为循环不变量：    //    - 所有操作数在循环外定义，或已被证明为循环不变量    //    - 没有副作用（或可证明安全外提）    //    - 对于 Load：循环内无对该地址的 Store（用 AA）    // 3. 将循环不变指令移动到 preheader        bool isLoopInvariant(Instruction* I, Loop* L);    bool canHoist(Instruction* I, Loop* L, DominatorTree& DT,                   AliasAnalysis& AA);    void insertPreheader(Loop* L);        // 存储下沉（store sinking）：循环内的 Store 如果每次迭代都写同一地址    // 且值不被循环内 Load 读取，可以移到循环出口    void sinkStores(Loop* L, AliasAnalysis& AA);};
Pass 11: 循环展开（Loop Unrolling）
C++class LoopUnrollingPass {public:    void run(Function* F, LoopAnalysis& LA);    private:    // 完全展开：tripCount 已知且 ≤ 阈值    void fullyUnroll(Loop* L, int tripCount);    // 阈值：tripCount * bodyInstrCount ≤ 1024        // 部分展开：tripCount 未知或过大    void partialUnroll(Loop* L, int factor);    // factor 选择：    // - Cortex-A53 是顺序双发射，不需要太大 unroll factor    // - 推荐 factor = 4（配合 NEON 4-lane 向量化）    // - 生成：展开体 + 余数循环（peeled loop）        // 循环剥离（Loop Peeling）    void peelLoop(Loop* L, int count);    // 剥离前几次迭代，有助于后续优化（如边界检查消除）};
Pass 12: 循环强度削减（Strength Reduction）
C++class StrengthReductionPass {public:    void run(Function* F, LoopAnalysis& LA);    private:    // 经典应用：    // 1. 归纳变量关联表达式 i*stride → 累加 sum += stride    // 2. 数组索引 a[i*4+j] 中的乘法 → 循环内加法        // 识别归纳变量族    struct IVChain {        Value* baseIV;     // 基础归纳变量 (i)        Value* derivedExpr; // 派生表达式 (i*4, i*4+j)        int scale;        int offset;    };        void findIVChains(Loop* L, std::vector<IVChain>& chains);    void reduce(Loop* L, IVChain& chain);};
Pass 13: 全局代码移动（GCM）+ 指令调度（MIR级别）
C++class GCMPass {public:    // Click 1995: Global Code Motion, Global Value Numbering    void run(Function* F, DominatorTree& DT, LoopAnalysis& LA);    private:    // 每条指令计算：最早可放置位置（由依赖决定）和最晚可放置位置（由使用决定）    // 在 [earliest, latest] 之间选择循环深度最浅的位置    void scheduleEarly(Instruction* I, DominatorTree& DT);    void scheduleLate(Instruction* I, DominatorTree& DT, LoopAnalysis& LA);    BasicBlock* findBestBlock(BasicBlock* early, BasicBlock* late,                                LoopAnalysis& LA);};
Pass 14: 尾调用优化 + 尾递归转循环
C++class TailCallOptPass {public:    void run(Function* F);    private:    // 检测尾调用：call 紧跟 ret，且 ret 的值就是 call 的结果    bool isTailCall(Instruction* call, Instruction* ret);        // 尾递归转循环：    // int f(int n, int acc) {    //     if (n == 0) return acc;    //     return f(n-1, acc*n);    // tail call to self    // }    // →    // int f(int n, int acc) {    //     while (n != 0) { acc = acc*n; n = n-1; }    //     return acc;    // }    void convertTailRecursionToLoop(Function* F);        // 累加器引入：    // int f(int n) { if (n==0) return 1; return n * f(n-1); }    // 不是直接尾递归，但可以通过引入累加器变换为尾递归    void introduceAccumulator(Function* F);};
Pass 15: 全局变量局部化
C++class GlobalToLocalPass {public:    void run(MIRModule* M);    private:    // 如果一个全局变量仅在 main 函数中使用    // 或仅在一个函数中使用且该函数不递归    // → 转为局部变量 (Alloca)，后续 mem2reg 可提升        // SysY 竞赛中很多测试点大量使用全局数组    // 全局变量访问需要 ADRP+ADD 计算地址，局部变量直接 SP+offset    bool canLocalize(GlobalVariable* GV, MIRModule* M);};
Pass 16: 乘除法优化
C++class MulDivOptPass {public:    void run(Function* F);    private:    // 乘法优化：    // x * 2^n → x << n    // x * (2^n + 1) → (x << n) + x    // x * (2^n - 1) → (x << n) - x    // x * C → 组合 shift + add/sub（最多3条指令）    Value* optimizeMultiply(Value* x, int C);        // 除法优化（极其重要！ARM 整数除法慢）    // x / C → x * magic_number >> shift (Montgomery/Granlund-Montgomery)    // x % C → x - (x/C)*C    // x / 2^n → (x + (x >> 31 >> (32-n))) >> n (处理负数)    // x % 2^n → x & (2^n - 1) (仅正数); 负数需额外处理        struct MagicNumber {        int64_t multiplier;        int shift;        bool needsAdd;      // 是否需要额外加法修正    };    MagicNumber computeMagic(int divisor);    Value* optimizeDivide(Value* x, int C);    Value* optimizeRemainder(Value* x, int C);};
极其重要：Cortex-A53 的 SDIV 指令延迟高达 4-20 个周期，用乘法替代除法是巨大优化。
资料：Hacker's Delight Chapter 10; LLVM TargetLowering::BuildSDIV; Warren 2012 论文
Pass 17: 自动向量化（NEON）
C++class SLPVectorizerPass { // Superword Level Parallelismpublic:    void run(Function* F, LoopAnalysis& LA);    private:    // SLP 向量化：识别连续的同类操作，合并为 NEON 向量操作    // 例: a[0]=b[0]+c[0]; a[1]=b[1]+c[1]; a[2]=b[2]+c[2]; a[3]=b[3]+c[3];    // → NEON: LD1 {v0.4s}, [b]; LD1 {v1.4s}, [c]; ADD v2.4s, v0.4s, v1.4s; ST1 {v2.4s}, [a]        struct VectorCandidate {        std::vector<Instruction*> scalars; // 4条标量指令        int vectorWidth;                    // 4 (NEON 128-bit / 32-bit)    };        void findSeedPairs(BasicBlock* BB, std::vector<VectorCandidate>& candidates);    bool canVectorize(const VectorCandidate& cand);    void vectorize(VectorCandidate& cand);};class LoopVectorizerPass {public:    void run(Function* F, LoopAnalysis& LA, AliasAnalysis& AA);    private:    // 循环向量化：将标量循环转换为向量循环    // for (i=0; i<n; i++) a[i] = b[i] + c[i]    // → for (i=0; i<n; i+=4) { NEON load/add/store }    //   + 余数循环处理        bool canVectorizeLoop(Loop* L, AliasAnalysis& AA);    // 检查：    // 1. 无复杂控制流（单 BB 最佳）    // 2. 无循环携带依赖（除归纳变量外）    // 3. 内存访问连续（stride-1）    // 4. 无函数调用（或只有可向量化的内置函数）        void vectorizeLoop(Loop* L, int VF); // VF = Vectorization Factor = 4        // 归约向量化    // sum = 0; for(i=0;i<n;i++) sum += a[i];    // → NEON 累加 4 路，最后 ADDV 归约    void vectorizeReduction(Loop* L, Value* accumulator);};
Pass 18: Memset/Memcpy 识别
C++class MemoryIdiomPass {public:    void run(Function* F, LoopAnalysis& LA);    private:    // 模式匹配：    // for (i=0; i<N; i++) a[i] = 0;  → memset(a, 0, N*4)    // for (i=0; i<N; i++) a[i] = b[i]; → memcpy(a, b, N*4)        bool matchMemset(Loop* L, Value*& base, Value*& value, Value*& size);    bool matchMemcpy(Loop* L, Value*& dst, Value*& src, Value*& size);        // 替换为高效的运行时调用或展开的 NEON STP 序列    void replaceWithMemset(Loop* L, Value* base, int value, int size);};
Pass 19: Phi 消除 + 临界边分裂
C++class PhiEliminationPass {    // MIR → LIR 过渡时执行    // 1. 临界边分裂：若 BB 有多个后继且后继有多个前驱，插入中间 BB    // 2. Phi 转 COPY：在各前驱 BB 末尾插入 PSEUDO_COPY    void splitCriticalEdges(Function* F);    void eliminatePhis(Function* F);};

六、后端设计（AArch64 代码生成）
Pass 20: 指令选择（Instruction Selection）
C++class InstructionSelector {public:    MachineFunction* select(Function* F);    private:    // 采用树模式匹配（Tree Pattern Matching）    // 自底向上遍历 DAG，匹配最大覆盖        // ---- 匹配规则示例 ----        // Add(reg, reg) → ADDw Rd, Rn, Rm    // Add(reg, imm12) → ADDwi Rd, Rn, #imm  (0~4095)    // Add(reg, Mul(reg, reg)) → MADDw Rd, Rm, Rn, Ra  (乘加融合)    // Sub(reg, Mul(reg, reg)) → MSUBw Rd, Rm, Rn, Ra  (乘减，取模用)        // Load(Add(base, Mul(idx, 4))) → LDRw Rt, [Xn, Xm, LSL #2]    // Load(Add(base, imm)) → LDRw Rt, [Xn, #imm]  (imm为4的倍数, 0~16380)        // ICmp(a, b) + CondBr → CMPw + Bcc    // ICmp(a, 0) + CondBr → CBZ/CBNZ (比较零优化)        // ICmp + Select → CMPw + CSELw / CSETw    // Sub(0, reg) → NEGw        // FMA: FAdd(FMul(a,b), c) → FMADDs Sd, Sn, Sm, Sa    // FNMA: FSub(c, FMul(a,b)) → FMSUBs        MachineInstr* matchTree(Instruction* I);        // 寻址模式匹配    struct AddressingMode {        enum Kind { BaseReg, BaseImm, BaseRegShift, BasePre, BasePost };        Kind kind;        int baseReg;        int indexReg;        int offset;        int shift;    };    AddressingMode matchAddress(Value* addr);        // 常量物化    void materializeConstant(int val, int destVReg);    // AArch64 常量加载策略:    // 0 → MOV Wd, WZR    // 0~65535 → MOV Wd, #imm16    // 带移位的16位 → MOV Wd, #imm16, LSL #16    // 其他 → MOV + MOVK 组合 (最多2条)    // 非常大/特殊模式 → ADRP + LDR from constant pool        void materializeFloatConstant(float val, int destVReg);    // FMOV Sd, #fimm8 (部分浮点数可直接编码)    // 否则放入常量池, ADRP+LDR};
关键：AArch64 指令融合模式（Cortex-A53 可融合的指令对）：


CMP + Bcc 融合


ADRP + ADD 融合


不支持 macro-op fusion（A53太简单），但指令选择仍要尽量减少指令数


Pass 21: 寄存器分配（Register Allocation）
C++class RegisterAllocator {public:    void allocate(MachineFunction* MF);    private:    // 方案：图着色 + 线性扫描混合    // 小函数用图着色（最优），大函数用线性扫描（快速）        // ---- 图着色法 ----    struct IGNode {        int vreg;        std::set<int> neighbors;        int degree;        int color;                // 分配的物理寄存器        double spillWeight;       // 溢出权重 = uses / defs * loop_depth_weight        bool isPrecolored;        // 已固定（如调用约定要求）    };        class GraphColoringAllocator {        std::vector<IGNode> nodes;                // Chaitin-Briggs 算法        void build();            // 构建干涉图        void coalesce();         // 合并 COPY 相关的不干涉的寄存器        void simplify();         // 度 < K 的节点入栈        void freeze();           // 放弃合并低度数节点        void selectSpill();      // 选择溢出候选（启发式）        void select();           // 出栈着色        void rewrite();          // 溢出后重写代码                // 可用物理寄存器        // 通用: W0-W15 (caller-saved), W19-W28 (callee-saved) → 共26个        // 浮点: S0-S7 (caller-saved), S8-S15 (callee-saved), S16-S31 → 共32个        static const int K_INT = 26;        static const int K_FP = 32;                // 溢出权重计算（关键启发式）        double computeSpillWeight(int vreg, LoopAnalysis& LA);        // weight = Σ(use/def次数 * 10^循环深度) / 干涉度数    };        // ---- 线性扫描法 ----    class LinearScanAllocator {        // 按活跃区间起点排序        void computeLiveIntervals(MachineFunction* MF);        void linearScan();        void expireOldIntervals();        void spillAtInterval();    };        // ---- 溢出代码生成 ----    void insertSpillCode(int vreg, int stackSlot);    // 在 def 后插入 STR, 在 use 前插入 LDR    // 优化：溢出后重新着色，可能减少进一步溢出（迭代着色）        // ---- Move 合并 ----    void coalesceRegisters();    // 消除不必要的 MOV：若 src 和 dst 不干涉，合并为同一寄存器};
Cortex-A53 寄存器分配注意事项：


X29(FP) 和 X30(LR) 叶函数可以不保存（省两条 STP/LDP）


优先使用 caller-saved 寄存器（W0-W15），减少 prologue/epilogue 开销


浮点密集代码优先用 S0-S31（32个），通常不溢出


Pass 22: Prologue/Epilogue 生成
C++class PrologueEpiloguePass {public:    void run(MachineFunction* MF);    private:    void emitPrologue(MachineFunction* MF);    // AArch64 prologue:    // STP X29, X30, [SP, #-frameSize]!   // 保存 FP, LR, SP前移    // MOV X29, SP                          // 建立帧指针    // STP X19, X20, [SP, #offset]          // 保存 callee-saved    // SUB SP, SP, #localSize              // 分配局部变量区    // (叶函数且不用帧指针时可简化)        void emitEpilogue(MachineFunction* MF);    // LDP X19, X20, [SP, #offset]          // 恢复 callee-saved    // LDP X29, X30, [SP], #frameSize       // 恢复 FP, LR, SP后移    // RET        void computeFrameLayout(MachineFunction* MF);    // 栈帧布局：    // [高地址]    //   调用者的栈帧    //   X29, X30 (保存区)    //   callee-saved 寄存器保存区    //   局部变量区（Alloca / 溢出）    //   调用参数区（超过8个参数时）    // [SP, 低地址]  ← SP 必须 16 字节对齐        void resolveFrameIndices(MachineFunction* MF);    // 将所有 FrameIndex 替换为 SP+offset 或 FP+offset        // 叶函数优化：不保存 LR，不建立 FP    bool isLeafFunction(MachineFunction* MF);};
Pass 23: 指令调度（Post-RA Scheduling）
C++class InstructionScheduler {public:    void run(MachineFunction* MF);    private:    // Cortex-A53 是 **顺序（in-order）双发射**    // Dual-issue 规则:    // - Pipe 0: 分支, 整数ALU, 乘法    // - Pipe 1: 整数ALU, Load/Store    // - 一个周期可以同时发射 Pipe0 + Pipe1 各一条    // - 不能两条 Load 同时发射    // - 不能两条分支同时发射        struct SchedUnit {        MachineInstr* MI;        int latency;        // 指令延迟        int pipe;           // 0, 1, or both        std::vector<int> deps;  // 数据依赖        int priority;        // 调度优先级    };        // 构建依赖 DAG    void buildDependencyDAG(MachineBasicBlock* MBB, std::vector<SchedUnit>& units);        // 列表调度（List Scheduling）    void listSchedule(std::vector<SchedUnit>& units);        // Cortex-A53 指令延迟表（关键！）    // ADD/SUB/AND/OR: 1 cycle    // MUL: 3 cycles (result forwarding at 3)    // SDIV: 4-20 cycles (数据相关)    // LDR (L1 hit): 3 cycles    // LDR (L1 miss, L2 hit): ~10 cycles    // STR: 1 cycle (retire)    // FADD/FSUB: 4 cycles    // FMUL: 4 cycles      // FDIV: 14-29 cycles    // NEON ALU: 3-4 cycles    // Branch (taken): 0 (predicted) / 8 (mispredicted)    int getLatency(MachineInstr* MI);        // 关键路径计算    int computeCriticalPathLength(std::vector<SchedUnit>& units);};
Pass 24: 窥孔优化（Peephole Optimization）
C++class PeepholePass {public:    void run(MachineFunction* MF);    private:    bool optimizeInstruction(MachineInstr* MI);        // 模式列表：        // 1. MOV Wd, Wd → 删除（自拷贝）    // 2. ADD Wd, Wn, #0 → MOV Wd, Wn (或删除若Wd==Wn)    // 3. MUL Wd, Wn, #1 → MOV Wd, Wn    // 4. MUL Wd, Wn, #0 → MOV Wd, WZR    // 5. STR Wt, [addr]; LDR Wt, [addr] → STR Wt, [addr] (冗余Load)    // 6. LDR Wt, [addr]; STR Wt, [addr] → LDR Wt, [addr] (冗余Store)    // 7. CMP Wn, #0; Bcc → CBZ/CBNZ Wn    // 8. CMP + CSET + CBZ/CBNZ → CMP + Bcc    // 9. 连续 LDR/STR 同一 base ± 连续 offset → LDP/STP    //    LDR W0, [SP, #0]; LDR W1, [SP, #4] → LDP W0, W1, [SP, #0]    //    (Cortex-A53 LDP 与两个 LDR 延迟相同，但占用一条发射槽)    // 10. SUB SP, SP, #N 接着 ADD SP, SP, #N → 删除    // 11. ADRP Xd, sym; ADD Xd, Xd, :lo12:sym 合并        // Load/Store 对合并    void mergeLoadStorePairs(MachineBasicBlock* MBB);        // 条件执行优化    // if (cond) x = a; else x = b;    // → CMP; CSEL Wd, Wa, Wb, cc  (无分支！)    void convertBranchToConditionalSelect(MachineBasicBlock* MBB);};
Pass 25: 分支优化
C++class BranchOptPass {public:    void run(MachineFunction* MF);    private:    // 1. 空块消除：若 BB 只含无条件跳转，前驱直接跳到后继    // 2. 跳转到下一个块 → 删除（fall-through）    // 3. 条件跳转两边目标相同 → 无条件跳转    // 4. 分支翻转：若条件跳转的 fall-through 是更远的块，    //    翻转条件使 taken 为远块，fall-through 为近块（减少跳转）    // 5. 尾合并（tail merging）：两个 BB 尾部相同的指令序列合并        void eliminateEmptyBlocks(MachineFunction* MF);    void optimizeConditionalBranches(MachineFunction* MF);    void layoutBlocks(MachineFunction* MF);    // 基本块重排：将热路径（循环体、大概率分支）布局为 fall-through    // Cortex-A53 分支预测器较简单，fall-through 路径更友好};
Pass 26: 汇编发射（Assembly Emission）
C++class AsmEmitter {public:    void emit(MachineModule* MM, std::ostream& out);    private:    void emitDirectives(std::ostream& out);    // .arch armv8-a    // .text    // .global main        void emitGlobalData(GlobalVariable* GV, std::ostream& out);    // .data / .bss / .rodata    // .align 2    // name: .word val / .space size / .zero size        void emitFunction(MachineFunction* MF, std::ostream& out);    // .type func, %function    // func:    //     指令序列    // .size func, .-func        void emitInstruction(MachineInstr* MI, std::ostream& out);    // 每条 MachineInstr → 对应的汇编文本        void emitConstantPool(std::ostream& out);    // .rodata    // .LCPI0_0: .word 0x3f800000  // float 1.0        // 注意浮点常量和大整数常量需要放在常量池中    // 通过 ADRP + LDR 访问        std::string regName(AArch64Reg reg);    // X0→"x0", W0→"w0", S0→"s0", V0→"v0"};

七、面向 Cortex-A53 的硬件级优化
7.1 缓存优化
代码L1D: 32KB, 4-way, 64B line → 128 setsL1I: 32KB, 2-way, 64B line → 256 setsL2:  1MB,  16-way, 64B line → 1024 sets
C++class CacheOptPass {    // 1. 循环分块（Loop Tiling）    // 矩阵乘法等大数组操作，按 L1 缓存大小分块    // 分块大小 B: B*B*4 bytes ≈ L1D/2 → B ≈ 64    void applyLoopTiling(Loop* outerLoop, Loop* innerLoop, int tileSize);        // 2. 循环交换（Loop Interchange）    // 确保最内层循环访问连续内存（行优先访问）    // for(i) for(j) a[j][i] → for(j) for(i) a[j][i]（若合法）    bool canInterchange(Loop* outer, Loop* inner);    void interchange(Loop* outer, Loop* inner);        // 3. 数据预取（Software Prefetch）    // Cortex-A53 支持 PRFM 指令    // 在循环中提前 N 次迭代预取下次要访问的缓存行    // PRFM PLDL1KEEP, [Xn, #offset]    void insertPrefetch(Loop* L, int lookahead);};
7.2 NEON 优化
C++// Cortex-A53 NEON 管线与整数管线共享部分资源// NEON 指令延迟一般 3-4 cycles// 关键：避免 NEON 与整数管线之间的数据传输（高延迟）class NEONOptPass {    // 数组初始化向量化    // memset-like: DUP v0.4s, #0; ST1 {v0.4s}, [Xn], #16; ...        // 数组拷贝向量化    // LD1 {v0.4s}, [src], #16; ST1 {v0.4s}, [dst], #16; ...        // 归约操作    // sum += a[i] → NEON 累加 4 路 + ADDV 最终归约        // 注意 SysY 只有 int32 和 float32    // NEON 128-bit = 4 x i32 或 4 x f32，向量化因子 = 4};
7.3 多线程优化（双核）
代码竞赛平台隔离核心 2,3，可用于并行测评若编译器生成多线程代码，可利用 2 个核心
C++class ParallelizationPass {    // 自动并行化：    // 1. 识别无依赖的循环（DOALL 并行）    // 2. 使用 pthread 或自制轻量线程池    // 3. 仅对大规模循环（trip count > threshold）并行化    // 4. 考虑线程创建开销：Cortex-A53 pthread_create 约 30-50μs    //    因此循环体需足够大才值得并行化        // 注意：仅2个核心，最多2路并行    // 对于矩阵乘法等 O(n³) 算法，外层循环二分到两个核心        // 实现方案：    // 1. 编译器生成调用 fork/join helper function 的代码    // 2. 链接自制运行时库 libparallel.a    // 3. 使用 __attribute__((section(".parallel"))) 标记可并行区域        // 保守策略：仅对确定无副作用的纯计算循环并行化    // 竞赛中可能不值得，因为只有2核且创建开销大    // 建议优先级低于其他优化};
7.4 乘除法硬件特性利用
C++// Cortex-A53:// MUL W: 3 cycles（32-bit 乘法，结果第3周期可用）// MADD W: 3 cycles（乘加融合，比 MUL+ADD 省1-2周期）// SDIV W: 4-20 cycles（数据相关，商越小越快）// 优化策略:// 1. 尽量用 MADD/MSUB 替代 MUL+ADD/SUB//    a + b*c → MADD (指令选择阶段)//    a - b*c → MSUB//    a * b + c * d → MADD + MADD chain// 2. 常数除法转乘法（Pass 16 已述）// 3. 浮点除法：FDIV 14-29 cycles//    如果除以常数：乘以倒数 x/C → x * (1.0/C)//    浮点精度通常可接受（SysY 浮点精度要求不高）

八、Pass 执行顺序（Pipeline）
非优化模式（-S，功能测试）
代码Lexer → Parser → SemanticAnalysis → HIR→MIR Lowering → Mem2Reg → SimpleDCE → InstructionSelection → LinearScanRegAlloc → PrologueEpilogue → AsmEmission
优化模式（-O1，性能测试）
代码=== 前端 ===1. Lexer2. Parser3. SemanticAnalysis (含编译期常量求值)4. HIR→MIR Lowering=== MIR 早期优化 (Canonicalization) ===5. Mem2Reg (SSA 构建)6. SCCP (稀疏条件常量传播)7. SimplifyCFG (合并空块、消除不可达块)8. ADCE (激进死代码消除)=== MIR 函数间优化 ===9. GlobalToLocal (全局变量局部化)10. FunctionInlining11. SideEffectAnalysis (为后续优化提供信息)=== MIR 标量优化 (迭代至不动点, 最多3轮) ===12. SCCP13. GVN14. ADCE15. MulDivOpt (乘除法强度削减)16. SimplifyCFG=== MIR 循环优化 ===17. LoopAnalysis (循环识别 + 归纳变量分析)18. LICM (循环不变代码外提)19. LoopStrengthReduction20. LoopUnrolling21. MemoryIdiomRecognition (memset/memcpy 识别)=== MIR 向量化 ===22. LoopVectorization (NEON)23. SLPVectorization (NEON)=== MIR 后期清理 ===24. GVN (向量化/展开后新的冗余消除)25. ADCE26. TailCallOpt27. GCM (全局代码移动)=== MIR → LIR 降级 ===28. PhiElimination + CriticalEdgeSplitting29. InstructionSelection (树模式匹配)=== LIR 优化 ===30. MachineLICM (机器级循环不变外提)31. RegisterAllocation (图着色)32. PrologueEpilogue33. InstructionScheduling (Post-RA 列表调度)34. BranchOptimization (块布局 + 分支简化)35. PeepholeOptimization (LDP/STP合并, 冗余消除)=== 输出 ===36. AsmEmission

九、四人团队分工与接口设计
角色划分
成员负责模块阶段A（前端）Lexer, Parser, SemanticAnalysis, HIR→MIR LoweringPass 1-4B（MIR 基础设施 + 标量优化）MIR 数据结构, Mem2Reg, SCCP, GVN, ADCE, SimplifyCFG, Inlining, GtoLPass 5-16C（循环/向量优化）LoopAnalysis, LICM, Unroll, StrengthReduction, Vectorization, MemIdiom, TailCall, GCMPass 17-27D（后端）ISel, RegAlloc, Scheduling, Peephole, BranchOpt, Prologue, AsmEmitPass 28-36
关键接口定义
接口 1：A→B（HIR→MIR Lowering 输出 = B 的输入）
C++// A 最终输出：一个完整的 MIRModule// B 从这里开始所有中端优化// ==== 接口约定 ====// file: mir_module.h（共同维护）class MIRModule {public:    std::vector<GlobalVariable*> globals;    std::vector<Function*> functions;        // 序列化/反序列化（可选，用于调试）    void dump(std::ostream& out);     // 打印人可读文本 IR    static MIRModule* parse(std::istream& in); // 从文本 IR 解析        // 验证    bool verify();  // 检查 SSA 性质、类型一致性、CFG 完整性};// A 的 Lowering 保证：// 1. 所有局部标量变量已用 Alloca + Load/Store 表示（未做 SSA 构建）// 2. 全局变量用 GlobalVariable 表示// 3. 控制流已转为 BB + Br/CondBr（不保留结构化信息）// 4. 短路求值已展开为分支链// 5. 类型转换已显式插入 SiToFp/FpToSi// 6. 数组已降为指针 + GEP（一维化）// 7. 函数参数按序排列，类型正确// B 对输入的假设：// 1. 尚未 SSA 化（有 Alloca/Load/Store）// 2. CFG 结构完整（每个 BB 以 terminator 结尾）// 3. 类型系统完整（每个 Value 有类型）
共同维护的核心文件：


ir/value.h, ir/instruction.h, ir/basic_block.h, ir/function.h, ir/module.h


ir/type.h, ir/constant.h


ir/ir_builder.h（A用于生成，B用于变换）


C++// IRBuilder: A 和 B 都会用的指令生成工具class IRBuilder {public:    void setInsertPoint(BasicBlock* BB);    void setInsertBefore(Instruction* I);    void setInsertAfter(Instruction* I);        // 创建指令并自动插入    Value* createAdd(Value* lhs, Value* rhs);    Value* createSub(Value* lhs, Value* rhs);    Value* createMul(Value* lhs, Value* rhs);    Value* createICmp(Predicate pred, Value* lhs, Value* rhs);    Value* createLoad(Value* ptr);    void createStore(Value* val, Value* ptr);    Value* createCall(Function* callee, std::vector<Value*> args);    Value* createPhi(MIRType* type, int numIncoming);    Value* createGEP(Value* base, std::vector<Value*> indices);    void createBr(BasicBlock* dest);    void createCondBr(Value* cond, BasicBlock* ifTrue, BasicBlock* ifFalse);    void createRet(Value* val);    void createRetVoid();    Value* createAlloca(MIRType* type, int arraySize = 1);    // ... 所有指令类型};
接口 2：B→C（标量优化后 = 循环优化输入）
C++// B 完成后保证：// 1. 已完成 SSA 构建（Mem2Reg），标量无 Alloca（数组 Alloca 保留）// 2. Phi 节点正确放置// 3. 已完成一轮 SCCP + GVN + ADCE，IR 较干净// 4. 已完成函数内联// 5. def-use chain 完整// C 需要的分析接口（B 可能已部分实现）：class AnalysisManager {public:    DominatorTree& getDomTree(Function* F);    LoopAnalysis& getLoopAnalysis(Function* F);    AliasAnalysis& getAliasAnalysis(Function* F);    SideEffectAnalysis& getSideEffectAnalysis();        // 分析结果缓存 + 失效机制    void invalidate(Function* F);  // 优化变换后使缓存失效};
接口 3：C→D（MIR→LIR 降级）
C++// C 完成后的 MIR 特征：// 1. 循环已优化（外提、展开、强度削减）// 2. 可能包含 NEON 相关的向量化 intrinsic// 3. 仍为 SSA 形式// 4. 可能包含 mem2reg 无法提升的数组 Alloca// C→D 的中间表示需要额外的向量化操作:enum class VectorIntrinsic {    VLOAD4_I32,     // 加载连续4个i32到向量    VSTORE4_I32,    // 存储向量到连续4个i32    VADD4_I32,      // 4路i32加法    VSUB4_I32,    VMUL4_I32,    VFLOAD4_F32,    VFSTORE4_F32,    VFADD4_F32,    VFSUB4_F32,    VFMUL4_F32,    VREDUCE_ADD_I32, // 归约求和    VDUP_I32,        // 广播标量到向量    // ...};// D 的 InstructionSelection 负责将这些 intrinsic 映射到具体 NEON 指令
接口 4：D 内部（ISel → RegAlloc → AsmEmit）
C++// LIR 数据结构全部由 D 负责// MachineModule, MachineFunction, MachineBasicBlock, MachineInstr// 这些数据结构在 backend/ 目录下，其他成员一般不接触// D 需要从 C 接收的信息：// 1. 每个 BB 的循环深度（寄存器分配溢出权重用）// 2. 分支概率/热度信息（块布局用）struct BlockInfo {    int loopDepth;    double executionFrequency; // 估计执行频率（简单启发式）};
开发时序建议
代码第 1-2 周：  A: 完成 Lexer + Parser + 语义分析  B: 搭建 MIR 数据结构 + IRBuilder + Verifier + dump  C: 学习循环优化理论，读 LLVM LoopAnalysis/LICM 源码  D: 学习 AArch64 ISA，搭建 LIR 数据结构 + AsmEmitter 框架第 3-4 周：  A: HIR→MIR Lowering  B: Mem2Reg + SimpleDCE + SimplifyCFG  D: 简单指令选择（一对一映射）+ 简单寄存器分配（线性扫描）  → 此时应能通过所有功能测试！第 5-6 周：  A: 协助 B 调试 IR，开发 IR 可视化工具  B: SCCP + GVN + ADCE + Inlining  C: LoopAnalysis + LICM + StrengthReduction  D: 图着色寄存器分配 + 指令调度第 7-8 周：  A: 测试框架（自动化测试 + 性能对比工具）  B: MulDivOpt + GlobalToLocal + 优化迭代调参  C: LoopUnrolling + LoopVectorization  D: Peephole + LDP/STP合并 + BranchOpt第 9-10 周：  全员: 性能调优、测试用例分析、针对性优化  特别关注:  - 大数组操作（memset/memcpy识别）  - 矩阵乘法类用例（循环分块+向量化）  - 递归用例（尾递归优化+内联展开）  - 整数除法密集用例（乘法替代）
代码仓库结构
代码compiler/├── CMakeLists.txt├── src/│   ├── main.cpp                    # 入口：解析命令行参数│   ├── frontend/                   # A 负责│   │   ├── lexer.h / lexer.cpp│   │   ├── parser.h / parser.cpp│   │   ├── semantic.h / semantic.cpp│   │   └── hir_to_mir.h / hir_to_mir.cpp│   ├── ir/                         # A+B 共同维护│   │   ├── type.h│   │   ├── value.h / value.cpp│   │   ├── constant.h│   │   ├── instruction.h / instruction.cpp│   │   ├── basic_block.h / basic_block.cpp│   │   ├── function.h / function.cpp│   │   ├── module.h / module.cpp│   │   ├── ir_builder.h / ir_builder.cpp│   │   └── verifier.h / verifier.cpp│   ├── analysis/                   # B+C 共同维护│   │   ├── dominator_tree.h / .cpp│   │   ├── loop_analysis.h / .cpp│   │   ├── alias_analysis.h / .cpp│   │   ├── side_effect.h / .cpp│   │   └── liveness.h / .cpp│   ├── transform/                  # B+C 负责│   │   ├── pass_manager.h / .cpp   # Pass 注册 + 调度│   │   ├── mem2reg.h / .cpp│   │   ├── sccp.h / .cpp│   │   ├── gvn.h / .cpp│   │   ├── adce.h / .cpp│   │   ├── simplify_cfg.h / .cpp│   │   ├── inlining.h / .cpp│   │   ├── global_to_local.h / .cpp│   │   ├── muldiv_opt.h / .cpp│   │   ├── licm.h / .cpp│   │   ├── loop_unroll.h / .cpp│   │   ├── strength_reduction.h / .cpp│   │   ├── loop_vectorize.h / .cpp│   │   ├── slp_vectorize.h / .cpp│   │   ├── mem_idiom.h / .cpp│   │   ├── tail_call.h / .cpp│   │   └── gcm.h / .cpp│   └── backend/                    # D 负责│       ├── machine_ir.h            # MachineInstr, MachineFunction 等│       ├── aarch64_isa.h           # 指令定义、寄存器定义│       ├── instruction_select.h / .cpp│       ├── reg_alloc.h / .cpp│       ├── prologue_epilogue.h / .cpp│       ├── inst_scheduler.h / .cpp│       ├── peephole.h / .cpp│       ├── branch_opt.h / .cpp│       └── asm_emitter.h / .cpp├── test/│   ├── functional/                 # SysY 功能测试用例│   ├── performance/                # 性能测试用例│   ├── unit/                       # 各 Pass 单元测试│   └── scripts/│       ├── run_tests.sh│       └── compare_gcc.sh         # 与 gcc -O2 对比性能└── docs/    └── design.md
Pass Manager 设计
C++class PassManager {public:    void addPass(std::unique_ptr<Pass> pass);    void run(MIRModule* M);    private:    std::vector<std::unique_ptr<Pass>> passes;};// Pass 基类class Pass {public:    virtual ~Pass() = default;    virtual std::string getName() = 0;    virtual bool runOnFunction(Function* F) = 0; // 返回是否修改了 IR    // 或    virtual bool runOnModule(MIRModule* M) { return false; } // 模块级};// FunctionPassManager: 对每个函数执行 pass 序列// ModulePassManager: 模块级 pass（如 Inlining, GlobalToLocal）// 使用示例:void buildOptPipeline(PassManager& PM, bool optimize) {    PM.addPass(std::make_unique<Mem2RegPass>());    if (optimize) {        PM.addPass(std::make_unique<SCCPPass>());        PM.addPass(std::make_unique<SimplifyCFGPass>());        PM.addPass(std::make_unique<ADCEPass>());        PM.addPass(std::make_unique<GlobalToLocalPass>()); // Module        PM.addPass(std::make_unique<InliningPass>());       // Module        // 迭代优化        for (int i = 0; i < 3; i++) {            PM.addPass(std::make_unique<SCCPPass>());            PM.addPass(std::make_unique<GVNPass>());            PM.addPass(std::make_unique<ADCEPass>());            PM.addPass(std::make_unique<MulDivOptPass>());            PM.addPass(std::make_unique<SimplifyCFGPass>());        }        PM.addPass(std::make_unique<LICMPass>());        PM.addPass(std::make_unique<LoopStrengthReductionPass>());        PM.addPass(std::make_unique<LoopUnrollingPass>());        PM.addPass(std::make_unique<MemoryIdiomPass>());        PM.addPass(std::make_unique<LoopVectorizationPass>());        PM.addPass(std::make_unique<SLPVectorizationPass>());        PM.addPass(std::make_unique<GVNPass>());        PM.addPass(std::make_unique<ADCEPass>());        PM.addPass(std::make_unique<TailCallOptPass>());        PM.addPass(std::make_unique<GCMPass>());    }}

十、参考资料索引
主题资料用途SSA 构建Cytron et al. 1991; LLVM PromoteMemoryToRegister.cppMem2RegSCCPWegman & Zadeck 1991; LLVM SCCP.cpp常量传播GVNKildall 1973; LLVM GVN.cpp冗余消除寄存器分配Chaitin 1982; Briggs et al. 1994; LLVM RegAllocGreedy.cpp图着色循环优化Allen & Kennedy "Optimizing Compilers for Modern Architectures"LICM/Unroll/Interchange指令调度Cortex-A53 Software Optimization Guide (ARM)延迟/吞吐量表常数除法Hacker's Delight Ch.10; Warren 2012乘法替代除法AArch64 ISAARM Architecture Reference Manual ARMv8-A (DDI 0487)指令编码/语义NEONARM NEON Programmer's Guide向量化指令参考整体架构LLVM: llvm/lib/Transforms/, llvm/lib/CodeGen/所有 Pass 参考实现MLIRhttps://mlir.llvm.org/docs/Tutorials/多层 IR 设计理念SSA 教材"SSA-based Compiler Design" (Springer 2022)SSA 形式的一切编译器教材Cooper & Torczon "Engineering a Compiler" 2nd Ed全面参考SysY 语言规范大赛官网发布的 SysY2022 语言定义语言细节历年特等奖作品北大/清华/中科大等参赛队技术报告 (GitHub搜索 "sysy compiler")竞赛经验竞赛开源编译器github.com/pku-minic/kira-rs, github.com/BUAA-SE-Compiling 等参考实现

十一、竞赛得分关键点总结
功能分（保底）：确保所有 SysY 2022 语义正确。重点：数组初始化列表补零、短路求值、隐式类型转换、全局变量初始化为零、运行时库正确链接。
性能分（拉开差距）的优化优先级排序：
优先级优化预估收益★★★★★函数内联30-50%★★★★★常数除法转乘法20-80%（除法密集用例）★★★★★Mem2Reg + SCCP + GVN + ADCE基础（必须有）★★★★☆循环不变外提10-30%★★★★☆循环展开10-40%★★★★☆寄存器分配（图着色 vs 线性扫描）5-20%★★★☆☆强度削减5-15%★★★☆☆NEON 向量化20-75%（数组密集用例）★★★☆☆memset/memcpy 识别10-50%（初始化密集用例）★★☆☆☆指令调度5-15%（A53 in-order 受益大）★★☆☆☆LDP/STP 合并3-8%★★☆☆☆分支→条件选择3-10%★☆☆☆☆循环分块视用例★☆☆☆☆多线程并行化视用例且实现复杂
第3周结束时必须通过全部功能测试，随后全力冲性能。

---