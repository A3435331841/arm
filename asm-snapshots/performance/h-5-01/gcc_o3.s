	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	kernel_ludcmp
	.type	kernel_ludcmp, %function
kernel_ludcmp:
.LFB0:
	.cfi_startproc
	stp	x29, x30, [sp, -112]!
	.cfi_def_cfa_offset 112
	.cfi_offset 29, -112
	.cfi_offset 30, -104
	mov	w13, w0
	mov	x11, x1
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	mov	x15, x4
	.cfi_offset 19, -96
	.cfi_offset 20, -88
	mov	x19, x3
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -80
	.cfi_offset 22, -72
	sub	w22, w0, #1
	cmp	w0, 0
	ble	.L2
	mov	x30, 5600
	mov	x20, x2
	add	x0, x1, x30
	mov	w14, w30
	uxtw	x21, w22
	mov	x18, x1
	mov	x5, x1
	mov	x6, x0
	mov	w16, -1
	mov	x9, 0
	mov	x12, 16800
	mov	x17, 5604
	stp	x23, x24, [sp, 48]
	.cfi_offset 24, -56
	.cfi_offset 23, -64
	stp	x25, x26, [sp, 64]
	.cfi_offset 26, -40
	.cfi_offset 25, -48
	stp	x27, x28, [sp, 80]
	.cfi_offset 28, -24
	.cfi_offset 27, -32
	str	x0, [sp, 104]
	mov	x0, 22400
	.p2align 3,,7
.L3:
	lsr	w3, w9, 2
	add	x1, x5, 16
	sub	w3, w3, #1
	mov	w28, w9
	mov	w26, w9
	and	w27, w9, -4
	add	x3, x1, w3, uxtw 4
	mov	x7, x18
	mov	x2, x9
	.p2align 3,,7
.L15:
	ldr	w1, [x5, x2, lsl 2]
	mov	w23, w2
	cbz	x9, .L10
	cmp	w16, 2
	bls	.L32
	movi	v1.4s, 0
	add	x10, x7, x12
	mov	x4, x7
	mov	x8, x5
	.p2align 3,,7
.L12:
	ldr	s0, [x4]
	ldr	s4, [x4, 5600]
	ldr	s3, [x4, 11200]
	add	x4, x4, x0
	ldr	q2, [x8], 16
	ins	v0.s[1], v4.s[0]
	ins	v0.s[2], v3.s[0]
	ld1	{v0.s}[3], [x10]
	add	x10, x10, x0
	mls	v1.4s, v0.4s, v2.4s
	cmp	x3, x8
	bne	.L12
	addv	s1, v1.4s
	fmov	w4, s1
	add	w1, w1, w4
	mov	w4, w27
	cmp	w27, w26
	beq	.L10
.L11:
	smaddl	x8, w4, w14, x11
	add	w10, w4, 1
	add	x25, x5, w4, sxtw 2
	add	x24, x8, w23, sxtw 2
	ldr	w8, [x8, w23, sxtw 2]
	ldr	w23, [x5, w4, sxtw 2]
	msub	w1, w8, w23, w1
	cmp	w10, w28
	bge	.L10
	ldr	w10, [x24, 5600]
	add	w4, w4, 2
	ldr	w8, [x25, 4]
	msub	w1, w10, w8, w1
	cmp	w4, w28
	bge	.L10
	ldr	w8, [x24, 11200]
	ldr	w4, [x25, 8]
	msub	w1, w8, w4, w1
.L10:
	str	w1, [x5, x2, lsl 2]
	add	x2, x2, 1
	add	x7, x7, 4
	cmp	w13, w2
	bgt	.L15
	cmp	x21, x9
	beq	.L16
	ldr	w1, [x6]
	ldr	w2, [x11]
	sdiv	w1, w1, w2
	str	w1, [x6]
	cbz	x9, .L8
	add	x10, x11, x17
	mov	x7, x11
	add	x28, x6, 16
	mov	x3, 1
	mov	w2, 0
	.p2align 3,,7
.L7:
	ldr	w1, [x6, x3, lsl 2]
	mov	w25, w3
	cmp	w2, 2
	bls	.L31
	lsr	w24, w3, 2
	add	x23, x7, x12
	sub	w24, w24, #1
	mov	x4, x7
	movi	v1.4s, 0
	mov	x8, x6
	add	x24, x28, w24, uxtw 4
	.p2align 3,,7
