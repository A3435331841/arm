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
	sdiv	w7, w0, w2
	cmp	w7, 0
	ble	.L2
	mov	w6, 0
	mov	w5, 0
	.p2align 3,,7
.L3:
	mov	w3, w5
	mov	w0, 0
	cmp	w2, 0
	ble	.L7
	.p2align 3,,7
.L5:
	add	w4, w0, w6
	cmp	w5, w0
	blt	.L4
	ldr	w4, [x1, w4, sxtw 2]
	str	w4, [x1, w3, sxtw 2]
.L4:
	add	w0, w0, 1
	add	w3, w3, w7
	cmp	w0, w2
	bne	.L5
.L7:
	add	w5, w5, 1
	add	w6, w6, w2
	cmp	w7, w5
	bne	.L3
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
	ble	.L17
	adrp	x1, matrix
	mov	w0, 4
	add	x2, x1, :lo12:matrix
	mov	w3, w0
	str	wzr, [x1, #:lo12:matrix]
	mov	w1, 0
	b	.L19
	.p2align 2,,3
.L16:
	tst	x1, 3
	str	w1, [x2, 4]!
	csel	w0, w1, w3, ne
.L19:
	add	w1, w1, 1
	str	w0, [x2]
	cmp	w19, w1
	bne	.L16
.L17:
	adrp	x1, matrix
	add	x21, x21, :lo12:a
	add	x1, x1, :lo12:matrix
	mov	x8, 0
	cmp	w20, 0
	ble	.L27
	.p2align 3,,7
.L13:
	ldr	w2, [x21, x8, lsl 2]
	mov	w0, w19
	add	x8, x8, 1
	bl	transpose
	cmp	w20, w8
	bgt	.L13
	mov	x2, 0
	mov	w19, 0
	.p2align 3,,7
.L18:
	mul	w3, w2, w2
	ldr	w0, [x1, x2, lsl 2]
	add	x2, x2, 1
	madd	w19, w3, w0, w19
	cmp	w20, w2
	bgt	.L18
.L14:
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
.L27:
	.cfi_restore_state
	mov	w19, 0
	b	.L14
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	a
	.global	matrix
	.bss
	.align	3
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
