#include "lexer.h"
#include <cctype>
#include <cstdlib>
#include <stdexcept>
#include <unordered_map>
#include <cmath>

// ============================================================
// 关键字表
// ============================================================
static const std::unordered_map<std::string, TK> KEYWORDS = {
    {"int",      TK::Int},
    {"float",    TK::Float},
    {"void",     TK::Void},
    {"const",    TK::Const},
    {"if",       TK::If},
    {"else",     TK::Else},
    {"while",    TK::While},
    {"break",    TK::Break},
    {"continue", TK::Continue},
    {"return",   TK::Return},
};

Lexer::Lexer(const std::string& source, std::string filename)
    : src_(source), filename_(std::move(filename)),
      pos_(0), line_(1), hasCached_(false), cached_(TK::Eof, "", 0) {}

// ============================================================
// peek: 不消费地查看下一个 token
// ============================================================
const Token& Lexer::peek() {
    if (!hasCached_) {
        cached_ = readToken();
        hasCached_ = true;
    }
    return cached_;
}

// ============================================================
// next: 消费并返回下一个 token
// ============================================================
Token Lexer::next() {
    if (hasCached_) {
        hasCached_ = false;
        return cached_;
    }
    return readToken();
}

// ============================================================
// skipWS: 跳过空白字符和注释
// ============================================================
void Lexer::skipWS() {
    while (pos_ < src_.size()) {
        char c = cur();
        if (std::isspace(c)) {
            advance();
        } else if (c == '/' && peek1() == '/') {
            // 单行注释：跳到行尾
            while (pos_ < src_.size() && cur() != '\n') advance();
        } else if (c == '/' && peek1() == '*') {
            // 块注释：找到 */
            advance(); advance(); // 消费 /*
            while (pos_ < src_.size()) {
                if (cur() == '*' && peek1() == '/') {
                    advance(); advance();
                    break;
                }
                advance();
            }
        } else {
            break;
        }
    }
}

// ============================================================
// readNumber: 读取整型或浮点字面量
// SysY2022 支持：
//   整型：十进制、0x前缀十六进制、0前缀八进制
//   浮点：十进制小数/指数形式、十六进制浮点 0x...p...
// ============================================================
Token Lexer::readNumber() {
    size_t start = pos_;
    int startLine = line_;
    bool isFloat = false;

    if (cur() == '0' && (peek1() == 'x' || peek1() == 'X')) {
        // 十六进制
        advance(); advance(); // 消费 0x
        while (std::isxdigit(cur()) || cur() == '_') advance();

        // 检查是否是十六进制浮点数（0x...p...）
        if (cur() == '.') {
            isFloat = true;
            advance();
            while (std::isxdigit(cur())) advance();
        }
        if (cur() == 'p' || cur() == 'P') {
            isFloat = true;
            advance();
            if (cur() == '+' || cur() == '-') advance();
            while (std::isdigit(cur())) advance();
        }
    } else {
        // 十进制或八进制
        while (std::isdigit(cur())) advance();

        // 浮点：小数点或指数
        if (cur() == '.') {
            isFloat = true;
            advance();
            while (std::isdigit(cur())) advance();
        }
        if (cur() == 'e' || cur() == 'E') {
            isFloat = true;
            advance();
            if (cur() == '+' || cur() == '-') advance();
            while (std::isdigit(cur())) advance();
        }
    }

    std::string text = src_.substr(start, pos_ - start);

    if (isFloat) {
        Token tok(TK::FloatLit, text, startLine);
        tok.fval = std::stof(text);
        return tok;
    } else {
        Token tok(TK::IntLit, text, startLine);
        // 使用 strtol 正确处理 0x 十六进制和 0 八进制前缀
        tok.ival = (int32_t)std::strtol(text.c_str(), nullptr, 0);
        return tok;
    }
}

// ============================================================
// readIdOrKw: 读取标识符或关键字
// ============================================================
Token Lexer::readIdOrKw() {
    size_t start = pos_;
    int startLine = line_;
    while (std::isalnum(cur()) || cur() == '_') advance();
    std::string text = src_.substr(start, pos_ - start);

    auto it = KEYWORDS.find(text);
    if (it != KEYWORDS.end()) {
        return Token(it->second, text, startLine);
    }
    return Token(TK::Id, text, startLine);
}

// ============================================================
// readToken: 读取一个 token 的核心逻辑
// ============================================================
Token Lexer::readToken() {
    skipWS();

    if (pos_ >= src_.size()) {
        return Token(TK::Eof, "", line_);
    }

    int startLine = line_;
    char c = cur();

    // 数字字面量
    if (std::isdigit(c) || (c == '.' && std::isdigit(peek1()))) {
        return readNumber();
    }

    // 标识符或关键字
    if (std::isalpha(c) || c == '_') {
        return readIdOrKw();
    }

    // 运算符和标点
    advance();
    switch (c) {
        case '+': return Token(TK::Plus,    "+", startLine);
        case '-': return Token(TK::Minus,   "-", startLine);
        case '*': return Token(TK::Star,    "*", startLine);
        case '/': return Token(TK::Slash,   "/", startLine);
        case '%': return Token(TK::Percent, "%", startLine);
        case '(': return Token(TK::LParen,  "(", startLine);
        case ')': return Token(TK::RParen,  ")", startLine);
        case '{': return Token(TK::LBrace,  "{", startLine);
        case '}': return Token(TK::RBrace,  "}", startLine);
        case '[': return Token(TK::LBracket,"[", startLine);
        case ']': return Token(TK::RBracket,"]", startLine);
        case ',': return Token(TK::Comma,   ",", startLine);
        case ';': return Token(TK::Semi,    ";", startLine);
        case '!':
            if (match('=')) return Token(TK::Ne,   "!=", startLine);
            return Token(TK::LNot, "!", startLine);
        case '=':
            if (match('=')) return Token(TK::Eq,   "==", startLine);
            return Token(TK::Assign, "=", startLine);
        case '<':
            if (match('=')) return Token(TK::Le,   "<=", startLine);
            return Token(TK::Lt, "<", startLine);
        case '>':
            if (match('=')) return Token(TK::Ge,   ">=", startLine);
            return Token(TK::Gt, ">", startLine);
        case '&':
            if (match('&')) return Token(TK::LAnd, "&&", startLine);
            throw std::runtime_error("Line " + std::to_string(startLine) +
                                     ": unexpected char '&'");
        case '|':
            if (match('|')) return Token(TK::LOr,  "||", startLine);
            throw std::runtime_error("Line " + std::to_string(startLine) +
                                     ": unexpected char '|'");
        default:
            throw std::runtime_error("Line " + std::to_string(startLine) +
                                     ": unexpected char '" + c + "'");
    }
}