.L5:
	ldr	s0, [x4]
	ldr	s4, [x4, 5600]
	ldr	s3, [x4, 11200]
	add	x4, x4, x0
	ldr	q2, [x8], 16
	ins	v0.s[1], v4.s[0]
	ins	v0.s[2], v3.s[0]
	ld1	{v0.s}[3], [x23]
	add	x23, x23, x0
	mls	v1.4s, v0.4s, v2.4s
	cmp	x24, x8
	bne	.L5
	addv	s1, v1.4s
	and	w4, w25, -4
	fmov	w8, s1
	add	w1, w1, w8
	tst	x25, 3
	beq	.L9
.L4:
	smull	x23, w4, w14
	add	x8, x11, w2, uxtw 2
	add	x25, x6, w4, sxtw 2
	add	w27, w4, 1
	add	x24, x8, x23
	ldr	w8, [x8, x23]
	ldr	w23, [x6, w4, sxtw 2]
	msub	w1, w8, w23, w1
	cmp	w2, w4
	ble	.L9
	ldr	w8, [x24, 5600]
	ldr	w4, [x25, 4]
	msub	w1, w8, w4, w1
	cmp	w2, w27
	ble	.L9
	ldr	w8, [x24, 11200]
	ldr	w4, [x25, 8]
	msub	w1, w8, w4, w1
.L9:
	ldr	w4, [x10]
	add	w2, w2, 1
	add	x7, x7, 4
	add	x10, x10, x17
	sdiv	w1, w1, w4
	str	w1, [x6, x3, lsl 2]
	add	x3, x3, 1
	cmp	w26, w2
	bne	.L7
.L8:
	add	x9, x9, 1
	add	x6, x6, x30
	add	x5, x5, x30
	add	x18, x18, 4
	add	w16, w16, 1
	b	.L3
.L31:
	mov	w4, 0
	b	.L4
.L32:
	mov	w4, 0
	b	.L11
.L16:
	ldr	w0, [x20]
	str	w0, [x15]
	cmp	w13, 1
	ble	.L47
	ldr	x2, [sp, 104]
	mov	x3, 1
	mov	w12, w3
	mov	x10, 5600
	.p2align 3,,7
.L22:
	cmp	w3, 0
	ldr	w4, [x20, x3, lsl 2]
	mov	w7, w3
	csel	w5, w3, w12, gt
	cmp	x3, 3
	bls	.L33
	lsr	w1, w5, 2
	mov	x0, 0
	movi	v0.4s, 0
	lsl	x1, x1, 4
	.p2align 3,,7
.L20:
	ldr	q2, [x15, x0]
	ldr	q1, [x2, x0]
	add	x0, x0, 16
	mls	v0.4s, v2.4s, v1.4s
	cmp	x1, x0
	bne	.L20
	addv	s0, v0.4s
	and	w0, w5, -4
	fmov	w1, s0
	add	w4, w4, w1
	tst	x5, 3
	beq	.L21
.L19:
	sxtw	x5, w0
	sbfiz	x1, x0, 2, 32
	add	w6, w0, 1
	add	x8, x2, x1
	ldr	w9, [x15, x5, lsl 2]
	ldr	w5, [x2, x5, lsl 2]
	msub	w4, w9, w5, w4
	cmp	w6, w7
	bge	.L21
	add	x1, x15, x1
	ldr	w5, [x8, 4]
	add	w0, w0, 2
	ldr	w6, [x1, 4]
	msub	w4, w6, w5, w4
	cmp	w0, w7
	bge	.L21
	ldr	w1, [x1, 8]
	ldr	w0, [x8, 8]
	msub	w4, w1, w0, w4
.L21:
	str	w4, [x15, x3, lsl 2]
	add	x3, x3, 1
	add	x2, x2, x10
	cmp	w13, w3
	bgt	.L22
.L47:
	ldp	x23, x24, [sp, 48]
	.cfi_restore 24
	.cfi_restore 23
	ldp	x25, x26, [sp, 64]
	.cfi_restore 26
	.cfi_restore 25
	ldp	x27, x28, [sp, 80]
	.cfi_restore 28
	.cfi_restore 27
.L29:
	mov	w3, 5604
	mov	w8, 5600
	sxtw	x7, w22
	smaddl	x3, w22, w3, x11
	mov	w6, w13
	smaddl	x8, w22, w8, x11
	add	x4, x19, w13, sxtw 2
	add	x3, x3, 4
	mov	w5, 0
	mov	x14, -5600
	mov	x12, -5604
	.p2align 3,,7
