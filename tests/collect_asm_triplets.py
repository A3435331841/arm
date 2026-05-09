#!/usr/bin/env python3
import argparse
import concurrent.futures
import csv
import shutil
import subprocess
import sys
from pathlib import Path

from perf_common import find_cases, preprocess_for_gcc


def case_family(case: Path) -> str:
    stem = case.stem
    if "-" in stem:
        head, tail = stem.rsplit("-", 1)
        if tail.isdigit():
            return head
    i = len(stem)
    while i > 0 and stem[i - 1].isdigit():
        i -= 1
    return stem[:i] or stem


def run_cmd(cmd, timeout: int):
    try:
        return subprocess.run(
            cmd,
            capture_output=True,
            timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        return None


def write_text(path: Path, text: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def copy_if_needed(src: Path, dst: Path):
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)


def collect_one(args, case: Path):
    family = case_family(case)
    case_dir = args.out_dir / case.stem
    case_dir.mkdir(parents=True, exist_ok=True)

    source_copy = case_dir / "source.sy"
    gcc_src = case_dir / "gcc_input.c"
    ours_asm = case_dir / "ours_current.s"
    gcc_o2_asm = case_dir / "gcc_o2.s"
    gcc_o3_asm = case_dir / "gcc_o3.s"

    copy_if_needed(case, source_copy)
    preprocessed = preprocess_for_gcc(case, case_dir)
    if preprocessed != gcc_src:
        shutil.move(str(preprocessed), str(gcc_src))

    ours_cmd = [str(args.compiler), "-S", "-o", str(ours_asm), str(case)]
    if args.opt:
        ours_cmd.append("-O1")
    if args.core_ir:
        ours_cmd.append("--experimental-core-ir")
    ours_cmd.extend(args.extra_compiler_arg)

    gcc_common = [
        args.gcc,
        "-march=armv8-a",
        "-x",
        "c",
        "-include",
        str(args.header),
        str(gcc_src),
    ]
    gcc_o2_cmd = gcc_common + ["-O2", "-S", "-o", str(gcc_o2_asm)]
    gcc_o3_cmd = gcc_common + ["-O3", "-S", "-o", str(gcc_o3_asm)]

    ours_result = run_cmd(ours_cmd, args.compile_timeout)
    gcc_o2_result = run_cmd(gcc_o2_cmd, args.compile_timeout)
    gcc_o3_result = run_cmd(gcc_o3_cmd, args.compile_timeout)

    write_text(case_dir / "ours_current.cmd.txt", " ".join(ours_cmd) + "\n")
    write_text(case_dir / "gcc_o2.cmd.txt", " ".join(gcc_o2_cmd) + "\n")
    write_text(case_dir / "gcc_o3.cmd.txt", " ".join(gcc_o3_cmd) + "\n")

    def record_result(name: str, result):
        if result is None:
            write_text(case_dir / f"{name}.stderr.txt", "TIMEOUT\n")
            return "TIMEOUT"
        write_text(
            case_dir / f"{name}.stderr.txt",
            result.stderr.decode(errors="replace"),
        )
        return "PASS" if result.returncode == 0 else f"ERR({result.returncode})"

    ours_status = record_result("ours_current", ours_result)
    gcc_o2_status = record_result("gcc_o2", gcc_o2_result)
    gcc_o3_status = record_result("gcc_o3", gcc_o3_result)

    return {
        "case": case.stem,
        "family": family,
        "source": str(case),
        "snapshot_dir": str(case_dir),
        "ours_current": ours_status,
        "gcc_o2": gcc_o2_status,
        "gcc_o3": gcc_o3_status,
    }


def write_reports(rows, out_dir: Path):
    csv_path = out_dir / "index.csv"
    md_path = out_dir / "README.md"
    fields = [
        "case",
        "family",
        "ours_current",
        "gcc_o2",
        "gcc_o3",
        "snapshot_dir",
        "source",
    ]
    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        for row in rows:
            writer.writerow(row)

    with md_path.open("w", encoding="utf-8") as f:
        f.write("# Performance ASM Triplets\n\n")
        f.write("每个性能样例目录下固定保留 3 份汇编：\n\n")
        f.write("- `ours_current.s`: 当前项目编译器输出（默认 `-O1 --experimental-core-ir`）\n")
        f.write("- `gcc_o2.s`: GCC `-O2` 输出\n")
        f.write("- `gcc_o3.s`: GCC `-O3` 输出\n\n")
        f.write("同时保留：\n\n")
        f.write("- `source.sy`: 原始 SysY 样例\n")
        f.write("- `gcc_input.c`: 供 GCC 编译的预处理版本\n")
        f.write("- `*.cmd.txt`: 生成命令\n")
        f.write("- `*.stderr.txt`: 编译 stderr\n\n")
        f.write("| case | family | ours_current | gcc_o2 | gcc_o3 | dir |\n")
        f.write("|---|---|---|---|---|---|\n")
        for row in rows:
            f.write(
                f"| `{row['case']}` | `{row['family']}` | {row['ours_current']} | "
                f"{row['gcc_o2']} | {row['gcc_o3']} | `{Path(row['snapshot_dir']).name}` |\n"
            )


def main():
    parser = argparse.ArgumentParser(
        description="Generate current/GCC -O2/GCC -O3 assembly snapshots for performance cases."
    )
    parser.add_argument("--compiler", type=Path, default=Path("./build/compiler"))
    parser.add_argument("--cases", type=Path, required=True)
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=Path("./asm-snapshots/performance"),
    )
    parser.add_argument(
        "--header",
        type=Path,
        default=Path("./tests/sysy_for_gcc.h"),
    )
    parser.add_argument("--gcc", default="aarch64-linux-gnu-gcc")
    parser.add_argument("--compile-timeout", type=int, default=120)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--opt", action="store_true")
    parser.add_argument("--core-ir", action="store_true")
    parser.add_argument(
        "--extra-compiler-arg",
        action="append",
        default=[],
        help="extra argument appended to each compiler invocation",
    )
    args = parser.parse_args()

    if not args.compiler.exists():
        print(f"compiler not found: {args.compiler}", file=sys.stderr)
        return 2
    if not args.header.exists():
        print(f"gcc header not found: {args.header}", file=sys.stderr)
        return 2
    if not shutil.which(args.gcc):
        print(f"gcc not found: {args.gcc}", file=sys.stderr)
        return 2

    cases = find_cases(args.cases)
    if not cases:
        print(f"no .sy cases found under {args.cases}", file=sys.stderr)
        return 2

    args.out_dir.mkdir(parents=True, exist_ok=True)
    rows = [None] * len(cases)

    with concurrent.futures.ThreadPoolExecutor(max_workers=max(args.jobs, 1)) as ex:
        future_map = {
            ex.submit(collect_one, args, case): idx
            for idx, case in enumerate(cases)
        }
        for future in concurrent.futures.as_completed(future_map):
            rows[future_map[future]] = future.result()

    write_reports(rows, args.out_dir)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
