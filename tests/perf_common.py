import csv
import re
import subprocess
import time
from pathlib import Path


def find_cases(root: Path):
    return sorted(root.rglob("*.sy"))


def case_key(case: Path) -> str:
    parts = case.parts
    if len(parts) >= 2:
        return "/".join(parts[-2:])
    return case.name


def case_family(case: Path) -> str:
    stem = case.stem
    if "-" in stem:
        head, tail = stem.rsplit("-", 1)
        if tail.isdigit():
            return head
    match = re.match(r"^(.*?)(\d+)$", stem)
    if match and match.group(1):
        return match.group(1)
    return stem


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


def same_output(actual: str, expected_file: Path) -> bool:
    expected = expected_file.read_text(errors="replace")
    a_lines = [line.rstrip() for line in actual.strip().splitlines()]
    e_lines = [line.rstrip() for line in expected.strip().splitlines()]
    return a_lines == e_lines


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


def parse_ms(value):
    if value in ("", None):
        return None
    try:
        return float(value)
    except (TypeError, ValueError):
        return None


def relative_metrics(ours_ms, o2_ms):
    if ours_ms is None or o2_ms is None or ours_ms <= 0 or o2_ms <= 0:
        return "", ""
    ratio_val = ours_ms / o2_ms
    score_val = o2_ms / ours_ms * 100.0
    return f"{ratio_val:.4f}", f"{score_val:.2f}"


def load_baseline(path: Path):
    rows = {}
    if not path or not path.exists():
        return rows
    with path.open(newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            key = row.get("case", "")
            if key:
                rows[key] = row
    return rows
