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

  .global trsm_optimized
  .type trsm_optimized, %function
trsm_optimized:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #144
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x24, [x29, #-48]
  stur w0, [x29, #-68]
  mov w23, w0
  stur x1, [x29, #-80]
  mov x24, x1
  stur x2, [x29, #-88]
  mov x22, x2
trsm_optimized.entry0:
  mov w0, #0
  mov w21, w0
  b trsm_optimized.while.cond2
trsm_optimized.while.cond2:
  mov w1, w21
  mov w0, w23
  cmp  w1, w0
  b.lt trsm_optimized.while.body3
  b trsm_optimized.while.end4
trsm_optimized.while.body3:
  mov w0, #0
  mov w19, w0
  b trsm_optimized.while.cond5
trsm_optimized.while.end4:
  ldur x24, [x29, #-48]
  ldur x23, [x29, #-40]
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
trsm_optimized.while.cond5:
  mov w1, w19
  mov w0, w23
  cmp  w1, w0
  b.lt trsm_optimized.while.body6
  b trsm_optimized.while.end7
trsm_optimized.while.body6:
  mov w1, w21
  lsl w0, w1, #12
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov x9, x22
  mov w17, w10
  ldr s0, [x9, w17, sxtw]
  stur s0, [x29, #-92]
  mov w1, w21
  lsl w0, w1, #12
  mov w10, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w11, w0
  mov x9, x24
  mov w17, w11
  ldr s0, [x9, w17, sxtw]
  ldur s1, [x29, #-92]
  fdiv s0, s1, s0
  fmov s1, s0
  movz w17, #0
  movk w17, #16256, lsl #16
  fmov s0, w17
  fadd s0, s1, s0
  stur s0, [x29, #-96]
  mov w1, w21
  lsl w0, w1, #12
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov x9, x22
  mov w17, w10
  str s0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b trsm_optimized.while.cond5
trsm_optimized.while.end7:
  mov w1, w21
  add w0, w1, #1
  mov w20, w0
  b trsm_optimized.while.cond8
trsm_optimized.while.cond8:
  mov w1, w20
  mov w0, w23
  cmp  w1, w0
  b.lt trsm_optimized.while.body9
  b trsm_optimized.while.end10
trsm_optimized.while.body9:
  mov w0, #0
  mov w19, w0
  b trsm_optimized.while.cond11
trsm_optimized.while.end10:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b trsm_optimized.while.cond2
trsm_optimized.while.cond11:
  mov w1, w19
  mov w0, w23
  cmp  w1, w0
  b.lt trsm_optimized.while.body12
  b trsm_optimized.while.end13
trsm_optimized.while.body12:
  mov w1, w20
  lsl w0, w1, #12
  mov w10, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w11, w0
  mov x9, x22
  mov w17, w11
  ldr s0, [x9, w17, sxtw]
  stur s0, [x29, #-100]
  mov w1, w20
  lsl w0, w1, #12
  mov w11, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov x9, x24
  mov w17, w10
  ldr s0, [x9, w17, sxtw]
  stur s0, [x29, #-104]
  mov w1, w21
  lsl w0, w1, #12
  mov w10, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w11, w0
  mov x9, x22
  mov w17, w11
  ldr s0, [x9, w17, sxtw]
  ldur s1, [x29, #-104]
  fmul s0, s1, s0
  ldur s1, [x29, #-100]
  fsub s0, s1, s0
  stur s0, [x29, #-108]
  mov w1, w20
  lsl w0, w1, #12
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov w17, w10
  str s0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b trsm_optimized.while.cond11
trsm_optimized.while.end13:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b trsm_optimized.while.cond8

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #272
  stur x19, [x29, #-16]
  stur x20, [x29, #-24]
  stur x21, [x29, #-32]
  stur x22, [x29, #-40]
  stur x23, [x29, #-48]
  stur x24, [x29, #-56]
  stur x25, [x29, #-64]
  stur x26, [x29, #-72]
  stur x27, [x29, #-80]
  stur x28, [x29, #-88]
main.entry0:
  bl getint
  stur w0, [x29, #-92]
  mov w0, #0
  mov w19, w0
  b main.while.cond2
main.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w25, #0
  b main.while.cond5
main.while.end4:
  mov w0, #0
  mov w19, w0
  mov w0, #0
  stur w0, [x29, #-112]
  b main.while.cond8
main.while.cond5:
  mov w1, w25
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body6
  b main.while.end7
main.while.body6:
  bl getfloat
  stur s0, [x29, #-96]
  mov w1, w19
  lsl w0, w1, #12
  stur w0, [x29, #-100]
  mov w1, w25
  lsl w0, w1, #2
  ldur w1, [x29, #-100]
  add w0, w1, w0
  stur w0, [x29, #-104]
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x9, x10
  mov w17, w0
  str s0, [x9, w17, sxtw]
  mov w1, w25
  add w0, w1, #1
  stur w0, [x29, #-108]
  mov w25, w0
  b main.while.cond5
main.while.end7:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond2
main.while.cond8:
  mov w1, w19
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body9
  b main.while.end10
main.while.body9:
  mov w24, #0
  b main.while.cond11
main.while.end10:
  mov w0, #55
  bl _sysy_starttime
  mov w0, #0
  mov w20, w0
  ldur w28, [x29, #-112]
  b main.while.cond14
main.while.cond11:
  mov w1, w24
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body12
  b main.while.end13
main.while.body12:
  bl getfloat
  stur s0, [x29, #-116]
  mov w1, w19
  lsl w0, w1, #12
  stur w0, [x29, #-120]
  mov w1, w24
  lsl w0, w1, #2
  ldur w1, [x29, #-120]
  add w0, w1, w0
  stur w0, [x29, #-124]
  adrp x10, C
  add  x10, x10, :lo12:C
  mov x9, x10
  mov w17, w0
  str s0, [x9, w17, sxtw]
  mov w1, w24
  add w0, w1, #1
  stur w0, [x29, #-128]
  mov w24, w0
  b main.while.cond11
main.while.end13:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  mov w0, w24
  stur w0, [x29, #-112]
  b main.while.cond8
main.while.cond14:
  mov w1, w20
  cmp  w1, #5
  b.lt main.while.body15
  b main.while.end16
main.while.body15:
  mov w0, #0
  mov w19, w0
  mov w27, w28
  b main.while.cond17
main.while.end16:
  mov w0, #70
  bl _sysy_stoptime
  mov w17, #0
  fmov s0, w17
  sub x9, x29, #4
  str s0, [x9]
  mov w0, #0
  mov w19, w0
  b main.while.cond23
main.while.cond17:
  mov w1, w19
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body18
  b main.while.end19
main.while.body18:
  ldur w1, [x29, #-92]
  asr w2, w1, #31
  lsr w2, w2, #30
  add w2, w1, w2
  asr w2, w2, #2
  lsl w2, w2, #2
  sub w0, w1, w2
  sub w0, w1, w0
  stur w0, [x29, #-132]
  mov w1, #0
  cmp  w1, w0
  b.lt main.vec_ph29
  b .Lphi_false0
.Lphi_false0:
  mov w23, #0
  b main.rem_ph32
main.while.end19:
  ldur w0, [x29, #-92]
  adrp x1, A
  add  x1, x1, :lo12:A
  adrp x2, B
  add  x2, x2, :lo12:B
  bl trsm_optimized
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  mov w28, w27
  b main.while.cond14
main.while.cond20:
  mov w1, w21
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body21
  b main.while.end22
main.while.body21:
  mov w1, w19
  lsl w0, w1, #12
  stur w0, [x29, #-136]
  mov w1, w21
  lsl w0, w1, #2
  stur w0, [x29, #-140]
  ldur w1, [x29, #-136]
  add w0, w1, w0
  stur w0, [x29, #-144]
  adrp x10, C
  add  x10, x10, :lo12:C
  mov x9, x10
  mov w17, w0
  ldr s0, [x9, w17, sxtw]
  stur s0, [x29, #-148]
  mov w1, w19
  lsl w0, w1, #12
  mov w1, w0
  ldur w0, [x29, #-140]
  add w0, w1, w0
  stur w0, [x29, #-152]
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x9, x10
  mov w17, w0
  str s0, [x9, w17, sxtw]
  mov w1, w21
  add w0, w1, #1
  stur w0, [x29, #-156]
  mov w21, w0
  b main.while.cond20
main.while.end22:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  mov w27, w21
  b main.while.cond17
main.while.cond23:
  mov w1, w19
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body24
  b main.while.end25
main.while.body24:
  mov w26, #0
  b main.while.cond26
main.while.end25:
  sub x9, x29, #4
  ldr s0, [x9]
  stur s0, [x29, #-160]
  bl putfloat
  mov w0, #10
  bl putch
  mov w0, #0
  ldur x28, [x29, #-88]
  ldur x27, [x29, #-80]
  ldur x26, [x29, #-72]
  ldur x25, [x29, #-64]
  ldur x24, [x29, #-56]
  ldur x23, [x29, #-48]
  ldur x22, [x29, #-40]
  ldur x21, [x29, #-32]
  ldur x20, [x29, #-24]
  ldur x19, [x29, #-16]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
main.while.cond26:
  mov w1, w26
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body27
  b main.while.end28
main.while.body27:
  sub x9, x29, #4
  ldr s0, [x9]
  stur s0, [x29, #-168]
  mov w1, w19
  lsl w0, w1, #12
  stur w0, [x29, #-172]
  mov w1, w26
  lsl w0, w1, #2
  ldur w1, [x29, #-172]
  add w0, w1, w0
  stur w0, [x29, #-176]
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x9, x10
  mov w17, w0
  ldr s0, [x9, w17, sxtw]
  ldur s1, [x29, #-168]
  fadd s0, s1, s0
  sub x9, x29, #4
  str s0, [x9]
  mov w1, w26
  add w0, w1, #1
  stur w0, [x29, #-180]
  mov w26, w0
  b main.while.cond26
main.while.end28:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond23
main.vec_ph29:
  mov w22, #0
  b main.vec_body30
main.vec_body30:
  mov w1, w19
  lsl w0, w1, #12
  stur w0, [x29, #-184]
  mov w1, w22
  lsl w0, w1, #2
  stur w0, [x29, #-188]
  ldur w1, [x29, #-184]
  add w0, w1, w0
  stur w0, [x29, #-192]
  adrp x10, C
  add  x10, x10, :lo12:C
  mov x0, x10
  ldur w17, [x29, #-192]
  sxtw x17, w17
  add x0, x0, x17
  stur x0, [x29, #-200]
  mov x9, x0
  ld1 {v0.4s}, [x9]
  stur q0, [x29, #-224]
  mov w1, w19
  lsl w0, w1, #12
  mov w1, w0
  ldur w0, [x29, #-188]
  add w0, w1, w0
  stur w0, [x29, #-228]
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x0, x10
  ldur w17, [x29, #-228]
  sxtw x17, w17
  add x0, x0, x17
  stur x0, [x29, #-240]
  mov x9, x0
  st1 {v0.4s}, [x9]
  b main.vec_latch31
main.vec_latch31:
  mov w1, w22
  add w0, w1, #4
  stur w0, [x29, #-244]
  mov w1, w0
  ldur w0, [x29, #-132]
  cmp  w1, w0
  b.lt .Lphi_true1
  b .Lphi_false2
.Lphi_true1:
  mov w22, w1
  b main.vec_body30
.Lphi_false2:
  mov w23, w1
  b main.rem_ph32
main.rem_ph32:
  mov w21, w23
  b main.while.cond20
