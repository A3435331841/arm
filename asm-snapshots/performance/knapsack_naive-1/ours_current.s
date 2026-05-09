  .arch armv8-a
  .file "program.sy"

  .bss
  .global N
  .align 2
N:
  .zero 4

  .bss
  .global W
  .align 2
W:
  .zero 4

  .bss
  .global weight
  .align 2
weight:
  .zero 200

  .bss
  .global value
  .align 2
value:
  .zero 200

  .text

  .global knapsack_naive
  .type knapsack_naive, %function
knapsack_naive:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #144
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x24, [x29, #-48]
  stur x28, [x29, #-56]
  stur w0, [x29, #-60]
  mov w22, w0
  stur w1, [x29, #-64]
  mov w21, w1
knapsack_naive.entry0:
  mov w1, w22
  cmp  w1, #0
  cset w0, eq
  stur w0, [x29, #-68]
  cmp  w0, #0
  b.ne .Lphi_true0
  b knapsack_naive.sc.rhs3
.Lphi_true0:
  mov w24, w0
  b knapsack_naive.sc.end2
knapsack_naive.ret1:
  mov w0, w23
  ldur x28, [x29, #-56]
  ldur x24, [x29, #-48]
  ldur x23, [x29, #-40]
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
knapsack_naive.sc.end2:
  mov w1, w24
  cmp  w1, #0
  b.ne knapsack_naive.then4
  b knapsack_naive.endif5
knapsack_naive.sc.rhs3:
  mov w1, w21
  cmp  w1, #0
  cset w0, eq
  stur w0, [x29, #-76]
  mov w24, w0
  b knapsack_naive.sc.end2
knapsack_naive.then4:
  mov w23, #0
  b knapsack_naive.ret1
knapsack_naive.endif5:
  mov w1, w22
  sub w0, w1, #1
  stur w0, [x29, #-80]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-84]
  adrp x10, weight
  add  x10, x10, :lo12:weight
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  mov w0, w21
  cmp  w1, w0
  b.gt knapsack_naive.then6
  b knapsack_naive.else7
knapsack_naive.then6:
  ldur w0, [x29, #-80]
  mov w1, w21
  bl knapsack_naive
  stur w0, [x29, #-88]
  mov w23, w0
  b knapsack_naive.ret1
knapsack_naive.else7:
  ldur w0, [x29, #-80]
  mov w1, w21
  bl knapsack_naive
  stur w0, [x29, #-92]
  mov w19, w0
  adrp x10, value
  add  x10, x10, :lo12:value
  mov x9, x10
  ldur w17, [x29, #-84]
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-96]
  adrp x10, weight
  add  x10, x10, :lo12:weight
  mov x9, x10
  ldr w0, [x9, w17, sxtw]
  mov w1, w21
  sub w0, w1, w0
  stur w0, [x29, #-100]
  ldur w0, [x29, #-80]
  ldur w1, [x29, #-100]
  bl knapsack_naive
  stur w0, [x29, #-104]
  ldur w1, [x29, #-96]
  add w0, w1, w0
  mov w28, w0
  mov w0, w28
  mov w20, w0
  mov w1, w28
  mov w0, w19
  cmp  w1, w0
  b.gt knapsack_naive.then9
  b knapsack_naive.else10
knapsack_naive.then9:
  mov w0, w20
  stur w0, [x29, #-108]
  mov w23, w0
  b knapsack_naive.ret1
knapsack_naive.else10:
  mov w0, w19
  stur w0, [x29, #-112]
  mov w23, w0
  b knapsack_naive.ret1

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
main.entry0:
  bl getint
  stur w0, [x29, #-4]
  adrp x10, N
  add  x10, x10, :lo12:N
  mov x9, x10
  str w0, [x9]
  bl getint
  stur w0, [x29, #-8]
  adrp x10, W
  add  x10, x10, :lo12:W
  mov x9, x10
  str w0, [x9]
  adrp x0, weight
  add  x0, x0, :lo12:weight
  bl getarray
  stur w0, [x29, #-12]
  adrp x0, value
  add  x0, x0, :lo12:value
  bl getarray
  stur w0, [x29, #-16]
  mov w0, #32
  bl _sysy_starttime
  adrp x10, N
  add  x10, x10, :lo12:N
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-20]
  adrp x10, W
  add  x10, x10, :lo12:W
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-24]
  ldur w0, [x29, #-20]
  ldur w1, [x29, #-24]
  bl knapsack_naive
  stur w0, [x29, #-28]
  mov w0, #34
  bl _sysy_stoptime
  ldur w0, [x29, #-28]
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
