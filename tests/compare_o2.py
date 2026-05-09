#!/usr/bin/env python3
import argparse
import csv
import math
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path


def find_cases(root: Path):
    return sorted(root.rglob("*.sy"))


def run_cmd(cmd, *, timeout, stdin_data=None):
    start = time.perf_counter()
    try:
        result = subprocess.run(
            cmd,
            input=stdin_data,
            capture_output=True,
            timeout=timeout,
        )
        return result, (time.perf_counter() - start) * 1000.0
    except subprocess.TimeoutExpired:
        return None, timeout * 1000.0


def normalized(stdout: bytes, retcode: int) -> str:
    text = stdout.decode(errors="replace")
    if text and not text.endswith("\n"):
        text += "\n"
    text += f"{retcode}\n"
    return text


def preprocess_for_gcc(src: Path, out_dir: Path) -> Path:
    text = src.read_text(errors="replace")

    def replace_const(match):
        return f"#define {match.group(1)} {match.group(2).strip()}"

    text = re.sub(
        r"(?m)^const\s+int\s+([A-Za-z_]\w*)\s*=\s*([^;]+);",
        replace_const,
        text,
    )
    out = out_dir / f"{src.stem}.gcc.c"
    out.write_text(text, encoding="utf-8")
    return out


def count_asm_instructions(path: Path) -> int:
    if not path.exists():
        return 0
    count = 0
    for line in path.read_text(errors="replace").splitlines():
        s = line.strip()
        if not s or s.startswith(".") or s.startswith("#") or s.endswith(":"):
            continue
        count += 1
    return count


def best_run_ms(qemu, elf: Path, stdin_data, runs: int, timeout: int):
    best = None
    last = None
    for _ in range(runs):
        result, ms = run_cmd([qemu, str(elf)], timeout=timeout, stdin_data=stdin_data)
        if result is None:
            return None, None
        last = result
        best = ms if best is None else min(best, ms)
    return best, last


def build_ours(args, case: Path, work_dir: Path):
    asm = work_dir / "ours.s"
    elf = work_dir / "ours.elf"
    cmd = [str(args.compiler), "-S", "-o", str(asm), str(case), "-O1"]
    if args.core_ir:
        cmd.append("--experimental-core-ir")
    cmd.extend(args.extra_compiler_arg)
    result, compile_ms = run_cmd(cmd, timeout=args.compile_timeout)
    if result is None:
        return False, "COMPILE_TIMEOUT", asm, elf, compile_ms
    if result.returncode != 0:
        return False, "COMPILE_ERR: " + result.stderr.decode(errors="replace")[:300], asm, elf, compile_ms

    link_cmd = [
        args.gcc,
        "-march=armv8-a",
        str(asm),
        str(args.runtime),
        "-o",
        str(elf),
        "-static",
    ]
    result, _ = run_cmd(link_cmd, timeout=args.link_timeout)
    if result is None:
        return False, "LINK_TIMEOUT", asm, elf, compile_ms
    if result.returncode != 0:
        return False, "LINK_ERR: " + result.stderr.decode(errors="replace")[:300], asm, elf, compile_ms
    return True, "", asm, elf, compile_ms


