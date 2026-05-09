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
	mov	w3, 43691
	mov	x2, 0
	movk	w3, 0xaaaa, lsl 16
	.p2align 3,,7
.L31:
	umull	x1, w2, w3
	lsr	x1, x1, 33
	add	w1, w1, w1, lsl 1
	sub	w1, w2, w1
	sub	w1, w1, #1
	str	w1, [x0, x2, lsl 2]
	add	x2, x2, 1
	cmp	x2, 25
	bne	.L31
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
	adrp	x18, .LANCHOR0
	add	x18, x18, :lo12:.LANCHOR0
	mov	x15, x0
	ldr	w0, [x18, 8]
	cmp	w0, 0
	ble	.L58
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	x14, x2
	mov	x30, x1
	mov	x29, sp
	str	x19, [sp, 16]
	.cfi_offset 19, -16
	mov	w19, 0
.L34:
	ldr	w2, [x18, 4]
	mov	w17, 0
.L57:
	cmp	w2, 0
	ble	.L40
	sub	w16, w17, #2
	mov	w11, -2
	mov	w3, 3
	mov	w10, 25
	mov	w13, 0
	.p2align 3,,7
.L39:
	mul	w6, w16, w2
	mov	w5, w16
	neg	w4, w13
	mov	w12, 0
.L38:
	cmp	w2, w5
	mvn	w1, w5
	cset	w7, gt
	mov	w0, w11
	and	w1, w7, w1, lsr 31
	add	w9, w4, 2
.L37:
	cmp	w0, 0
	ccmp	w2, w0, 4, ge
	ccmp	w1, 0, 4, gt
	bne	.L59
.L36:
	add	w0, w0, 1
	cmp	w3, w0
	bne	.L37
	add	w4, w4, 5
	add	w5, w5, 1
	add	w6, w6, w2
	cmp	w10, w4
	bne	.L38
	madd	w2, w17, w2, w13
	add	w13, w13, 1
	sub	w10, w10, #1
	add	w3, w3, 1
	add	w11, w11, 1
	str	w12, [x30, w2, sxtw 2]
	ldr	w2, [x18, 4]
	cmp	w2, w13
	bgt	.L39
	add	w17, w17, 1
	cmp	w2, w17
	bgt	.L57
.L40:
	ldr	w0, [x18, 8]
	add	w19, w19, 1
	cmp	w0, w19
	bgt	.L34
	ldr	x19, [sp, 16]
	ldp	x29, x30, [sp], 32
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L59:
	.cfi_restore_state
	add	w8, w9, w0
	add	w7, w6, w0
	ldr	w8, [x14, w8, sxtw 2]
	ldr	w7, [x15, w7, sxtw 2]
	madd	w12, w8, w7, w12
	b	.L36
.L58:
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
	cbz	w1, .L60
	mov	w6, 2027
	mov	x3, 0
	movk	w6, 0x151d, lsl 16
	mov	w5, 97
	.p2align 3,,7
.L62:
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
	bgt	.L62
.L60:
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
	adrp	x8, .LANCHOR0
	add	x8, x8, :lo12:.LANCHOR0
	mov	w6, 0
	ldr	w2, [x8, 4]
	cmp	w2, 0
	ble	.L67
	.p2align 3,,7
.L68:
	mul	w1, w6, w2
	mov	x3, 0
	mov	w4, 0
	add	x7, x0, w1, sxtw 2
	.p2align 3,,7
.L69:
	ldr	w5, [x7, x3, lsl 2]
	add	x3, x3, 1
	add	w4, w4, w5
	cmp	w2, w3
	bgt	.L69
	cmp	w2, 0
	ble	.L70
	mov	w3, 0
	b	.L71
	.p2align 2,,3
.L78:
	mul	w1, w6, w2
.L71:
	add	w1, w1, w3
	add	w3, w3, 1
	sxtw	x1, w1
	ldr	w2, [x0, x1, lsl 2]
	sub	w2, w2, w4
	str	w2, [x0, x1, lsl 2]
	ldr	w2, [x8, 4]
	cmp	w2, w3
	bgt	.L78
.L70:
	add	w6, w6, 1
	cmp	w6, w2
	blt	.L68
.L67:
	ret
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
	cbz	w3, .L82
	mov	x1, 0
	mov	w0, 0
	.p2align 3,,7
.L81:
	ldr	w2, [x4, x1, lsl 2]
	add	x1, x1, 1
	add	w0, w0, w2
	cmp	w3, w1
	bgt	.L81
	ret
	.p2align 2,,3
.L82:
	mov	w0, 0
	ret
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
	add	x19, x20, :lo12:.LANCHOR0
	str	x21, [sp, 32]
	.cfi_offset 21, -16
	bl	getint
	str	w0, [x20, #:lo12:.LANCHOR0]
	bl	getint
	ldr	w2, [x20, #:lo12:.LANCHOR0]
	mov	w1, 8177
	movk	w1, 0x7fc0, lsl 16
	mov	w3, w0
	mov	w0, 134
	adrp	x20, In
	smull	x1, w2, w1
	asr	x1, x1, 40
	sub	w1, w1, w2, asr 31
	add	w1, w1, w1, lsl 9
	sub	w2, w2, w1
	add	w2, w2, 64
	stp	w2, w3, [x19, 4]
	bl	_sysy_starttime
	add	x0, x20, :lo12:In
	bl	init_matrix
	mov	w3, 43691
	add	x2, x19, 16
	mov	x1, 0
	movk	w3, 0xaaaa, lsl 16
	.p2align 3,,7
.L85:
	umull	x0, w1, w3
	lsr	x0, x0, 33
	add	w0, w0, w0, lsl 1
	sub	w0, w1, w0
	sub	w0, w0, #1
	str	w0, [x2, x1, lsl 2]
	add	x1, x1, 1
	cmp	x1, 25
	bne	.L85
	adrp	x21, Out
	add	x21, x21, :lo12:Out
	mov	x1, x21
	add	x0, x20, :lo12:In
	bl	conv2d
	mov	x0, x21
	bl	nonlinear
	bl	row_reduce
	ldr	w3, [x19, 4]
	mul	w3, w3, w3
	cbz	w3, .L88
	mov	x0, 0
	mov	w19, 0
	.p2align 3,,7
.L87:
	ldr	w2, [x21, x0, lsl 2]
	add	x0, x0, 1
	add	w19, w19, w2
	cmp	w3, w0
	bgt	.L87
.L86:
	mov	w0, 145
	bl	_sysy_stoptime
	mov	w0, w19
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
.L88:
	.cfi_restore_state
	mov	w19, 0
	b	.L86
	.cfi_endproc
.LFE8:
	.size	main, .-main
	.global	K
	.global	Out
	.global	In
	.global	N_eff
	.global	repeat_factor
	.global	state
	.bss
	.align	3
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
	.zero	4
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
