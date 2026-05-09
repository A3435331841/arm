  .arch armv8-a
  .file "program.sy"

  .bss
  .global crc32table
  .align 2
crc32table:
  .zero 1024

  .bss
  .global a
  .align 2
a:
  .zero 400080

  .text

  .global _and
  .type _and, %function
_and:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #48
  stur w0, [x29, #-4]
  stur w1, [x29, #-8]
_and.entry0:
  ldur w1, [x29, #-4]
  ldur w0, [x29, #-8]
  and w0, w1, w0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global _xor
  .type _xor, %function
_xor:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #48
  stur w0, [x29, #-4]
  stur w1, [x29, #-8]
_xor.entry0:
  ldur w1, [x29, #-4]
  ldur w0, [x29, #-8]
  eor w0, w1, w0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global rotr8
  .type rotr8, %function
rotr8:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #32
  stur w0, [x29, #-4]
rotr8.entry0:
  ldur w1, [x29, #-4]
  asr w2, w1, #31
  lsr w2, w2, #24
  add w0, w1, w2
  asr w0, w0, #8
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global crc32
  .type crc32, %function
crc32:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur w0, [x29, #-44]
  stur x1, [x29, #-56]
  stur w2, [x29, #-60]
crc32.entry0:
  mov w20, #0
  ldur w21, [x29, #-44]
  b crc32.while.cond2
crc32.while.cond2:
  mov w1, w20
  ldur w0, [x29, #-60]
  cmp  w1, w0
  b.lt crc32.while.body3
  b crc32.while.end4
crc32.while.body3:
  mov w1, w21
  mov w0, #255
  and w0, w1, w0
  mov w11, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w10, w0
  ldur x9, [x29, #-56]
  mov w17, w10
  ldr w0, [x9, w17, sxtw]
  mov w1, w11
  eor w0, w1, w0
  mov w19, w0
  mov w1, w21
  asr w2, w1, #31
  lsr w2, w2, #24
  add w0, w1, w2
  asr w0, w0, #8
  mov w10, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w11, w0
  adrp x12, crc32table
  add  x12, x12, :lo12:crc32table
  mov x9, x12
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w10
  eor w0, w1, w0
  stur w0, [x29, #-64]
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-68]
  mov w20, w0
  ldur w21, [x29, #-64]
  b crc32.while.cond2
crc32.while.end4:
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
  sub sp, sp, #96
  stur x19, [x29, #-16]
  stur x20, [x29, #-24]
  stur x28, [x29, #-32]
  stur x27, [x29, #-40]
main.entry0:
  adrp x0, a
  add  x0, x0, :lo12:a
  bl getarray
  stur w0, [x29, #-44]
  mov w19, w0
  mov w20, #0
  b main.while.cond2
main.while.cond2:
  mov w1, w20
  cmp  w1, #256
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w1, w20
  movz w1, #58769
  movk w1, #293, lsl #16
  mov w0, w20
  add w0, w1, w0
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w27, w0
  mov w0, w28
  adrp x10, crc32table
  add  x10, x10, :lo12:crc32table
  mov x9, x10
  mov w17, w27
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-48]
  mov w20, w0
  b main.while.cond2
main.while.end4:
  mov w0, #68
  bl _sysy_starttime
  b main.while.cond5
main.while.cond5:
  mov w1, w19
  cmp  w1, #0
  b.ne main.while.body6
  b main.while.end7
main.while.body6:
  mov w27, w19
  mov w0, #0
  adrp x1, a
  add  x1, x1, :lo12:a
  mov w2, w27
  bl crc32
  stur w0, [x29, #-52]
  mov w1, w0
  movz w0, #58769
  movk w0, #293, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  sub x9, x29, #4
  str w0, [x9]
  mov w1, w19
  sub w0, w1, #1
  mov w19, w0
  b main.while.cond5
main.while.end7:
  mov w0, #73
  bl _sysy_stoptime
  sub x9, x29, #4
  ldr w0, [x9]
  stur w0, [x29, #-56]
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
  ldur x27, [x29, #-40]
  ldur x28, [x29, #-32]
  ldur x20, [x29, #-24]
  ldur x19, [x29, #-16]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
