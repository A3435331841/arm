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
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	sub	w0, w0, #1
	cmp	w1, 0
	mov	x29, sp
	sxtw	x0, w0
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	mov	w20, w1
	cset	w1, eq
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	adrp	x21, .LANCHOR0
	add	x21, x21, :lo12:.LANCHOR0
	b	.L3
	.p2align 2,,3
.L9:
	add	x2, x21, x0, lsl 2
	ldr	w19, [x2, 4]
	cmp	w19, w20
	ble	.L8
.L3:
	cmp	w1, 0
	mov	w22, w0
	ccmn	w0, #1, 4, eq
	sub	x0, x0, #1
	bne	.L9
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 64
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L8:
	.cfi_restore_state
	add	x21, x21, 200
	mov	w1, w20
	mov	w0, w22
	str	x23, [sp, 48]
	.cfi_offset 23, -16
	bl	knapsack_naive
	mov	w23, w0
	sub	w1, w20, w19
	mov	w0, w22
	bl	knapsack_naive
	ldr	w1, [x21, w22, sxtw 2]
	ldp	x19, x20, [sp, 16]
	add	w1, w0, w1
	cmp	w1, w23
	csel	w0, w1, w23, ge
	ldp	x21, x22, [sp, 32]
	ldr	x23, [sp, 48]
	.cfi_restore 23
	ldp	x29, x30, [sp], 64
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
	str	w0, [x19, 400]
	bl	getint
	mov	w1, w0
	mov	x0, x19
	str	w1, [x19, 404]
	bl	getarray
	add	x0, x19, 200
	bl	getarray
	mov	w0, 32
	bl	_sysy_starttime
	ldr	w1, [x19, 404]
	ldr	w0, [x19, 400]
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
	.align	3
	.set	.LANCHOR0,. + 0
	.type	weight, %object
	.size	weight, 200
weight:
	.zero	200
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
