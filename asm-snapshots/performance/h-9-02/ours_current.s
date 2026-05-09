  .arch armv8-a
  .file "program.sy"

  .data
  .global seed
  .align 2
seed:
  .word 0

  .text

  .global rand
  .type rand, %function
rand:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #32
rand.entry0:
  adrp x10, seed
  add  x10, x10, :lo12:seed
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  movz w0, #57186
  movk w0, #304, lsl #16
  mul w0, w1, w0
  mov w1, w0
  mov w0, #23333
  add w0, w1, w0
  mov w1, w0
  movz w0, #57607
  movk w0, #1525, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  str w0, [x9]
  mov w1, w0
  cmp  w1, #0
  b.lt rand.then2
  b rand.endif3
rand.then2:
  adrp x10, seed
  add  x10, x10, :lo12:seed
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  movz w0, #57607
  movk w0, #1525, lsl #16
  add w0, w1, w0
  str w0, [x9]
  b rand.endif3
rand.endif3:
  adrp x10, seed
  add  x10, x10, :lo12:seed
  mov x9, x10
  ldr w0, [x9]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global gcd
  .type gcd, %function
gcd:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur w0, [x29, #-20]
  stur w1, [x29, #-24]
gcd.entry0:
  ldur w20, [x29, #-20]
  ldur w19, [x29, #-24]
  b gcd.while.cond2
gcd.while.cond2:
  mov w1, w19
  cmp  w1, #0
  b.ne gcd.while.body3
  b gcd.while.end4
gcd.while.body3:
  mov w1, w20
  mov w0, w19
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  stur w0, [x29, #-28]
  mov w19, w0
  mov w20, w19
  b gcd.while.cond2
gcd.while.end4:
  mov w0, w20
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global prime_factors
  .type prime_factors, %function
prime_factors:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #80
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur w0, [x29, #-44]
prime_factors.entry0:
  ldur w0, [x29, #-44]
  mov w19, w0
  mov w0, #0
  mov w21, w0
  mov w0, #3
  mov w20, w0
  b prime_factors.while.cond2
prime_factors.while.cond2:
  mov w1, w19
  and w0, w1, #1
  cmp  w1, #0
  cneg w0, w0, lt
  mov w1, w0
  cmp  w1, #0
  b.eq prime_factors.while.body3
  b prime_factors.while.end4
prime_factors.while.body3:
  mov w1, w19
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  mov w19, w0
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b prime_factors.while.cond2
prime_factors.while.end4:
  b prime_factors.while.cond5
prime_factors.while.cond5:
  mov w11, w20
  mov w1, w11
  mov w0, w20
  mul w0, w1, w0
  mov w10, w0
  mov w1, w10
  mov w0, w19
  cmp  w1, w0
  b.le prime_factors.while.body6
  b prime_factors.while.end7
prime_factors.while.body6:
  b prime_factors.while.cond8
prime_factors.while.end7:
  mov w1, w19
  cmp  w1, #2
  b.gt prime_factors.then11
  b prime_factors.endif12
prime_factors.while.cond8:
  mov w10, w19
  mov w1, w10
  mov w0, w20
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  cmp  w1, #0
  b.eq prime_factors.while.body9
  b prime_factors.while.end10
prime_factors.while.body9:
  mov w10, w19
  mov w1, w10
  mov w0, w20
  sdiv w0, w1, w0
  mov w19, w0
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b prime_factors.while.cond8
prime_factors.while.end10:
  mov w1, w20
  add w0, w1, #2
  mov w20, w0
  b prime_factors.while.cond5
prime_factors.then11:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b prime_factors.endif12
prime_factors.endif12:
  mov w0, w21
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
  sub sp, sp, #112
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
main.entry0:
  bl getint
  stur w0, [x29, #-36]
  bl getint
  stur w0, [x29, #-40]
  adrp x10, seed
  add  x10, x10, :lo12:seed
  mov x9, x10
  str w0, [x9]
  mov w0, #52
  bl _sysy_starttime
  mov w20, #0
  mov w21, #0
  b main.while.cond2
main.while.cond2:
  mov w1, w20
  ldur w0, [x29, #-36]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w0, #0
  mov w19, w0
  mov w1, w20
  and w0, w1, #1
  cmp  w1, #0
  cneg w0, w0, lt
  mov w1, w0
  cmp  w1, #0
  b.eq main.then5
  b main.else6
main.while.end4:
  mov w0, #76
  bl _sysy_stoptime
  mov w0, #0
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
main.then5:
  bl rand
  stur w0, [x29, #-48]
  mov w1, w0
  mov w0, #10007
  sdiv w0, w1, w0
  mov w1, w21
  sub w0, w1, w0
  stur w0, [x29, #-52]
  bl prime_factors
  stur w0, [x29, #-56]
  mov w19, w0
  ldur w22, [x29, #-52]
  b main.endif7
main.else6:
  bl rand
  stur w0, [x29, #-60]
  mov w1, w0
  movz w0, #55529
  movk w0, #65535, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w21
  add w0, w1, w0
  stur w0, [x29, #-64]
  bl prime_factors
  stur w0, [x29, #-68]
  mov w19, w0
  ldur w22, [x29, #-64]
  b main.endif7
main.endif7:
  mov w1, w22
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  asr w2, w1, #31
  lsr w2, w2, #24
  add w2, w1, w2
  asr w2, w2, #8
  lsl w2, w2, #8
  sub w0, w1, w2
  stur w0, [x29, #-72]
  bl putint
  mov w0, #10
  bl putch
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-76]
  mov w20, w0
  ldur w21, [x29, #-72]
  b main.while.cond2
