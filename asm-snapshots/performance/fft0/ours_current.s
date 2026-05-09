  .arch armv8-a
  .file "program.sy"

  .data
  .global mod
  .align 2
mod:
  .word 998244353

  .bss
  .global d
  .align 2
d:
  .zero 4

  .data
  .global maxlen
  .align 2
maxlen:
  .word 2097152

  .bss
  .global temp
  .align 2
temp:
  .zero 8388608

  .bss
  .global a
  .align 2
a:
  .zero 8388608

  .bss
  .global b
  .align 2
b:
  .zero 8388608

  .bss
  .global c
  .align 2
c:
  .zero 8388608

  .text

  .global multiply
  .type multiply, %function
multiply:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur w0, [x29, #-36]
  mov w21, w0
  stur w1, [x29, #-40]
  mov w20, w1
multiply.entry0:
  mov w1, w20
  cmp  w1, #0
  b.eq multiply.then2
  b multiply.endif3
multiply.ret1:
  mov w0, w22
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
multiply.then2:
  mov w22, #0
  b multiply.ret1
multiply.endif3:
  mov w1, w20
  cmp  w1, #1
  b.eq multiply.then4
  b multiply.endif5
multiply.then4:
  mov w1, w21
  movz w0, #1
  movk w0, #15232, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  stur w0, [x29, #-48]
  mov w22, w0
  b multiply.ret1
multiply.endif5:
  mov w1, w20
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  stur w0, [x29, #-52]
  mov w0, w21
  ldur w1, [x29, #-52]
  bl multiply
  stur w0, [x29, #-56]
  mov w1, w0
  mov w0, w1
  add w0, w1, w0
  mov w1, w0
  movz w0, #1
  movk w0, #15232, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w19, w0
  mov w1, w20
  and w0, w1, #1
  cmp  w1, #0
  cneg w0, w0, lt
  mov w1, w0
  cmp  w1, #1
  b.eq multiply.then6
  b multiply.else7
multiply.then6:
  mov w1, w19
  mov w0, w21
  add w0, w1, w0
  mov w1, w0
  movz w0, #1
  movk w0, #15232, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  stur w0, [x29, #-60]
  mov w22, w0
  b multiply.ret1
multiply.else7:
  mov w0, w19
  stur w0, [x29, #-64]
  mov w22, w0
  b multiply.ret1

  .global power
  .type power, %function
power:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur w0, [x29, #-36]
  mov w21, w0
  stur w1, [x29, #-40]
  mov w20, w1
power.entry0:
  mov w1, w20
  cmp  w1, #0
  b.eq power.then2
  b power.endif3
power.ret1:
  mov w0, w22
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
power.then2:
  mov w22, #1
  b power.ret1
power.endif3:
  mov w1, w20
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  stur w0, [x29, #-48]
  mov w0, w21
  ldur w1, [x29, #-48]
  bl power
  stur w0, [x29, #-52]
  mov w19, w0
  mov w1, w0
  bl multiply
  stur w0, [x29, #-56]
  mov w19, w0
  mov w1, w20
  and w0, w1, #1
  cmp  w1, #0
  cneg w0, w0, lt
  mov w1, w0
  cmp  w1, #1
  b.eq power.then4
  b power.else5
power.then4:
  mov w0, w19
  stur w0, [x29, #-60]
  mov w1, w21
  bl multiply
  stur w0, [x29, #-64]
  mov w22, w0
  b power.ret1
power.else5:
  mov w0, w19
  stur w0, [x29, #-68]
  mov w22, w0
  b power.ret1

  .global memmove
  .type memmove, %function
memmove:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x0, [x29, #-32]
  stur w1, [x29, #-36]
  stur x2, [x29, #-48]
  stur w3, [x29, #-52]
memmove.entry0:
  mov w19, #0
  b memmove.while.cond2
memmove.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-52]
  cmp  w1, w0
  b.lt memmove.while.body3
  b memmove.while.end4
memmove.while.body3:
  mov w1, w19
  lsl w0, w1, #2
  mov w11, w0
  ldur x9, [x29, #-48]
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  ldur w1, [x29, #-36]
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w10, w0
  mov w0, w11
  ldur x9, [x29, #-32]
  mov w17, w10
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-56]
  mov w19, w0
  b memmove.while.cond2
memmove.while.end4:
  mov w0, w19
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global fft
  .type fft, %function
fft:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #160
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x28, [x29, #-48]
  stur x27, [x29, #-56]
  stur x26, [x29, #-64]
  stur x25, [x29, #-72]
  stur x0, [x29, #-80]
  mov x21, x0
  stur w1, [x29, #-84]
  mov w22, w1
  stur w2, [x29, #-88]
  stur w3, [x29, #-92]
fft.entry0:
  ldur w1, [x29, #-88]
  cmp  w1, #1
  b.eq fft.then2
  b fft.endif3
fft.ret1:
  mov w0, w23
  ldur x25, [x29, #-72]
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
fft.then2:
  mov w23, #1
  b fft.ret1
fft.endif3:
  mov w0, #0
  mov w19, w0
  b fft.while.cond4
fft.while.cond4:
  mov w1, w19
  ldur w0, [x29, #-88]
  cmp  w1, w0
  b.lt fft.while.body5
  b fft.while.end6
fft.while.body5:
  mov w1, w19
  and w0, w1, #1
  cmp  w1, #0
  cneg w0, w0, lt
  mov w1, w0
  cmp  w1, #0
  b.eq fft.then7
  b fft.else8
fft.while.end6:
  mov x0, x21
  mov w1, w22
  adrp x2, temp
  add  x2, x2, :lo12:temp
  ldur w3, [x29, #-88]
  bl memmove
  stur w0, [x29, #-100]
  ldur w1, [x29, #-88]
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  stur w0, [x29, #-104]
  ldur w0, [x29, #-92]
  mov w1, w0
  bl multiply
  stur w0, [x29, #-108]
  mov x0, x21
  mov w1, w22
  ldur w2, [x29, #-104]
  ldur w3, [x29, #-108]
  bl fft
  stur w0, [x29, #-112]
  mov w1, w22
  ldur w0, [x29, #-104]
  add w0, w1, w0
  stur w0, [x29, #-116]
  ldur w0, [x29, #-92]
  mov w1, w0
  bl multiply
  stur w0, [x29, #-120]
  mov x0, x21
  ldur w1, [x29, #-116]
  ldur w2, [x29, #-104]
  ldur w3, [x29, #-120]
  bl fft
  stur w0, [x29, #-124]
  mov w0, #0
  mov w19, w0
  mov w0, #1
  mov w20, w0
  b fft.while.cond10
fft.then7:
  mov w1, w19
  mov w0, w22
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  mov x9, x21
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w1, w19
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  mov w0, w28
  adrp x10, temp
  add  x10, x10, :lo12:temp
  mov x9, x10
  mov w17, w27
  str w0, [x9, w17, sxtw]
  b fft.endif9
fft.else8:
  mov w1, w19
  mov w0, w22
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  mov x9, x21
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  ldur w1, [x29, #-88]
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  mov w28, w0
  mov w1, w19
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  mov w1, w28
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  adrp x10, temp
  add  x10, x10, :lo12:temp
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  b fft.endif9
fft.endif9:
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b fft.while.cond4
fft.while.cond10:
  mov w1, w19
  ldur w0, [x29, #-104]
  cmp  w1, w0
  b.lt fft.while.body11
  b fft.while.end12
fft.while.body11:
  mov w1, w22
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  mov x9, x21
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w1, w22
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  ldur w0, [x29, #-104]
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w26, w20
  mov w0, w26
  mov w1, w27
  bl multiply
  stur w0, [x29, #-128]
  mov w1, w28
  add w0, w1, w0
  mov w1, w0
  movz w0, #1
  movk w0, #15232, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w26, w0
  mov w1, w22
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w25, w0
  mov w0, w26
  mov x9, x21
  mov w17, w25
  str w0, [x9, w17, sxtw]
  mov w25, w20
  mov w0, w25
  mov w1, w27
  bl multiply
  stur w0, [x29, #-132]
  mov w1, w28
  sub w0, w1, w0
  mov w1, w0
  movz w0, #1
  movk w0, #15232, lsl #16
  add w0, w1, w0
  mov w1, w0
  movz w0, #1
  movk w0, #15232, lsl #16
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w25, w0
  mov w1, w22
  mov w0, w19
  add w0, w1, w0
  mov w1, w0
  ldur w0, [x29, #-104]
  add w0, w1, w0
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  mov w0, w25
  mov x9, x21
  mov w17, w27
  str w0, [x9, w17, sxtw]
  mov w27, w20
  mov w0, w27
  ldur w1, [x29, #-92]
  bl multiply
  stur w0, [x29, #-136]
  mov w20, w0
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b fft.while.cond10
fft.while.end12:
  mov w23, #0
  b fft.ret1

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #144
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x28, [x29, #-24]
  stur x27, [x29, #-32]
main.entry0:
  adrp x0, a
  add  x0, x0, :lo12:a
  bl getarray
  stur w0, [x29, #-36]
  adrp x0, b
  add  x0, x0, :lo12:b
  bl getarray
  stur w0, [x29, #-40]
  mov w0, #60
  bl _sysy_starttime
  mov w0, #1
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  str w0, [x9]
  ldur w1, [x29, #-36]
  ldur w0, [x29, #-40]
  add w0, w1, w0
  mov w1, w0
  sub w0, w1, #1
  stur w0, [x29, #-44]
  b main.while.cond2
main.while.cond2:
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  ldur w0, [x29, #-44]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #1
  str w0, [x9]
  b main.while.cond2
main.while.end4:
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-48]
  ldr w0, [x9]
  movz w1, #0
  movk w1, #15232, lsl #16
  sdiv w0, w1, w0
  stur w0, [x29, #-52]
  mov w0, #5
  ldur w1, [x29, #-52]
  bl power
  stur w0, [x29, #-56]
  adrp x0, a
  add  x0, x0, :lo12:a
  mov w1, #0
  ldur w2, [x29, #-48]
  ldur w3, [x29, #-56]
  bl fft
  stur w0, [x29, #-60]
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-64]
  ldr w0, [x9]
  movz w1, #0
  movk w1, #15232, lsl #16
  sdiv w0, w1, w0
  stur w0, [x29, #-68]
  mov w0, #5
  ldur w1, [x29, #-68]
  bl power
  stur w0, [x29, #-72]
  adrp x0, b
  add  x0, x0, :lo12:b
  mov w1, #0
  ldur w2, [x29, #-64]
  ldur w3, [x29, #-72]
  bl fft
  stur w0, [x29, #-76]
  mov w20, #0
  b main.while.cond5
main.while.cond5:
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  mov w1, w20
  cmp  w1, w0
  b.lt main.while.body6
  b main.while.end7
main.while.body6:
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  adrp x10, b
  add  x10, x10, :lo12:b
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w0, w27
  mov w1, w28
  bl multiply
  stur w0, [x29, #-80]
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-84]
  mov w20, w0
  b main.while.cond5
main.while.end7:
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-88]
  ldr w0, [x9]
  movz w1, #0
  movk w1, #15232, lsl #16
  sdiv w0, w1, w0
  movz w1, #0
  movk w1, #15232, lsl #16
  sub w0, w1, w0
  stur w0, [x29, #-92]
  mov w0, #5
  ldur w1, [x29, #-92]
  bl power
  stur w0, [x29, #-96]
  adrp x0, a
  add  x0, x0, :lo12:a
  mov w1, #0
  ldur w2, [x29, #-88]
  ldur w3, [x29, #-96]
  bl fft
  stur w0, [x29, #-100]
  mov w19, #0
  b main.while.cond8
main.while.cond8:
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  mov w1, w19
  cmp  w1, w0
  b.lt main.while.body9
  b main.while.end10
main.while.body9:
  mov w1, w19
  lsl w0, w1, #2
  mov w28, w0
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  adrp x10, d
  add  x10, x10, :lo12:d
  mov x9, x10
  ldr w0, [x9]
  mov w27, w0
  mov w0, w27
  movz w1, #65535
  movk w1, #15231, lsl #16
  bl power
  stur w0, [x29, #-104]
  mov w0, w28
  ldur w1, [x29, #-104]
  bl multiply
  stur w0, [x29, #-108]
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-112]
  mov w19, w0
  b main.while.cond8
main.while.end10:
  mov w0, #79
  bl _sysy_stoptime
  ldur w0, [x29, #-44]
  adrp x1, a
  add  x1, x1, :lo12:a
  bl putarray
  mov w0, #0
  ldur x27, [x29, #-32]
  ldur x28, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
