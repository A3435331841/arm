  .arch armv8-a
  .file "program.sy"

  .bss
  .global lim
  .align 2
lim:
  .zero 4

  .data
  .global mod
  .align 2
mod:
  .word 1000000007

  .text

  .global fun
  .type fun, %function
fun:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur w0, [x29, #-28]
  stur w1, [x29, #-32]
fun.entry0:
  ldur w20, [x29, #-32]
  ldur w19, [x29, #-28]
  b fun.while.cond2
fun.ret1:
  mov w0, w21
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
fun.while.cond2:
  mov w1, w19
  cmp  w1, #1
  b.eq fun.then5
  b fun.else6
fun.then5:
  mov w21, w20
  b fun.ret1
fun.else6:
  mov w1, w19
  and w0, w1, #1
  cmp  w1, #0
  cneg w0, w0, lt
  mov w1, w0
  cmp  w1, #0
  b.eq fun.then8
  b fun.else9
fun.then8:
  mov w1, w19
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  stur w0, [x29, #-40]
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-44]
  mov w20, w0
  ldur w19, [x29, #-40]
  b fun.while.cond2
fun.else9:
  mov w1, w19
  add w0, w1, w1, lsl #1
  mov w1, w0
  add w0, w1, #1
  stur w0, [x29, #-48]
  adrp x10, lim
  add  x10, x10, :lo12:lim
  mov x9, x10
  ldr w0, [x9]
  ldur w1, [x29, #-48]
  cmp  w1, w0
  b.le fun.then11
  b fun.endif12
fun.then11:
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-52]
  mov w20, w0
  ldur w19, [x29, #-48]
  b fun.while.cond2
fun.endif12:
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w0
  add w0, w1, #1
  stur w0, [x29, #-56]
  adrp x10, lim
  add  x10, x10, :lo12:lim
  mov x9, x10
  ldr w0, [x9]
  ldur w1, [x29, #-56]
  cmp  w1, w0
  b.le fun.then13
  b fun.endif14
fun.then13:
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-60]
  mov w20, w0
  ldur w19, [x29, #-56]
  b fun.while.cond2
fun.endif14:
  mov w21, #7
  b fun.ret1

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
main.entry0:
  bl getint
  stur w0, [x29, #-20]
  adrp x10, lim
  add  x10, x10, :lo12:lim
  mov x9, x10
  str w0, [x9]
  mov w0, #23
  bl _sysy_starttime
  mov w20, #0
  mov w19, #1
  b main.while.cond2
main.while.cond2:
  adrp x10, lim
  add  x10, x10, :lo12:lim
  mov x9, x10
  ldr w0, [x9]
  mov w1, w19
  cmp  w1, w0
  b.le main.while.body3
  b main.while.end4
main.while.body3:
  mov w0, w19
  mov w1, #0
  bl fun
  stur w0, [x29, #-24]
  mov w1, w20
  add w0, w1, w0
  mov w1, w0
  movz w0, #51719
  movk w0, #15258, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  stur w0, [x29, #-28]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-32]
  ldur w20, [x29, #-28]
  mov w19, w0
  b main.while.cond2
main.while.end4:
  mov w0, #28
  bl _sysy_stoptime
  mov w0, w20
  bl putint
  mov w0, #0
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
