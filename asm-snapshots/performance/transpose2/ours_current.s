  .arch armv8-a
  .file "program.sy"

  .bss
  .global matrix
  .align 2
matrix:
  .zero 80000000

  .bss
  .global a
  .align 2
a:
  .zero 400000

  .text

  .global transpose
  .type transpose, %function
transpose:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #128
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur w0, [x29, #-60]
  stur x1, [x29, #-72]
  mov x21, x1
  stur w2, [x29, #-76]
  mov w20, w2
transpose.entry0:
  ldur w1, [x29, #-60]
  mov w0, w20
  sdiv w0, w1, w0
  stur w0, [x29, #-80]
  mov w0, #0
  mov w19, w0
  b transpose.while.cond2
transpose.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-80]
  cmp  w1, w0
  b.lt transpose.while.body3
  b transpose.while.end4
transpose.while.body3:
  mov w22, #0
  b transpose.while.cond5
transpose.while.end4:
  movz w0, #65535
  movk w0, #65535, lsl #16
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
transpose.while.cond5:
  mov w1, w22
  mov w0, w20
  cmp  w1, w0
  b.lt transpose.while.body6
  b transpose.while.end7
transpose.while.body6:
  mov w1, w19
  mov w0, w22
  cmp  w1, w0
  b.lt transpose.then8
  b transpose.endif9
transpose.while.end7:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b transpose.while.cond2
transpose.then8:
  mov w1, w22
  add w0, w1, #1
  stur w0, [x29, #-88]
  mov w22, w0
  b transpose.while.cond5
transpose.endif9:
  mov w1, w19
  mov w0, w20
  mul w0, w1, w0
  mov w1, w0
  mov w0, w22
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w11, w0
  mov x9, x21
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w19
  mov w0, w20
  mul w0, w1, w0
  mov w1, w0
  mov w0, w22
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w10, w0
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w10, w0
  mov w1, w22
  ldur w0, [x29, #-80]
  mul w0, w1, w0
  mov w8, w0
  mov w1, w8
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w8, w0
  mov w0, w10
  mov w17, w8
  str w0, [x9, w17, sxtw]
  mov w1, w19
  mov w0, w20
  mul w0, w1, w0
  mov w1, w0
  mov w0, w22
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w8, w0
  mov w0, w11
  mov w17, w8
  str w0, [x9, w17, sxtw]
  mov w1, w22
  add w0, w1, #1
  stur w0, [x29, #-92]
  mov w22, w0
  b transpose.while.cond5

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #128
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x28, [x29, #-48]
  stur x27, [x29, #-56]
main.entry0:
  bl getint
  stur w0, [x29, #-60]
  adrp x0, a
  add  x0, x0, :lo12:a
  bl getarray
  stur w0, [x29, #-64]
  mov w0, #28
  bl _sysy_starttime
  mov w19, #0
  b main.while.cond2
main.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-60]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w1, w19
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w19
  adrp x10, matrix
  add  x10, x10, :lo12:matrix
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #30
  add w2, w1, w2
  asr w2, w2, #2
  lsl w2, w2, #2
  sub w0, w1, w2
  mov w1, w0
  cmp  w1, #0
  b.eq main.then5
  b main.endif6
main.while.end4:
  mov w21, #0
  b main.while.cond7
main.then5:
  mov w0, #4
  adrp x10, matrix
  add  x10, x10, :lo12:matrix
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  b main.endif6
main.endif6:
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-68]
  mov w19, w0
  b main.while.cond2
main.while.cond7:
  mov w1, w21
  ldur w0, [x29, #-64]
  cmp  w1, w0
  b.lt main.while.body8
  b main.while.end9
main.while.body8:
  mov w1, w21
  lsl w0, w1, #2
  mov w28, w0
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  ldur w0, [x29, #-60]
  adrp x1, matrix
  add  x1, x1, :lo12:matrix
  mov w2, w28
  bl transpose
  stur w0, [x29, #-72]
  mov w1, w21
  add w0, w1, #1
  stur w0, [x29, #-76]
  mov w21, w0
  b main.while.cond7
main.while.end9:
  mov w22, #0
  mov w20, #0
  b main.while.cond10
main.while.cond10:
  mov w1, w20
  ldur w0, [x29, #-64]
  cmp  w1, w0
  b.lt main.while.body11
  b main.while.end12
main.while.body11:
  mov w1, w20
  mov w0, w20
  mul w0, w1, w0
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w27, w0
  adrp x10, matrix
  add  x10, x10, :lo12:matrix
  mov x9, x10
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  mul w0, w1, w0
  mov w1, w22
  add w0, w1, w0
  stur w0, [x29, #-80]
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-84]
  ldur w22, [x29, #-80]
  mov w20, w0
  b main.while.cond10
main.while.end12:
  mov w1, w22
  cmp  w1, #0
  b.lt main.then13
  b .Lphi_false0
.Lphi_false0:
  mov w23, w1
  b main.endif14
main.then13:
  mov w0, w22
  neg w0, w0
  stur w0, [x29, #-88]
  mov w23, w0
  b main.endif14
main.endif14:
  mov w0, #49
  bl _sysy_stoptime
  mov w0, w23
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
  ldur x27, [x29, #-56]
  ldur x28, [x29, #-48]
  ldur x23, [x29, #-40]
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
