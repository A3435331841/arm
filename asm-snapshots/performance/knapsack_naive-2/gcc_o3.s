	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	knapsack_naive
	.type	knapsack_naive, %function
knapsack_naive:
.LFB0:
	.cfi_startproc
	stp	x29, x30, [sp, -128]!
	.cfi_def_cfa_offset 128
	.cfi_offset 29, -128
	.cfi_offset 30, -120
	sub	w0, w0, #1
	cmp	w1, 0
	mov	x29, sp
	sxtw	x0, w0
	cset	w3, eq
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	.cfi_offset 19, -112
	.cfi_offset 20, -104
	.cfi_offset 21, -96
	.cfi_offset 22, -88
	mov	w21, w1
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -80
	.cfi_offset 24, -72
	adrp	x23, .LANCHOR0
	add	x4, x23, :lo12:.LANCHOR0
	b	.L3
	.p2align 2,,3
.L58:
	ldr	w20, [x4, x0, lsl 2]
	sub	x1, x0, #1
	cmp	w20, w21
	ble	.L57
	mov	x0, x1
.L3:
	cmp	w3, 0
	ccmn	w0, #1, 4, eq
	bne	.L58
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x29, x30, [sp], 128
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L57:
	.cfi_restore_state
	sub	w2, w0, #1
	stp	x25, x26, [sp, 64]
	.cfi_offset 26, -56
	.cfi_offset 25, -64
	sxtw	x25, w0
	sub	x3, x25, #1
	mov	x19, x25
	sxtw	x2, w2
	sub	x3, x3, w0, uxtw
	add	x4, x23, :lo12:.LANCHOR0
	b	.L5
	.p2align 2,,3
.L60:
	ldr	w22, [x4, x2, lsl 2]
	sub	x1, x2, #1
	cmp	w21, w22
	bge	.L59
	mov	x2, x1
.L5:
	cmp	x2, x3
	bne	.L60
	mov	w24, 0
.L4:
	add	x2, x23, :lo12:.LANCHOR0
	subs	w20, w21, w20
	add	x0, x2, 208
	cset	w3, eq
	ldr	w25, [x0, x25, lsl 2]
	b	.L19
	.p2align 2,,3
.L62:
	ldr	w21, [x2, x19, lsl 2]
	cmp	w20, w21
	bge	.L61
.L19:
	cmp	w19, 0
	mov	w1, w19
	sub	w4, w19, #1
	ccmp	w3, 0, 0, ne
	sub	x19, x19, #1
	beq	.L62
	cmp	w24, w25
	csel	w0, w24, w25, ge
	ldp	x25, x26, [sp, 64]
	.cfi_restore 26
	.cfi_restore 25
.L71:
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x29, x30, [sp], 128
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L59:
	.cfi_def_cfa_offset 128
	.cfi_offset 19, -112
	.cfi_offset 20, -104
	.cfi_offset 21, -96
	.cfi_offset 22, -88
	.cfi_offset 23, -80
	.cfi_offset 24, -72
	.cfi_offset 25, -64
	.cfi_offset 26, -56
	.cfi_offset 29, -128
	.cfi_offset 30, -120
	sub	w0, w2, #1
	stp	x27, x28, [sp, 80]
	.cfi_offset 28, -40
	.cfi_offset 27, -48
	sxtw	x28, w2
	sub	x3, x28, #1
	mov	x27, x28
	sxtw	x0, w0
	sub	x3, x3, w2, uxtw
	add	x4, x23, :lo12:.LANCHOR0
	b	.L7
	.p2align 2,,3
.L64:
	ldr	w24, [x4, x0, lsl 2]
	sub	x2, x0, #1
	cmp	w21, w24
	bge	.L63
	mov	x0, x2
.L7:
	cmp	x3, x0
	bne	.L64
	mov	w4, 0
.L6:
	add	x1, x23, :lo12:.LANCHOR0
	subs	w22, w21, w22
	add	x0, x1, 208
	cset	w2, eq
	ldr	w28, [x0, x28, lsl 2]
	b	.L13
	.p2align 2,,3
.L66:
	ldr	w26, [x1, x27, lsl 2]
	cmp	w22, w26
	bge	.L65
.L13:
	cmp	w27, 0
	mov	w0, w27
	sub	w3, w27, #1
	ccmp	w2, 0, 0, ne
	sub	x27, x27, #1
	beq	.L66
	cmp	w4, w28
	csel	w24, w4, w28, ge
	ldp	x27, x28, [sp, 80]
	.cfi_restore 28
	.cfi_restore 27
	b	.L4
	.p2align 2,,3
