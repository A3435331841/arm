#include "a64_peephole.h"
#include <algorithm>
#include <cctype>
#include <regex>
#include <sstream>
#include <unordered_set>

namespace rewrite {

namespace {

std::string trim(const std::string& s) {
  size_t start = s.find_first_not_of(" \t");
  if (start == std::string::npos) return "";
  size_t end = s.find_last_not_of(" \t");
  return s.substr(start, end - start + 1);
}

bool isMov(const std::string& line, std::string& dst, std::string& src) {
  // Match: mov dst, src
  std::istringstream iss(line);
  std::string op;
  iss >> op;
  if (op != "mov") return false;
  std::string rest;
  std::getline(iss, rest);
  rest = trim(rest);
  auto comma = rest.find(',');
  if (comma == std::string::npos) return false;
  dst = trim(rest.substr(0, comma));
  src = trim(rest.substr(comma + 1));
  return !dst.empty() && !src.empty();
}

bool isStr(const std::string& line, std::string& reg, std::string& base, int& offset) {
  // Match: str reg, [base]  or  str reg, [base, #N]
  std::istringstream iss(line);
  std::string op;
  iss >> op;
  if (op != "str") return false;
  std::string rest;
  std::getline(iss, rest);
  rest = trim(rest);
  auto comma = rest.find(',');
  if (comma == std::string::npos) return false;
  reg = trim(rest.substr(0, comma));
  std::string addr = trim(rest.substr(comma + 1));
  // Parse [base] or [base, #N]
  if (addr.size() < 3 || addr[0] != '[' || addr.back() != ']') return false;
  addr = addr.substr(1, addr.size() - 2);
  auto offComma = addr.find(',');
  if (offComma == std::string::npos) {
    base = trim(addr);
    offset = 0;
  } else {
    base = trim(addr.substr(0, offComma));
    std::string offStr = trim(addr.substr(offComma + 1));
    if (!offStr.empty() && offStr[0] == '#')
      offStr = offStr.substr(1);
    try { offset = std::stoi(offStr); }
    catch (...) { return false; }
  }
  return true;
}

bool isLdr(const std::string& line, std::string& reg, std::string& base, int& offset) {
  std::istringstream iss(line);
  std::string op;
  iss >> op;
  if (op != "ldr") return false;
  std::string rest;
  std::getline(iss, rest);
  rest = trim(rest);
  auto comma = rest.find(',');
  if (comma == std::string::npos) return false;
  reg = trim(rest.substr(0, comma));
  std::string addr = trim(rest.substr(comma + 1));
  if (addr.size() < 3 || addr[0] != '[' || addr.back() != ']') return false;
  addr = addr.substr(1, addr.size() - 2);
  auto offComma = addr.find(',');
  if (offComma == std::string::npos) {
    base = trim(addr);
    offset = 0;
  } else {
    base = trim(addr.substr(0, offComma));
    std::string offStr = trim(addr.substr(offComma + 1));
    if (!offStr.empty() && offStr[0] == '#')
      offStr = offStr.substr(1);
    try { offset = std::stoi(offStr); }
    catch (...) { return false; }
  }
  return true;
}

} // namespace

std::string applyA64Peephole(const std::string& asmText) {
  std::vector<std::string> lines;
  std::istringstream input(asmText);
  std::string line;
  while (std::getline(input, line)) {
    lines.push_back(line);
  }

  std::vector<std::string> result;
  result.reserve(lines.size());

  for (size_t i = 0; i < lines.size(); ++i) {
    std::string current = trim(lines[i]);

    // Skip empty lines and labels
    if (current.empty() || current.back() == ':') {
      result.push_back(lines[i]);
      continue;
    }

    // Peephole 1: Remove redundant mov x, x
    std::string dst, src;
    if (isMov(current, dst, src) && dst == src) {
      // Skip this instruction entirely
      continue;
    }

    // Peephole 2: Remove str immediately followed by ldr from same address
    if (i + 1 < lines.size()) {
      std::string next = trim(lines[i + 1]);
      std::string strReg, strBase, ldrReg, ldrBase;
      int strOff = 0, ldrOff = 0;

      if (isStr(current, strReg, strBase, strOff) &&
          isLdr(next, ldrReg, ldrBase, ldrOff) &&
          strReg == ldrReg && strBase == ldrBase && strOff == ldrOff) {
        // str x, [base, #N]; ldr x, [base, #N] → keep str, skip ldr
        result.push_back(lines[i]);
        ++i; // skip next line
        continue;
      }
    }

    // Peephole 3: Merge adjacent str pairs into stp (if applicable)
    if (i + 1 < lines.size()) {
      std::string next = trim(lines[i + 1]);
      std::string s1Reg, s1Base, s2Reg, s2Base;
      int s1Off = 0, s2Off = 0;

      if (isStr(current, s1Reg, s1Base, s1Off) &&
          isStr(next, s2Reg, s2Base, s2Off) &&
          s1Base == s2Base && s1Off + 8 == s2Off && (s2Off % 16 == 0 || s1Off % 16 == 0)) {
        // str w1, [x29, #N]; str w2, [x29, #N+4] → stp w1, w2, [x29, #N]
        // Actually stp requires 64-bit regs. For 32-bit, use stp w1, w2, [...]
        std::string stpOp = "stp";
        if (s1Reg[0] == 'w' && s2Reg[0] == 'w')
          stpOp = "stp " + s1Reg + ", " + s2Reg + ", [" + s1Base;
        else if (s1Reg[0] == 'x' && s2Reg[0] == 'x')
          stpOp = "stp " + s1Reg + ", " + s2Reg + ", [" + s1Base;
        else
          stpOp = "";

        if (!stpOp.empty()) {
          if (s1Off > 0)
            stpOp += ", #" + std::to_string(s1Off);
          stpOp += "]";
          result.push_back("  " + stpOp);
          ++i; // skip next line
          continue;
        }
      }
    }

    result.push_back(lines[i]);
  }

  std::string out;
  for (const auto& l : result) {
    out += l;
    if (!l.empty() || l == "")
      out += "\n";
  }
  return out;
}

} // namespace rewrite
