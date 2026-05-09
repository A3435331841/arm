  .arch armv8-a
  .file "program.sy"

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

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #288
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
main.entry0:
  bl getint
  stur w0, [x29, #-84]
  bl getint
  stur w0, [x29, #-88]
  mov w0, #0
  mov w20, w0
  b main.while.cond2
main.while.cond2:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w0, w20
  stur w0, [x29, #-92]
  ldur w1, [x29, #-84]
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  ldur w1, [x29, #-92]
  cmp  w1, w0
  b.lt main.then5
  b main.endif6
main.while.end4:
  mov w0, #0
  mov w20, w0
  b main.while.cond7
main.then5:
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-96]
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x0, x10
  ldur w17, [x29, #-96]
  sxtw x17, w17
  add x0, x0, x17
  bl getarray
  stur w0, [x29, #-100]
  b main.endif6
main.endif6:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond2
main.while.cond7:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body8
  b main.while.end9
main.while.body8:
  mov w0, w20
  stur w0, [x29, #-104]
  ldur w1, [x29, #-84]
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  ldur w1, [x29, #-104]
  cmp  w1, w0
  b.ge main.then10
  b main.endif11
main.while.end9:
  mov w0, #25
  bl _sysy_starttime
  mov w0, #0
  mov w20, w0
  b main.while.cond12
main.then10:
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-108]
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x0, x10
  ldur w17, [x29, #-108]
  sxtw x17, w17
  add x0, x0, x17
  bl getarray
  stur w0, [x29, #-112]
  b main.endif11
main.endif11:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond7
main.while.cond12:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body13
  b main.while.end14
main.while.body13:
  mov w0, w20
  stur w0, [x29, #-116]
  ldur w1, [x29, #-84]
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  ldur w1, [x29, #-116]
  cmp  w1, w0
  b.ge main.then15
  b main.endif16
main.while.end14:
  mov w0, #0
  mov w20, w0
  b main.while.cond20
main.then15:
  mov w0, #0
  mov w26, w0
  b main.while.cond17
main.endif16:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond12
main.while.cond17:
  mov w1, w26
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body18
  b main.while.end19
main.while.body18:
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-120]
  mov w1, w26
  lsl w0, w1, #2
  ldur w1, [x29, #-120]
  add w0, w1, w0
  stur w0, [x29, #-124]
  movz w0, #65535
  movk w0, #65535, lsl #16
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x9, x10
  ldur w17, [x29, #-124]
  str w0, [x9, w17, sxtw]
  mov w1, w26
  add w0, w1, #1
  mov w26, w0
  b main.while.cond17
main.while.end19:
  b main.endif16
main.while.cond20:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body21
  b main.while.end22
main.while.body21:
  mov w0, w20
  stur w0, [x29, #-128]
  ldur w1, [x29, #-84]
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  ldur w1, [x29, #-128]
  cmp  w1, w0
  b.lt main.then23
  b main.endif24
main.while.end22:
  mov w0, #0
  mov w20, w0
  b main.while.cond28
main.then23:
  mov w0, #0
  mov w27, w0
  b main.while.cond25
main.endif24:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond20
main.while.cond25:
  mov w1, w27
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body26
  b main.while.end27
main.while.body26:
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-132]
  mov w1, w27
  lsl w0, w1, #2
  ldur w1, [x29, #-132]
  add w0, w1, w0
  stur w0, [x29, #-136]
  movz w0, #65535
  movk w0, #65535, lsl #16
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x9, x10
  ldur w17, [x29, #-136]
  str w0, [x9, w17, sxtw]
  mov w1, w27
  add w0, w1, #1
  mov w27, w0
  b main.while.cond25
main.while.end27:
  b main.endif24
main.while.cond28:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body29
  b main.while.end30
main.while.body29:
  mov w0, #0
  mov w23, w0
  b main.while.cond31
main.while.end30:
  mov w0, #0
  mov w20, w0
  b main.while.cond34
main.while.cond31:
  mov w1, w23
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body32
  b main.while.end33
main.while.body32:
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-140]
  mov w1, w23
  lsl w0, w1, #2
  ldur w1, [x29, #-140]
  add w0, w1, w0
  stur w0, [x29, #-144]
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  lsl w0, w1, #1
  stur w0, [x29, #-148]
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-152]
  mov w1, w23
  lsl w0, w1, #2
  ldur w1, [x29, #-152]
  add w0, w1, w0
  stur w0, [x29, #-156]
  adrp x10, B
  add  x10, x10, :lo12:B
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  add w0, w1, w1, lsl #1
  ldur w1, [x29, #-148]
  add w0, w1, w0
  stur w0, [x29, #-160]
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-164]
  mov w1, w23
  lsl w0, w1, #2
  ldur w1, [x29, #-164]
  add w0, w1, w0
  stur w0, [x29, #-168]
  ldur w0, [x29, #-160]
  adrp x10, C
  add  x10, x10, :lo12:C
  mov x9, x10
  ldur w17, [x29, #-168]
  str w0, [x9, w17, sxtw]
  mov w1, w23
  add w0, w1, #1
  mov w23, w0
  b main.while.cond31
main.while.end33:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond28
main.while.cond34:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body35
  b main.while.end36
main.while.body35:
  mov w0, #0
  mov w24, w0
  b main.while.cond37
main.while.end36:
  mov w0, #0
  mov w20, w0
  b main.while.cond40
main.while.cond37:
  mov w1, w24
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body38
  b main.while.end39
main.while.body38:
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-172]
  mov w1, w24
  lsl w0, w1, #2
  ldur w1, [x29, #-172]
  add w0, w1, w0
  stur w0, [x29, #-176]
  adrp x10, C
  add  x10, x10, :lo12:C
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  mov w0, w1
  mul w0, w1, w0
  mov w1, w0
  add w0, w1, #7
  mov w1, w0
  mov w0, #3
  sdiv w0, w1, w0
  stur w0, [x29, #-180]
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-184]
  mov w1, w24
  lsl w0, w1, #2
  ldur w1, [x29, #-184]
  add w0, w1, w0
  stur w0, [x29, #-188]
  ldur w0, [x29, #-180]
  ldur w17, [x29, #-188]
  str w0, [x9, w17, sxtw]
  mov w1, w24
  add w0, w1, #1
  mov w24, w0
  b main.while.cond37
main.while.end39:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond34
main.while.cond40:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body41
  b main.while.end42
main.while.body41:
  mov w0, #0
  mov w22, w0
  b main.while.cond43
main.while.end42:
  mov w0, #0
  mov w28, w0
  ldur w1, [x29, #-88]
  cmp  w1, #0
  b.gt main.then49
  b main.endif50
main.while.cond43:
  mov w1, w22
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body44
  b main.while.end45
main.while.body44:
  mov w0, #0
  mov w19, w0
  mov w0, #0
  mov w21, w0
  b main.while.cond46
main.while.end45:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond40
main.while.cond46:
  mov w1, w19
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body47
  b main.while.end48
main.while.body47:
  mov w0, w21
  stur w0, [x29, #-192]
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-196]
  mov w1, w19
  lsl w0, w1, #2
  ldur w1, [x29, #-196]
  add w0, w1, w0
  stur w0, [x29, #-200]
  adrp x10, C
  add  x10, x10, :lo12:C
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-204]
  mov w1, w19
  lsl w0, w1, #12
  stur w0, [x29, #-208]
  mov w1, w22
  lsl w0, w1, #2
  ldur w1, [x29, #-208]
  add w0, w1, w0
  stur w0, [x29, #-212]
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  ldur w1, [x29, #-204]
  mul w0, w1, w0
  ldur w1, [x29, #-192]
  add w0, w1, w0
  mov w21, w0
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond46
main.while.end48:
  mov w0, w21
  stur w0, [x29, #-216]
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-220]
  mov w1, w22
  lsl w0, w1, #2
  ldur w1, [x29, #-220]
  add w0, w1, w0
  stur w0, [x29, #-224]
  ldur w0, [x29, #-216]
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x9, x10
  ldur w17, [x29, #-224]
  str w0, [x9, w17, sxtw]
  mov w1, w22
  add w0, w1, #1
  mov w22, w0
  b main.while.cond43
main.then49:
  mov w0, #0
  mov w20, w0
  b main.while.cond51
main.endif50:
  mov w0, #105
  bl _sysy_stoptime
  mov w0, w28
  stur w0, [x29, #-228]
  bl putint
  mov w0, #10
  bl putch
  mov w0, #0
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
main.while.cond51:
  mov w1, w20
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body52
  b main.while.end53
main.while.body52:
  mov w0, #0
  mov w25, w0
  b main.while.cond54
main.while.end53:
  mov w1, w28
  ldur w0, [x29, #-88]
  mul w0, w1, w0
  mov w28, w0
  b main.endif50
main.while.cond54:
  mov w1, w25
  ldur w0, [x29, #-84]
  cmp  w1, w0
  b.lt main.while.body55
  b main.while.end56
main.while.body55:
  mov w0, w28
  stur w0, [x29, #-236]
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-240]
  mov w1, w25
  lsl w0, w1, #2
  ldur w1, [x29, #-240]
  add w0, w1, w0
  stur w0, [x29, #-244]
  adrp x10, A
  add  x10, x10, :lo12:A
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-248]
  mov w1, w20
  lsl w0, w1, #12
  stur w0, [x29, #-252]
  mov w1, w25
  lsl w0, w1, #2
  ldur w1, [x29, #-252]
  add w0, w1, w0
  stur w0, [x29, #-256]
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  ldur w1, [x29, #-248]
  mul w0, w1, w0
  ldur w1, [x29, #-236]
  add w0, w1, w0
  mov w28, w0
  mov w1, w25
  add w0, w1, #1
  mov w25, w0
  b main.while.cond54
main.while.end56:
  mov w1, w20
  add w0, w1, #1
  mov w20, w0
  b main.while.cond51
