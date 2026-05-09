  .arch armv8-a
  .file "program.sy"

  .bss
  .global x
  .align 2
x:
  .zero 864000000

  .bss
  .global y
  .align 2
y:
  .zero 864000000

  .text

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #208
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x24, [x29, #-48]
  stur x28, [x29, #-56]
  stur x27, [x29, #-64]
  stur x26, [x29, #-72]
  stur x25, [x29, #-80]
main.entry0:
  bl getint
  stur w0, [x29, #-84]
  bl getint
  stur w0, [x29, #-88]
  mov w0, #13
  bl _sysy_starttime
  mov w0, #0
  mov w20, w0
  mov w0, #0
  mov w19, w0
  b main.while.cond2
main.while.cond2:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w0, #0
  mov w19, w0
  b main.while.cond5
main.while.end4:
  mov w0, #1
  mov w20, w0
  mov w0, #1
  mov w19, w0
  ldur w1, [x29, #-84]
  sub w0, w1, #1
  stur w0, [x29, #-92]
  b main.while.cond11
main.while.cond5:
  mov w1, w19
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body6
  b main.while.end7
main.while.body6:
  ldur w1, [x29, #-84]
  asr w2, w1, #31
  lsr w2, w2, #30
  add w2, w1, w2
  asr w2, w2, #2
  lsl w2, w2, #2
  sub w0, w1, w2
  sub w0, w1, w0
  stur w0, [x29, #-96]
  mov w1, #0
  cmp  w1, w0
  b.lt main.vec_ph20
  b .Lphi_false0
.Lphi_false0:
  mov w24, #0
  b main.rem_ph23
main.while.end7:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond2
main.while.cond8:
  mov w1, w22
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body9
  b main.while.end10
main.while.body9:
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w28, w0
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  mov w1, w22
  lsl w0, w1, #2
  mov w28, w0
  mov w1, w27
  mov w0, w28
  add w0, w1, w0
  mov w26, w0
  mov w0, #1
  adrp x10, x
  add  x10, x10, :lo12:x
  mov x9, x10
  mov w17, w26
  str w0, [x9, w17, sxtw]
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w26, w0
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w26
  add w0, w1, w0
  mov w1, w0
  mov w0, w28
  add w0, w1, w0
  mov w26, w0
  mov w0, #0
  adrp x10, y
  add  x10, x10, :lo12:y
  mov x9, x10
  mov w17, w26
  str w0, [x9, w17, sxtw]
  mov w1, w22
  add w0, w1, #1
  stur w0, [x29, #-100]
  mov w22, w0
  b main.while.cond8
main.while.end10:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond5
main.while.cond11:
  mov w1, w20
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body12
  b main.while.end13
main.while.body12:
  mov w0, #1
  mov w19, w0
  b main.while.cond14
main.while.end13:
  mov w0, #53
  bl _sysy_stoptime
  ldur w0, [x29, #-84]
  adrp x10, x
  add  x10, x10, :lo12:x
  mov x1, x10
  bl putarray
  ldur w1, [x29, #-84]
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  mov w26, w0
  mov w1, w26
  mov w1, w26
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  stur w0, [x29, #-104]
  mov w1, w26
  mov w1, w26
  mov w0, #2400
  mul w0, w1, w0
  ldur w1, [x29, #-104]
  add w0, w1, w0
  stur w0, [x29, #-108]
  ldur w0, [x29, #-84]
  adrp x10, x
  add  x10, x10, :lo12:x
  mov x1, x10
  ldur w17, [x29, #-108]
  sxtw x17, w17
  add x1, x1, x17
  bl putarray
  mov w1, w20
  sub w0, w1, #1
  mov w1, w0
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  stur w0, [x29, #-112]
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  mov w0, #2400
  mul w0, w1, w0
  ldur w1, [x29, #-112]
  add w0, w1, w0
  stur w0, [x29, #-116]
  ldur w0, [x29, #-84]
  adrp x10, x
  add  x10, x10, :lo12:x
  mov x1, x10
  ldur w17, [x29, #-116]
  sxtw x17, w17
  add x1, x1, x17
  bl putarray
  mov w0, #0
  ldur x25, [x29, #-80]
  ldur x26, [x29, #-72]
  ldur x27, [x29, #-64]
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
main.while.cond14:
  mov w1, w19
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body15
  b main.while.end16
main.while.body15:
  mov w21, #1
  b main.while.cond17
main.while.end16:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond11
main.while.cond17:
  mov w1, w21
  ldur w0, [x29, #-92]
  cmp  w1, w0
  b.lt main.while.body18
  b main.while.end19
main.while.body18:
  mov w1, w20
  sub w0, w1, #1
  mov w1, w0
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w26, w0
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w26
  add w0, w1, w0
  mov w28, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w26, w0
  mov w1, w28
  mov w0, w26
  add w0, w1, w0
  mov w27, w0
  adrp x10, x
  add  x10, x10, :lo12:x
  mov x9, x10
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w28, w0
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w28
  add w0, w1, w0
  mov w1, w0
  mov w0, w26
  add w0, w1, w0
  mov w28, w0
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w27
  add w0, w1, w0
  mov w28, w0
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w27, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w27
  add w0, w1, w0
  mov w1, w0
  mov w0, w26
  add w0, w1, w0
  mov w27, w0
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w28, w0
  mov w1, w19
  add w0, w1, #1
  mov w1, w0
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w28
  add w0, w1, w0
  mov w1, w0
  mov w0, w26
  add w0, w1, w0
  mov w28, w0
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w27
  add w0, w1, w0
  mov w28, w0
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w27, w0
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w27
  add w0, w1, w0
  mov w25, w0
  mov w1, w21
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  mov w1, w25
  mov w0, w27
  add w0, w1, w0
  stur w0, [x29, #-124]
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  add w0, w1, w0
  mov w25, w0
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w28, w0
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w28
  add w0, w1, w0
  stur w0, [x29, #-128]
  mov w1, w21
  add w0, w1, #1
  stur w0, [x29, #-132]
  mov w1, w0
  lsl w0, w1, #2
  ldur w1, [x29, #-128]
  add w0, w1, w0
  mov w28, w0
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w25
  add w0, w1, w0
  mov w28, w0
  mov w1, w20
  sub w0, w1, #1
  mov w1, w0
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w25, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w25
  add w0, w1, w0
  mov w1, w0
  mov w0, w27
  add w0, w1, w0
  mov w25, w0
  mov w17, w25
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  add w0, w1, w0
  mov w1, w0
  ldur w0, [x29, #-88]
  sdiv w0, w1, w0
  mov w25, w0
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w28, w0
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w1, w28
  add w0, w1, w0
  mov w1, w0
  mov w0, w26
  add w0, w1, w0
  mov w28, w0
  mov w0, w25
  mov w17, w28
  str w0, [x9, w17, sxtw]
  ldur w21, [x29, #-132]
  b main.while.cond17
main.while.end19:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond14
main.vec_ph20:
  mov w23, #0
  b main.vec_body21
main.vec_body21:
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w28, w0
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w1, w0
  mov w0, w28
  add w0, w1, w0
  mov w25, w0
  mov w1, w23
  lsl w0, w1, #2
  mov w28, w0
  mov w1, w25
  mov w0, w28
  add w0, w1, w0
  mov w26, w0
  adrp x10, x
  add  x10, x10, :lo12:x
  mov x0, x10
  mov w17, w26
  sxtw x17, w17
  add x0, x0, x17
  mov x25, x0
  mov w0, #1
  dup v0.4s, w0
  stur q0, [x29, #-160]
  mov x9, x25
  st1 {v0.4s}, [x9]
  mov w1, w19
  mov w0, #2400
  mul w0, w1, w0
  mov w25, w0
  mov w1, w20
  movz w0, #63744
  movk w0, #21, lsl #16
  mul w0, w1, w0
  mov w1, w0
  mov w0, w25
  add w0, w1, w0
  mov w1, w0
  mov w0, w28
  add w0, w1, w0
  mov w25, w0
  adrp x10, y
  add  x10, x10, :lo12:y
  mov x0, x10
  mov w17, w25
  sxtw x17, w17
  add x0, x0, x17
  mov x28, x0
  mov w0, #0
  dup v0.4s, w0
  stur q0, [x29, #-176]
  mov x9, x28
  st1 {v0.4s}, [x9]
  b main.vec_latch22
main.vec_latch22:
  mov w1, w23
  add w0, w1, #4
  stur w0, [x29, #-180]
  mov w1, w0
  ldur w0, [x29, #-96]
  cmp  w1, w0
  b.lt .Lphi_true1
  b .Lphi_false2
.Lphi_true1:
  mov w23, w1
  b main.vec_body21
.Lphi_false2:
  mov w24, w1
  b main.rem_ph23
main.rem_ph23:
  mov w22, w24
  b main.while.cond8
