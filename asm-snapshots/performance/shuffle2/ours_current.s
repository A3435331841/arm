  .arch armv8-a
  .file "program.sy"

  .bss
  .global hashmod
  .align 2
hashmod:
  .zero 4

  .data
  .global maxn
  .align 2
maxn:
  .word 10000000

  .data
  .global maxm
  .align 2
maxm:
  .word 10000000

  .bss
  .global bucket
  .align 2
bucket:
  .zero 40000000

  .bss
  .global head
  .align 2
head:
  .zero 40000000

  .bss
  .global next
  .align 2
next:
  .zero 40000000

  .bss
  .global nextvalue
  .align 2
nextvalue:
  .zero 40000000

  .bss
  .global key
  .align 2
key:
  .zero 40000000

  .bss
  .global value
  .align 2
value:
  .zero 40000000

  .bss
  .global cnt
  .align 2
cnt:
  .zero 4

  .bss
  .global keys
  .align 2
keys:
  .zero 40000000

  .bss
  .global values
  .align 2
values:
  .zero 40000000

  .bss
  .global requests
  .align 2
requests:
  .zero 40000000

  .bss
  .global ans
  .align 2
ans:
  .zero 40000000

  .text

  .global hash
  .type hash, %function
hash:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #32
  stur w0, [x29, #-4]
hash.entry0:
  adrp x10, hashmod
  add  x10, x10, :lo12:hashmod
  mov x9, x10
  ldr w0, [x9]
  ldur w1, [x29, #-4]
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global insert
  .type insert, %function
insert:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #144
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur w0, [x29, #-44]
  mov w20, w0
  stur w1, [x29, #-48]
  mov w21, w1
insert.entry0:
  adrp x10, hashmod
  add  x10, x10, :lo12:hashmod
  mov x9, x10
  ldr w0, [x9]
  mov w1, w20
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-52]
  adrp x10, head
  add  x10, x10, :lo12:head
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  cmp  w1, #0
  b.eq insert.then2
  b insert.endif3
insert.ret1:
  mov w0, w22
  ldur x22, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
insert.then2:
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  add w0, w1, #1
  str w0, [x9]
  adrp x10, head
  add  x10, x10, :lo12:head
  mov x9, x10
  ldur w17, [x29, #-52]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-60]
  mov w0, w20
  adrp x10, key
  add  x10, x10, :lo12:key
  mov x9, x10
  ldur w17, [x29, #-60]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-64]
  mov w0, w21
  adrp x10, value
  add  x10, x10, :lo12:value
  mov x9, x10
  ldur w17, [x29, #-64]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-68]
  mov w0, #0
  adrp x10, next
  add  x10, x10, :lo12:next
  mov x9, x10
  ldur w17, [x29, #-68]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-72]
  mov w0, #0
  adrp x10, nextvalue
  add  x10, x10, :lo12:nextvalue
  mov x9, x10
  ldur w17, [x29, #-72]
  str w0, [x9, w17, sxtw]
  mov w22, #0
  b insert.ret1
insert.endif3:
  adrp x10, head
  add  x10, x10, :lo12:head
  mov x9, x10
  ldur w17, [x29, #-52]
  ldr w0, [x9, w17, sxtw]
  mov w19, w0
  b insert.while.cond4
insert.while.cond4:
  mov w1, w19
  cmp  w1, #0
  b.ne insert.while.body5
  b insert.while.end6
insert.while.body5:
  mov w1, w19
  lsl w0, w1, #2
  mov w11, w0
  adrp x10, key
  add  x10, x10, :lo12:key
  mov x9, x10
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  mov w0, w20
  cmp  w1, w0
  b.eq insert.then7
  b insert.endif8
insert.while.end6:
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  add w0, w1, #1
  str w0, [x9]
  adrp x10, head
  add  x10, x10, :lo12:head
  mov x9, x10
  ldur w17, [x29, #-52]
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-76]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-80]
  ldur w0, [x29, #-76]
  adrp x10, next
  add  x10, x10, :lo12:next
  mov x9, x10
  ldur w17, [x29, #-80]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  adrp x10, head
  add  x10, x10, :lo12:head
  mov x9, x10
  ldur w17, [x29, #-52]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-84]
  mov w0, w20
  adrp x10, key
  add  x10, x10, :lo12:key
  mov x9, x10
  ldur w17, [x29, #-84]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-88]
  mov w0, w21
  adrp x10, value
  add  x10, x10, :lo12:value
  mov x9, x10
  ldur w17, [x29, #-88]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-92]
  mov w0, #0
  adrp x10, nextvalue
  add  x10, x10, :lo12:nextvalue
  mov x9, x10
  ldur w17, [x29, #-92]
  str w0, [x9, w17, sxtw]
  mov w22, #0
  b insert.ret1
insert.then7:
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  add w0, w1, #1
  str w0, [x9]
  mov w1, w19
  lsl w0, w1, #2
  stur w0, [x29, #-96]
  adrp x10, nextvalue
  add  x10, x10, :lo12:nextvalue
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-100]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-104]
  ldur w0, [x29, #-100]
  adrp x10, nextvalue
  add  x10, x10, :lo12:nextvalue
  mov x9, x10
  ldur w17, [x29, #-104]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-108]
  mov w1, w19
  lsl w0, w1, #2
  stur w0, [x29, #-112]
  ldur w0, [x29, #-108]
  adrp x10, nextvalue
  add  x10, x10, :lo12:nextvalue
  mov x9, x10
  ldur w17, [x29, #-112]
  str w0, [x9, w17, sxtw]
  adrp x10, cnt
  add  x10, x10, :lo12:cnt
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-116]
  mov w0, w21
  adrp x10, value
  add  x10, x10, :lo12:value
  mov x9, x10
  ldur w17, [x29, #-116]
  str w0, [x9, w17, sxtw]
  mov w22, #1
  b insert.ret1
insert.endif8:
  mov w1, w19
  lsl w0, w1, #2
  mov w11, w0
  adrp x10, next
  add  x10, x10, :lo12:next
  mov x9, x10
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w19, w0
  b insert.while.cond4

  .global reduce
  .type reduce, %function
reduce:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #128
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x22, [x29, #-32]
  stur x23, [x29, #-40]
  stur x24, [x29, #-48]
  stur x25, [x29, #-56]
  stur w0, [x29, #-68]
  mov w21, w0
reduce.entry0:
  adrp x10, hashmod
  add  x10, x10, :lo12:hashmod
  mov x9, x10
  ldr w0, [x9]
  mov w1, w21
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  lsl w0, w1, #2
  stur w0, [x29, #-72]
  adrp x10, head
  add  x10, x10, :lo12:head
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-76]
  mov w22, w0
  b reduce.while.cond2
reduce.ret1:
  mov w0, w25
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
reduce.while.cond2:
  mov w1, w22
  cmp  w1, #0
  b.ne reduce.while.body3
  b reduce.while.end4
reduce.while.body3:
  mov w1, w22
  lsl w0, w1, #2
  stur w0, [x29, #-84]
  adrp x10, key
  add  x10, x10, :lo12:key
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  mov w1, w0
  mov w0, w21
  cmp  w1, w0
  b.eq reduce.then5
  b reduce.endif6
reduce.while.end4:
  mov w25, #0
  b reduce.ret1
reduce.then5:
  mov w0, #0
  mov w19, w0
  mov w0, w22
  mov w20, w0
  mov w23, w0
  mov w24, #0
  b reduce.while.cond7
reduce.endif6:
  adrp x10, next
  add  x10, x10, :lo12:next
  mov x9, x10
  ldur w17, [x29, #-84]
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-88]
  mov w22, w0
  b reduce.while.cond2
reduce.while.cond7:
  mov w1, w23
  cmp  w1, #0
  b.ne reduce.while.body8
  b reduce.while.end9
reduce.while.body8:
  mov w1, w23
  lsl w0, w1, #2
  mov w11, w0
  adrp x10, value
  add  x10, x10, :lo12:value
  mov x9, x10
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  mov w1, w24
  add w0, w1, w0
  stur w0, [x29, #-92]
  mov w19, w0
  adrp x10, nextvalue
  add  x10, x10, :lo12:nextvalue
  mov x9, x10
  mov w17, w11
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-96]
  mov w20, w0
  mov w23, w0
  ldur w24, [x29, #-92]
  b reduce.while.cond7
reduce.while.end9:
  mov w1, w21
  cmp  w1, #100
  b.gt reduce.then10
  b reduce.else11
reduce.then10:
  mov w1, w24
  lsl w0, w1, #1
  stur w0, [x29, #-100]
  mov w25, w0
  b reduce.ret1
reduce.else11:
  mov w1, w24
  add w0, w1, w1, lsl #1
  stur w0, [x29, #-104]
  mov w25, w0
  b reduce.ret1

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x28, [x29, #-24]
  stur x27, [x29, #-32]
main.entry0:
  bl getint
  stur w0, [x29, #-36]
  adrp x10, hashmod
  add  x10, x10, :lo12:hashmod
  mov x9, x10
  str w0, [x9]
  adrp x0, keys
  add  x0, x0, :lo12:keys
  bl getarray
  stur w0, [x29, #-40]
  adrp x0, values
  add  x0, x0, :lo12:values
  bl getarray
  stur w0, [x29, #-44]
  adrp x0, requests
  add  x0, x0, :lo12:requests
  bl getarray
  stur w0, [x29, #-48]
  mov w0, #81
  bl _sysy_starttime
  mov w20, #0
  b main.while.cond2
main.while.cond2:
  mov w1, w20
  ldur w0, [x29, #-40]
  cmp  w1, w0
  b.lt main.while.body3
  b main.while.end4
main.while.body3:
  mov w1, w20
  lsl w0, w1, #2
  mov w28, w0
  adrp x10, keys
  add  x10, x10, :lo12:keys
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  adrp x10, values
  add  x10, x10, :lo12:values
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w28, w0
  mov w0, w27
  mov w1, w28
  bl insert
  stur w0, [x29, #-52]
  mov w1, w20
  add w0, w1, #1
  stur w0, [x29, #-56]
  mov w20, w0
  b main.while.cond2
main.while.end4:
  mov w19, #0
  b main.while.cond5
main.while.cond5:
  mov w1, w19
  ldur w0, [x29, #-48]
  cmp  w1, w0
  b.lt main.while.body6
  b main.while.end7
main.while.body6:
  mov w1, w19
  lsl w0, w1, #2
  mov w28, w0
  adrp x10, requests
  add  x10, x10, :lo12:requests
  mov x9, x10
  mov w17, w28
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  mov w0, w27
  bl reduce
  stur w0, [x29, #-60]
  adrp x10, ans
  add  x10, x10, :lo12:ans
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  stur w0, [x29, #-64]
  mov w19, w0
  b main.while.cond5
main.while.end7:
  mov w0, #93
  bl _sysy_stoptime
  ldur w0, [x29, #-48]
  adrp x1, ans
  add  x1, x1, :lo12:ans
  bl putarray
  mov w0, #0
  ldur x27, [x29, #-32]
  ldur x28, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
