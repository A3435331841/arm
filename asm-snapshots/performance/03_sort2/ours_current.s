  .arch armv8-a
  .file "program.sy"

  .data
  .global base
  .align 2
base:
  .word 16

  .bss
  .global a
  .align 2
a:
  .zero 120000040

  .bss
  .global ans
  .align 2
ans:
  .zero 4

  .text

  .global getMaxNum
  .type getMaxNum, %function
getMaxNum:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #80
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur w0, [x29, #-28]
  stur x1, [x29, #-40]
getMaxNum.entry0:
  mov w0, #0
  mov w19, w0
  mov w20, #0
  b getMaxNum.while.cond2
getMaxNum.while.cond2:
  mov w1, w20
  ldur w0, [x29, #-28]
  cmp  w1, w0
  b.lt getMaxNum.while.body3
  b getMaxNum.while.end4
getMaxNum.while.body3:
  mov w1, w20
  lsl w0, w1, #2
  mov w11, w0
  ldur x9, [x29, #-40]
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w11, w0
  mov w1, w11
  mov w0, w19
  cmp  w1, w0
  b.gt getMaxNum.then5
  b getMaxNum.endif6
getMaxNum.while.end4:
  mov w0, w19
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
getMaxNum.then5:
  ldur x9, [x29, #-40]
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w19, w0
  b getMaxNum.endif6
getMaxNum.endif6:
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-48]
  mov w20, w0
  b getMaxNum.while.cond2

  .global getNumPos
  .type getNumPos, %function
getNumPos:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur w0, [x29, #-20]
  stur w1, [x29, #-24]
getNumPos.entry0:
  mov w19, #0
  ldur w20, [x29, #-20]
  b getNumPos.while.cond2
getNumPos.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-24]
  cmp  w1, w0
  b.lt getNumPos.while.body3
  b getNumPos.while.end4
getNumPos.while.body3:
  mov w1, w20
  asr w2, w1, #31
  lsr w2, w2, #28
  add w0, w1, w2
  asr w0, w0, #4
  stur w0, [x29, #-28]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-32]
  mov w19, w0
  ldur w20, [x29, #-28]
  b getNumPos.while.cond2
getNumPos.while.end4:
  mov w1, w20
  asr w2, w1, #31
  lsr w2, w2, #28
  add w2, w1, w2
  asr w2, w2, #4
  lsl w2, w2, #4
  sub w0, w1, w2
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global radixSort
  .type radixSort, %function
radixSort:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #352
  stur x19, [x29, #-200]
  stur x20, [x29, #-208]
  stur x21, [x29, #-216]
  stur x22, [x29, #-224]
  stur x23, [x29, #-232]
  stur x28, [x29, #-240]
  stur x27, [x29, #-248]
  stur w0, [x29, #-252]
  mov w22, w0
  sub x16, x29, #264
  str x1, [x16]
  sub x16, x29, #268
  str w2, [x16]
  sub x16, x29, #272
  str w3, [x16]
radixSort.entry0:
  sub x0, x29, #64
  mov w1, #0
  mov w2, #64
  bl memset
  sub x0, x29, #128
  mov w1, #0
  mov w2, #64
  bl memset
  sub x0, x29, #192
  mov w1, #0
  mov w2, #64
  bl memset
  mov w1, w22
  cmn  w1, #1
  cset w0, eq
  sub x16, x29, #276
  str w0, [x16]
  cmp  w0, #0
  b.ne .Lphi_true0
  b radixSort.sc.rhs3
.Lphi_true0:
  mov w23, w0
  b radixSort.sc.end2
radixSort.ret1:
  ldur x27, [x29, #-248]
  ldur x28, [x29, #-240]
  ldur x23, [x29, #-232]
  ldur x22, [x29, #-224]
  ldur x21, [x29, #-216]
  ldur x20, [x29, #-208]
  ldur x19, [x29, #-200]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
radixSort.sc.end2:
  mov w1, w23
  cmp  w1, #0
  b.ne radixSort.then4
  b radixSort.endif5
radixSort.sc.rhs3:
  sub x16, x29, #268
  ldr w1, [x16]
  add w0, w1, #1
  mov w1, w0
  sub x16, x29, #272
  ldr w0, [x16]
  cmp  w1, w0
  cset w0, ge
  sub x16, x29, #280
  str w0, [x16]
  mov w23, w0
  b radixSort.sc.end2
radixSort.then4:
  b radixSort.ret1
radixSort.endif5:
  sub x16, x29, #268
  ldr w0, [x16]
  mov w20, w0
  b radixSort.while.cond6
radixSort.while.cond6:
  mov w1, w20
  sub x16, x29, #272
  ldr w0, [x16]
  cmp  w1, w0
  b.lt radixSort.while.body7
  b radixSort.while.end8
radixSort.while.body7:
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  sub x16, x29, #264
  ldr x9, [x16]
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w0, w28
  mov w1, w22
  bl getNumPos
  sub x16, x29, #284
  str w0, [x16]
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #192
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  add w0, w1, #1
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w27, w0
  sub x16, x29, #264
  ldr x9, [x16]
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w0, w27
  mov w1, w22
  bl getNumPos
  sub x16, x29, #288
  str w0, [x16]
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  mov w0, w28
  sub x9, x29, #192
  mov w17, w27
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b radixSort.while.cond6
radixSort.while.end8:
  sub x16, x29, #268
  ldr w0, [x16]
  sub x9, x29, #64
  str w0, [x9]
  sub x9, x29, #192
  ldr w0, [x9]
  sub x16, x29, #268
  ldr w1, [x16]
  add w0, w1, w0
  sub x16, x29, #292
  str w0, [x16]
  sub x9, x29, #128
  str w0, [x9]
  mov w0, #1
  mov w20, w0
  b radixSort.while.cond9
radixSort.while.cond9:
  mov w1, w20
  cmp  w1, #16
  b.lt radixSort.while.body10
  b radixSort.while.end11
radixSort.while.body10:
  mov w1, w20
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  sub x9, x29, #128
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  sub x9, x29, #64
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w27, w0
  sub x9, x29, #192
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  sub x9, x29, #128
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b radixSort.while.cond9
radixSort.while.end11:
  mov w0, #0
  mov w20, w0
  b radixSort.while.cond12
radixSort.while.cond12:
  mov w1, w20
  cmp  w1, #16
  b.lt radixSort.while.body13
  b radixSort.while.end14
radixSort.while.body13:
  b radixSort.while.cond15
radixSort.while.end14:
  sub x16, x29, #268
  ldr w0, [x16]
  sub x9, x29, #64
  str w0, [x9]
  sub x9, x29, #192
  ldr w0, [x9]
  sub x16, x29, #268
  ldr w1, [x16]
  add w0, w1, w0
  sub x9, x29, #128
  str w0, [x9]
  mov w0, #0
  mov w21, w0
  mov w1, w22
  sub w0, w1, #1
  sub x16, x29, #296
  str w0, [x16]
  b radixSort.while.cond21
radixSort.while.cond15:
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #64
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w27, w0
  sub x9, x29, #128
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  cmp  w1, w0
  b.lt radixSort.while.body16
  b radixSort.while.end17
radixSort.while.body16:
  mov w1, w20
  lsl w0, w1, #2
  mov w27, w0
  sub x9, x29, #64
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  sub x16, x29, #264
  ldr x9, [x16]
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w19, w0
  b radixSort.while.cond18
radixSort.while.end17:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b radixSort.while.cond12
radixSort.while.cond18:
  mov w27, w19
  mov w0, w27
  mov w1, w22
  bl getNumPos
  sub x16, x29, #300
  str w0, [x16]
  mov w1, w0
  mov w0, w20
  cmp  w1, w0
  b.ne radixSort.while.body19
  b radixSort.while.end20
radixSort.while.body19:
  mov w27, w19
  mov w0, w27
  mov w1, w22
  bl getNumPos
  sub x16, x29, #304
  str w0, [x16]
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #64
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  sub x16, x29, #264
  ldr x9, [x16]
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w19, w0
  mov w0, w27
  mov w1, w22
  bl getNumPos
  sub x16, x29, #308
  str w0, [x16]
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #64
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  sub x16, x29, #264
  ldr x9, [x16]
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w0, w27
  mov w1, w22
  bl getNumPos
  sub x16, x29, #312
  str w0, [x16]
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #64
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  add w0, w1, #1
  mov w28, w0
  mov w0, w27
  mov w1, w22
  bl getNumPos
  sub x16, x29, #316
  str w0, [x16]
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  mov w0, w28
  sub x9, x29, #64
  mov w17, w27
  str w0, [x9, w17, sxtw]
  b radixSort.while.cond18
radixSort.while.end20:
  mov w27, w19
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #64
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  sub x16, x29, #264
  ldr x9, [x16]
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #64
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  add w0, w1, #1
  mov w28, w0
  mov w1, w20
  lsl w0, w1, #2
  mov w27, w0
  mov w0, w28
  mov w17, w27
  str w0, [x9, w17, sxtw]
  b radixSort.while.cond15
radixSort.while.cond21:
  mov w1, w21
  cmp  w1, #16
  b.lt radixSort.while.body22
  b radixSort.while.end23
radixSort.while.body22:
  mov w1, w21
  cmp  w1, #0
  b.gt radixSort.then24
  b radixSort.endif25
radixSort.while.end23:
  b radixSort.ret1
radixSort.then24:
  mov w1, w21
  sub w0, w1, #1
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  sub x9, x29, #128
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  sub x9, x29, #64
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w21
  lsl w0, w1, #2
  mov w28, w0
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w27, w0
  sub x9, x29, #192
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w1, w28
  add w0, w1, w0
  mov w27, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  sub x9, x29, #128
  mov w17, w28
  str w0, [x9, w17, sxtw]
  b radixSort.endif25
radixSort.endif25:
  mov w1, w21
  lsl w0, w1, #2
  mov w28, w0
  sub x9, x29, #64
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w1, w21
  lsl w0, w1, #2
  mov w27, w0
  sub x9, x29, #128
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  sub x16, x29, #296
  ldr w0, [x16]
  sub x16, x29, #264
  ldr x1, [x16]
  mov w2, w28
  mov w3, w27
  bl radixSort
  mov w1, w21
  add w0, w1, #1
  mov w21, w0
  b radixSort.while.cond21

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #64
  stur x19, [x29, #-8]
  stur x28, [x29, #-16]
  stur x27, [x29, #-24]
main.entry0:
  adrp x0, a
  add  x0, x0, :lo12:a
  bl getarray
  stur w0, [x29, #-28]
  mov w0, #90
  bl _sysy_starttime
  mov w0, #9
  adrp x1, a
  add  x1, x1, :lo12:a
  mov w2, #0
  ldur w3, [x29, #-28]
  bl radixSort
  mov w19, #0
  b main.while.cond2
main.while.cond2:
  mov w1, w19
  ldur w0, [x29, #-28]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  adrp x10, ans
  add  x10, x10, :lo12:ans
  mov x9, x10
  ldr w0, [x9]
  mov w28, w0
  mov w1, w19
  lsl w0, w1, #2
  mov w27, w0
  adrp x10, a
  add  x10, x10, :lo12:a
  mov x9, x10
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w1, w19
  add w0, w1, #2
  mov w1, w27
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w19
  mul w0, w1, w0
  mov w1, w28
  add w0, w1, w0
  mov w1, w0
  add w0, w1, #3
  adrp x10, ans
  add  x10, x10, :lo12:ans
  mov x9, x10
  str w0, [x9]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-32]
  mov w19, w0
  b main.while.cond2
main.while.end4:
  adrp x10, ans
  add  x10, x10, :lo12:ans
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  cmp  w1, #0
  b.lt main.then5
  b main.endif6
main.then5:
  adrp x10, ans
  add  x10, x10, :lo12:ans
  mov x9, x10
  ldr w0, [x9]
  neg w0, w0
  str w0, [x9]
  b main.endif6
main.endif6:
  mov w0, #102
  bl _sysy_stoptime
  adrp x10, ans
  add  x10, x10, :lo12:ans
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-36]
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
  ldur x27, [x29, #-24]
  ldur x28, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
