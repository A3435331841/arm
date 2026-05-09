  .arch armv8-a
  .file "program.sy"

  .data
  .global mod
  .align 2
mod:
  .word 998244853

  .text

  .global max
  .type max, %function
max:
  cmp  w0, w1
  csel w0, w1, w0, lt
  ret

  .global f
  .type f, %function
f:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
  stur x19, [x29, #-8]
  stur w0, [x29, #-12]
  mov w19, w0
f.entry0:
  movz w1, #65535
  movk w1, #32767, lsl #16
  mov w0, w19
  sub w0, w1, w0
  stur w0, [x29, #-16]
  mov w1, w19
  cmp  w1, w0
  csel w0, w0, w1, lt
  stur w0, [x29, #-20]
  movz w1, #65535
  movk w1, #16383, lsl #16
  sub w0, w1, w0
  stur w0, [x29, #-24]
  ldur w1, [x29, #-20]
  cmp  w1, w0
  csel w0, w0, w1, lt
  stur w0, [x29, #-28]
  movz w1, #0
  movk w1, #8192, lsl #16
  sub w0, w1, w0
  stur w0, [x29, #-32]
  ldur w1, [x29, #-28]
  cmp  w1, w0
  csel w0, w0, w1, lt
  stur w0, [x29, #-36]
  mov w1, w0
  add w0, w1, w1, lsl #1
  mov w1, w0
  mov w0, #1000
  sdiv w0, w1, w0
  mov w1, w0
  mov w0, #1001
  mul w0, w1, w0
  ldur w1, [x29, #-36]
  add w0, w1, w0
  mov w1, w0
  movz w0, #26809
  movk w0, #297, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global loop_test
  .type loop_test, %function
loop_test:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x28, [x29, #-24]
  stur w0, [x29, #-28]
  stur w1, [x29, #-32]
  stur w2, [x29, #-36]
loop_test.entry0:
  mov w20, #0
  ldur w19, [x29, #-28]
  b loop_test.while.cond2
loop_test.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-32]
  cmp  w1, w0
  b.lt loop_test.while.body3
  b loop_test.while.end4
loop_test.while.body3:
  movz w1, #65535
  movk w1, #32767, lsl #16
  mov w0, w19
  sub w0, w1, w0
  mov w28, w0
  mov w1, w19
  mov w0, w28
  cmp  w1, w0
  csel w0, w0, w1, lt
  stur w0, [x29, #-40]
  movz w1, #65535
  movk w1, #16383, lsl #16
  sub w0, w1, w0
  mov w28, w0
  ldur w1, [x29, #-40]
  mov w0, w28
  cmp  w1, w0
  csel w0, w0, w1, lt
  stur w0, [x29, #-44]
  movz w1, #0
  movk w1, #8192, lsl #16
  sub w0, w1, w0
  mov w28, w0
  ldur w1, [x29, #-44]
  mov w0, w28
  cmp  w1, w0
  csel w0, w0, w1, lt
  stur w0, [x29, #-48]
  mov w1, w0
  add w0, w1, w1, lsl #1
  mov w1, w0
  mov w0, #1000
  sdiv w0, w1, w0
  mov w1, w0
  mov w0, #1001
  mul w0, w1, w0
  ldur w1, [x29, #-48]
  add w0, w1, w0
  mov w1, w0
  movz w0, #26809
  movk w0, #297, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w20
  add w0, w1, w0
  mov w1, w0
  add w0, w1, #1
  mov w1, w0
  movz w0, #501
  movk w0, #15232, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  stur w0, [x29, #-52]
  mov w1, w19
  ldur w0, [x29, #-36]
  add w0, w1, w0
  stur w0, [x29, #-56]
  ldur w20, [x29, #-52]
  mov w19, w0
  b loop_test.while.cond2
loop_test.while.end4:
  mov w0, w20
  ldur x28, [x29, #-24]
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
  sub sp, sp, #64
  stur x19, [x29, #-8]
main.entry0:
  bl getint
  stur w0, [x29, #-12]
  mov w0, #33
  bl _sysy_starttime
  ldur w19, [x29, #-12]
  b main.while.cond2
main.while.cond2:
  mov w1, w19
  cmp  w1, #0
  b.ne main.while.body3
  b main.while.end4
main.while.body3:
  bl getint
  stur w0, [x29, #-16]
  bl getint
  stur w0, [x29, #-20]
  bl getint
  stur w0, [x29, #-24]
  ldur w0, [x29, #-16]
  ldur w1, [x29, #-20]
  ldur w2, [x29, #-24]
  bl loop_test
  stur w0, [x29, #-28]
  bl putint
  mov w0, #10
  bl putch
  mov w1, w19
  sub w0, w1, #1
  stur w0, [x29, #-32]
  mov w19, w0
  b main.while.cond2
main.while.end4:
  mov w0, #42
  bl _sysy_stoptime
  mov w0, #0
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
