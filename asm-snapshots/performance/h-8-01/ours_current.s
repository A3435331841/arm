  .arch armv8-a
  .file "program.sy"

  .data
  .global n
  .align 2
n:
  .word 1400

  .bss
  .global seq
  .align 2
seq:
  .zero 5600

  .bss
  .global table
  .align 2
table:
  .zero 7840000

  .text

  .global kernel_nussinov
  .type kernel_nussinov, %function
kernel_nussinov:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #192
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x24, [x29, #-48]
  stur x25, [x29, #-56]
  stur x26, [x29, #-64]
  stur w0, [x29, #-100]
  mov w25, w0
  stur x1, [x29, #-112]
  mov x26, x1
  stur x2, [x29, #-120]
  mov x24, x2
kernel_nussinov.entry0:
  mov w1, w25
  sub w0, w1, #1
  mov w20, w0
  b kernel_nussinov.while.cond2
kernel_nussinov.while.cond2:
  mov w1, w20
  cmp  w1, #0
  b.ge kernel_nussinov.while.body3
  b kernel_nussinov.while.end4
kernel_nussinov.while.body3:
  mov w1, w20
  add w0, w1, #1
  mov w19, w0
  b kernel_nussinov.while.cond5
kernel_nussinov.while.end4:
  mov w0, #0
  mov w20, w0
  b kernel_nussinov.while.cond34
kernel_nussinov.while.cond5:
  mov w1, w19
  mov w0, w25
  cmp  w1, w0
  b.lt kernel_nussinov.while.body6
  b kernel_nussinov.while.end7
kernel_nussinov.while.body6:
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  cmp  w1, #0
  b.ge kernel_nussinov.then8
  b kernel_nussinov.endif9
kernel_nussinov.while.end7:
  mov w1, w20
  sub w0, w1, #1
  mov w20, w0
  b kernel_nussinov.while.cond2
kernel_nussinov.then8:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov x9, x24
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w10, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w1, w10
  cmp  w1, w0
  b.lt kernel_nussinov.then10
  b kernel_nussinov.endif11
kernel_nussinov.endif9:
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, w25
  cmp  w1, w0
  b.lt kernel_nussinov.then12
  b kernel_nussinov.endif13
kernel_nussinov.then10:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w11, w0
  mov x9, x24
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w10, w0
  mov w0, w11
  mov w17, w10
  str w0, [x9, w17, sxtw]
  b kernel_nussinov.endif11
kernel_nussinov.endif11:
  b kernel_nussinov.endif9
kernel_nussinov.then12:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w10, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w8, w0
  mov x9, x24
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w10, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w11, w0
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  cmp  w1, w0
  b.lt kernel_nussinov.then14
  b kernel_nussinov.endif15
kernel_nussinov.endif13:
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  cmp  w1, #0
  cset w0, ge
  mov w11, w0
  mov w0, w11
  mov w23, w0
  mov w0, w11
  cmp  w0, #0
  b.ne kernel_nussinov.sc.rhs17
  b .Lphi_false0
.Lphi_false0:
  b kernel_nussinov.sc.end16
kernel_nussinov.then14:
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov x9, x24
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  lsl w0, w1, #1
  mov w10, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov w0, w10
  mov w17, w8
  str w0, [x9, w17, sxtw]
  b kernel_nussinov.endif15
kernel_nussinov.endif15:
  b kernel_nussinov.endif13
kernel_nussinov.sc.end16:
  mov w1, w23
  cmp  w1, #0
  b.ne kernel_nussinov.then18
  b .Lphi_false1
.Lphi_false1:
  b kernel_nussinov.endif19
kernel_nussinov.sc.rhs17:
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, w25
  cmp  w1, w0
  cset w0, lt
  mov w23, w0
  b kernel_nussinov.sc.end16
kernel_nussinov.then18:
  mov w8, w20
  mov w1, w19
  sub w0, w1, #1
  mov w1, w8
  cmp  w1, w0
  b.lt kernel_nussinov.then20
  b kernel_nussinov.else21
kernel_nussinov.endif19:
  mov w1, w20
  add w0, w1, #1
  mov w21, w0
  b kernel_nussinov.while.cond29
kernel_nussinov.then20:
  mov w0, #0
  mov w22, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w8, w0
  mov x9, x26
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w11, w0
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  add w0, w1, w0
  mov w1, w0
  cmp  w1, #3
  b.eq kernel_nussinov.then23
  b .Lphi_false2
.Lphi_false2:
  b kernel_nussinov.endif24
kernel_nussinov.else21:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w8, w0
  mov x9, x24
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  cmp  w1, w0
  b.lt kernel_nussinov.then27
  b kernel_nussinov.endif28
kernel_nussinov.endif22:
  b kernel_nussinov.endif19
kernel_nussinov.then23:
  mov w0, #3
  mov w22, w0
  b kernel_nussinov.endif24
kernel_nussinov.endif24:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w10, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w11, w0
  mov x9, x24
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w10, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w8, w0
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w8, w0
  mov w1, w8
  mov w0, w22
  add w0, w1, w0
  mov w1, w11
  cmp  w1, w0
  b.lt kernel_nussinov.then25
  b kernel_nussinov.endif26
kernel_nussinov.then25:
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w11, w0
  mov x9, x24
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w11
  mov w0, w22
  add w0, w1, w0
  mov w8, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w11, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w11
  add w0, w1, w0
  mov w10, w0
  mov w0, w8
  mov w17, w10
  str w0, [x9, w17, sxtw]
  b kernel_nussinov.endif26
kernel_nussinov.endif26:
  b kernel_nussinov.endif22
kernel_nussinov.then27:
  mov w1, w20
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w10, w0
  mov w1, w19
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w11, w0
  mov x9, x24
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w10, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w10
  add w0, w1, w0
  mov w8, w0
  mov w0, w11
  mov w17, w8
  str w0, [x9, w17, sxtw]
  b kernel_nussinov.endif28
kernel_nussinov.endif28:
  b kernel_nussinov.endif22
kernel_nussinov.while.cond29:
  mov w8, w21
  mov w1, w8
  mov w0, w19
  cmp  w1, w0
  b.lt kernel_nussinov.while.body30
  b kernel_nussinov.while.end31
kernel_nussinov.while.body30:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w10, w0
  mov x9, x24
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w10, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w11, w0
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w21
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w15, w0
  mov w17, w15
  ldr w0, [x9, w17, sxtw]
  mov w1, w11
  add w0, w1, w0
  mov w1, w10
  cmp  w1, w0
  b.lt kernel_nussinov.then32
  b kernel_nussinov.endif33
kernel_nussinov.while.end31:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b kernel_nussinov.while.cond5
kernel_nussinov.then32:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w15, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w1, w15
  add w0, w1, w0
  mov w8, w0
  mov x9, x24
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  lsl w0, w1, #1
  mov w8, w0
  mov w1, w21
  add w0, w1, #1
  mov w1, w0
  mov w0, #5600
  mul w0, w1, w0
  mov w15, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w15
  add w0, w1, w0
  mov w11, w0
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w8
  add w0, w1, w0
  mov w11, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w8, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w8
  add w0, w1, w0
  mov w15, w0
  mov w0, w11
  mov w17, w15
  str w0, [x9, w17, sxtw]
  b kernel_nussinov.endif33
kernel_nussinov.endif33:
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b kernel_nussinov.while.cond29
kernel_nussinov.while.cond34:
  mov w1, w20
  mov w0, w25
  cmp  w1, w0
  b.lt kernel_nussinov.while.body35
  b kernel_nussinov.while.end36
kernel_nussinov.while.body35:
  mov w0, #0
  mov w19, w0
  b kernel_nussinov.while.cond37
kernel_nussinov.while.end36:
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
kernel_nussinov.while.cond37:
  mov w1, w19
  mov w0, w25
  cmp  w1, w0
  b.lt kernel_nussinov.while.body38
  b kernel_nussinov.while.end39
kernel_nussinov.while.body38:
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w15, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w15
  add w0, w1, w0
  mov w8, w0
  mov x9, x24
  mov w17, w8
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  mov w0, #11
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w8, w0
  mov w1, w20
  mov w0, #5600
  mul w0, w1, w0
  mov w15, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w1, w15
  add w0, w1, w0
  mov w11, w0
  mov w0, w8
  mov w17, w11
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b kernel_nussinov.while.cond37
kernel_nussinov.while.end39:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b kernel_nussinov.while.cond34

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #48
main.entry0:
  adrp x0, seq
  add  x0, x0, :lo12:seq
  bl getarray
  stur w0, [x29, #-4]
  adrp x0, table
  add  x0, x0, :lo12:table
  bl getarray
  stur w0, [x29, #-8]
  mov w0, #79
  bl _sysy_starttime
  adrp x10, n
  add  x10, x10, :lo12:n
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-12]
  adrp x1, seq
  add  x1, x1, :lo12:seq
  adrp x2, table
  add  x2, x2, :lo12:table
  bl kernel_nussinov
  mov w0, #81
  bl _sysy_stoptime
  adrp x10, n
  add  x10, x10, :lo12:n
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-16]
  ldr w0, [x9]
  ldur w1, [x29, #-16]
  mul w0, w1, w0
  stur w0, [x29, #-20]
  adrp x1, table
  add  x1, x1, :lo12:table
  bl putarray
  mov w0, #0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
