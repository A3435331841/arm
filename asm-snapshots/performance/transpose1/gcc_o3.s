	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	transpose
	.type	transpose, %function
transpose:
.LFB0:
	.cfi_startproc
	sdiv	w12, w0, w2
	cmp	w12, 0
	ble	.L2
	cmp	w2, 0
	ble	.L2
	mov	x10, x1
	sbfiz	x7, x12, 2, 32
	sub	w11, w2, #1
	mov	w9, 0
	mov	w8, 0
	.p2align 3,,7
.L4:
	cmp	w11, w8
	add	x6, x1, w9, sxtw 2
	csel	w5, w11, w8, le
	mov	x3, x10
	mov	x0, 0
	.p2align 3,,7
.L5:
	ldr	w4, [x6, x0, lsl 2]
	add	x0, x0, 1
	str	w4, [x3]
	add	x3, x3, x7
	cmp	w5, w0
	bge	.L5
	add	w8, w8, 1
	add	x10, x10, 4
	add	w9, w9, w2
	cmp	w12, w8
	bne	.L4
.L2:
	mov	w0, -1
	ret
	.cfi_endproc
.LFE0:
	.size	transpose, .-transpose
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB1:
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
	bl	getint
	adrp	x21, a
	mov	w19, w0
	add	x0, x21, :lo12:a
	bl	getarray
	mov	w20, w0
	mov	w0, 28
	bl	_sysy_starttime
	cmp	w19, 0
	ble	.L16
	adrp	x14, matrix
	mov	w0, 4
	add	x1, x14, :lo12:matrix
	str	w0, [x14, #:lo12:matrix]
	cmp	w19, 1
	beq	.L16
	sub	w0, w19, #2
	sub	w3, w19, #1
	cmp	w0, 2
	bls	.L13
	lsr	w1, w3, 2
	adrp	x0, .LC0
	movi	v3.4s, 0x4
	adrp	x2, matrix+4
	movi	v4.4s, 0x3
	lsl	x1, x1, 4
	add	x2, x2, :lo12:matrix+4
	ldr	q2, [x0, #:lo12:.LC0]
	mov	x0, 0
.L14:
	mov	v1.16b, v2.16b
	add	v2.4s, v2.4s, v3.4s
	and	v0.16b, v1.16b, v4.16b
	cmeq	v0.4s, v0.4s, #0
	bsl	v0.16b, v3.16b, v1.16b
	str	q0, [x2, x0]
	add	x0, x0, 16
	cmp	x0, x1
	bne	.L14
	and	w0, w3, -4
	add	w2, w0, 1
	cmp	w3, w0
	beq	.L16
	add	x3, x14, :lo12:matrix
	tst	x2, 3
	mov	w1, 4
	add	w0, w0, 2
	csel	w4, w2, w1, ne
	str	w4, [x3, w2, sxtw 2]
	cmp	w19, w0
	ble	.L16
	tbnz	x0, 1, .L31
.L20:
	add	x14, x14, :lo12:matrix
	add	w2, w0, 1
	str	w1, [x14, w0, sxtw 2]
	cmp	w19, w2
	ble	.L16
	tst	x2, 3
	mov	w0, 4
	csel	w0, w2, w0, ne
	str	w0, [x14, w2, sxtw 2]
.L16:
	adrp	x14, matrix
	add	x15, x21, :lo12:a
	add	x12, x14, :lo12:matrix
	mov	x13, 0
	cmp	w20, 0
	ble	.L46
	.p2align 3,,7
.L11:
	ldr	w10, [x15, x13, lsl 2]
	sdiv	w11, w19, w10
	cmp	w11, 0
	ble	.L22
	cmp	w10, 0
	ble	.L22
	add	x8, x14, :lo12:matrix
	sbfiz	x5, x11, 2, 32
	sub	w9, w10, #1
	mov	w7, 0
	mov	w6, 0
	.p2align 3,,7
.L24:
	cmp	w9, w6
	add	x4, x12, w7, sxtw 2
	csel	w3, w9, w6, le
	mov	x1, x8
	mov	x0, 0
	.p2align 3,,7
.L25:
	ldr	w2, [x4, x0, lsl 2]
	add	x0, x0, 1
	str	w2, [x1]
	add	x1, x1, x5
	cmp	w3, w0
	bge	.L25
	add	w6, w6, 1
	add	x8, x8, 4
	add	w7, w7, w10
	cmp	w11, w6
	bne	.L24
.L22:
	add	x13, x13, 1
	cmp	w20, w13
	bgt	.L11
	sub	w0, w20, #1
	cmp	w0, 2
	bls	.L36
	adrp	x3, .LC1
	lsr	w1, w20, 2
	movi	v1.4s, 0
	add	x2, x14, :lo12:matrix
	ldr	q2, [x3, #:lo12:.LC1]
	lsl	x1, x1, 4
	movi	v4.4s, 0x4
	mov	x0, 0
.L27:
	mov	v0.16b, v2.16b
	ldr	q3, [x2, x0]
	add	x0, x0, 16
	add	v2.4s, v2.4s, v4.4s
	mul	v0.4s, v0.4s, v0.4s
	mla	v1.4s, v0.4s, v3.4s
	cmp	x0, x1
	bne	.L27
	addv	s1, v1.4s
	and	w0, w20, -4
	fmov	w19, s1
	tst	x20, 3
	beq	.L12
.L26:
	add	x14, x14, :lo12:matrix
	mul	w2, w0, w0
	add	w1, w0, 1
	ldr	w3, [x14, w0, sxtw 2]
	madd	w19, w2, w3, w19
	cmp	w20, w1
	ble	.L12
	mul	w2, w1, w1
	ldr	w1, [x14, w1, sxtw 2]
	add	w0, w0, 2
	madd	w19, w2, w1, w19
	cmp	w20, w0
	ble	.L12
	mul	w1, w0, w0
	ldr	w0, [x14, w0, sxtw 2]
	madd	w19, w1, w0, w19
.L12:
	mov	w0, 49
	bl	_sysy_stoptime
	cmp	w19, 0
	csneg	w0, w19, w19, ge
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldr	x21, [sp, 32]
	ldp	x29, x30, [sp], 48
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L13:
	.cfi_restore_state
	mov	w0, 1
	str	w0, [x1, 4]
	mov	w0, 2
	cmp	w19, w0
	ble	.L16
.L31:
	mov	w1, w0
	b	.L20
.L46:
	mov	w19, 0
	b	.L12
.L36:
	mov	w19, 0
	mov	w0, 0
	b	.L26
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	a
	.global	matrix
	.section	.rodata.cst16,"aM",@progbits,16
	.align	4
.LC0:
	.word	1
	.word	2
	.word	3
	.word	4
	.align	4
.LC1:
	.word	0
	.word	1
	.word	2
	.word	3
	.bss
	.align	4
	.type	a, %object
	.size	a, 400000
a:
	.zero	400000
	.type	matrix, %object
	.size	matrix, 80000000
matrix:
	.zero	80000000
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