def build_gcc_o2(args, case: Path, work_dir: Path):
    hdr = Path(__file__).with_name("sysy_for_gcc.h")
    gcc_src = preprocess_for_gcc(case, work_dir)
    asm = work_dir / "gcc_o2.s"
    elf = work_dir / "gcc_o2.elf"
    asm_cmd = [
        args.gcc,
        "-march=armv8-a",
        "-x", "c",
        "-include", str(hdr),
        str(gcc_src),
        "-O2",
        "-S",
        "-o",
        str(asm),
    ]
    result, compile_ms = run_cmd(asm_cmd, timeout=args.compile_timeout)
    if result is None:
        return False, "GCC_COMPILE_TIMEOUT", asm, elf, compile_ms
    if result.returncode != 0:
        return False, "GCC_COMPILE_ERR: " + result.stderr.decode(errors="replace")[:300], asm, elf, compile_ms

    link_cmd = [
        args.gcc,
        "-march=armv8-a",
        "-x", "c",
        "-include", str(hdr),
        str(gcc_src),
        "-O2",
        "-x", "none",
        str(args.runtime),
        "-o",
        str(elf),
        "-static",
    ]
    result, _ = run_cmd(link_cmd, timeout=args.link_timeout)
    if result is None:
        return False, "GCC_LINK_TIMEOUT", asm, elf, compile_ms
    if result.returncode != 0:
        return False, "GCC_LINK_ERR: " + result.stderr.decode(errors="replace")[:300], asm, elf, compile_ms
    return True, "", asm, elf, compile_ms


def compare_one(args, case: Path):
    rel = case.relative_to(args.cases) if case.is_relative_to(args.cases) else case
    rel_key = "_".join(case.with_suffix("").parts[-2:])
    work_dir = args.work_dir / rel_key
    work_dir.mkdir(parents=True, exist_ok=True)
    input_file = case.with_suffix(".in")
    stdin_data = input_file.read_bytes() if input_file.exists() else None

    ours_ok, ours_msg, ours_asm, ours_elf, ours_compile_ms = build_ours(args, case, work_dir)
    gcc_ok, gcc_msg, gcc_asm, gcc_elf, gcc_compile_ms = build_gcc_o2(args, case, work_dir)

    ours_run_ms = gcc_run_ms = None
    output_match = False
    status = "PASS"
    message = ""

    if not ours_ok:
        status = "OURS_BUILD_FAIL"
        message = ours_msg
    elif not gcc_ok:
        status = "GCC_BUILD_FAIL"
        message = gcc_msg
    else:
        ours_run_ms, ours_result = best_run_ms(args.qemu, ours_elf, stdin_data, args.runs, args.run_timeout)
        gcc_run_ms, gcc_result = best_run_ms(args.qemu, gcc_elf, stdin_data, args.runs, args.run_timeout)
        if ours_result is None:
            status = "OURS_RUN_TIMEOUT"
        elif gcc_result is None:
            status = "GCC_RUN_TIMEOUT"
        else:
            ours_out = normalized(ours_result.stdout, ours_result.returncode)
            gcc_out = normalized(gcc_result.stdout, gcc_result.returncode)
            output_match = ours_out.strip().splitlines() == gcc_out.strip().splitlines()
            if not output_match:
                status = "OUTPUT_DIFF"
                message = ours_out[:200]

    ratio = ""
    score = ""
    if status == "PASS" and ours_run_ms and gcc_run_ms and gcc_run_ms > 0 and ours_run_ms > 0:
        ratio_val = ours_run_ms / gcc_run_ms
        score_val = gcc_run_ms / ours_run_ms * 100.0
        ratio = f"{ratio_val:.4f}"
        score = f"{score_val:.2f}"

    return {
        "case": str(rel),
        "status": status,
        "output_match": output_match,
        "ours_compile_ms": ours_compile_ms,
        "gcc_o2_compile_ms": gcc_compile_ms,
        "ours_run_ms": ours_run_ms if ours_run_ms is not None else "",
        "gcc_o2_run_ms": gcc_run_ms if gcc_run_ms is not None else "",
        "ours_over_o2": ratio,
        "relative_score": score,
        "ours_asm_instr": count_asm_instructions(ours_asm),
        "gcc_o2_asm_instr": count_asm_instructions(gcc_asm),
        "message": message,
    }


