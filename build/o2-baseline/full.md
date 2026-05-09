- passed: 60/60
- wall_s: 169.5
- total_compile_ms: 9255.7
- total_link_ms: 126084.7
- total_run_ms: 526174.0
- jobs: 4
- expected_match: 55
- expected_mismatch: 5
- expected_missing_out: 0

| case | family | status | expected | gcc_o2_compile_ms | gcc_o2_link_ms | gcc_o2_run_ms |
|---|---|---:|---:|---:|---:|---:|
| `performance/01_mm1.sy` | `01_mm` | PASS | MATCH | 144.6 | 2635.4 | 5793.8 |
| `performance/01_mm2.sy` | `01_mm` | PASS | MATCH | 134.4 | 2614.4 | 5755.8 |
| `performance/01_mm3.sy` | `01_mm` | PASS | MATCH | 140.2 | 2644.5 | 5736.6 |
| `performance/03_sort1.sy` | `03_sort` | PASS | MATCH | 163.1 | 2673.6 | 2437.7 |
| `performance/03_sort2.sy` | `03_sort` | PASS | MATCH | 158.4 | 1924.1 | 147.4 |
| `performance/03_sort3.sy` | `03_sort` | PASS | MATCH | 134.9 | 2307.3 | 304.5 |
| `performance/conv2d-1.sy` | `conv2d` | PASS | MATCH | 192.1 | 2470.2 | 838.8 |
| `performance/conv2d-2.sy` | `conv2d` | PASS | MATCH | 194.0 | 2498.6 | 287.9 |
| `performance/conv2d-3.sy` | `conv2d` | PASS | MATCH | 164.4 | 2487.1 | 127.6 |
| `performance/crc1.sy` | `crc` | PASS | MATCH | 150.0 | 2551.4 | 38.0 |
| `performance/crc2.sy` | `crc` | PASS | MATCH | 127.2 | 2575.6 | 34.9 |
| `performance/crc3.sy` | `crc` | PASS | MATCH | 130.3 | 2547.3 | 35.7 |
| `performance/crypto-1.sy` | `crypto` | PASS | MATCH | 198.6 | 2540.9 | 130.6 |
| `performance/crypto-2.sy` | `crypto` | PASS | MATCH | 171.6 | 2359.4 | 107.2 |
| `performance/crypto-3.sy` | `crypto` | PASS | MATCH | 194.1 | 2384.9 | 73.5 |
| `performance/fft0.sy` | `fft` | PASS | MATCH | 348.3 | 2442.3 | 7150.5 |
| `performance/fft1.sy` | `fft` | PASS | MATCH | 267.2 | 2437.4 | 13930.2 |
| `performance/fft2.sy` | `fft` | PASS | MATCH | 295.0 | 2518.4 | 84.0 |
| `performance/h-1-01.sy` | `h-1` | PASS | MATCH | 134.9 | 2379.7 | 33087.9 |
| `performance/h-1-02.sy` | `h-1` | PASS | MATCH | 136.6 | 1847.3 | 3322.5 |
| `performance/h-1-03.sy` | `h-1` | PASS | MATCH | 121.1 | 2043.2 | 14907.2 |
| `performance/h-10-01.sy` | `h-10` | PASS | MATCH | 156.3 | 1882.9 | 81.5 |
| `performance/h-10-02.sy` | `h-10` | PASS | MISMATCH | 120.8 | 1618.1 | 150.8 |
| `performance/h-10-03.sy` | `h-10` | PASS | MISMATCH | 117.1 | 1651.2 | 232.3 |
| `performance/h-4-01.sy` | `h-4` | PASS | MISMATCH | 123.4 | 1780.4 | 1771.6 |
| `performance/h-4-02.sy` | `h-4` | PASS | MISMATCH | 109.7 | 1952.8 | 5266.9 |
| `performance/h-4-03.sy` | `h-4` | PASS | MISMATCH | 135.0 | 1574.2 | 9560.9 |
| `performance/h-5-01.sy` | `h-5` | PASS | MATCH | 176.0 | 1698.2 | 5044.1 |
| `performance/h-5-02.sy` | `h-5` | PASS | MATCH | 138.0 | 1720.9 | 4679.2 |
| `performance/h-5-03.sy` | `h-5` | PASS | MATCH | 137.5 | 1782.2 | 6019.1 |
| `performance/h-8-01.sy` | `h-8` | PASS | MATCH | 137.9 | 1853.0 | 6311.9 |
| `performance/h-8-02.sy` | `h-8` | PASS | MATCH | 167.4 | 2161.8 | 5878.8 |
| `performance/h-8-03.sy` | `h-8` | PASS | MATCH | 135.3 | 2199.6 | 5232.7 |
| `performance/h-9-01.sy` | `h-9` | PASS | MATCH | 133.6 | 2066.7 | 41.3 |
| `performance/h-9-02.sy` | `h-9` | PASS | MATCH | 125.0 | 2087.2 | 49.9 |
| `performance/h-9-03.sy` | `h-9` | PASS | MATCH | 128.3 | 2601.5 | 49.3 |
| `performance/huffman-01.sy` | `huffman` | PASS | MATCH | 185.6 | 2639.8 | 57634.8 |
| `performance/huffman-02.sy` | `huffman` | PASS | MATCH | 252.2 | 2527.8 | 57245.9 |
| `performance/huffman-03.sy` | `huffman` | PASS | MATCH | 207.4 | 2296.0 | 57164.6 |
| `performance/knapsack_naive-1.sy` | `knapsack_naive` | PASS | MATCH | 128.6 | 2175.1 | 2034.0 |
| `performance/knapsack_naive-2.sy` | `knapsack_naive` | PASS | MATCH | 119.5 | 2059.0 | 1580.0 |
| `performance/knapsack_naive-3.sy` | `knapsack_naive` | PASS | MATCH | 119.5 | 2034.8 | 1466.4 |
| `performance/many_mat_cal-1.sy` | `many_mat_cal` | PASS | MATCH | 128.7 | 1863.2 | 46801.2 |
| `performance/many_mat_cal-2.sy` | `many_mat_cal` | PASS | MATCH | 127.8 | 1800.7 | 47467.7 |
| `performance/many_mat_cal-3.sy` | `many_mat_cal` | PASS | MATCH | 140.9 | 1929.9 | 47077.0 |
| `performance/matmul1.sy` | `matmul` | PASS | MATCH | 214.0 | 1587.7 | 12962.3 |
| `performance/matmul2.sy` | `matmul` | PASS | MATCH | 156.2 | 1718.0 | 12725.5 |
| `performance/matmul3.sy` | `matmul` | PASS | MATCH | 122.0 | 1996.1 | 12021.5 |
| `performance/optimization_scheduling1.sy` | `optimization_scheduling` | PASS | MATCH | 122.1 | 1614.7 | 42.1 |
| `performance/optimization_scheduling2.sy` | `optimization_scheduling` | PASS | MATCH | 212.1 | 1713.1 | 38.2 |
| `performance/optimization_scheduling3.sy` | `optimization_scheduling` | PASS | MATCH | 100.9 | 1551.1 | 45.6 |
| `performance/shuffle0.sy` | `shuffle` | PASS | MATCH | 113.7 | 1531.9 | 3012.5 |
| `performance/shuffle1.sy` | `shuffle` | PASS | MATCH | 112.2 | 1788.8 | 5592.5 |
| `performance/shuffle2.sy` | `shuffle` | PASS | MATCH | 125.7 | 1914.6 | 606.6 |
| `performance/sl1.sy` | `sl` | PASS | MATCH | 146.4 | 2078.5 | 5077.6 |
| `performance/sl2.sy` | `sl` | PASS | MATCH | 127.4 | 1893.0 | 2250.1 |
| `performance/sl3.sy` | `sl` | PASS | MATCH | 123.3 | 2341.1 | 639.0 |
| `performance/transpose0.sy` | `transpose` | PASS | MATCH | 171.2 | 2185.6 | 1689.5 |
| `performance/transpose1.sy` | `transpose` | PASS | MATCH | 138.5 | 1672.5 | 2662.1 |
| `performance/transpose2.sy` | `transpose` | PASS | MATCH | 117.2 | 1657.6 | 3634.7 |
