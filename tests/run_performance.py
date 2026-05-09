#!/usr/bin/env python3
import argparse
import concurrent.futures
import csv
import math
import shutil
import sys
import time
from pathlib import Path

from perf_common import (
    case_family,
    case_key,
    find_cases,
    load_baseline,
    normalized,
    parse_ms,
    relative_metrics,
    run_cmd,
    same_output,
)


def format_ms(value) -> str:
    if value in ("", None):
        return ""
    if isinstance(value, str):
        return value
    return f"{value:.1f}"


def enrich_with_baseline(row, baseline_rows):
    baseline = baseline_rows.get(row["case"])
    row["o2_status"] = ""
    row["o2_compile_ms"] = ""
    row["o2_run_ms"] = ""
    row["ours_over_o2"] = ""
    row["relative_score"] = ""
    if not baseline:
        return row

    row["o2_status"] = baseline.get("status", "")
    o2_compile_ms = parse_ms(
        baseline.get("gcc_o2_compile_ms", baseline.get("o2_compile_ms", ""))
    )
    o2_run_ms = parse_ms(
        baseline.get("gcc_o2_run_ms", baseline.get("o2_run_ms", ""))
    )
    row["o2_compile_ms"] = o2_compile_ms if o2_compile_ms is not None else ""
    row["o2_run_ms"] = o2_run_ms if o2_run_ms is not None else ""
    if row["status"] == "PASS" and row["o2_status"] == "PASS":
        ratio, score = relative_metrics(row["run_ms"], row["o2_run_ms"])
        row["ours_over_o2"] = ratio
        row["relative_score"] = score
    return row


def run_one(args, case: Path):
    case_id = case_key(case)
    family = case_family(case)
    rel_key = "_".join(case.with_suffix("").parts[-2:])
    work_dir = args.work_dir / rel_key
    work_dir.mkdir(parents=True, exist_ok=True)

    asm = work_dir / f"{case.stem}.s"
    elf = work_dir / f"{case.stem}.elf"
    actual_file = work_dir / f"{case.stem}.actual"
    expected = case.with_suffix(".out")
    input_file = case.with_suffix(".in")

    compile_cmd = [str(args.compiler), "-S", "-o", str(asm), str(case)]
    if args.opt:
        compile_cmd.append("-O1")
    if args.core_ir:
        compile_cmd.append("--experimental-core-ir")
    compile_cmd.extend(args.extra_compiler_arg)
    compile_result, compile_ms = run_cmd(compile_cmd, timeout=args.compile_timeout)
    if compile_result is None:
        return {
            "case": case_id, "family": family, "status": "COMPILE_TIMEOUT",
            "compile_ms": compile_ms, "link_ms": 0.0, "run_ms": 0.0,
            "message": "",
        }
    if compile_result.returncode != 0:
        return {
            "case": case_id, "family": family, "status": "COMPILE_ERR",
            "compile_ms": compile_ms, "link_ms": 0.0, "run_ms": 0.0,
            "message": compile_result.stderr.decode(errors="replace")[:300],
        }

    link_cmd = [
        args.gcc,
        "-march=armv8-a",
        str(asm),
        str(args.runtime),
        "-o",
        str(elf),
        "-static",
    ]
    link_result, link_ms = run_cmd(link_cmd, timeout=args.link_timeout)
    if link_result is None:
        return {
            "case": case_id, "family": family, "status": "LINK_TIMEOUT",
            "compile_ms": compile_ms, "link_ms": link_ms, "run_ms": 0.0,
            "message": "",
        }
    if link_result.returncode != 0:
        return {
            "case": case_id, "family": family, "status": "LINK_ERR",
            "compile_ms": compile_ms, "link_ms": link_ms, "run_ms": 0.0,
            "message": link_result.stderr.decode(errors="replace")[:300],
        }

    stdin_data = input_file.read_bytes() if input_file.exists() else None
    run_result, run_ms = run_cmd(
        [args.qemu, str(elf)],
        timeout=args.run_timeout,
        stdin_data=stdin_data,
    )
    if run_result is None:
        return {
            "case": case_id, "family": family, "status": "RUN_TIMEOUT",
            "compile_ms": compile_ms, "link_ms": link_ms, "run_ms": run_ms,
            "message": "",
        }

    actual = normalized(run_result.stdout, run_result.returncode)
    actual_file.write_text(actual, encoding="utf-8")
    if not expected.exists():
        return {
            "case": case_id, "family": family, "status": "MISSING_OUT",
            "compile_ms": compile_ms, "link_ms": link_ms, "run_ms": run_ms,
            "message": "",
        }
    if not same_output(actual, expected):
        return {
            "case": case_id, "family": family, "status": "WRONG",
            "compile_ms": compile_ms, "link_ms": link_ms, "run_ms": run_ms,
            "message": actual[:300],
        }

    return {
        "case": case_id, "family": family, "status": "PASS",
        "compile_ms": compile_ms, "link_ms": link_ms, "run_ms": run_ms,
        "message": "",
    }


