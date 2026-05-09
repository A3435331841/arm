	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	get_random
	.type	get_random, %function
get_random:
.LFB0:
	.cfi_startproc
	adrp	x6, .LANCHOR0
	mov	w5, 32769
	mov	w2, 0
	movk	w5, 0x8000, lsl 16
	ldr	w0, [x6, #:lo12:.LANCHOR0]
	negs	w4, w0
	and	w1, w0, 2047
	and	w4, w4, 2047
	csneg	w4, w1, w4, mi
	cmp	w4, 0
	ble	.L8
	.p2align 3,,7
.L2:
	add	w1, w0, 128
	add	w2, w2, 1
	smull	x0, w1, w5
	lsr	x0, x0, 32
	add	w0, w1, w0
	asr	w0, w0, 15
	sub	w0, w0, w1, asr 31
	lsl	w3, w0, 16
	sub	w0, w3, w0
	sub	w0, w1, w0
	cmp	w4, w2
	bne	.L2
	str	w0, [x6, #:lo12:.LANCHOR0]
	ret
	.p2align 2,,3
.L8:
	smull	x1, w0, w5
	lsr	x1, x1, 32
	add	w1, w0, w1
	asr	w1, w1, 15
	sub	w1, w1, w0, asr 31
	lsl	w2, w1, 16
	sub	w1, w2, w1
	sub	w0, w0, w1
	str	w0, [x6, #:lo12:.LANCHOR0]
	ret
	.cfi_endproc
.LFE0:
	.size	get_random, .-get_random
	.align	2
	.p2align 4,,11
	.global	idx
	.type	idx, %function
idx:
.LFB1:
	.cfi_startproc
	madd	w0, w0, w2, w1
	ret
	.cfi_endproc
.LFE1:
	.size	idx, .-idx
	.align	2
	.p2align 4,,11
	.global	init_matrix
	.type	init_matrix, %function
init_matrix:
.LFB2:
	.cfi_startproc
	adrp	x7, .LANCHOR0
	add	x7, x7, :lo12:.LANCHOR0
	mov	w6, 32769
	mov	x10, x0
	mov	w9, 0
	movk	w6, 0x8000, lsl 16
	ldr	w5, [x7, 4]
	mov	w11, -1
	cmp	w5, 0
	ble	.L10
	.p2align 3,,7
.L11:
	cmp	w9, w5, asr 1
	blt	.L12
	cmp	w5, 0
	ble	.L10
	mov	w0, 0
	.p2align 3,,7
.L13:
	madd	w5, w5, w9, w0
	add	w0, w0, 1
	str	w11, [x10, w5, sxtw 2]
	ldr	w5, [x7, 4]
	cmp	w5, w0
	bgt	.L13
.L18:
	add	w9, w9, 1
	cmp	w9, w5
	blt	.L11
.L10:
	ret
	.p2align 2,,3
.L12:
	cmp	w5, 0
	ble	.L10
	ldr	w0, [x7]
	mov	w8, 0
	mov	w2, 0
	negs	w4, w0
	and	w1, w0, 2047
	and	w4, w4, 2047
	csneg	w4, w1, w4, mi
	cmp	w4, 0
	ble	.L29
	.p2align 3,,7
.L15:
	add	w1, w0, 128
	add	w2, w2, 1
	smull	x0, w1, w6
	lsr	x0, x0, 32
	add	w0, w1, w0
	asr	w0, w0, 15
	sub	w0, w0, w1, asr 31
	lsl	w3, w0, 16
	sub	w0, w3, w0
	sub	w0, w1, w0
	cmp	w4, w2
	bne	.L15
	madd	w5, w5, w9, w8
	str	w0, [x7]
	add	w8, w8, 1
	str	w0, [x10, w5, sxtw 2]
	ldr	w5, [x7, 4]
	cmp	w5, w8
	ble	.L18
.L28:
	ldr	w0, [x7]
	mov	w2, 0
	negs	w4, w0
	and	w1, w0, 2047
	and	w4, w4, 2047
	csneg	w4, w1, w4, mi
	cmp	w4, 0
	bgt	.L15
.L29:
	smull	x1, w0, w6
	madd	w5, w5, w9, w8
	add	w8, w8, 1
	lsr	x1, x1, 32
	add	w1, w0, w1
	asr	w1, w1, 15
	sub	w1, w1, w0, asr 31
	lsl	w2, w1, 16
	sub	w1, w2, w1
	sub	w0, w0, w1
	str	w0, [x7]
	str	w0, [x10, w5, sxtw 2]
	ldr	w5, [x7, 4]
	cmp	w5, w8
	bgt	.L28
	b	.L18
	.cfi_endproc
.LFE2:
	.size	init_matrix, .-init_matrix
	.align	2
	.p2align 4,,11
	.global	init_kernel
	.type	init_kernel, %function
init_kernel:
.LFB3:
	.cfi_startproc
	adrp	x2, .LC0
	mov	w1, -1
	str	w1, [x0, 96]
	adrp	x1, .LC2
	ldr	q2, [x2, #:lo12:.LC0]
	adrp	x2, .LC1
	ldr	q0, [x1, #:lo12:.LC2]
	ldr	q1, [x2, #:lo12:.LC1]
	str	q0, [x0, 32]
	stp	q2, q1, [x0]
	stp	q2, q1, [x0, 48]
	str	q0, [x0, 80]
	ret
	.cfi_endproc
.LFE3:
	.size	init_kernel, .-init_kernel
	.align	2
	.p2align 4,,11
	.global	conv2d
	.type	conv2d, %function
conv2d:
.LFB4:
	.cfi_startproc
	adrp	x17, .LANCHOR0
	add	x17, x17, :lo12:.LANCHOR0
	ldr	w3, [x17, 8]
	cmp	w3, 0
	ble	.L59
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	x14, x0
	mov	x30, x1
	mov	x29, sp
	ldr	w0, [x17, 4]
	mov	x18, x2
	add	x11, x2, 100
	str	x19, [sp, 16]
	.cfi_offset 19, -16
	mov	w19, 0
.L33:
	mov	w15, -2
	mov	w16, 0
	cmp	w0, 0
	ble	.L41
.L48:
	mov	w9, -2
	mov	w8, -1
	mov	w13, 2
	mov	w10, 0
	.p2align 3,,7
.L38:
	mov	w12, w10
	mov	x2, x18
	add	w10, w10, 1
	mov	w1, w15
	mov	w7, 0
	madd	w3, w15, w0, w12
	add	w3, w3, 2
.L37:
	tbnz	w1, #31, .L34
	cmp	w0, w1
	cset	w4, gt
	cmp	w9, 0
	ccmp	w0, w9, 4, ge
	ccmp	w4, 0, 4, gt
	bne	.L62
.L35:
	cmp	w0, w8
	ccmn	w8, #1, 4, gt
	ccmp	w4, 0, 4, ne
	bne	.L63
	cmp	w0, w1
	bgt	.L43
.L34:
	add	x2, x2, 20
	add	w1, w1, 1
	add	w3, w3, w0
	cmp	x11, x2
	bne	.L37
	madd	w0, w16, w0, w12
	add	w13, w13, 1
	add	w8, w8, 1
	add	w9, w9, 1
	str	w7, [x30, w0, sxtw 2]
	ldr	w0, [x17, 4]
	cmp	w0, w10
	bgt	.L38
	add	w16, w16, 1
	cmp	w0, w16
	ble	.L47
	add	w15, w15, 1
	cmp	w0, 0
	bgt	.L48
.L47:
	ldr	w3, [x17, 8]
.L41:
	add	w19, w19, 1
	cmp	w3, w19
	bgt	.L33
	ldr	x19, [sp, 16]
	ldp	x29, x30, [sp], 32
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L63:
	.cfi_restore_state
	sub	w5, w3, #3
	ldr	w6, [x2, 4]
	ldr	w5, [x14, w5, sxtw 2]
	madd	w7, w5, w6, w7
.L43:
	sub	w5, w3, #2
	ldr	w6, [x2, 8]
	ldr	w5, [x14, w5, sxtw 2]
	madd	w7, w5, w6, w7
	cmp	w0, w10
	ble	.L36
	sub	w5, w3, #1
	ldr	w6, [x2, 12]
	ldr	w5, [x14, w5, sxtw 2]
	madd	w7, w5, w6, w7
.L36:
	cmp	w4, 0
	ccmp	w0, w13, 4, ne
	ble	.L34
	ldr	w5, [x14, w3, sxtw 2]
	ldr	w4, [x2, 16]
	madd	w7, w5, w4, w7
	b	.L34
	.p2align 2,,3
.L62:
	sub	w5, w3, #4
	ldr	w6, [x2]
	ldr	w5, [x14, w5, sxtw 2]
	madd	w7, w5, w6, w7
	b	.L35
.L59:
	.cfi_def_cfa_offset 0
	.cfi_restore 19
	.cfi_restore 29
	.cfi_restore 30
	ret
	.cfi_endproc
.LFE4:
	.size	conv2d, .-conv2d
	.align	2
	.p2align 4,,11
	.global	nonlinear
	.type	nonlinear, %function
nonlinear:
.LFB5:
	.cfi_startproc
	adrp	x4, .LANCHOR0
	add	x4, x4, :lo12:.LANCHOR0
	ldr	w1, [x4, 4]
	mul	w1, w1, w1
	cbz	w1, .L64
	mov	w6, 2027
	mov	x3, 0
	movk	w6, 0x151d, lsl 16
	mov	w5, 97
	.p2align 3,,7
.L66:
	ldr	w1, [x0, x3, lsl 2]
	add	w2, w1, w1, lsl 1
	madd	w1, w1, w1, w2
	sub	w1, w1, #7
	smull	x2, w1, w6
	asr	x2, x2, 35
	sub	w2, w2, w1, asr 31
	msub	w1, w2, w5, w1
	str	w1, [x0, x3, lsl 2]
	add	x3, x3, 1
	ldr	w1, [x4, 4]
	mul	w1, w1, w1
	cmp	w1, w3
	bgt	.L66
.L64:
	ret
	.cfi_endproc
.LFE5:
	.size	nonlinear, .-nonlinear
	.align	2
	.p2align 4,,11
	.global	row_reduce
	.type	row_reduce, %function
row_reduce:
.LFB6:
	.cfi_startproc
	adrp	x7, .LANCHOR0
	add	x7, x7, :lo12:.LANCHOR0
	mov	w6, 0
	mov	w9, 1
	ldr	w3, [x7, 4]
	cmp	w3, 0
	ble	.L71
	.p2align 3,,7
.L72:
	cmp	w3, 0
	mul	w1, w6, w3
	csel	w8, w3, w9, gt
	cmp	w3, 3
	ble	.L81
	lsr	w5, w8, 2
	add	x4, x0, w1, sxtw 2
	sub	w5, w5, #1
	add	x2, x4, 16
	movi	v0.4s, 0
	add	x5, x2, w5, uxtw 4
	b	.L74
	.p2align 2,,3
.L89:
	add	x2, x2, 16
.L74:
	ldr	q1, [x4]
	mov	x4, x2
	add	v0.4s, v0.4s, v1.4s
	cmp	x2, x5
	bne	.L89
	addv	s0, v0.4s
	and	w2, w8, -4
	fmov	w4, s0
	tst	x8, 3
	beq	.L79
.L73:
	add	w8, w1, w2
	add	w5, w2, 1
	ldr	w8, [x0, w8, sxtw 2]
	add	w4, w4, w8
	cmp	w5, w3
	bge	.L76
	add	w5, w1, w5
	add	w2, w2, 2
	ldr	w5, [x0, w5, sxtw 2]
	add	w4, w4, w5
	cmp	w3, w2
	ble	.L79
	add	w2, w1, w2
	ldr	w2, [x0, w2, sxtw 2]
	add	w4, w4, w2
.L79:
	mov	w2, 0
	b	.L78
	.p2align 2,,3
.L90:
	mul	w1, w6, w3
.L78:
	add	w1, w1, w2
	add	w2, w2, 1
	sxtw	x1, w1
	ldr	w3, [x0, x1, lsl 2]
	sub	w3, w3, w4
	str	w3, [x0, x1, lsl 2]
	ldr	w3, [x7, 4]
	cmp	w3, w2
	bgt	.L90
	add	w6, w6, 1
	cmp	w3, w6
	bgt	.L72
.L71:
	ret
	.p2align 2,,3
.L76:
	cmp	w3, 0
	bgt	.L79
	ret
	.p2align 2,,3
.L81:
	mov	w2, 0
	mov	w4, 0
	b	.L73
	.cfi_endproc
.LFE6:
	.size	row_reduce, .-row_reduce
	.align	2
	.p2align 4,,11
	.global	checksum
	.type	checksum, %function
checksum:
.LFB7:
	.cfi_startproc
	adrp	x1, .LANCHOR0+4
	mov	x4, x0
	ldr	w3, [x1, #:lo12:.LANCHOR0+4]
	mul	w3, w3, w3
	cbz	w3, .L97
	sub	w0, w3, #1
	cmp	w0, 2
	bls	.L98
	lsr	w2, w3, 2
	add	x0, x4, 16
	sub	w2, w2, #1
	mov	x1, x4
	movi	v0.4s, 0
	add	x2, x0, w2, uxtw 4
	.p2align 3,,7
.L94:
	ldr	q1, [x1], 16
	add	v0.4s, v0.4s, v1.4s
	cmp	x1, x2
	bne	.L94
	addv	s0, v0.4s
	and	w1, w3, -4
	fmov	w0, s0
	tst	x3, 3
	beq	.L91
.L93:
	ldr	w5, [x4, w1, sxtw 2]
	add	w2, w1, 1
	sbfiz	x6, x1, 2, 32
	add	w0, w0, w5
	cmp	w2, w3
	bge	.L91
	add	x4, x4, x6
	add	w1, w1, 2
	ldr	w2, [x4, 4]
	add	w0, w0, w2
	cmp	w3, w1
	ble	.L91
	ldr	w1, [x4, 8]
	add	w0, w0, w1
.L91:
	ret
	.p2align 2,,3
.L97:
	mov	w0, 0
	ret
.L98:
	mov	w1, 0
	mov	w0, 0
	b	.L93
	.cfi_endproc
.LFE7:
	.size	checksum, .-checksum
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB8:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	adrp	x20, .LANCHOR0
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -16
	.cfi_offset 22, -8
	bl	getint
	add	x22, x20, :lo12:.LANCHOR0
	str	w0, [x20, #:lo12:.LANCHOR0]
	bl	getint
	ldr	w2, [x20, #:lo12:.LANCHOR0]
	mov	w1, 8177
	movk	w1, 0x7fc0, lsl 16
	mov	w3, w0
	mov	w0, 134
	adrp	x21, Out
	add	x19, x21, :lo12:Out
	smull	x1, w2, w1
	asr	x1, x1, 40
	sub	w1, w1, w2, asr 31
	add	w1, w1, w1, lsl 9
	sub	w2, w2, w1
	add	w2, w2, 64
	stp	w2, w3, [x22, 4]
	bl	_sysy_starttime
	adrp	x12, In
	add	x12, x12, :lo12:In
	mov	x0, x12
	bl	init_matrix
	adrp	x0, .LC1
	adrp	x1, .LC0
	add	x2, x22, 16
	mov	w3, -1
	ldr	q1, [x0, #:lo12:.LC1]
	adrp	x0, .LC2
	ldr	q2, [x1, #:lo12:.LC0]
	str	w3, [x2, 96]
	ldr	q0, [x0, #:lo12:.LC2]
	mov	x1, x19
	mov	x0, x12
	str	q2, [x22, 16]
	stp	q1, q0, [x2, 16]
	stp	q2, q1, [x2, 48]
	str	q0, [x2, 80]
	bl	conv2d
	ldr	w2, [x22, 4]
	mul	w2, w2, w2
	cbz	w2, .L101
	sub	w0, w2, #1
	cmp	w0, 2
	bls	.L109
	lsr	w0, w2, 2
	adrp	x4, .LC3
	sub	w0, w0, #1
	add	x3, x19, 16
	mvni	v6.4s, 0x6
	mov	x1, x19
	ldr	q2, [x4, #:lo12:.LC3]
	add	x0, x3, w0, uxtw 4
	movi	v5.4s, 0x61
	.p2align 3,,7
.L103:
	ldr	q1, [x1]
	shl	v0.4s, v1.4s, 1
	add	v0.4s, v0.4s, v1.4s
	mla	v0.4s, v1.4s, v1.4s
	add	v0.4s, v0.4s, v6.4s
	smull	v1.2d, v0.2s, v2.2s
	smull2	v4.2d, v0.4s, v2.4s
	sshr	v3.4s, v0.4s, 31
	uzp2	v1.4s, v1.4s, v4.4s
	sshr	v1.4s, v1.4s, 3
	sub	v1.4s, v1.4s, v3.4s
	mls	v0.4s, v1.4s, v5.4s
	str	q0, [x1], 16
	cmp	x1, x0
	bne	.L103
	and	w3, w2, -4
	tst	x2, 3
	beq	.L101
.L102:
	sxtw	x8, w3
	add	x4, x21, :lo12:Out
	mov	w1, 2027
	mov	w5, 97
	movk	w1, 0x151d, lsl 16
	add	w7, w3, 1
	ldr	w0, [x4, x8, lsl 2]
	sbfiz	x6, x3, 2, 32
	add	w9, w0, w0, lsl 1
	madd	w0, w0, w0, w9
	sub	w0, w0, #7
	smull	x1, w0, w1
	asr	x1, x1, 35
	sub	w1, w1, w0, asr 31
	msub	w0, w1, w5, w0
	str	w0, [x4, x8, lsl 2]
	cmp	w7, w2
	bge	.L101
	add	x7, x6, 4
	add	w3, w3, 2
	ldr	w0, [x4, x7]
	add	w1, w0, w0, lsl 1
	madd	w0, w0, w0, w1
	sub	w0, w0, #7
	sdiv	w1, w0, w5
	msub	w0, w1, w5, w0
	str	w0, [x4, x7]
	cmp	w2, w3
	ble	.L101
	add	x6, x6, 8
	ldr	w0, [x4, x6]
	add	w1, w0, w0, lsl 1
	madd	w0, w0, w0, w1
	sub	w0, w0, #7
	sdiv	w1, w0, w5
	msub	w0, w1, w5, w0
	str	w0, [x4, x6]
.L101:
	add	x20, x20, :lo12:.LANCHOR0
	add	x0, x21, :lo12:Out
	bl	row_reduce
	ldr	w2, [x20, 4]
	mul	w2, w2, w2
	cbz	w2, .L110
	sub	w1, w2, #1
	cmp	w1, 2
	bls	.L111
	lsr	w3, w2, 2
	mov	x1, 0
	movi	v0.4s, 0
	lsl	x3, x3, 4
	.p2align 3,,7
.L107:
	ldr	q1, [x0, x1]
	add	x1, x1, 16
	add	v0.4s, v0.4s, v1.4s
	cmp	x3, x1
	bne	.L107
	addv	s0, v0.4s
	and	w0, w2, -4
	fmov	w19, s0
	tst	x2, 3
	beq	.L105
.L106:
	add	x21, x21, :lo12:Out
	add	w1, w0, 1
	sbfiz	x3, x0, 2, 32
	ldr	w4, [x21, w0, sxtw 2]
	add	w19, w19, w4
	cmp	w1, w2
	bge	.L105
	adrp	x1, Out+4
	add	x1, x1, :lo12:Out+4
	add	w0, w0, 2
	ldr	w1, [x1, x3]
	add	w19, w19, w1
	cmp	w0, w2
	bge	.L105
	adrp	x0, Out+8
	add	x0, x0, :lo12:Out+8
	ldr	w0, [x0, x3]
	add	w19, w19, w0
.L105:
	mov	w0, 145
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 48
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L110:
	.cfi_restore_state
	mov	w19, 0
	b	.L105
.L111:
	mov	w19, 0
	mov	w0, 0
	b	.L106
.L109:
	mov	w3, 0
	b	.L102
	.cfi_endproc
.LFE8:
	.size	main, .-main
	.global	K
	.global	Out
	.global	In
	.global	N_eff
	.global	repeat_factor
	.global	state
	.section	.rodata.cst16,"aM",@progbits,16
	.align	4
.LC0:
	.word	-1
	.word	0
	.word	1
	.word	-1
	.align	4
.LC1:
	.word	0
	.word	1
	.word	-1
	.word	0
	.align	4
.LC2:
	.word	1
	.word	-1
	.word	0
	.word	1
	.align	4
.LC3:
	.word	354224107
	.word	354224107
	.word	354224107
	.word	354224107
	.bss
	.align	4
	.set	.LANCHOR0,. + 0
	.type	state, %object
	.size	state, 4
state:
	.zero	4
	.type	N_eff, %object
	.size	N_eff, 4
N_eff:
	.zero	4
	.type	repeat_factor, %object
	.size	repeat_factor, 4
repeat_factor:
	.zero	4
	.zero	4
	.type	K, %object
	.size	K, 100
K:
	.zero	100
	.zero	12
	.type	Out, %object
	.size	Out, 16777216
Out:
	.zero	16777216
	.type	In, %object
	.size	In, 16777216
In:
	.zero	16777216
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
