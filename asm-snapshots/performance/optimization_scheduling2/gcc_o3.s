	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	dependent_computation
	.type	dependent_computation, %function
dependent_computation:
.LFB0:
	.cfi_startproc
	cmp	w0, 0
	ble	.L4
	mov	w5, 0
	mov	w2, 4
	mov	w3, 3
	mov	w4, 2
	mov	w1, 1
	.p2align 3,,7
.L3:
	add	w1, w1, w4
	add	w5, w5, 1
	add	w4, w4, w3
	add	w3, w3, w2
	add	w2, w2, w1
	cmp	w0, w5
	bne	.L3
	add	w0, w1, w4
	add	w0, w0, w3
	add	w0, w0, w2
	ret
	.p2align 2,,3
.L4:
	mov	w0, 10
	ret
	.cfi_endproc
.LFE0:
	.size	dependent_computation, .-dependent_computation
	.align	2
	.p2align 4,,11
	.global	independent_computation
	.type	independent_computation, %function
independent_computation:
.LFB1:
	.cfi_startproc
	cmp	w0, 0
	ble	.L10
	mov	w5, 0
	mov	w2, 4
	mov	w3, 3
	mov	w4, 2
	mov	w1, 1
	.p2align 3,,7
.L9:
	mov	w6, w1
	add	w5, w5, 1
	add	w1, w1, w4
	add	w4, w4, w3
	add	w3, w3, w2
	add	w2, w2, w6
	cmp	w0, w5
	bne	.L9
	add	w0, w1, w4
	add	w0, w0, w3
	add	w0, w0, w2
	ret
	.p2align 2,,3
.L10:
	mov	w0, 10
	ret
	.cfi_endproc
.LFE1:
	.size	independent_computation, .-independent_computation
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB2:
	.cfi_startproc
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -16
	.cfi_offset 20, -8
	bl	getint
	mov	w19, w0
	mov	w0, 40
	bl	_sysy_starttime
	cmp	w19, 0
	ble	.L17
	mov	w5, 0
	mov	w2, 4
	mov	w3, 3
	mov	w4, 2
	mov	w1, 1
	.p2align 3,,7
.L14:
	add	w1, w1, w4
	mov	w6, w5
	add	w5, w5, 1
	add	w4, w4, w3
	add	w3, w3, w2
	add	w2, w2, w1
	cmp	w19, w5
	bne	.L14
	add	w20, w1, w4
	mov	w5, 0
	add	w20, w20, w3
	mov	w4, 4
	add	w20, w20, w2
	mov	w3, 3
	mov	w0, 1
	mov	w2, 2
	.p2align 3,,7
.L16:
	mov	w7, w0
	cmp	w5, w6
	add	w0, w0, w2
	add	w5, w5, 1
	add	w2, w2, w3
	add	w3, w3, w4
	add	w4, w4, w7
	bne	.L16
.L13:
	add	w19, w2, w0
	mov	w0, 43
	add	w19, w19, w3
	add	w19, w19, w4
	bl	_sysy_stoptime
	mov	w0, w20
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, w19
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 32
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L17:
	.cfi_restore_state
	mov	w20, 10
	mov	w4, 4
	mov	w3, 3
	mov	w0, 1
	mov	w2, 2
	b	.L13
	.cfi_endproc
.LFE2:
	.size	main, .-main
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