.L61:
	sub	w1, w1, #2
	stp	x27, x28, [sp, 80]
	.cfi_offset 28, -40
	.cfi_offset 27, -48
	sxtw	x28, w4
	sub	x3, x28, #1
	mov	x26, x28
	sub	x3, x3, w4, uxtw
	sxtw	x1, w1
	add	x4, x23, :lo12:.LANCHOR0
	b	.L21
	.p2align 2,,3
.L68:
	ldr	w19, [x4, x1, lsl 2]
	sub	x0, x1, #1
	cmp	w20, w19
	bge	.L67
	mov	x1, x0
.L21:
	cmp	x3, x1
	bne	.L68
	mov	w27, 0
.L20:
	add	x0, x23, :lo12:.LANCHOR0
	subs	w21, w20, w21
	add	x1, x0, 208
	cset	w2, eq
	ldr	w28, [x1, x28, lsl 2]
	b	.L27
	.p2align 2,,3
.L70:
	ldr	w20, [x0, x26, lsl 2]
	cmp	w21, w20
	bge	.L69
.L27:
	cmp	w26, 0
	mov	w1, w26
	sub	w3, w26, #1
	ccmp	w2, 0, 0, ne
	sub	x26, x26, #1
	beq	.L70
	cmp	w27, w28
	csel	w27, w27, w28, ge
	add	w25, w25, w27
	ldp	x27, x28, [sp, 80]
	.cfi_restore 28
	.cfi_restore 27
.L88:
	cmp	w24, w25
	csel	w0, w24, w25, ge
	ldp	x25, x26, [sp, 64]
	.cfi_restore 26
	.cfi_restore 25
	b	.L71
	.p2align 2,,3
.L63:
	.cfi_offset 25, -64
	.cfi_offset 26, -56
	.cfi_offset 27, -48
	.cfi_offset 28, -40
	sxtw	x6, w0
	sub	w1, w0, #1
	sub	x3, x6, #1
	mov	x26, x6
	sxtw	x1, w1
	sub	x3, x3, w0, uxtw
	add	x4, x23, :lo12:.LANCHOR0
	b	.L9
	.p2align 2,,3
.L73:
	sub	x1, x1, #1
	add	x0, x4, x1, lsl 2
	ldr	w2, [x0, 4]
	cmp	w21, w2
	bge	.L72
.L9:
	mov	w5, w1
	cmp	x1, x3
	bne	.L73
	mov	w4, 0
.L8:
	add	x3, x23, :lo12:.LANCHOR0
	subs	w24, w21, w24
	add	x1, x3, 208
	cset	w0, eq
	ldr	w6, [x1, x6, lsl 2]
	b	.L11
	.p2align 2,,3
.L75:
	ldr	w2, [x3, x26, lsl 2]
	cmp	w24, w2
	bge	.L74
.L11:
	cmp	w26, 0
	sub	w5, w26, #1
	ccmp	w0, 0, 0, ne
	sub	x26, x26, #1
	beq	.L75
.L10:
	cmp	w4, w6
	csel	w4, w4, w6, ge
	b	.L6
	.p2align 2,,3
.L67:
	sxtw	x5, w1
	sub	w2, w1, #1
	sub	x0, x5, #1
	mov	x22, x5
	sxtw	x2, w2
	sub	x1, x0, w1, uxtw
	add	x3, x23, :lo12:.LANCHOR0
	b	.L23
	.p2align 2,,3
.L77:
	sub	x2, x2, #1
	add	x0, x3, x2, lsl 2
	ldr	w27, [x0, 4]
	cmp	w20, w27
	bge	.L76
.L23:
	mov	w4, w2
	cmp	x1, x2
	bne	.L77
	mov	w4, 0
.L22:
	add	x2, x23, :lo12:.LANCHOR0
	subs	w19, w20, w19
	add	x1, x2, 208
	cset	w0, eq
	ldr	w5, [x1, x5, lsl 2]
	b	.L25
	.p2align 2,,3
.L79:
	ldr	w27, [x2, x22, lsl 2]
	cmp	w19, w27
	bge	.L78
.L25:
	cmp	w22, 0
	sub	w3, w22, #1
	ccmp	w0, 0, 0, ne
	sub	x22, x22, #1
	beq	.L79
.L24:
	cmp	w4, w5
	csel	w27, w4, w5, ge
	b	.L20
	.p2align 2,,3
.L65:
	sxtw	x6, w3
	sub	w0, w0, #2
	sub	x2, x6, #1
	mov	x24, x6
	sub	x2, x2, w3, uxtw
	sxtw	x0, w0
	add	x3, x23, :lo12:.LANCHOR0
	b	.L15
	.p2align 2,,3
.L81:
	sub	x0, x0, #1
	add	x1, x3, x0, lsl 2
	ldr	w27, [x1, 4]
	cmp	w22, w27
	bge	.L80
