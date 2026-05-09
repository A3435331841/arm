#!/usr/bin/env python3
import argparse
import concurrent.futures
import csv
import shutil
import sys
import time
from pathlib import Path

from perf_common import (
    case_family,
    case_key,
    find_cases,
    normalized,
    preprocess_for_gcc,
    run_cmd,
    same_output,
)


def format_ms(value) -> str:
    if value in ("", None):
        return ""
    if isinstance(value, str):
        return value
    return f"{value:.1f}"


def collect_one(args, case: Path):
    case_id = case_key(case)
    family = case_family(case)
    rel_key = "_".join(case.with_suffix("").parts[-2:])
    work_dir = args.work_dir / rel_key
    work_dir.mkdir(parents=True, exist_ok=True)

    hdr = Path(__file__).with_name("sysy_for_gcc.h")
    gcc_src = preprocess_for_gcc(case, work_dir)
    asm = work_dir / "gcc_o2.s"
    elf = work_dir / "gcc_o2.elf"
    actual_file = work_dir / f"{case.stem}.actual"
    expected = case.with_suffix(".out")
    input_file = case.with_suffix(".in")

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
    compile_result, compile_ms = run_cmd(asm_cmd, timeout=args.compile_timeout)
    if compile_result is None:
        return {
            "case": case_id,
            "family": family,
            "status": "GCC_COMPILE_TIMEOUT",
            "gcc_o2_compile_ms": compile_ms,
            "gcc_o2_link_ms": 0.0,
            "gcc_o2_run_ms": 0.0,
            "message": "",
        }
    if compile_result.returncode != 0:
        return {
            "case": case_id,
            "family": family,
            "status": "GCC_COMPILE_ERR",
            "gcc_o2_compile_ms": compile_ms,
            "gcc_o2_link_ms": 0.0,
            "gcc_o2_run_ms": 0.0,
            "message": compile_result.stderr.decode(errors="replace")[:300],
        }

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
    link_result, link_ms = run_cmd(link_cmd, timeout=args.link_timeout)
    if link_result is None:
        return {
            "case": case_id,
            "family": family,
            "status": "GCC_LINK_TIMEOUT",
            "gcc_o2_compile_ms": compile_ms,
            "gcc_o2_link_ms": link_ms,
            "gcc_o2_run_ms": 0.0,
            "message": "",
        }
    if link_result.returncode != 0:
        return {
            "case": case_id,
            "family": family,
            "status": "GCC_LINK_ERR",
            "gcc_o2_compile_ms": compile_ms,
            "gcc_o2_link_ms": link_ms,
            "gcc_o2_run_ms": 0.0,
            "message": link_result.stderr.decode(errors="replace")[:300],
        }

    stdin_data = input_file.read_bytes() if input_file.exists() else None
    run_result, run_ms = run_cmd([args.qemu, str(elf)], timeout=args.run_timeout, stdin_data=stdin_data)
    if run_result is None:
        return {
            "case": case_id,
            "family": family,
            "status": "GCC_RUN_TIMEOUT",
            "gcc_o2_compile_ms": compile_ms,
            "gcc_o2_link_ms": link_ms,
            "gcc_o2_run_ms": run_ms,
            "message": "",
        }

    actual = normalized(run_result.stdout, run_result.returncode)
    actual_file.write_text(actual, encoding="utf-8")
    expected_status = "MISSING_OUT"
    message = ""
    if expected.exists():
        expected_status = "MATCH" if same_output(actual, expected) else "MISMATCH"
        if expected_status == "MISMATCH":
            message = actual[:300]

    return {
        "case": case_id,
        "family": family,
        "status": "PASS",
        "expected_status": expected_status,
        "gcc_o2_compile_ms": compile_ms,
        "gcc_o2_link_ms": link_ms,
        "gcc_o2_run_ms": run_ms,
        "message": message,
    }


def write_reports(rows, out_prefix: Path, summary):
    out_prefix.parent.mkdir(parents=True, exist_ok=True)
    csv_path = out_prefix.with_suffix(".csv")
    md_path = out_prefix.with_suffix(".md")
    fields = [
        "case",
        "family",
        "status",
        "expected_status",
        "gcc_o2_compile_ms",
        "gcc_o2_link_ms",
        "gcc_o2_run_ms",
        "message",
    ]
    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        for row in rows:
            writer.writerow(row)

    with md_path.open("w", encoding="utf-8") as f:
        f.write(f"- passed: {summary['passed']}/{summary['total']}\n")
        f.write(f"- wall_s: {summary['wall_s']:.1f}\n")
        f.write(f"- total_compile_ms: {summary['total_compile_ms']:.1f}\n")
        f.write(f"- total_link_ms: {summary['total_link_ms']:.1f}\n")
        f.write(f"- total_run_ms: {summary['total_run_ms']:.1f}\n")
        f.write(f"- jobs: {summary['jobs']}\n")
        f.write(f"- expected_match: {summary['expected_match']}\n")
        f.write(f"- expected_mismatch: {summary['expected_mismatch']}\n")
        f.write(f"- expected_missing_out: {summary['expected_missing_out']}\n")
        if summary["skipped_family_timeout"]:
            f.write(f"- skipped_family_timeout: {summary['skipped_family_timeout']}\n")
        f.write("\n")
        f.write("| case | family | status | expected | gcc_o2_compile_ms | gcc_o2_link_ms | gcc_o2_run_ms |\n")
        f.write("|---|---|---:|---:|---:|---:|---:|\n")
        for row in rows:
            f.write(
                f"| `{row['case']}` | `{row['family']}` | {row['status']} | {row.get('expected_status', '')} | "
                f"{format_ms(row['gcc_o2_compile_ms'])} | {format_ms(row['gcc_o2_link_ms'])} | "
                f"{format_ms(row['gcc_o2_run_ms'])} |\n"
            )
    return csv_path, md_path


