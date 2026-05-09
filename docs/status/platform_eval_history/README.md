# Platform Eval History

- Official ordering source: `compiler2026-arm/testcases/performance/*.sy` sorted by filename.
- Previous snapshot: `2026-05-06_041201_platform_eval.csv` from `2026-05-06 04:12:01 +0800` in `/home/xiaobai/.codex/history.jsonl`.
- Current snapshot: `2026-05-06_074712_platform_eval.csv` from `2026-05-06 07:47:12 +0800` in `/home/xiaobai/.codex/history.jsonl`.
- Comparison: `2026-05-06_041201_vs_2026-05-06_074712.csv`.

## Summary

- Previous PASS count: `57/60`
- Current PASS count: `60/60`
- Functional regressions: `0`
- Functional fixes: `3`
- Uncached performance regressions (>5% slower): `3`
- Uncached performance improvements (>5% faster): `13`
- Cache-sensitive current cases: `9`

## Fixed Cases

- `huffman-01`: `WA -> AC`, `0.000000s -> 42.401079s`
- `huffman-02`: `WA -> AC`, `0.000000s -> 42.409275s`
- `huffman-03`: `WA -> AC`, `0.000000s -> 42.400854s`

## Regression Watchlist

- `01_mm3`: `105.063642s -> 112.456467s` (`7.04%`)
- `01_mm1`: `104.997359s -> 112.228279s` (`6.89%`)
- `01_mm2`: `105.043002s -> 112.112549s` (`6.73%`)

## Improvement Watchlist

- `crc1`: `0.663395s -> 0.005896s` (`-99.11%`)
- `crc2`: `0.664035s -> 0.006037s` (`-99.09%`)
- `crc3`: `0.663174s -> 0.006014s` (`-99.09%`)
- `h-1-02`: `25.097499s -> 15.791296s` (`-37.08%`)
- `h-1-01`: `285.412220s -> 182.523730s` (`-36.05%`)
- `h-1-03`: `135.048281s -> 87.506669s` (`-35.20%`)
- `fft1`: `58.676710s -> 49.756746s` (`-15.20%`)
- `fft0`: `27.653924s -> 23.460923s` (`-15.16%`)
- `03_sort1`: `11.732761s -> 10.349319s` (`-11.79%`)
- `03_sort3`: `1.732538s -> 1.591492s` (`-8.14%`)

## High Runtime Watchlist

- `many_mat_cal-1`: `220.049212s`
- `many_mat_cal-2`: `222.995303s`
- `many_mat_cal-3`: `223.947855s`
- `h-1-01`: `182.523730s`
- `matmul1`: `173.696510s`
- `matmul2`: `173.873850s`
- `matmul3`: `172.336632s`
- `h-4-03`: `113.439034s`
- `01_mm1`: `112.228279s`
- `01_mm2`: `112.112549s`
- `01_mm3`: `112.456467s`

## Suspicious Large Changes

- `crc1/crc2/crc3` all dropped from about `0.66s` to about `0.006s`, which is much larger than ordinary iteration noise.
- These three cases are not marked as cache hits in the platform log, so they are worth re-running once to confirm the platform timing caliber did not change.

## Cache-sensitive Cases

- `h-9-01`
- `h-9-02`
- `h-9-03`
- `optimization_scheduling1`
- `optimization_scheduling2`
- `optimization_scheduling3`
- `sl1`
- `sl2`
- `sl3`
