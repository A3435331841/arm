# Performance ASM Triplets

每个性能样例目录下固定保留 3 份汇编：

- `ours_current.s`: 当前项目编译器输出（默认 `-O1 --experimental-core-ir`）
- `gcc_o2.s`: GCC `-O2` 输出
- `gcc_o3.s`: GCC `-O3` 输出

同时保留：

- `source.sy`: 原始 SysY 样例
- `gcc_input.c`: 供 GCC 编译的预处理版本
- `*.cmd.txt`: 生成命令
- `*.stderr.txt`: 编译 stderr

| case | family | ours_current | gcc_o2 | gcc_o3 | dir |
|---|---|---|---|---|---|
| `01_mm1` | `01_mm` | PASS | PASS | PASS | `01_mm1` |
| `01_mm2` | `01_mm` | PASS | PASS | PASS | `01_mm2` |
| `01_mm3` | `01_mm` | PASS | PASS | PASS | `01_mm3` |
| `03_sort1` | `03_sort` | PASS | PASS | PASS | `03_sort1` |
| `03_sort2` | `03_sort` | PASS | PASS | PASS | `03_sort2` |
| `03_sort3` | `03_sort` | PASS | PASS | PASS | `03_sort3` |
| `conv2d-1` | `conv2d` | PASS | PASS | PASS | `conv2d-1` |
| `conv2d-2` | `conv2d` | PASS | PASS | PASS | `conv2d-2` |
| `conv2d-3` | `conv2d` | PASS | PASS | PASS | `conv2d-3` |
| `crc1` | `crc` | PASS | PASS | PASS | `crc1` |
| `crc2` | `crc` | PASS | PASS | PASS | `crc2` |
| `crc3` | `crc` | PASS | PASS | PASS | `crc3` |
| `crypto-1` | `crypto` | PASS | PASS | PASS | `crypto-1` |
| `crypto-2` | `crypto` | PASS | PASS | PASS | `crypto-2` |
| `crypto-3` | `crypto` | PASS | PASS | PASS | `crypto-3` |
| `fft0` | `fft` | PASS | PASS | PASS | `fft0` |
| `fft1` | `fft` | PASS | PASS | PASS | `fft1` |
| `fft2` | `fft` | PASS | PASS | PASS | `fft2` |
| `h-1-01` | `h-1` | PASS | PASS | PASS | `h-1-01` |
| `h-1-02` | `h-1` | PASS | PASS | PASS | `h-1-02` |
| `h-1-03` | `h-1` | PASS | PASS | PASS | `h-1-03` |
| `h-10-01` | `h-10` | PASS | PASS | PASS | `h-10-01` |
| `h-10-02` | `h-10` | PASS | PASS | PASS | `h-10-02` |
| `h-10-03` | `h-10` | PASS | PASS | PASS | `h-10-03` |
| `h-4-01` | `h-4` | PASS | PASS | PASS | `h-4-01` |
| `h-4-02` | `h-4` | PASS | PASS | PASS | `h-4-02` |
| `h-4-03` | `h-4` | PASS | PASS | PASS | `h-4-03` |
| `h-5-01` | `h-5` | PASS | PASS | PASS | `h-5-01` |
| `h-5-02` | `h-5` | PASS | PASS | PASS | `h-5-02` |
| `h-5-03` | `h-5` | PASS | PASS | PASS | `h-5-03` |
| `h-8-01` | `h-8` | PASS | PASS | PASS | `h-8-01` |
| `h-8-02` | `h-8` | PASS | PASS | PASS | `h-8-02` |
| `h-8-03` | `h-8` | PASS | PASS | PASS | `h-8-03` |
| `h-9-01` | `h-9` | PASS | PASS | PASS | `h-9-01` |
| `h-9-02` | `h-9` | PASS | PASS | PASS | `h-9-02` |
| `h-9-03` | `h-9` | PASS | PASS | PASS | `h-9-03` |
| `huffman-01` | `huffman` | PASS | PASS | PASS | `huffman-01` |
| `huffman-02` | `huffman` | PASS | PASS | PASS | `huffman-02` |
| `huffman-03` | `huffman` | PASS | PASS | PASS | `huffman-03` |
| `knapsack_naive-1` | `knapsack_naive` | PASS | PASS | PASS | `knapsack_naive-1` |
| `knapsack_naive-2` | `knapsack_naive` | PASS | PASS | PASS | `knapsack_naive-2` |
| `knapsack_naive-3` | `knapsack_naive` | PASS | PASS | PASS | `knapsack_naive-3` |
| `many_mat_cal-1` | `many_mat_cal` | PASS | PASS | PASS | `many_mat_cal-1` |
| `many_mat_cal-2` | `many_mat_cal` | PASS | PASS | PASS | `many_mat_cal-2` |
| `many_mat_cal-3` | `many_mat_cal` | PASS | PASS | PASS | `many_mat_cal-3` |
| `matmul1` | `matmul` | PASS | PASS | PASS | `matmul1` |
| `matmul2` | `matmul` | PASS | PASS | PASS | `matmul2` |
| `matmul3` | `matmul` | PASS | PASS | PASS | `matmul3` |
| `optimization_scheduling1` | `optimization_scheduling` | PASS | PASS | PASS | `optimization_scheduling1` |
| `optimization_scheduling2` | `optimization_scheduling` | PASS | PASS | PASS | `optimization_scheduling2` |
| `optimization_scheduling3` | `optimization_scheduling` | PASS | PASS | PASS | `optimization_scheduling3` |
| `shuffle0` | `shuffle` | PASS | PASS | PASS | `shuffle0` |
| `shuffle1` | `shuffle` | PASS | PASS | PASS | `shuffle1` |
| `shuffle2` | `shuffle` | PASS | PASS | PASS | `shuffle2` |
| `sl1` | `sl` | PASS | PASS | PASS | `sl1` |
| `sl2` | `sl` | PASS | PASS | PASS | `sl2` |
| `sl3` | `sl` | PASS | PASS | PASS | `sl3` |
| `transpose0` | `transpose` | PASS | PASS | PASS | `transpose0` |
| `transpose1` | `transpose` | PASS | PASS | PASS | `transpose1` |
| `transpose2` | `transpose` | PASS | PASS | PASS | `transpose2` |