def write_reports(rows, out_prefix: Path, summary):
    out_prefix.parent.mkdir(parents=True, exist_ok=True)
    csv_path = out_prefix.with_suffix(".csv")
    md_path = out_prefix.with_suffix(".md")
    fields = [
        "case",
        "family",
        "status",
        "compile_ms",
        "link_ms",
        "run_ms",
        "o2_status",
        "o2_compile_ms",
        "o2_run_ms",
        "ours_over_o2",
        "relative_score",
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
        f.write(f"- jobs: {summary['jobs']}\n\n")
        if summary["comparable"]:
            f.write(f"- comparable_vs_o2: {summary['comparable']}/{summary['total']}\n")
            f.write(f"- geomean_relative_score: {summary['geomean_score']:.2f}\n")
        if summary["skipped_family_timeout"]:
            f.write(f"- skipped_family_timeout: {summary['skipped_family_timeout']}\n")
        f.write("\n")
        f.write("| case | family | status | compile_ms | link_ms | run_ms | o2_status | o2_run_ms | ours/O2 | score |\n")
        f.write("|---|---|---:|---:|---:|---:|---:|---:|---:|---:|\n")
        for row in rows:
            f.write(
                f"| `{row['case']}` | `{row['family']}` | {row['status']} | "
                f"{format_ms(row['compile_ms'])} | {format_ms(row['link_ms'])} | {format_ms(row['run_ms'])} | "
                f"{row['o2_status']} | {format_ms(row['o2_run_ms'])} | "
                f"{row['ours_over_o2']} | {row['relative_score']} |\n"
            )
    return csv_path, md_path


def main():
    parser = argparse.ArgumentParser(description="Run ARM performance correctness and timing tests.")
    parser.add_argument("--compiler", type=Path, default=Path("./build/compiler"))
    parser.add_argument("--cases", type=Path, required=True)
    parser.add_argument("--runtime", type=Path, default=Path("./build/libsysy_runtime.a"))
    parser.add_argument("--work-dir", type=Path, default=Path("./build/perf-work"))
    parser.add_argument("--report", type=Path, default=Path("./build/perf-work/performance_report"))
    parser.add_argument("--o2-baseline", type=Path, help="CSV report generated by collect_o2_baseline.py")
    parser.add_argument("--filter", default="")
    parser.add_argument("--opt", action="store_true", help="pass -O1 to compiler")
    parser.add_argument("--core-ir", action="store_true", help="pass --experimental-core-ir to compiler")
    parser.add_argument(
        "--extra-compiler-arg",
        action="append",
        default=[],
        help="extra argument appended to each compiler invocation",
    )
    parser.add_argument("--gcc", default="aarch64-linux-gnu-gcc")
    parser.add_argument("--qemu", default="qemu-aarch64")
    parser.add_argument("--compile-timeout", type=int, default=60)
    parser.add_argument("--link-timeout", type=int, default=60)
    parser.add_argument("--run-timeout", type=int, default=300)
    parser.add_argument("--jobs", type=int, default=1, help="number of cases to run in parallel")
    parser.add_argument(
        "--skip-family-timeout",
        dest="skip_family_timeout",
        action="store_true",
        help="skip later cases in the same family after a RUN_TIMEOUT",
    )
    parser.add_argument(
        "--no-skip-family-timeout",
        dest="skip_family_timeout",
        action="store_false",
        help="disable family timeout skipping",
    )
    parser.set_defaults(skip_family_timeout=True)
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
    if args.o2_baseline and not args.o2_baseline.exists():
        print(f"o2 baseline not found: {args.o2_baseline}", file=sys.stderr)
        return 2

    cases = find_cases(args.cases)
    if args.filter:
        cases = [c for c in cases if args.filter in c.name or args.filter in str(c.parent)]
    if not cases:
        print(f"no .sy cases found under {args.cases}", file=sys.stderr)
        return 2

    args.work_dir.mkdir(parents=True, exist_ok=True)
    baseline_rows = load_baseline(args.o2_baseline) if args.o2_baseline else {}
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
                    "compile_ms": 0.0,
                    "link_ms": 0.0,
                    "run_ms": 0.0,
                    "message": "skipped after earlier family timeout",
                }
            else:
                row = run_one(args, case)
                if family_skip_enabled and row["status"] == "RUN_TIMEOUT":
                    timed_out_families.add(row["family"])
            row = enrich_with_baseline(row, baseline_rows)
            rows[i] = row
            print(
                f"{row['status']:>22} {row['case']} "
                f"run={row['run_ms']:.1f}ms o2={format_ms(row['o2_run_ms'])}ms "
                f"ratio={row['ours_over_o2']}",
                flush=True,
            )
    else:
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
            future_to_index = {
                pool.submit(run_one, args, case): i
                for i, case in enumerate(cases)
            }
            for future in concurrent.futures.as_completed(future_to_index):
                i = future_to_index[future]
                row = enrich_with_baseline(future.result(), baseline_rows)
                rows[i] = row
                print(
                    f"{row['status']:>22} {row['case']} "
                    f"run={row['run_ms']:.1f}ms o2={format_ms(row['o2_run_ms'])}ms "
                    f"ratio={row['ours_over_o2']}",
                    flush=True,
                )

    rows = [row for row in rows if row is not None]
    passed = sum(1 for row in rows if row["status"] == "PASS")
    skipped_family_timeout = sum(1 for row in rows if row["status"] == "SKIPPED_FAMILY_TIMEOUT")
    comparable_scores = [float(row["relative_score"]) for row in rows if row["relative_score"]]
    wall_s = time.time() - start
    summary = {
        "passed": passed,
        "total": len(rows),
        "wall_s": wall_s,
        "total_compile_ms": sum(row["compile_ms"] for row in rows),
        "total_link_ms": sum(row["link_ms"] for row in rows),
        "total_run_ms": sum(row["run_ms"] for row in rows),
        "jobs": args.jobs,
        "comparable": len(comparable_scores),
        "geomean_score": math.exp(sum(math.log(score) for score in comparable_scores) / len(comparable_scores))
        if comparable_scores else 0.0,
        "skipped_family_timeout": skipped_family_timeout,
    }
    csv_path, md_path = write_reports(rows, args.report, summary)
    print(f"\nResult: {passed}/{len(rows)} passed in {wall_s:.1f}s")
    print(f"Total compile_ms: {summary['total_compile_ms']:.1f}")
    print(f"Total link_ms: {summary['total_link_ms']:.1f}")
    print(f"Total run_ms: {summary['total_run_ms']:.1f}")
    if comparable_scores:
        print(f"Comparable vs O2: {summary['comparable']}/{len(rows)}")
        print(f"Geomean relative score: {summary['geomean_score']:.2f}")
    print(f"Reports: {csv_path} {md_path}")
    return 0 if all(row["status"] == "PASS" for row in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
