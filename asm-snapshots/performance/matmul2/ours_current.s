  .arch armv8-a
  .file "program.sy"

  .bss
  .global a
  .align 2
a:
  .zero 4000000

  .bss
  .global b
  .align 2
b:
  .zero 4000000

  .bss
  .global c
  .align 2
c:
  .zero 4000000

  .data
  .global MAX
  .align 2
MAX:
  .word 2147483647

  .text

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #160
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x24, [x29, #-48]
  stur x25, [x29, #-56]
  stur x26, [x29, #-64]
  stur x28, [x29, #-72]
  stur x27, [x29, #-80]
main.entry0:
  mov w0, #0
  mov w24, w0
  mov w0, #0
  mov w21, w0
  b main.while.cond2
main.ret1:
  mov w0, w26
  ldur x27, [x29, #-80]
  ldur x28, [x29, #-72]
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
main.while.cond2:
  mov w1, w21
  cmp  w1, #1000
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x0, x10
  mov w17, w28
  sxtw x17, w17
  add x0, x0, x17
  bl getarray
  stur w0, [x29, #-88]
  mov w25, w0
  mov w1, w0
  cmp  w1, #1000
  b.ne main.then5
  b main.endif6
main.while.end4:
  mov w0, #23
  bl _sysy_starttime
  mov w0, #0
  mov w21, w0
  b main.while.cond7
main.then5:
  mov w0, w25
  stur w0, [x29, #-92]
  mov w26, w0
  b main.ret1
main.endif6:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b main.while.cond2
main.while.cond7:
  mov w1, w21
  cmp  w1, #1000
  b.lt main.while.body8
  b main.while.end9
main.while.body8:
  mov w0, #0
  mov w20, w0
  b main.while.cond10
main.while.end9:
  mov w0, #0
  mov w21, w0
  b main.while.cond13
main.while.cond10:
  mov w1, w20
  cmp  w1, #1000
  b.lt main.while.body11
  b main.while.end12
main.while.body11:
  mov w1, w20
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  stur w0, [x29, #-96]
  mov w0, w27
  adrp x10, b
  add  x10, x10, :lo12:b
  mov x9, x10
  ldur w17, [x29, #-96]
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond10
main.while.end12:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b main.while.cond7
main.while.cond13:
  mov w1, w21
  cmp  w1, #1000
  b.lt main.while.body14
  b main.while.end15
main.while.body14:
  mov w0, #0
  mov w20, w0
  b main.while.cond16
main.while.end15:
  mov w0, #0
  mov w21, w0
  b main.while.cond24
main.while.cond16:
  mov w1, w20
  cmp  w1, #1000
  b.lt main.while.body17
  b main.while.end18
main.while.body17:
  mov w0, #0
  mov w19, w0
  mov w0, #0
  mov w22, w0
  b main.while.cond19
main.while.end18:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b main.while.cond13
main.while.cond19:
  mov w1, w19
  cmp  w1, #1000
  b.lt main.while.body20
  b main.while.end21
main.while.body20:
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w1, w19
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  stur w0, [x29, #-100]
  adrp x10, b
  add  x10, x10, :lo12:b
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w27
  mul w0, w1, w0
  mov w1, w0
  and w0, w1, #1
  cmp  w1, #0
  cneg w0, w0, lt
  mov w1, w0
  cmp  w1, #0
  b.eq main.then22
  b main.endif23
main.while.end21:
  mov w28, w22
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w27, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w27
  add w0, w1, w0
  stur w0, [x29, #-104]
  mov w0, w28
  adrp x10, c
  add  x10, x10, :lo12:c
  mov x9, x10
  ldur w17, [x29, #-104]
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond16
main.then22:
  mov w27, w22
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  stur w0, [x29, #-108]
  adrp x10, b
  add  x10, x10, :lo12:b
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w1, w19
  mov w0, #4000
  mul w0, w1, w0
  stur w0, [x29, #-112]
  mov w1, w20
  lsl w0, w1, #2
  ldur w1, [x29, #-112]
  add w0, w1, w0
  stur w0, [x29, #-116]
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  mul w0, w1, w0
  mov w1, w27
  add w0, w1, w0
  mov w22, w0
  b main.endif23
main.endif23:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond19
main.while.cond24:
  mov w1, w21
  cmp  w1, #1000
  b.lt main.while.body25
  b main.while.end26
main.while.body25:
  mov w0, #0
  mov w20, w0
  movz w0, #65535
  movk w0, #32767, lsl #16
  mov w23, w0
  b main.while.cond27
main.while.end26:
  mov w0, #0
  mov w21, w0
  b main.while.cond35
main.while.cond27:
  mov w1, w20
  cmp  w1, #1000
  b.lt main.while.body28
  b main.while.end29
main.while.body28:
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  adrp x10, c
  add  x10, x10, :lo12:c
  mov x9, x10
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w1, w27
  mov w0, w23
  cmp  w1, w0
  b.lt main.then30
  b main.endif31
main.while.end29:
  mov w0, #0
  mov w20, w0
  b main.while.cond32
main.then30:
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w27, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w27
  add w0, w1, w0
  mov w28, w0
  adrp x10, c
  add  x10, x10, :lo12:c
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w23, w0
  b main.endif31
main.endif31:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond27
main.while.cond32:
  mov w1, w20
  cmp  w1, #1000
  b.lt main.while.body33
  b main.while.end34
main.while.body33:
  mov w28, w23
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w27, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w27
  add w0, w1, w0
  stur w0, [x29, #-120]
  mov w0, w28
  adrp x10, c
  add  x10, x10, :lo12:c
  mov x9, x10
  ldur w17, [x29, #-120]
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond32
main.while.end34:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b main.while.cond24
main.while.cond35:
  mov w1, w21
  cmp  w1, #1000
  b.lt main.while.body36
  b main.while.end37
main.while.body36:
  mov w0, #0
  mov w20, w0
  b main.while.cond38
main.while.end37:
  mov w0, #0
  mov w21, w0
  b main.while.cond41
main.while.cond38:
  mov w1, w20
  cmp  w1, #1000
  b.lt main.while.body39
  b main.while.end40
main.while.body39:
  mov w1, w20
  mov w0, #4000
  mul w0, w1, w0
  mov w27, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w1, w27
  add w0, w1, w0
  mov w28, w0
  adrp x10, c
  add  x10, x10, :lo12:c
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  neg w0, w0
  mov w28, w0
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w27, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w27
  add w0, w1, w0
  stur w0, [x29, #-124]
  mov w0, w28
  ldur w17, [x29, #-124]
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond38
main.while.end40:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b main.while.cond35
main.while.cond41:
  mov w1, w21
  cmp  w1, #1000
  b.lt main.while.body42
  b main.while.end43
main.while.body42:
  mov w0, #0
  mov w20, w0
  b main.while.cond44
main.while.end43:
  mov w0, #93
  bl _sysy_stoptime
  mov w0, w24
  stur w0, [x29, #-128]
  bl putint
  mov w26, #0
  b main.ret1
main.while.cond44:
  mov w1, w20
  cmp  w1, #1000
  b.lt main.while.body45
  b main.while.end46
main.while.body45:
  mov w27, w24
  mov w1, w21
  mov w0, #4000
  mul w0, w1, w0
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w28
  add w0, w1, w0
  stur w0, [x29, #-132]
  adrp x10, c
  add  x10, x10, :lo12:c
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w27
  add w0, w1, w0
  mov w24, w0
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond44
main.while.end46:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b main.while.cond41