def write_reports(rows, out_prefix: Path):
    out_prefix.parent.mkdir(parents=True, exist_ok=True)
    csv_path = out_prefix.with_suffix(".csv")
    md_path = out_prefix.with_suffix(".md")
    fields = [
        "case", "status", "output_match",
        "ours_compile_ms", "gcc_o2_compile_ms",
        "ours_run_ms", "gcc_o2_run_ms",
        "ours_over_o2", "relative_score",
        "ours_asm_instr", "gcc_o2_asm_instr", "message",
    ]
    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        for row in rows:
            writer.writerow(row)

    with md_path.open("w", encoding="utf-8") as f:
        f.write("| case | status | ours_ms | gcc_o2_ms | ours/O2 | score | ours_instr | gcc_instr |\n")
        f.write("|---|---:|---:|---:|---:|---:|---:|---:|\n")
        for row in rows:
            f.write(
                f"| `{row['case']}` | {row['status']} | "
                f"{row['ours_run_ms']} | {row['gcc_o2_run_ms']} | "
                f"{row['ours_over_o2']} | {row['relative_score']} | "
                f"{row['ours_asm_instr']} | {row['gcc_o2_asm_instr']} |\n"
            )
    return csv_path, md_path


def main():
    parser = argparse.ArgumentParser(description="Compare this compiler's -O1 output with aarch64 gcc -O2.")
    parser.add_argument("--compiler", type=Path, default=Path("./build/compiler"))
    parser.add_argument("--cases", type=Path, required=True)
    parser.add_argument("--runtime", type=Path, default=Path("./build/libsysy_runtime.a"))
    parser.add_argument("--work-dir", type=Path, default=Path("./build/o2-compare"))
    parser.add_argument("--report", type=Path, default=Path("./build/o2-compare/o2_compare"))
    parser.add_argument("--filter", default="")
    parser.add_argument("--core-ir", action="store_true", help="pass --experimental-core-ir to compiler")
    parser.add_argument(
        "--extra-compiler-arg",
        action="append",
        default=[],
        help="extra argument appended to each compiler invocation",
    )
    parser.add_argument("--runs", type=int, default=1)
    parser.add_argument("--gcc", default="aarch64-linux-gnu-gcc")
    parser.add_argument("--qemu", default="qemu-aarch64")
    parser.add_argument("--compile-timeout", type=int, default=120)
    parser.add_argument("--link-timeout", type=int, default=120)
    parser.add_argument("--run-timeout", type=int, default=300)
    args = parser.parse_args()

    if not args.compiler.exists():
        print(f"compiler not found: {args.compiler}", file=sys.stderr)
        return 2
    if not args.runtime.exists():
        print(f"runtime not found: {args.runtime}", file=sys.stderr)
        return 2
    if not shutil.which(args.gcc):
        print(f"gcc not found: {args.gcc}", file=sys.stderr)
        return 2
    if not shutil.which(args.qemu):
        print(f"qemu not found: {args.qemu}", file=sys.stderr)
        return 2

    cases = find_cases(args.cases)
    if args.filter:
        cases = [c for c in cases if args.filter in c.name or args.filter in str(c.parent)]
    if not cases:
        print(f"no .sy cases found under {args.cases}", file=sys.stderr)
        return 2

    rows = []
    for case in cases:
        row = compare_one(args, case)
        rows.append(row)
        print(
            f"{row['status']:>16} {row['case']} "
            f"ours={row['ours_run_ms']}ms gcc={row['gcc_o2_run_ms']}ms ratio={row['ours_over_o2']}",
            flush=True,
        )

    csv_path, md_path = write_reports(rows, args.report)
    comparable = [r for r in rows if r["status"] == "PASS" and r["relative_score"]]
    if comparable:
        scores = [float(r["relative_score"]) for r in comparable]
        geo = math.exp(sum(math.log(max(s, 1e-9)) for s in scores) / len(scores))
        print(f"\nComparable: {len(comparable)}/{len(rows)}")
        print(f"Geomean relative score: {geo:.2f}")
    print(f"Reports: {csv_path} {md_path}")
    return 0 if len(comparable) == len(rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
