	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	_and
	.type	_and, %function
_and:
.LFB0:
	.cfi_startproc
	mov	w2, w0
	mov	w6, 32
	mov	w5, 1
	mov	w0, 0
	.p2align 3,,7
.L3:
	cmp	w2, 0
	and	w3, w2, 1
	csneg	w4, w3, w3, ge
	cmp	w1, 0
	and	w3, w1, 1
	add	w2, w2, w2, lsr 31
	csneg	w3, w3, w3, ge
	add	w1, w1, w1, lsr 31
	cmp	w4, 1
	add	w4, w0, w5
	ccmp	w3, 1, 0, eq
	asr	w2, w2, 1
	csel	w0, w4, w0, eq
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L3
	ret
	.cfi_endproc
.LFE0:
	.size	_and, .-_and
	.align	2
	.p2align 4,,11
	.global	_xor
	.type	_xor, %function
_xor:
.LFB1:
	.cfi_startproc
	mov	w2, w0
	mov	w6, 32
	mov	w5, 1
	mov	w0, 0
	.p2align 3,,7
.L10:
	cmp	w2, 0
	and	w3, w2, 1
	csneg	w3, w3, w3, ge
	and	w4, w1, 1
	cmp	w1, 0
	add	w2, w2, w2, lsr 31
	csneg	w4, w4, w4, ge
	add	w1, w1, w1, lsr 31
	cmp	w4, w3
	add	w3, w0, w5
	csel	w0, w3, w0, ne
	asr	w2, w2, 1
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L10
	ret
	.cfi_endproc
.LFE1:
	.size	_xor, .-_xor
	.align	2
	.p2align 4,,11
	.global	rotr8
	.type	rotr8, %function
rotr8:
.LFB2:
	.cfi_startproc
	cmp	w0, 0
	add	w1, w0, 255
	csel	w0, w1, w0, lt
	asr	w0, w0, 8
	ret
	.cfi_endproc
.LFE2:
	.size	rotr8, .-rotr8
	.align	2
	.p2align 4,,11
	.global	crc32
	.type	crc32, %function
crc32:
.LFB3:
	.cfi_startproc
	mov	w7, w2
	mov	x9, x1
	cmp	w2, 0
	ble	.L14
	adrp	x8, .LANCHOR0
	add	x8, x8, :lo12:.LANCHOR0
	mov	x6, 0
	.p2align 3,,7
.L21:
	mov	w2, w0
	mov	w11, 32
	mov	w10, 1
	mov	w3, 0
	mov	w1, 255
	.p2align 3,,7
.L16:
	cmp	w2, 0
	and	w4, w2, 1
	csneg	w5, w4, w4, ge
	cmp	w1, 0
	and	w4, w1, 1
	add	w2, w2, w2, lsr 31
	csneg	w4, w4, w4, ge
	add	w1, w1, w1, lsr 31
	cmp	w5, 1
	add	w5, w3, w10
	ccmp	w4, 1, 0, eq
	asr	w2, w2, 1
	csel	w3, w5, w3, eq
	asr	w1, w1, 1
	lsl	w10, w10, 1
	subs	w11, w11, #1
	bne	.L16
	ldr	w1, [x9, x6, lsl 2]
	mov	w10, 32
	mov	w5, 1
	mov	w4, 0
	.p2align 3,,7
.L18:
	cmp	w1, 0
	and	w2, w1, 1
	and	w12, w3, 1
	csneg	w2, w2, w2, ge
	add	w1, w1, w1, lsr 31
	add	w11, w4, w5
	cmp	w12, w2
	asr	w3, w3, 1
	csel	w4, w11, w4, ne
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w10, w10, #1
	bne	.L18
	cmp	w0, 0
	add	w1, w0, 255
	csel	w1, w1, w0, lt
	ldr	w2, [x8, w4, sxtw 2]
	mov	w10, 32
	mov	w5, 1
	asr	w1, w1, 8
	mov	w0, 0
	.p2align 3,,7
.L20:
	cmp	w1, 0
	and	w3, w1, 1
	csneg	w3, w3, w3, ge
	and	w4, w2, 1
	cmp	w2, 0
	add	w1, w1, w1, lsr 31
	csneg	w4, w4, w4, ge
	add	w2, w2, w2, lsr 31
	cmp	w4, w3
	add	w3, w0, w5
	csel	w0, w3, w0, ne
	asr	w1, w1, 1
	asr	w2, w2, 1
	lsl	w5, w5, 1
	subs	w10, w10, #1
	bne	.L20
	add	x6, x6, 1
	cmp	w7, w6
	bgt	.L21
.L14:
	ret
	.cfi_endproc
.LFE3:
	.size	crc32, .-crc32
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB4:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	str	x21, [sp, 32]
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	.cfi_offset 21, -16
	adrp	x21, a
	add	x0, x21, :lo12:a
	bl	getarray
	mov	w20, w0
	adrp	x0, .LC1
	adrp	x2, .LC0
	adrp	x1, .LANCHOR0
	movi	v3.4s, 0x4
	add	x1, x1, :lo12:.LANCHOR0
	ldr	q2, [x0, #:lo12:.LC1]
	ldr	q1, [x2, #:lo12:.LC0]
	add	x2, x1, 1024
	.p2align 3,,7
.L29:
	mov	v0.16b, v1.16b
	add	v1.4s, v1.4s, v3.4s
	add	v0.4s, v0.4s, v2.4s
	str	q0, [x1], 16
	cmp	x2, x1
	bne	.L29
	mov	w0, 68
	bl	_sysy_starttime
	cbz	w20, .L30
	add	x1, x21, :lo12:a
	mov	w2, 1
	mov	w0, 0
	bl	crc32
	mov	w1, 23095
	mov	w2, 58769
	movk	w1, 0x37bf, lsl 16
	movk	w2, 0x125, lsl 16
	smull	x19, w0, w1
	asr	x19, x19, 54
	sub	w19, w19, w0, asr 31
	msub	w19, w19, w2, w0
.L30:
	mov	w0, 73
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldr	x21, [sp, 32]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE4:
	.size	main, .-main
	.global	a
	.global	crc32table
	.section	.rodata.cst16,"aM",@progbits,16
	.align	4
.LC0:
	.word	0
	.word	1
	.word	2
	.word	3
	.align	4
.LC1:
	.word	19260817
	.word	19260817
	.word	19260817
	.word	19260817
	.bss
	.align	4
	.set	.LANCHOR0,. + 0
	.type	crc32table, %object
	.size	crc32table, 1024
crc32table:
	.zero	1024
	.type	a, %object
	.size	a, 400080
a:
	.zero	400080
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