.L28:
	ldr	w1, [x15, x7, lsl 2]
	mov	w0, w6
	cmp	w13, w6
	ble	.L23
	sub	w2, w5, #1
	cmp	w2, 2
	bls	.L24
	lsr	w2, w5, 2
	mov	x0, 0
	movi	v0.4s, 0
	lsl	x2, x2, 4
	.p2align 3,,7
.L25:
	ldr	q2, [x4, x0]
	ldr	q1, [x3, x0]
	add	x0, x0, 16
	mls	v0.4s, v2.4s, v1.4s
	cmp	x2, x0
	bne	.L25
	addv	s0, v0.4s
	and	w9, w5, -4
	add	w0, w6, w9
	fmov	w2, s0
	add	w1, w1, w2
	cmp	w9, w5
	beq	.L23
.L24:
	sxtw	x9, w0
	sbfiz	x2, x0, 2, 32
	add	w10, w0, 1
	add	x11, x8, x2
	ldr	w16, [x19, x9, lsl 2]
	ldr	w9, [x8, x9, lsl 2]
	msub	w1, w16, w9, w1
	cmp	w13, w10
	ble	.L23
	add	x2, x19, x2
	ldr	w9, [x11, 4]
	add	w0, w0, 2
	ldr	w10, [x2, 4]
	msub	w1, w10, w9, w1
	cmp	w0, w13
	bge	.L23
	ldr	w2, [x2, 8]
	ldr	w0, [x11, 8]
	msub	w1, w2, w0, w1
.L23:
	ldr	w0, [x3, -4]
	add	w5, w5, 1
	sub	x7, x7, #1
	sub	w6, w6, #1
	add	x8, x8, x14
	add	x3, x3, x12
	sdiv	w1, w1, w0
	str	w1, [x4, -4]!
	tbz	w7, #31, .L28
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 112
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L33:
	.cfi_def_cfa_offset 112
	.cfi_offset 19, -96
	.cfi_offset 20, -88
	.cfi_offset 21, -80
	.cfi_offset 22, -72
	.cfi_offset 23, -64
	.cfi_offset 24, -56
	.cfi_offset 25, -48
	.cfi_offset 26, -40
	.cfi_offset 27, -32
	.cfi_offset 28, -24
	.cfi_offset 29, -112
	.cfi_offset 30, -104
	mov	w0, 0
	b	.L19
.L2:
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 25
	.cfi_restore 26
	.cfi_restore 27
	.cfi_restore 28
	tbz	w22, #31, .L29
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 112
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE0:
	.size	kernel_ludcmp, .-kernel_ludcmp
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB1:
	.cfi_startproc
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	adrp	x20, A
	add	x20, x20, :lo12:A
	mov	x0, x20
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	adrp	x21, b
	add	x21, x21, :lo12:b
	str	x23, [sp, 48]
	.cfi_offset 23, -16
	bl	getarray
	adrp	x19, x
	mov	x0, x21
	add	x19, x19, :lo12:x
	bl	getarray
	adrp	x22, y
	mov	x0, x19
	add	x22, x22, :lo12:y
	bl	getarray
	adrp	x23, .LANCHOR0
	mov	x0, x22
	bl	getarray
	mov	w0, 68
	bl	_sysy_starttime
	ldr	w0, [x23, #:lo12:.LANCHOR0]
	mov	x4, x22
	mov	x2, x21
	mov	x3, x19
	mov	x1, x20
	bl	kernel_ludcmp
	mov	w0, 70
	bl	_sysy_stoptime
	ldr	w0, [x23, #:lo12:.LANCHOR0]
	mov	x1, x19
	bl	putarray
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldr	x23, [sp, 48]
	ldp	x29, x30, [sp], 64
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 23
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	y
	.global	x
	.global	b
	.global	A
	.global	n
	.data
	.align	2
	.set	.LANCHOR0,. + 0
	.type	n, %object
	.size	n, 4
n:
	.word	1400
	.bss
	.align	4
	.type	y, %object
	.size	y, 5600
y:
	.zero	5600
	.type	x, %object
	.size	x, 5600
x:
	.zero	5600
	.type	b, %object
	.size	b, 5600
b:
	.zero	5600
	.type	A, %object
	.size	A, 7840000
A:
	.zero	7840000
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
