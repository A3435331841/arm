  .arch armv8-a
  .file "program.sy"

  .text

  .global dependent_computation
  .type dependent_computation, %function
dependent_computation:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur w0, [x29, #-44]
dependent_computation.entry0:
  mov w22, #0
  mov w23, #1
  mov w21, #4
  mov w20, #3
  mov w19, #2
  b dependent_computation.while.cond2
dependent_computation.while.cond2:
  mov w1, w22
  ldur w0, [x29, #-44]
  cmp  w1, w0
  b.lt dependent_computation.while.body3
  b dependent_computation.while.end4
dependent_computation.while.body3:
  mov w1, w23
  mov w0, w19
  add w0, w1, w0
  stur w0, [x29, #-48]
  mov w1, w19
  mov w0, w20
  add w0, w1, w0
  stur w0, [x29, #-52]
  mov w1, w20
  mov w0, w21
  add w0, w1, w0
  stur w0, [x29, #-56]
  mov w1, w21
  ldur w0, [x29, #-48]
  add w0, w1, w0
  stur w0, [x29, #-60]
  mov w1, w22
  add w0, w1, #1
  stur w0, [x29, #-64]
  mov w22, w0
  ldur w23, [x29, #-48]
  ldur w21, [x29, #-60]
  ldur w20, [x29, #-56]
  ldur w19, [x29, #-52]
  b dependent_computation.while.cond2
dependent_computation.while.end4:
  mov w1, w23
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  mov w0, w20
  add w0, w1, w0
  mov w1, w0
  mov w0, w21
  add w0, w1, w0
  ldur x23, [x29, #-40]
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global independent_computation
  .type independent_computation, %function
independent_computation:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur w0, [x29, #-44]
independent_computation.entry0:
  mov w23, #0
  mov w22, #4
  mov w21, #3
  mov w20, #2
  mov w19, #1
  b independent_computation.while.cond2
independent_computation.while.cond2:
  mov w1, w23
  ldur w0, [x29, #-44]
  cmp  w1, w0
  b.lt independent_computation.while.body3
  b independent_computation.while.end4
independent_computation.while.body3:
  mov w1, w19
  mov w0, w20
  add w0, w1, w0
  stur w0, [x29, #-48]
  mov w1, w20
  mov w0, w21
  add w0, w1, w0
  stur w0, [x29, #-52]
  mov w1, w21
  mov w0, w22
  add w0, w1, w0
  stur w0, [x29, #-56]
  mov w1, w22
  mov w0, w19
  add w0, w1, w0
  stur w0, [x29, #-60]
  mov w1, w23
  add w0, w1, #1
  stur w0, [x29, #-64]
  mov w23, w0
  ldur w22, [x29, #-60]
  ldur w21, [x29, #-56]
  ldur w20, [x29, #-52]
  ldur w19, [x29, #-48]
  b independent_computation.while.cond2
independent_computation.while.end4:
  mov w1, w19
  mov w0, w20
  add w0, w1, w0
  mov w1, w0
  mov w0, w21
  add w0, w1, w0
  mov w1, w0
  mov w0, w22
  add w0, w1, w0
  ldur x23, [x29, #-40]
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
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
  mov w0, #40
  bl _sysy_starttime
  ldur w0, [x29, #-4]
  bl dependent_computation
  stur w0, [x29, #-8]
  ldur w0, [x29, #-4]
  bl independent_computation
  stur w0, [x29, #-12]
  mov w0, #43
  bl _sysy_stoptime
  ldur w0, [x29, #-8]
  bl putint
  mov w0, #10
  bl putch
  ldur w0, [x29, #-12]
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