.L15:
	mov	w5, w0
	cmp	x0, x2
	bne	.L81
	mov	w3, 0
.L14:
	add	x27, x23, :lo12:.LANCHOR0
	subs	w22, w22, w26
	add	x1, x27, 208
	cset	w0, eq
	ldr	w5, [x1, x6, lsl 2]
	b	.L17
	.p2align 2,,3
.L83:
	ldr	w26, [x27, x24, lsl 2]
	cmp	w22, w26
	bge	.L82
.L17:
	cmp	w24, 0
	sub	w2, w24, #1
	ccmp	w0, 0, 0, ne
	sub	x24, x24, #1
	beq	.L83
.L16:
	cmp	w3, w5
	csel	w3, w3, w5, ge
	add	w28, w28, w3
	cmp	w4, w28
	csel	w24, w4, w28, ge
	ldp	x27, x28, [sp, 80]
	.cfi_remember_state
	.cfi_restore 28
	.cfi_restore 27
	b	.L4
	.p2align 2,,3
.L69:
	.cfi_restore_state
	sxtw	x4, w3
	sub	w1, w1, #2
	sub	x2, x4, #1
	mov	x19, x4
	sxtw	x1, w1
	sub	x2, x2, w3, uxtw
	add	x26, x23, :lo12:.LANCHOR0
	b	.L29
	.p2align 2,,3
.L85:
	sub	x1, x1, #1
	add	x0, x26, x1, lsl 2
	ldr	w22, [x0, 4]
	cmp	w21, w22
	bge	.L84
.L29:
	mov	w3, w1
	cmp	x2, x1
	bne	.L85
	mov	w26, 0
.L28:
	add	x23, x23, :lo12:.LANCHOR0
	subs	w21, w21, w20
	add	x1, x23, 208
	cset	w0, eq
	ldr	w2, [x1, x4, lsl 2]
	b	.L31
	.p2align 2,,3
.L87:
	ldr	w20, [x23, x19, lsl 2]
	cmp	w21, w20
	bge	.L86
.L31:
	cmp	w19, 0
	sub	w22, w19, #1
	ccmp	w0, 0, 0, ne
	sub	x19, x19, #1
	beq	.L87
.L30:
	cmp	w26, w2
	csel	w26, w26, w2, ge
	add	w28, w28, w26
	cmp	w27, w28
	csel	w27, w27, w28, ge
	add	w25, w25, w27
	ldp	x27, x28, [sp, 80]
	.cfi_remember_state
	.cfi_restore 28
	.cfi_restore 27
	b	.L88
.L82:
	.cfi_restore_state
	mov	w1, w22
	mov	w0, w2
	stp	w2, w5, [sp, 96]
	add	x27, x27, 208
	str	w4, [sp, 104]
	str	w3, [sp, 112]
	bl	knapsack_naive
	ldr	w2, [sp, 96]
	mov	w24, w0
	sub	w1, w22, w26
	str	w2, [sp, 96]
	mov	w0, w2
	bl	knapsack_naive
	ldp	w2, w5, [sp, 96]
	ldr	w4, [sp, 104]
	ldr	w3, [sp, 112]
	ldr	w1, [x27, w2, sxtw 2]
	add	w1, w0, w1
	cmp	w1, w24
	csel	w1, w1, w24, ge
	add	w5, w5, w1
	b	.L16
.L72:
	mov	w1, w21
	mov	w0, w5
	str	w5, [sp, 96]
	str	w2, [sp, 104]
	stp	x6, x4, [sp, 112]
	bl	knapsack_naive
	ldr	w5, [sp, 96]
	ldr	w2, [sp, 104]
	mov	w3, w0
	mov	w0, w5
	stp	w5, w3, [sp, 96]
	sub	w1, w21, w2
	bl	knapsack_naive
	ldp	x6, x4, [sp, 112]
	ldp	w5, w3, [sp, 96]
	add	x4, x4, 208
	ldr	w1, [x4, w5, sxtw 2]
	add	w4, w0, w1
	cmp	w4, w3
	csel	w4, w4, w3, ge
	b	.L8
.L76:
	mov	w1, w20
	mov	w0, w4
	str	w4, [sp, 96]
	stp	x5, x3, [sp, 104]
	bl	knapsack_naive
	ldr	w4, [sp, 96]
	mov	w2, w0
	sub	w1, w20, w27
	mov	w0, w4
	stp	w4, w2, [sp, 96]
	bl	knapsack_naive
	ldp	x5, x3, [sp, 104]
	ldp	w4, w2, [sp, 96]
	add	x3, x3, 208
	ldr	w1, [x3, w4, sxtw 2]
	add	w4, w0, w1
	cmp	w4, w2
	csel	w4, w4, w2, ge
	b	.L22
