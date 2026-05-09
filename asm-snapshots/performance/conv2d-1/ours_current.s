  .arch armv8-a
  .file "program.sy"

  .data
  .global N
  .align 2
N:
  .word 2048

  .data
  .global KSIZE
  .align 2
KSIZE:
  .word 5

  .bss
  .global state
  .align 2
state:
  .zero 4

  .bss
  .global repeat_factor
  .align 2
repeat_factor:
  .zero 4

  .bss
  .global N_eff
  .align 2
N_eff:
  .zero 4

  .bss
  .global In
  .align 2
In:
  .zero 16777216

  .bss
  .global Out
  .align 2
Out:
  .zero 16777216

  .bss
  .global K
  .align 2
K:
  .zero 100

  .text

  .global get_random
  .type get_random, %function
get_random:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #48
  stur x19, [x29, #-8]
get_random.entry0:
  adrp x10, state
  add  x10, x10, :lo12:state
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  asr w2, w1, #31
  lsr w2, w2, #21
  add w2, w1, w2
  asr w2, w2, #11
  lsl w2, w2, #11
  sub w0, w1, w2
  stur w0, [x29, #-12]
  mov w19, #0
  b get_random.while.cond2
get_random.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-12]
  cmp  w1, w0
  b.lt get_random.while.body3
  b get_random.while.end4
get_random.while.body3:
  adrp x10, state
  add  x10, x10, :lo12:state
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  add w0, w1, #128
  str w0, [x9]
  mov w1, w0
  mov w0, #65535
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  str w0, [x9]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-16]
  mov w19, w0
  b get_random.while.cond2
get_random.while.end4:
  adrp x10, state
  add  x10, x10, :lo12:state
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  mov w0, #65535
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  str w0, [x9]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global idx
  .type idx, %function
