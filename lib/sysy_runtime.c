/**
 * SysY2022 运行时库（sysy_runtime.c）
 * 实现了 SysY 语言规范要求的所有内置 I/O 函数和计时函数
 *
 * 编译方式（RISC-V）：
 *   riscv64-linux-gnu-gcc -march=rv64gc -c sysy_runtime.c -o sysy_runtime.o
 *   ar rcs sysy_runtime.a sysy_runtime.o
 *
 * 编译方式（ARM）：
 *   aarch64-linux-gnu-gcc -march=armv8-a -c sysy_runtime.c -o sysy_runtime.o
 *   ar rcs sysy_runtime.a sysy_runtime.o
 */

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <stdint.h>

/* ============================================================
 * 整型 I/O
 * ============================================================ */

/**
 * getint: 从标准输入读取一个整数
 */
int getint() {
    int t;
    scanf("%d", &t);
    return t;
}

/**
 * getch: 从标准输入读取一个字符（以 ASCII 码返回）
 */
int getch() {
    char c;
    scanf("%c", &c);
    return (int)c;
}

/**
 * getarray: 从标准输入读取 n 个整数到数组 a
 * 格式：第一个数是数组长度 n，然后读取 n 个整数
 * 返回值：读取的元素个数 n
 */
int getarray(int a[]) {
    int n;
    scanf("%d", &n);
    for (int i = 0; i < n; i++)
        scanf("%d", &a[i]);
    return n;
}

/**
 * putint: 输出一个整数，不带换行（SysY2022 竞赛规范）
 */
void putint(int a) {
    printf("%d", a);
}

/**
 * putch: 输出单个字符（不加换行）
 */
void putch(int a) {
    printf("%c", (char)a);
}

/**
 * putarray: 输出整数数组
 * 格式：先输出 "n:"，然后空格分隔输出每个元素，最后换行
 * 例：putarray(3, {1,2,3}) → "3: 1 2 3\n"
 */
void putarray(int n, int a[]) {
    printf("%d:", n);
    for (int i = 0; i < n; i++)
        printf(" %d", a[i]);
    printf("\n");
}

/* ============================================================
 * 浮点 I/O（2025年新增）
 * ============================================================ */

/**
 * getfloat: 从标准输入读取一个浮点数
 */
float getfloat() {
    float t;
    scanf("%f", &t);
    return t;
}

/**
 * getfarray: 从标准输入读取 n 个浮点数到数组 a
 * 返回值：读取的元素个数 n
 */
int getfarray(float a[]) {
    int n;
    scanf("%d", &n);
    for (int i = 0; i < n; i++)
        scanf("%f", &a[i]);
    return n;
}

/**
 * putfloat: 输出一个浮点数（%f 格式，6位小数），不带换行
 * 例：putfloat(3.14) → "3.140000"
 */
void putfloat(float a) {
    printf("%a", a);
}

/**
 * putfarray: 输出浮点数组
 * 格式：先输出 "n:"，然后空格分隔输出每个元素（%f），最后换行
 */
void putfarray(int n, float a[]) {
    printf("%d:", n);
    for (int i = 0; i < n; i++)
        printf(" %a", a[i]);
    printf("\n");
}

/* ============================================================
 * 计时函数（用于性能测试）
 * SysY 代码中调用 starttime() / stoptime()
 * 编译器将其翻译为 _sysy_starttime(line) / _sysy_stoptime(line)
 * ============================================================ */

/* 存储计时区间信息（最多支持 1024 个计时区间） */
#define SYSY_MAX_TIMERS 1024

static struct {
    struct timespec start;
    int             startLine;
    long long       elapsed_ms; // 本区间累计毫秒
    int             count;      // 调用次数
} _sysy_timers[SYSY_MAX_TIMERS];

static int _sysy_timer_cnt = 0;

/**
 * _sysy_starttime: 记录某个计时区间的开始时间
 * lineno: SysY 源码中 starttime() 调用所在的行号（由编译器自动传入）
 */
void _sysy_starttime(int lineno) {
    if (_sysy_timer_cnt < SYSY_MAX_TIMERS) {
        _sysy_timers[_sysy_timer_cnt].startLine = lineno;
        clock_gettime(CLOCK_PROCESS_CPUTIME_ID,
                      &_sysy_timers[_sysy_timer_cnt].start);
        // 不自增 cnt，stoptime 时才确认
    }
}

/**
 * _sysy_stoptime: 记录某个计时区间的结束时间，计算时长
 * lineno: SysY 源码中 stoptime() 调用所在的行号
 */
void _sysy_stoptime(int lineno) {
    struct timespec end;
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &end);

    long long ms = (long long)(end.tv_sec  - _sysy_timers[_sysy_timer_cnt].start.tv_sec)  * 1000
                 + (long long)(end.tv_nsec - _sysy_timers[_sysy_timer_cnt].start.tv_nsec) / 1000000;

    _sysy_timers[_sysy_timer_cnt].elapsed_ms += ms;
    _sysy_timers[_sysy_timer_cnt].count++;

    /* 将计时结果输出到 stderr（不影响 stdout 的功能测试结果）*/
    fprintf(stderr, "Timer@%d-%d: %lldms\n",
            _sysy_timers[_sysy_timer_cnt].startLine,
            lineno,
            _sysy_timers[_sysy_timer_cnt].elapsed_ms);

    if (_sysy_timer_cnt + 1 < SYSY_MAX_TIMERS)
        ++_sysy_timer_cnt;
}
