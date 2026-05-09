  .arch armv8-a
  .file "program.sy"

  .data
  .global n
  .align 2
n:
  .word 1400

  .bss
  .global A
  .align 2
A:
  .zero 7840000

  .bss
  .global b
  .align 2
b:
  .zero 5600

  .bss
  .global x
  .align 2
x:
  .zero 5600

  .bss
  .global y
  .align 2
y:
  .zero 5600

  .text

  .global kernel_ludcmp
  .type kernel_ludcmp, %function
kernel_ludcmp:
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
  stur w0, [x29, #-100]
  mov w24, w0
  stur x1, [x29, #-112]
  mov x23, x1
  stur x2, [x29, #-120]
  stur x3, [x29, #-128]
  mov x26, x3
  stur x4, [x29, #-136]
  mov x25, x4
kernel_ludcmp.entry0:
  mov w0, #0
  mov w22, w0
  b kernel_ludcmp.while.cond2
kernel_ludcmp.while.cond2:
  mov w1, w22
  mov w0, w24
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body3
  b kernel_ludcmp.while.end4
kernel_ludcmp.while.body3:
  mov w0, #0
  mov w20, w0
  b kernel_ludcmp.while.cond5
kernel_ludcmp.while.end4:
  mov w0, #0
  mov w22, w0
  b kernel_ludcmp.while.cond17
kernel_ludcmp.while.cond5:
  mov w11, w20
  mov w1, w11
  mov w0, w22
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body6
  b kernel_ludcmp.while.end7
kernel_ludcmp.while.body6:
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov x9, x23
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w21, w0
  mov w0, #0
  mov w19, w0
  b kernel_ludcmp.while.cond8
kernel_ludcmp.while.end7:
  mov w0, w22
  mov w20, w0
  b kernel_ludcmp.while.cond11
kernel_ludcmp.while.cond8:
  mov w10, w19
  mov w1, w10
  mov w0, w20
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body9
  b kernel_ludcmp.while.end10
kernel_ludcmp.while.body9:
  mov w10, w21
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov x9, x23
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w19
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w15, w0
  mov w17, w15
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  mul w0, w1, w0
  mov w1, w10
  sub w0, w1, w0
  mov w21, w0
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b kernel_ludcmp.while.cond8
kernel_ludcmp.while.end10:
  mov w15, w21
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov x9, x23
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w1, w15
  sdiv w0, w1, w0
  mov w8, w0
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w15, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w15
  add w0, w1, w0
  mov w11, w0
  mov w0, w8
  mov w17, w11
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b kernel_ludcmp.while.cond5
kernel_ludcmp.while.cond11:
  mov w1, w20
  mov w0, w24
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body12
  b kernel_ludcmp.while.end13
kernel_ludcmp.while.body12:
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w15, w0
  mov x9, x23
  mov w17, w15
  ldr w0, [x9, w17, sxtw]
  mov w21, w0
  mov w0, #0
  mov w19, w0
  b kernel_ludcmp.while.cond14
kernel_ludcmp.while.end13:
  mov w1, w22
  add w0, w1, #1
  mov w22, w0
  b kernel_ludcmp.while.cond2
kernel_ludcmp.while.cond14:
  mov w15, w19
  mov w1, w15
  mov w0, w22
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body15
  b kernel_ludcmp.while.end16
kernel_ludcmp.while.body15:
  mov w15, w21
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov x9, x23
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w19
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  mul w0, w1, w0
  mov w1, w15
  sub w0, w1, w0
  mov w21, w0
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b kernel_ludcmp.while.cond14
kernel_ludcmp.while.end16:
  mov w10, w21
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov w0, w10
  mov x9, x23
  mov w17, w8
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b kernel_ludcmp.while.cond11
kernel_ludcmp.while.cond17:
  mov w1, w22
  mov w0, w24
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body18
  b kernel_ludcmp.while.end19
kernel_ludcmp.while.body18:
  mov w1, w22
  lsl w0, w1, #2
  mov w8, w0
  ldur x9, [x29, #-120]
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w21, w0
  mov w0, #0
  mov w20, w0
  b kernel_ludcmp.while.cond20
kernel_ludcmp.while.end19:
  mov w1, w24
  sub w0, w1, #1
  mov w22, w0
  b kernel_ludcmp.while.cond23
kernel_ludcmp.while.cond20:
  mov w8, w20
  mov w1, w8
  mov w0, w22
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body21
  b kernel_ludcmp.while.end22
kernel_ludcmp.while.body21:
  mov w8, w21
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov x9, x23
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w10, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w11, w0
  mov x9, x25
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w10
  mul w0, w1, w0
  mov w1, w8
  sub w0, w1, w0
  mov w21, w0
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b kernel_ludcmp.while.cond20
kernel_ludcmp.while.end22:
  mov w11, w21
  mov w1, w22
  lsl w0, w1, #2
  mov w10, w0
  mov w0, w11
  mov x9, x25
  mov w17, w10
  str w0, [x9, w17, sxtw]
  mov w1, w22
  add w0, w1, #1
  mov w22, w0
  b kernel_ludcmp.while.cond17
kernel_ludcmp.while.cond23:
  mov w1, w22
  cmp  w1, #0
  b.ge kernel_ludcmp.while.body24
  b kernel_ludcmp.while.end25
kernel_ludcmp.while.body24:
  mov w1, w22
  lsl w0, w1, #2
  mov w10, w0
  mov x9, x25
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w21, w0
  mov w1, w22
  add w0, w1, #1
  mov w20, w0
  b kernel_ludcmp.while.cond26
kernel_ludcmp.while.end25:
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
kernel_ludcmp.while.cond26:
  mov w1, w20
  mov w0, w24
  cmp  w1, w0
  b.lt kernel_ludcmp.while.body27
  b kernel_ludcmp.while.end28
kernel_ludcmp.while.body27:
  mov w10, w21
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov x9, x23
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w11, w0
  mov x9, x26
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  mul w0, w1, w0
  mov w1, w10
  sub w0, w1, w0
  mov w21, w0
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b kernel_ludcmp.while.cond26
kernel_ludcmp.while.end28:
  mov w11, w21
  mov w1, w22
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w22
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w10, w0
  mov x9, x23
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w1, w11
  sdiv w0, w1, w0
  mov w10, w0
  mov w1, w22
  lsl w0, w1, #2
  mov w11, w0
  mov w0, w10
  mov x9, x26
  mov w17, w11
  str w0, [x9, w17, sxtw]
  mov w1, w22
  sub w0, w1, #1
  mov w22, w0
  b kernel_ludcmp.while.cond23

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
main.entry0:
  adrp x0, A
  add  x0, x0, :lo12:A
  bl getarray
  stur w0, [x29, #-4]
  adrp x0, b
  add  x0, x0, :lo12:b
  bl getarray
  stur w0, [x29, #-8]
  adrp x0, x
  add  x0, x0, :lo12:x
  bl getarray
  stur w0, [x29, #-12]
  adrp x0, y
  add  x0, x0, :lo12:y
  bl getarray
  stur w0, [x29, #-16]
  mov w0, #68
  bl _sysy_starttime
  adrp x10, n
  add  x10, x10, :lo12:n
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-20]
  adrp x1, A
  add  x1, x1, :lo12:A
  adrp x2, b
  add  x2, x2, :lo12:b
  adrp x3, x
  add  x3, x3, :lo12:x
  adrp x4, y
  add  x4, x4, :lo12:y
  bl kernel_ludcmp
  mov w0, #70
  bl _sysy_stoptime
  adrp x10, n
  add  x10, x10, :lo12:n
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-24]
  adrp x1, x
  add  x1, x1, :lo12:x
  bl putarray
  mov w0, #0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