.L78:
	mov	w1, w19
	mov	w0, w3
	stp	w3, w4, [sp, 96]
	str	w5, [sp, 104]
	str	x2, [sp, 112]
	bl	knapsack_naive
	ldr	w3, [sp, 96]
	mov	w22, w0
	sub	w1, w19, w27
	str	w3, [sp, 96]
	mov	w0, w3
	bl	knapsack_naive
	ldr	x2, [sp, 112]
	ldp	w3, w4, [sp, 96]
	add	x2, x2, 208
	ldr	w5, [sp, 104]
	ldr	w1, [x2, w3, sxtw 2]
	add	w1, w0, w1
	cmp	w1, w22
	csel	w1, w1, w22, ge
	add	w5, w5, w1
	b	.L24
.L74:
	mov	w1, w24
	mov	w0, w5
	stp	w5, w6, [sp, 96]
	str	w2, [sp, 104]
	str	w4, [sp, 112]
	str	x3, [sp, 120]
	bl	knapsack_naive
	ldr	w5, [sp, 96]
	mov	w26, w0
	ldr	w2, [sp, 104]
	mov	w0, w5
	str	w5, [sp, 96]
	sub	w1, w24, w2
	bl	knapsack_naive
	ldr	x3, [sp, 120]
	ldp	w5, w6, [sp, 96]
	add	x3, x3, 208
	ldr	w4, [sp, 112]
	ldr	w1, [x3, w5, sxtw 2]
	add	w1, w0, w1
	cmp	w1, w26
	csel	w1, w1, w26, ge
	add	w6, w6, w1
	b	.L10
.L80:
	mov	w1, w22
	mov	w0, w5
	str	w5, [sp, 96]
	str	w4, [sp, 104]
	stp	x6, x3, [sp, 112]
	bl	knapsack_naive
	ldr	w5, [sp, 96]
	mov	w2, w0
	sub	w1, w22, w27
	mov	w0, w5
	stp	w5, w2, [sp, 96]
	bl	knapsack_naive
	ldp	x6, x3, [sp, 112]
	ldp	w5, w2, [sp, 96]
	ldr	w4, [sp, 104]
	add	x3, x3, 208
	ldr	w1, [x3, w5, sxtw 2]
	add	w3, w0, w1
	cmp	w3, w2
	csel	w3, w3, w2, ge
	b	.L14
.L84:
	mov	w1, w21
	mov	w0, w3
	str	w3, [sp, 96]
	add	x26, x26, 208
	str	x4, [sp, 104]
	bl	knapsack_naive
	ldr	w3, [sp, 96]
	mov	w2, w0
	sub	w1, w21, w22
	stp	w3, w2, [sp, 96]
	mov	w0, w3
	bl	knapsack_naive
	ldp	w3, w2, [sp, 96]
	ldr	x4, [sp, 104]
	ldr	w1, [x26, w3, sxtw 2]
	add	w26, w0, w1
	cmp	w26, w2
	csel	w26, w26, w2, ge
	b	.L28
.L86:
	add	x23, x23, 208
	mov	w1, w21
	mov	w0, w22
	str	w2, [sp, 96]
	bl	knapsack_naive
	mov	w19, w0
	sub	w1, w21, w20
	mov	w0, w22
	bl	knapsack_naive
	ldr	w1, [x23, w22, sxtw 2]
	ldr	w2, [sp, 96]
	add	w1, w0, w1
	cmp	w1, w19
	csel	w1, w1, w19, ge
	add	w2, w2, w1
	b	.L30
	.cfi_endproc
.LFE0:
	.size	knapsack_naive, .-knapsack_naive
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB1:
	.cfi_startproc
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	x29, sp
	str	x19, [sp, 16]
	.cfi_offset 19, -16
	adrp	x19, .LANCHOR0
	add	x19, x19, :lo12:.LANCHOR0
	bl	getint
	str	w0, [x19, 408]
	bl	getint
	mov	w1, w0
	mov	x0, x19
	str	w1, [x19, 412]
	bl	getarray
	add	x0, x19, 208
	bl	getarray
	mov	w0, 32
	bl	_sysy_starttime
	ldr	w1, [x19, 412]
	ldr	w0, [x19, 408]
	bl	knapsack_naive
	mov	w19, w0
	mov	w0, 34
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldr	x19, [sp, 16]
	ldp	x29, x30, [sp], 32
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	value
	.global	weight
	.global	W
	.global	N
	.bss
	.align	4
	.set	.LANCHOR0,. + 0
	.type	weight, %object
	.size	weight, 200
weight:
	.zero	200
	.zero	8
	.type	value, %object
	.size	value, 200
value:
	.zero	200
	.type	N, %object
	.size	N, 4
N:
	.zero	4
	.type	W, %object
	.size	W, 4
W:
	.zero	4
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
