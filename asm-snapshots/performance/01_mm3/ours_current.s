  .arch armv8-a
  .file "program.sy"

  .data
  .global N
  .align 2
N:
  .word 1024

  .bss
  .global A
  .align 2
A:
  .zero 4194304

  .bss
  .global B
  .align 2
B:
  .zero 4194304

  .bss
  .global C
  .align 2
C:
  .zero 4194304

  .text

  .global mm
  .type mm, %function
mm:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #224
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
  stur w0, [x29, #-124]
  mov w22, w0
  stur x1, [x29, #-136]
  mov x23, x1
  stur x2, [x29, #-144]
  stur x3, [x29, #-152]
  mov x21, x3
mm.entry0:
  mov w0, #0
  mov w19, w0
  b mm.while.cond2
mm.while.cond2:
  mov w1, w19
  mov w0, w22
  cmp  w1, w0
  b.lt mm.while.body3
  b mm.while.end4
mm.while.body3:
  mov w1, w22
  asr w2, w1, #31
  lsr w2, w2, #30
  add w2, w1, w2
  asr w2, w2, #2
  lsl w2, w2, #2
  sub w0, w1, w2
  mov w1, w22
  sub w0, w1, w0
  stur w0, [x29, #-156]
  mov w1, #0
  cmp  w1, w0
  b.lt mm.vec_ph19
  b .Lphi_false0
.Lphi_false0:
  mov w12, #0
  b mm.rem_ph22
mm.while.end4:
  mov w0, #0
  mov w19, w0
  mov w0, #0
  mov w20, w0
  mov w28, #0
  b mm.while.cond8
mm.while.cond5:
  mov w1, w25
  mov w0, w22
  cmp  w1, w0
  b.lt mm.while.body6
  b mm.while.end7
mm.while.body6:
  mov w1, w19
  lsl w0, w1, #12
  mov w11, w0
  mov w1, w25
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov w0, #0
  mov x9, x21
  mov w17, w10
  str w0, [x9, w17, sxtw]
  mov w1, w25
  add w0, w1, #1
  stur w0, [x29, #-160]
  mov w25, w0
  b mm.while.cond5
mm.while.end7:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b mm.while.cond2
mm.while.cond8:
  mov w1, w20
  mov w0, w22
  cmp  w1, w0
  b.lt mm.while.body9
  b mm.while.end10
mm.while.body9:
  mov w0, #0
  mov w19, w0
  mov w27, w28
  b mm.while.cond11
mm.while.end10:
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
mm.while.cond11:
  mov w1, w19
  mov w0, w22
  cmp  w1, w0
  b.lt mm.while.body12
  b mm.while.end13
mm.while.body12:
  mov w1, w19
  lsl w0, w1, #12
  mov w10, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w11, w0
  mov x9, x23
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  cmp  w1, #1
  b.eq mm.then14
  b mm.endif15
mm.while.end13:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  mov w28, w27
  b mm.while.cond8
mm.then14:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b mm.while.cond11
mm.endif15:
  mov w24, #0
  b mm.while.cond16
mm.while.cond16:
  mov w1, w24
  mov w0, w22
  cmp  w1, w0
  b.lt mm.while.body17
  b mm.while.end18
mm.while.body17:
  mov w1, w19
  lsl w0, w1, #12
  mov w11, w0
  mov w1, w24
  lsl w0, w1, #2
  mov w10, w0
  mov w1, w11
  mov w0, w10
  add w0, w1, w0
  mov w8, w0
  mov x9, x21
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w19
  lsl w0, w1, #12
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w15, w0
  mov x9, x23
  mov w17, w15
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  mul w0, w1, w0
  mov w15, w0
  mov w1, w20
  lsl w0, w1, #12
  mov w1, w0
  mov w0, w10
  add w0, w1, w0
  mov w8, w0
  ldur x9, [x29, #-144]
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w1, w15
  add w0, w1, w0
  mov w8, w0
  mov w1, w19
  lsl w0, w1, #12
  mov w1, w0
  mov w0, w10
  add w0, w1, w0
  mov w15, w0
  mov w0, w8
  mov x9, x21
  mov w17, w15
  str w0, [x9, w17, sxtw]
  mov w1, w24
  add w0, w1, #1
  stur w0, [x29, #-164]
  mov w24, w0
  b mm.while.cond16
mm.while.end18:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  mov w27, w24
  b mm.while.cond11
mm.vec_ph19:
  mov w26, #0
  b mm.vec_body20
mm.vec_body20:
  mov w1, w19
  lsl w0, w1, #12
  mov w15, w0
  mov w1, w26
  lsl w0, w1, #2
  mov w1, w15
  add w0, w1, w0
  mov w8, w0
  mov x0, x21
  mov w17, w8
  sxtw x17, w17
  add x0, x0, x17
  mov x15, x0
  mov w0, #0
  dup v0.4s, w0
  stur q0, [x29, #-192]
  mov x9, x15
  st1 {v0.4s}, [x9]
  b mm.vec_latch21
mm.vec_latch21:
  mov w1, w26
  add w0, w1, #4
  stur w0, [x29, #-196]
  mov w1, w0
  ldur w0, [x29, #-156]
  cmp  w1, w0
  b.lt .Lphi_true1
  b .Lphi_false2
.Lphi_true1:
  mov w26, w1
  b mm.vec_body20
.Lphi_false2:
  mov w12, w1
  b mm.rem_ph22
mm.rem_ph22:
  mov w25, w12
  b mm.while.cond5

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
  stur x26, [x29, #-64]
main.entry0:
  bl getint
  stur w0, [x29, #-68]
  mov w0, #0
  mov w19, w0
  b main.while.cond2
main.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-68]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w22, #0
  b main.while.cond5
main.while.end4:
  mov w0, #0
  mov w19, w0
  b main.while.cond8
main.while.cond5:
  mov w1, w22
  ldur w0, [x29, #-68]
  cmp  w1, w0
  b.lt main.while.body6
  b main.while.end7
main.while.body6:
  bl getint
  stur w0, [x29, #-72]
  mov w1, w19
  lsl w0, w1, #12
  mov w28, w0
  mov w1, w22
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  ldur w0, [x29, #-72]
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x9, x10
  mov w17, w27
  str w0, [x9, w17, sxtw]
  mov w1, w22
  add w0, w1, #1
  stur w0, [x29, #-76]
  mov w22, w0
  b main.while.cond5
main.while.end7:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond2
main.while.cond8:
  mov w1, w19
  ldur w0, [x29, #-68]
  cmp  w1, w0
  b.lt main.while.body9
  b main.while.end10
main.while.body9:
  mov w21, #0
  b main.while.cond11
main.while.end10:
  mov w0, #65
  bl _sysy_starttime
  mov w0, #0
  mov w19, w0
  b main.while.cond14
main.while.cond11:
  mov w1, w21
  ldur w0, [x29, #-68]
  cmp  w1, w0
  b.lt main.while.body12
  b main.while.end13
main.while.body12:
  bl getint
  stur w0, [x29, #-80]
  mov w1, w19
  lsl w0, w1, #12
  mov w27, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w1, w27
  add w0, w1, w0
  mov w28, w0
  ldur w0, [x29, #-80]
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w21
  add w0, w1, #1
  stur w0, [x29, #-84]
  mov w21, w0
  b main.while.cond11
main.while.end13:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond8
main.while.cond14:
  mov w1, w19
  cmp  w1, #5
  b.lt main.while.body15
  b main.while.end16
main.while.body15:
  ldur w0, [x29, #-68]
  adrp x1, A
  add  x1, x1, :lo12:A
  adrp x2, B
  add  x2, x2, :lo12:B
  adrp x3, C
  add  x3, x3, :lo12:C
  bl mm
  ldur w0, [x29, #-68]
  adrp x1, A
  add  x1, x1, :lo12:A
  adrp x2, C
  add  x2, x2, :lo12:C
  adrp x3, B
  add  x3, x3, :lo12:B
  bl mm
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond14
main.while.end16:
  mov w0, #0
  mov w20, w0
  mov w0, #0
  mov w19, w0
  b main.while.cond17
main.while.cond17:
  mov w1, w19
  ldur w0, [x29, #-68]
  cmp  w1, w0
  b.lt main.while.body18
  b main.while.end19
main.while.body18:
  mov w23, #0
  b main.while.cond20
main.while.end19:
  mov w0, #84
  bl _sysy_stoptime
  mov w0, w20
  stur w0, [x29, #-88]
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
  ldur x26, [x29, #-64]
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
main.while.cond20:
  mov w1, w23
  ldur w0, [x29, #-68]
  cmp  w1, w0
  b.lt main.while.body21
  b main.while.end22
main.while.body21:
  mov w28, w20
  mov w1, w19
  lsl w0, w1, #12
  mov w27, w0
  mov w1, w23
  lsl w0, w1, #2
  mov w1, w27
  add w0, w1, w0
  mov w26, w0
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x9, x10
  mov w17, w26
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  add w0, w1, w0
  mov w20, w0
  mov w1, w23
  add w0, w1, #1
  stur w0, [x29, #-96]
  mov w23, w0
  b main.while.cond20
main.while.end22:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond17