idx:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #48
  stur w0, [x29, #-4]
  stur w1, [x29, #-8]
  stur w2, [x29, #-12]
idx.entry0:
  ldur w1, [x29, #-4]
  ldur w0, [x29, #-12]
  mul w0, w1, w0
  mov w1, w0
  ldur w0, [x29, #-8]
  add w0, w1, w0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global init_matrix
  .type init_matrix, %function
init_matrix:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x28, [x29, #-32]
  stur x27, [x29, #-40]
  stur x26, [x29, #-48]
  stur x0, [x29, #-56]
  mov x21, x0
init_matrix.entry0:
  mov w0, #0
  mov w20, w0
  b init_matrix.while.cond2
init_matrix.while.cond2:
  mov w28, w20
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  ldr w0, [x9]
  mov w1, w28
  cmp  w1, w0
  b.lt init_matrix.while.body3
  b init_matrix.while.end4
init_matrix.while.body3:
  mov w0, #0
  mov w19, w0
  mov w28, w20
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  mov w1, w28
  cmp  w1, w0
  b.lt init_matrix.then5
  b init_matrix.else6
init_matrix.while.end4:
  ldur x26, [x29, #-48]
  ldur x27, [x29, #-40]
  ldur x28, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
init_matrix.then5:
  b init_matrix.while.cond8
init_matrix.else6:
  b init_matrix.while.cond11
init_matrix.endif7:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b init_matrix.while.cond2
init_matrix.while.cond8:
  mov w28, w19
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  ldr w0, [x9]
  mov w1, w28
  cmp  w1, w0
  b.lt init_matrix.while.body9
  b init_matrix.while.end10
init_matrix.while.body9:
  bl get_random
  stur w0, [x29, #-60]
  mov w1, w0
  mov w0, #65535
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w28, w0
  mov w27, w20
  mov w26, w19
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  ldr w0, [x9]
  mov w1, w27
  mul w0, w1, w0
  mov w1, w0
  mov w0, w26
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w26, w0
  mov w0, w28
  mov x9, x21
  mov w17, w26
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b init_matrix.while.cond8
init_matrix.while.end10:
  b init_matrix.endif7
init_matrix.while.cond11:
  mov w26, w19
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  ldr w0, [x9]
  mov w1, w26
  cmp  w1, w0
  b.lt init_matrix.while.body12
  b init_matrix.while.end13
init_matrix.while.body12:
  mov w26, w20
  mov w28, w19
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  ldr w0, [x9]
  mov w1, w26
  mul w0, w1, w0
  mov w1, w0
  mov w0, w28
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  movz w0, #65535
  movk w0, #65535, lsl #16
  mov x9, x21
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b init_matrix.while.cond11
init_matrix.while.end13:
  b init_matrix.endif7

  .global init_kernel
  .type init_kernel, %function
init_kernel:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
  stur x19, [x29, #-8]
  stur x0, [x29, #-32]
init_kernel.entry0:
  mov w19, #0
  b init_kernel.while.cond2
init_kernel.while.cond2:
  mov w1, w19
  cmp  w1, #25
  b.lt init_kernel.while.body3
  b init_kernel.while.end4
init_kernel.while.body3:
  mov w1, w19
  mov w0, #3
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  sub w0, w1, #1
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w10, w0
  mov w0, w11
  ldur x9, [x29, #-32]
  mov w17, w10
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-36]
  mov w19, w0
  b init_kernel.while.cond2
init_kernel.while.end4:
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global conv2d
  .type conv2d, %function
conv2d:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #176
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x24, [x29, #-48]
  stur x25, [x29, #-56]
  stur x26, [x29, #-64]
  stur x27, [x29, #-72]
  stur x28, [x29, #-80]
  stur x0, [x29, #-128]
  stur x1, [x29, #-136]
  stur x2, [x29, #-144]
conv2d.entry0:
  mov w0, #0
  mov w12, w0
  b conv2d.while.cond2
conv2d.while.cond2:
  mov w11, w12
  adrp x9, repeat_factor
  add  x9, x9, :lo12:repeat_factor
  ldr w0, [x9]
  mov w1, w11
  cmp  w1, w0
  b.lt conv2d.while.body3
  b conv2d.while.end4
conv2d.while.body3:
  mov w0, #0
  mov w28, w0
  b conv2d.while.cond5
conv2d.while.end4:
  ldur x28, [x29, #-80]
  ldur x27, [x29, #-72]
  ldur x26, [x29, #-64]
  ldur x25, [x29, #-56]
  ldur x24, [x29, #-48]
  ldur x23, [x29, #-40]
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
conv2d.while.cond5:
  mov w11, w28
  adrp x9, N_eff
  add  x9, x9, :lo12:N_eff
  ldr w0, [x9]
  mov w1, w11
  cmp  w1, w0
  b.lt conv2d.while.body6
  b conv2d.while.end7
conv2d.while.body6:
  mov w0, #0
  mov w21, w0
  b conv2d.while.cond8
conv2d.while.end7:
  mov w1, w12
  add w0, w1, #1
  mov w12, w0
  b conv2d.while.cond2
conv2d.while.cond8:
  mov w11, w21
  adrp x9, N_eff
  add  x9, x9, :lo12:N_eff
  ldr w0, [x9]
  mov w1, w11
  cmp  w1, w0
  b.lt conv2d.while.body9
  b conv2d.while.end10
conv2d.while.body9:
  mov w0, #0
  mov w24, w0
  mov w0, #0
  mov w19, w0
  b conv2d.while.cond11
conv2d.while.end10:
  mov w1, w28
  add w0, w1, #1
  mov w28, w0
  b conv2d.while.cond5
conv2d.while.cond11:
  mov w1, w19
  cmp  w1, #5
  b.lt conv2d.while.body12
  b conv2d.while.end13
conv2d.while.body12:
  mov w0, #0
  mov w20, w0
  mov w11, w28
  mov w1, w11
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  sub w0, w1, #2
  mov w22, w0
  b conv2d.while.cond14
conv2d.while.end13:
  mov w11, w24
  mov w10, w28
  mov w8, w21
  adrp x9, N_eff
  add  x9, x9, :lo12:N_eff
  ldr w0, [x9]
  mov w1, w10
  mul w0, w1, w0
  mov w1, w0
  mov w0, w8
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w8, w0
  mov w0, w11
  ldur x9, [x29, #-136]
  mov w17, w8
  str w0, [x9, w17, sxtw]
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b conv2d.while.cond8
conv2d.while.cond14:
  mov w1, w20
  cmp  w1, #5
  b.lt conv2d.while.body15
  b conv2d.while.end16
conv2d.while.body15:
  mov w8, w21
  mov w1, w8
  mov w0, w20
  add w0, w1, w0
  mov w1, w0
  sub w0, w1, #2
  mov w23, w0
  mov w1, w22
  cmp  w1, #0
  cset w0, ge
  mov w8, w0
  mov w0, w8
  mov w27, w0
  mov w0, w8
  cmp  w0, #0
  b.ne conv2d.sc.rhs20
  b conv2d.sc.end19
conv2d.while.end16:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b conv2d.while.cond11
conv2d.sc.end17:
  mov w1, w25
  cmp  w1, #0
  b.ne conv2d.then23
  b conv2d.endif24
conv2d.sc.end18:
  mov w1, w26
  cmp  w1, #0
  cset w0, ne
  mov w8, w0
  mov w0, w8
  mov w25, w0
  mov w0, w8
  cmp  w0, #0
  b.ne conv2d.sc.rhs22
  b conv2d.sc.end17
conv2d.sc.end19:
  mov w1, w27
  cmp  w1, #0
  cset w0, ne
  mov w8, w0
  mov w0, w8
  mov w26, w0
  mov w0, w8
  cmp  w0, #0
  b.ne conv2d.sc.rhs21
  b conv2d.sc.end18
conv2d.sc.rhs20:
  mov w8, w22
  adrp x9, N_eff
  add  x9, x9, :lo12:N_eff
  ldr w0, [x9]
  mov w1, w8
  cmp  w1, w0
  cset w0, lt
  mov w27, w0
  b conv2d.sc.end19
conv2d.sc.rhs21:
  mov w1, w23
  cmp  w1, #0
  cset w0, ge
  mov w26, w0
  b conv2d.sc.end18
conv2d.sc.rhs22:
  mov w8, w23
  adrp x9, N_eff
  add  x9, x9, :lo12:N_eff
  ldr w0, [x9]
  mov w1, w8
  cmp  w1, w0
  cset w0, lt
  mov w25, w0
  b conv2d.sc.end17
conv2d.then23:
  mov w8, w24
  mov w11, w22
  mov w10, w23
  adrp x9, N_eff
  add  x9, x9, :lo12:N_eff
  ldr w0, [x9]
  mov w1, w11
  mul w0, w1, w0
  mov w1, w0
  mov w0, w10
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w10, w0
  ldur x9, [x29, #-128]
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w10, w0
  mov w11, w19
  mov w15, w20
  mov w1, w11
  add w0, w1, w1, lsl #2
  mov w1, w0
  mov w0, w15
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w15, w0
  ldur x9, [x29, #-144]
  mov w17, w15
  ldr w0, [x9, w17, sxtw]
  mov w1, w10
  mul w0, w1, w0
  mov w1, w8
  add w0, w1, w0
  mov w24, w0
  b conv2d.endif24
conv2d.endif24:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b conv2d.while.cond14

  .global nonlinear
  .type nonlinear, %function
nonlinear:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
  stur x19, [x29, #-8]
  stur x0, [x29, #-32]
nonlinear.entry0:
  mov w19, #0
  b nonlinear.while.cond2
nonlinear.while.cond2:
  adrp x12, N_eff
  add  x12, x12, :lo12:N_eff
  mov x9, x12
  ldr w0, [x9]
  mov w11, w0
  ldr w0, [x9]
  mov w1, w11
  mul w0, w1, w0
  mov w1, w19
  cmp  w1, w0
  b.lt nonlinear.while.body3
  b nonlinear.while.end4
nonlinear.while.body3:
  mov w1, w19
  lsl w0, w1, #2
  mov w11, w0
  ldur x9, [x29, #-32]
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w11
  mov w0, w11
  mul w0, w1, w0
  mov w10, w0
  mov w1, w11
  add w0, w1, w1, lsl #1
  mov w1, w10
  add w0, w1, w0
  mov w1, w0
  sub w0, w1, #7
  mov w1, w0
  mov w0, #97
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w17, w11
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-36]
  mov w19, w0
  b nonlinear.while.cond2
nonlinear.while.end4:
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global row_reduce
  .type row_reduce, %function
row_reduce:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x0, [x29, #-64]
  mov x22, x0
row_reduce.entry0:
  mov w0, #0
  mov w20, w0
  b row_reduce.while.cond2
row_reduce.while.cond2:
  mov w11, w20
  adrp x12, N_eff
  add  x12, x12, :lo12:N_eff
  mov x9, x12
  ldr w0, [x9]
  mov w1, w11
  cmp  w1, w0
  b.lt row_reduce.while.body3
  b row_reduce.while.end4
row_reduce.while.body3:
  mov w0, #0
  mov w21, w0
  mov w0, #0
  mov w19, w0
  b row_reduce.while.cond5
row_reduce.while.end4:
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
row_reduce.while.cond5:
  mov w11, w19
  adrp x12, N_eff
  add  x12, x12, :lo12:N_eff
  mov x9, x12
  ldr w0, [x9]
  mov w1, w11
  cmp  w1, w0
  b.lt row_reduce.while.body6
  b row_reduce.while.end7
row_reduce.while.body6:
  mov w11, w21
  mov w10, w20
  mov w8, w19
  adrp x12, N_eff
  add  x12, x12, :lo12:N_eff
  mov x9, x12
  ldr w0, [x9]
  mov w1, w10
  mul w0, w1, w0
  mov w1, w0
  mov w0, w8
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w8, w0
  mov x9, x22
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w1, w11
  add w0, w1, w0
  mov w21, w0
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b row_reduce.while.cond5
row_reduce.while.end7:
  mov w0, #0
  mov w19, w0
  b row_reduce.while.cond8
row_reduce.while.cond8:
  mov w8, w19
  adrp x12, N_eff
  add  x12, x12, :lo12:N_eff
  mov x9, x12
  ldr w0, [x9]
  mov w1, w8
  cmp  w1, w0
  b.lt row_reduce.while.body9
  b row_reduce.while.end10
row_reduce.while.body9:
  mov w8, w20
  mov w11, w19
  adrp x12, N_eff
  add  x12, x12, :lo12:N_eff
  mov x9, x12
  ldr w0, [x9]
  mov w1, w8
  mul w0, w1, w0
  mov w1, w0
  mov w0, w11
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w11, w0
  mov x9, x22
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w11
  mov w0, w21
  sub w0, w1, w0
  mov w8, w0
  mov w11, w20
  mov w10, w19
  adrp x12, N_eff
  add  x12, x12, :lo12:N_eff
  mov x9, x12
  ldr w0, [x9]
  mov w1, w11
  mul w0, w1, w0
  mov w1, w0
  mov w0, w10
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w10, w0
  mov w0, w8
  mov x9, x22
  mov w17, w10
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b row_reduce.while.cond8
row_reduce.while.end10:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b row_reduce.while.cond2

  .global checksum
  .type checksum, %function
checksum:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #80
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x0, [x29, #-32]
checksum.entry0:
  mov w20, #0
  mov w19, #0
  b checksum.while.cond2
checksum.while.cond2:
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  ldr w0, [x9]
  mov w11, w0
  ldr w0, [x9]
  mov w1, w11
  mul w0, w1, w0
  mov w1, w19
  cmp  w1, w0
  b.lt checksum.while.body3
  b checksum.while.end4
checksum.while.body3:
  mov w1, w19
  lsl w0, w1, #2
  mov w11, w0
  ldur x9, [x29, #-32]
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, w0
  stur w0, [x29, #-36]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-40]
  ldur w20, [x29, #-36]
  mov w19, w0
  b checksum.while.cond2
checksum.while.end4:
  mov w0, w20
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #48
main.entry0:
  bl getint
  stur w0, [x29, #-4]
  adrp x10, state
  add  x10, x10, :lo12:state
  mov x9, x10
  str w0, [x9]
  bl getint
  stur w0, [x29, #-8]
  adrp x10, repeat_factor
  add  x10, x10, :lo12:repeat_factor
  mov x9, x10
  str w0, [x9]
  adrp x10, state
  add  x10, x10, :lo12:state
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  mov w0, #513
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  add w0, w1, #64
  adrp x10, N_eff
  add  x10, x10, :lo12:N_eff
  mov x9, x10
  str w0, [x9]
  mov w0, #134
  bl _sysy_starttime
  adrp x0, In
  add  x0, x0, :lo12:In
  bl init_matrix
  adrp x0, K
  add  x0, x0, :lo12:K
  bl init_kernel
  adrp x0, In
  add  x0, x0, :lo12:In
  adrp x1, Out
  add  x1, x1, :lo12:Out
  adrp x2, K
  add  x2, x2, :lo12:K
  bl conv2d
  adrp x0, Out
  add  x0, x0, :lo12:Out
  bl nonlinear
  adrp x0, Out
  add  x0, x0, :lo12:Out
  bl row_reduce
  adrp x0, Out
  add  x0, x0, :lo12:Out
  bl checksum
  stur w0, [x29, #-12]
  mov w0, #145
  bl _sysy_stoptime
  ldur w0, [x29, #-12]
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