def main():
    parser = argparse.ArgumentParser(description="Collect GCC -O2 ARM performance baseline.")
    parser.add_argument("--cases", type=Path, required=True)
    parser.add_argument("--runtime", type=Path, default=Path("./build/libsysy_runtime.a"))
    parser.add_argument("--work-dir", type=Path, default=Path("./build/o2-baseline"))
    parser.add_argument("--report", type=Path, default=Path("./build/o2-baseline/o2_baseline"))
    parser.add_argument("--filter", default="")
    parser.add_argument("--gcc", default="aarch64-linux-gnu-gcc")
    parser.add_argument("--qemu", default="qemu-aarch64")
    parser.add_argument("--compile-timeout", type=int, default=120)
    parser.add_argument("--link-timeout", type=int, default=120)
    parser.add_argument("--run-timeout", type=int, default=300)
    parser.add_argument("--jobs", type=int, default=1, help="number of cases to run in parallel")
    parser.add_argument(
        "--skip-family-timeout",
        dest="skip_family_timeout",
        action="store_true",
        help="skip later cases in the same family after a GCC_RUN_TIMEOUT",
    )
    parser.add_argument(
        "--no-skip-family-timeout",
        dest="skip_family_timeout",
        action="store_false",
        help="disable family timeout skipping",
    )
    parser.set_defaults(skip_family_timeout=True)
    args = parser.parse_args()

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

    args.work_dir.mkdir(parents=True, exist_ok=True)
    rows = [None] * len(cases)
    start = time.time()
    family_skip_enabled = args.skip_family_timeout and args.jobs <= 1
    if args.skip_family_timeout and args.jobs > 1:
        print("note: family timeout skip is disabled when --jobs > 1", flush=True)

    if args.jobs <= 1:
        timed_out_families = set()
        for i, case in enumerate(cases):
            family = case_family(case)
            if family_skip_enabled and family in timed_out_families:
                row = {
                    "case": case_key(case),
                    "family": family,
                    "status": "SKIPPED_FAMILY_TIMEOUT",
                    "expected_status": "",
                    "gcc_o2_compile_ms": 0.0,
                    "gcc_o2_link_ms": 0.0,
                    "gcc_o2_run_ms": 0.0,
                    "message": "skipped after earlier family timeout",
                }
            else:
                row = collect_one(args, case)
                if family_skip_enabled and row["status"] == "GCC_RUN_TIMEOUT":
                    timed_out_families.add(row["family"])
            rows[i] = row
            print(
                f"{row['status']:>22} {row['case']} "
                f"run={row['gcc_o2_run_ms']:.1f}ms",
                flush=True,
            )
    else:
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
            future_to_index = {
                pool.submit(collect_one, args, case): i
                for i, case in enumerate(cases)
            }
            for future in concurrent.futures.as_completed(future_to_index):
                i = future_to_index[future]
                row = future.result()
                rows[i] = row
                print(
                    f"{row['status']:>22} {row['case']} "
                    f"run={row['gcc_o2_run_ms']:.1f}ms",
                    flush=True,
                )

    rows = [row for row in rows if row is not None]
    passed = sum(1 for row in rows if row["status"] == "PASS")
    skipped_family_timeout = sum(1 for row in rows if row["status"] == "SKIPPED_FAMILY_TIMEOUT")
    expected_match = sum(1 for row in rows if row.get("expected_status") == "MATCH")
    expected_mismatch = sum(1 for row in rows if row.get("expected_status") == "MISMATCH")
    expected_missing_out = sum(1 for row in rows if row.get("expected_status") == "MISSING_OUT")
    wall_s = time.time() - start
    summary = {
        "passed": passed,
        "total": len(rows),
        "wall_s": wall_s,
        "total_compile_ms": sum(row["gcc_o2_compile_ms"] for row in rows),
        "total_link_ms": sum(row["gcc_o2_link_ms"] for row in rows),
        "total_run_ms": sum(row["gcc_o2_run_ms"] for row in rows),
        "jobs": args.jobs,
        "skipped_family_timeout": skipped_family_timeout,
        "expected_match": expected_match,
        "expected_mismatch": expected_mismatch,
        "expected_missing_out": expected_missing_out,
    }
    csv_path, md_path = write_reports(rows, args.report, summary)
    print(f"\nResult: {passed}/{len(rows)} passed in {wall_s:.1f}s")
    print(f"Total compile_ms: {summary['total_compile_ms']:.1f}")
    print(f"Total link_ms: {summary['total_link_ms']:.1f}")
    print(f"Total run_ms: {summary['total_run_ms']:.1f}")
    print(f"Reports: {csv_path} {md_path}")
    return 0 if all(row["status"] == "PASS" for row in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
