  .arch armv8-a
  .file "program.sy"

  .bss
  .global data
  .align 2
data:
  .zero 400000

  .bss
  .global size
  .align 2
size:
  .zero 4

  .bss
  .global out
  .align 2
out:
  .zero 400000

  .data
  .global out_num
  .align 2
out_num:
  .word 0

  .bss
  .global pos
  .align 2
pos:
  .zero 4

  .bss
  .global buf
  .align 2
buf:
  .zero 4

  .bss
  .global bits
  .align 2
bits:
  .zero 4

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

  .global _or
  .type _or, %function
_or:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #48
  stur w0, [x29, #-4]
  stur w1, [x29, #-8]
_or.entry0:
  ldur w1, [x29, #-4]
  ldur w0, [x29, #-8]
  orr w0, w1, w0
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global rotrN
  .type rotrN, %function
rotrN:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur w0, [x29, #-28]
  mov w19, w0
  stur w1, [x29, #-32]
  mov w20, w1
rotrN.entry0:
  mov w1, w20
  cmp  w1, #1
  b.eq rotrN.then2
  b rotrN.endif3
rotrN.ret1:
  mov w0, w21
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
rotrN.then2:
  mov w1, w19
  add w0, w1, w1, lsr #31
  asr w0, w0, #1
  stur w0, [x29, #-40]
  mov w21, w0
  b rotrN.ret1
rotrN.endif3:
  mov w1, w20
  cmp  w1, #2
  b.eq rotrN.then4
  b rotrN.endif5
rotrN.then4:
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #30
  add w0, w1, w2
  asr w0, w0, #2
  stur w0, [x29, #-44]
  mov w21, w0
  b rotrN.ret1
rotrN.endif5:
  mov w1, w20
  cmp  w1, #3
  b.eq rotrN.then6
  b rotrN.endif7
rotrN.then6:
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #29
  add w0, w1, w2
  asr w0, w0, #3
  stur w0, [x29, #-48]
  mov w21, w0
  b rotrN.ret1
rotrN.endif7:
  mov w1, w20
  cmp  w1, #4
  b.eq rotrN.then8
  b rotrN.endif9
rotrN.then8:
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #28
  add w0, w1, w2
  asr w0, w0, #4
  stur w0, [x29, #-52]
  mov w21, w0
  b rotrN.ret1
rotrN.endif9:
  mov w1, w20
  cmp  w1, #5
  b.eq rotrN.then10
  b rotrN.endif11
rotrN.then10:
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #27
  add w0, w1, w2
  asr w0, w0, #5
  stur w0, [x29, #-56]
  mov w21, w0
  b rotrN.ret1
rotrN.endif11:
  mov w1, w20
  cmp  w1, #6
  b.eq rotrN.then12
  b rotrN.endif13
rotrN.then12:
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #26
  add w0, w1, w2
  asr w0, w0, #6
  stur w0, [x29, #-60]
  mov w21, w0
  b rotrN.ret1
rotrN.endif13:
  mov w1, w20
  cmp  w1, #7
  b.eq rotrN.then14
  b rotrN.endif15
rotrN.then14:
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #25
  add w0, w1, w2
  asr w0, w0, #7
  stur w0, [x29, #-64]
  mov w21, w0
  b rotrN.ret1
rotrN.endif15:
  mov w1, w20
  cmp  w1, #8
  b.eq rotrN.then16
  b rotrN.endif17
rotrN.then16:
  mov w1, w19
  asr w2, w1, #31
  lsr w2, w2, #24
  add w0, w1, w2
  asr w0, w0, #8
  stur w0, [x29, #-68]
  mov w21, w0
  b rotrN.ret1
rotrN.endif17:
  mov w21, w19
  b rotrN.ret1

  .global rotlN
  .type rotlN, %function
rotlN:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur w0, [x29, #-28]
  mov w19, w0
  stur w1, [x29, #-32]
  mov w20, w1
rotlN.entry0:
  mov w1, w20
  cmp  w1, #1
  b.eq rotlN.then2
  b rotlN.endif3
rotlN.ret1:
  mov w0, w21
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
rotlN.then2:
  mov w1, w19
  lsl w0, w1, #1
  stur w0, [x29, #-40]
  mov w21, w0
  b rotlN.ret1
rotlN.endif3:
  mov w1, w20
  cmp  w1, #2
  b.eq rotlN.then4
  b rotlN.endif5
rotlN.then4:
  mov w1, w19
  lsl w0, w1, #2
  stur w0, [x29, #-44]
  mov w21, w0
  b rotlN.ret1
rotlN.endif5:
  mov w1, w20
  cmp  w1, #3
  b.eq rotlN.then6
  b rotlN.endif7
rotlN.then6:
  mov w1, w19
  lsl w0, w1, #3
  stur w0, [x29, #-48]
  mov w21, w0
  b rotlN.ret1
rotlN.endif7:
  mov w1, w20
  cmp  w1, #4
  b.eq rotlN.then8
  b rotlN.endif9
rotlN.then8:
  mov w1, w19
  lsl w0, w1, #4
  stur w0, [x29, #-52]
  mov w21, w0
  b rotlN.ret1
rotlN.endif9:
  mov w1, w20
  cmp  w1, #5
  b.eq rotlN.then10
  b rotlN.endif11
rotlN.then10:
  mov w1, w19
  lsl w0, w1, #5
  stur w0, [x29, #-56]
  mov w21, w0
  b rotlN.ret1
rotlN.endif11:
  mov w1, w20
  cmp  w1, #6
  b.eq rotlN.then12
  b rotlN.endif13
rotlN.then12:
  mov w1, w19
  lsl w0, w1, #6
  stur w0, [x29, #-60]
  mov w21, w0
  b rotlN.ret1
rotlN.endif13:
  mov w1, w20
  cmp  w1, #7
  b.eq rotlN.then14
  b rotlN.endif15
rotlN.then14:
  mov w1, w19
  lsl w0, w1, #7
  stur w0, [x29, #-64]
  mov w21, w0
  b rotlN.ret1
rotlN.endif15:
  mov w1, w20
  cmp  w1, #8
  b.eq rotlN.then16
  b rotlN.endif17
rotlN.then16:
  mov w1, w19
  lsl w0, w1, #8
  stur w0, [x29, #-68]
  mov w21, w0
  b rotlN.ret1
rotlN.endif17:
  mov w21, w19
  b rotlN.ret1

  .global read_bits
  .type read_bits, %function
read_bits:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x28, [x29, #-24]
  stur x27, [x29, #-32]
  stur x26, [x29, #-40]
  stur w0, [x29, #-44]
  mov w20, w0
read_bits.entry0:
  b read_bits.while.cond2
read_bits.while.cond2:
  adrp x10, bits
  add  x10, x10, :lo12:bits
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  mov w0, w20
  cmp  w1, w0
  cset w0, lt
  mov w28, w0
  mov w0, w28
  mov w19, w0
  mov w0, w28
  cmp  w0, #0
  b.ne read_bits.sc.rhs6
  b read_bits.sc.end5
read_bits.while.body3:
  adrp x10, buf
  add  x10, x10, :lo12:buf
  mov x9, x10
  ldr w0, [x9]
  mov w28, w0
  adrp x10, pos
  add  x10, x10, :lo12:pos
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  lsl w0, w1, #2
  mov w27, w0
  adrp x10, data
  add  x10, x10, :lo12:data
  mov x9, x10
  mov w17, w27
  ldr w0, [x9, w17, sxtw]
  mov w27, w0
  adrp x10, bits
  add  x10, x10, :lo12:bits
  mov x9, x10
  ldr w0, [x9]
  mov w26, w0
  mov w0, w27
  mov w1, w26
  bl rotlN
  stur w0, [x29, #-48]
  mov w1, w28
  orr w0, w1, w0
  adrp x10, buf
  add  x10, x10, :lo12:buf
  mov x9, x10
  str w0, [x9]
  adrp x10, bits
  add  x10, x10, :lo12:bits
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  add w0, w1, #8
  str w0, [x9]
  adrp x10, pos
  add  x10, x10, :lo12:pos
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  add w0, w1, #1
  str w0, [x9]
  b read_bits.while.cond2
read_bits.while.end4:
  adrp x10, buf
  add  x10, x10, :lo12:buf
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-52]
  mov w0, #1
  mov w1, w20
  bl rotlN
  stur w0, [x29, #-56]
  mov w1, w0
  sub w0, w1, #1
  ldur w1, [x29, #-52]
  and w0, w1, w0
  stur w0, [x29, #-60]
  adrp x10, buf
  add  x10, x10, :lo12:buf
  mov x9, x10
  ldr w0, [x9]
  stur w0, [x29, #-64]
  mov w1, w20
  bl rotrN
  stur w0, [x29, #-68]
  adrp x10, buf
  add  x10, x10, :lo12:buf
  mov x9, x10
  str w0, [x9]
  adrp x10, bits
  add  x10, x10, :lo12:bits
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  mov w0, w20
  sub w0, w1, w0
  str w0, [x9]
  ldur w0, [x29, #-60]
  ldur x26, [x29, #-40]
  ldur x27, [x29, #-32]
  ldur x28, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
read_bits.sc.end5:
  mov w1, w19
  cmp  w1, #0
  b.ne read_bits.while.body3
  b read_bits.while.end4
read_bits.sc.rhs6:
  adrp x10, pos
  add  x10, x10, :lo12:pos
  mov x9, x10
  ldr w0, [x9]
  mov w26, w0
  adrp x10, size
  add  x10, x10, :lo12:size
  mov x9, x10
  ldr w0, [x9]
  mov w1, w26
  cmp  w1, w0
  cset w0, lt
  mov w19, w0
  b read_bits.sc.end5

  .global decode_fixed_huffman
  .type decode_fixed_huffman, %function
decode_fixed_huffman:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #80
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x28, [x29, #-32]
  stur x27, [x29, #-40]
decode_fixed_huffman.entry0:
  mov w0, #0
  mov w19, w0
  b decode_fixed_huffman.while.cond2
decode_fixed_huffman.while.cond2:
  adrp x10, bits
  add  x10, x10, :lo12:bits
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  cmp  w1, #0
  b.gt decode_fixed_huffman.while.body3
  b decode_fixed_huffman.while.end4
decode_fixed_huffman.while.body3:
  mov w0, #1
  bl read_bits
  stur w0, [x29, #-44]
  b decode_fixed_huffman.while.cond2
decode_fixed_huffman.while.end4:
  b decode_fixed_huffman.while.cond5
decode_fixed_huffman.while.cond5:
  mov w0, #5
  bl read_bits
  stur w0, [x29, #-48]
  mov w1, w0
  add w0, w1, #64
  mov w28, w0
  mov w0, w28
  mov w20, w0
  mov w1, w28
  cmp  w1, #64
  cset w0, gt
  mov w27, w0
  mov w0, w27
  mov w21, w0
  mov w0, w27
  cmp  w0, #0
  b.ne decode_fixed_huffman.sc.rhs9
  b decode_fixed_huffman.sc.end8
decode_fixed_huffman.sc.end8:
  mov w1, w21
  cmp  w1, #0
  b.ne decode_fixed_huffman.then10
  b decode_fixed_huffman.else11
decode_fixed_huffman.sc.rhs9:
  mov w1, w20
  cmp  w1, #144
  cset w0, le
  mov w21, w0
  b decode_fixed_huffman.sc.end8
decode_fixed_huffman.then10:
  mov w27, w20
  mov w1, w19
  lsl w0, w1, #2
  mov w28, w0
  mov w0, w27
  adrp x10, out
  add  x10, x10, :lo12:out
  mov x9, x10
  mov w17, w28
  str w0, [x9, w17, sxtw]
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b decode_fixed_huffman.while.cond5
decode_fixed_huffman.else11:
  adrp x10, pos
  add  x10, x10, :lo12:pos
  mov x9, x10
  ldr w0, [x9]
  mov w28, w0
  adrp x10, size
  add  x10, x10, :lo12:size
  mov x9, x10
  ldr w0, [x9]
  mov w1, w28
  cmp  w1, w0
  b.lt decode_fixed_huffman.then13
  b decode_fixed_huffman.else14
decode_fixed_huffman.then13:
  b decode_fixed_huffman.while.cond5
decode_fixed_huffman.else14:
  mov w0, w19
  adrp x10, out_num
  add  x10, x10, :lo12:out_num
  mov x9, x10
  str w0, [x9]
  ldur x27, [x29, #-40]
  ldur x28, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret

  .global output_data
  .type output_data, %function
output_data:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-8]
  stur x20, [x29, #-16]
  stur x21, [x29, #-24]
  stur x28, [x29, #-32]
  stur w0, [x29, #-36]
  mov w21, w0
output_data.entry0:
  adrp x10, out_num
  add  x10, x10, :lo12:out_num
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  cmp  w1, #1000
  b.le output_data.then2
  b output_data.else3
output_data.ret1:
  ldur x28, [x29, #-32]
  ldur x21, [x29, #-24]
  ldur x20, [x29, #-16]
  ldur x19, [x29, #-8]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
output_data.then2:
  mov w1, w21
  lsl w0, w1, #2
  stur w0, [x29, #-40]
  adrp x10, out
  add  x10, x10, :lo12:out
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-44]
  bl putch
  b output_data.endif4
output_data.else3:
  adrp x10, out_num
  add  x10, x10, :lo12:out_num
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  cmp  w1, #1000
  cset w0, gt
  mov w28, w0
  mov w0, w28
  mov w19, w0
  mov w0, w28
  cmp  w0, #0
  b.ne output_data.sc.rhs6
  b output_data.sc.end5
output_data.endif4:
  b output_data.ret1
output_data.sc.end5:
  mov w1, w19
  cmp  w1, #0
  b.ne output_data.then7
  b output_data.else8
output_data.sc.rhs6:
  adrp x10, out_num
  add  x10, x10, :lo12:out_num
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  mov w0, #10000
  cmp  w1, w0
  cset w0, le
  mov w19, w0
  b output_data.sc.end5
output_data.then7:
  mov w1, w21
  mov w0, #5
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  cmp  w1, #0
  b.eq output_data.then10
  b output_data.endif11
output_data.else8:
  adrp x10, out_num
  add  x10, x10, :lo12:out_num
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  mov w0, #10000
  cmp  w1, w0
  cset w0, gt
  mov w28, w0
  mov w0, w28
  mov w20, w0
  mov w0, w28
  cmp  w0, #0
  b.ne output_data.sc.rhs13
  b output_data.sc.end12
output_data.endif9:
  b output_data.endif4
output_data.then10:
  mov w1, w21
  lsl w0, w1, #2
  stur w0, [x29, #-48]
  adrp x10, out
  add  x10, x10, :lo12:out
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-52]
  bl putch
  b output_data.endif11
output_data.endif11:
  b output_data.endif9
output_data.sc.end12:
  mov w1, w20
  cmp  w1, #0
  b.ne output_data.then14
  b output_data.else15
output_data.sc.rhs13:
  adrp x10, out_num
  add  x10, x10, :lo12:out_num
  mov x9, x10
  ldr w0, [x9]
  mov w1, w0
  movz w0, #34464
  movk w0, #1, lsl #16
  cmp  w1, w0
  cset w0, le
  mov w20, w0
  b output_data.sc.end12
output_data.then14:
  mov w1, w21
  mov w0, #50
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  cmp  w1, #0
  b.eq output_data.then17
  b output_data.endif18
output_data.else15:
  mov w1, w21
  mov w0, #100
  sdiv w2, w1, w0
  msub w0, w2, w0, w1
  mov w1, w0
  cmp  w1, #0
  b.eq output_data.then19
  b output_data.else20
output_data.endif16:
  b output_data.endif9
output_data.then17:
  mov w1, w21
  lsl w0, w1, #2
  stur w0, [x29, #-56]
  adrp x10, out
  add  x10, x10, :lo12:out
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-60]
  bl putch
  b output_data.endif18
output_data.endif18:
  b output_data.endif16
output_data.then19:
  mov w1, w21
  lsl w0, w1, #2
  stur w0, [x29, #-64]
  adrp x10, out
  add  x10, x10, :lo12:out
  mov x9, x10
  mov w17, w0
  ldr w0, [x9, w17, sxtw]
  stur w0, [x29, #-68]
  bl putch
  b output_data.endif16
output_data.else20:
  b output_data.ret1

  .global main
  .type main, %function
main:
  stp x29, x30, [sp, #-16]!
  mov x29, sp
  sub sp, sp, #96
  stur x19, [x29, #-16]
  stur x20, [x29, #-24]
  stur x28, [x29, #-32]
main.entry0:
  mov w0, #0
  mov w19, w0
  adrp x0, data
  add  x0, x0, :lo12:data
  bl getarray
  stur w0, [x29, #-36]
  adrp x10, size
  add  x10, x10, :lo12:size
  mov x9, x10
  str w0, [x9]
  mov w0, #153
  bl _sysy_starttime
  mov w20, #2000
  b main.while.cond2
main.while.cond2:
  mov w1, w20
  cmp  w1, #0
  b.gt main.while.body3
  b main.while.end4
main.while.body3:
  mov w0, #0
  adrp x10, pos
  add  x10, x10, :lo12:pos
  mov x9, x10
  str w0, [x9]
  mov w0, #0
  adrp x10, bits
  add  x10, x10, :lo12:bits
  mov x9, x10
  str w0, [x9]
  mov w0, #1
  bl read_bits
  stur w0, [x29, #-40]
  sub x9, x29, #4
  str w0, [x9]
  mov w0, #2
  bl read_bits
  stur w0, [x29, #-44]
  sub x9, x29, #8
  str w0, [x9]
  bl decode_fixed_huffman
  mov w1, w20
  sub w0, w1, #1
  stur w0, [x29, #-48]
  mov w20, w0
  b main.while.cond2
main.while.end4:
  mov w0, #162
  bl _sysy_stoptime
  sub x9, x29, #4
  ldr w0, [x9]
  stur w0, [x29, #-52]
  bl putint
  mov w0, #32
  bl putch
  sub x9, x29, #8
  ldr w0, [x9]
  stur w0, [x29, #-56]
  bl putint
  mov w0, #10
  bl putch
  b main.while.cond5
main.while.cond5:
  mov w28, w19
  adrp x10, out_num
  add  x10, x10, :lo12:out_num
  mov x9, x10
  ldr w0, [x9]
  mov w1, w28
  cmp  w1, w0
  b.lt main.then8
  b main.else9
main.then8:
  mov w28, w19
  mov w0, w28
  bl output_data
  mov w1, w19
  add w0, w1, #1
  mov w19, w0
  b main.while.cond5
main.else9:
  mov w0, #10
  bl putch
  mov w0, #0
  ldur x28, [x29, #-32]
  ldur x20, [x29, #-24]
  ldur x19, [x29, #-16]
  mov sp, x29
  ldp x29, x30, [sp], #16
  ret
