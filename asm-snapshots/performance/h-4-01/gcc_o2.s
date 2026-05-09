	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	max
	.type	max, %function
max:
.LFB0:
	.cfi_startproc
	cmp	w0, w1
	csel	w0, w0, w1, ge
	ret
	.cfi_endproc
.LFE0:
	.size	max, .-max
	.align	2
	.p2align 4,,11
	.global	f
	.type	f, %function
f:
.LFB1:
	.cfi_startproc
	mov	w3, 2147483647
	sub	w3, w3, w0
	cmp	w3, w0
	mov	w1, 1073741823
	csel	w3, w3, w0, ge
	mov	w2, 536870912
	sub	w1, w1, w3
	mov	w6, 19923
	cmp	w1, w3
	movk	w6, 0x1062, lsl 16
	csel	w1, w1, w3, ge
	mov	w5, 1001
	sub	w2, w2, w1
	mov	w0, 26581
	cmp	w2, w1
	movk	w0, 0x1b8b, lsl 16
	csel	w2, w2, w1, ge
	mov	w4, 26809
	movk	w4, 0x129, lsl 16
	add	w1, w2, w2, lsl 1
	umull	x1, w1, w6
	lsr	x1, x1, 38
	madd	w1, w1, w5, w2
	umull	x0, w1, w0
	lsr	x0, x0, 53
	msub	w0, w0, w4, w1
	ret
	.cfi_endproc
.LFE1:
	.size	f, .-f
	.align	2
	.p2align 4,,11
	.global	loop_test
	.type	loop_test, %function
loop_test:
.LFB2:
	.cfi_startproc
	mov	w5, w0
	cmp	w0, w1
	bge	.L7
	mov	w12, 19923
	mov	w10, 26581
	mov	w9, 26809
	mov	w8, 15363
	mov	w7, 501
	mov	w6, 2147483647
	mov	w14, 1073741823
	sub	w6, w6, w0
	mov	w13, 536870912
	mov	w0, 0
	movk	w12, 0x1062, lsl 16
	mov	w11, 1001
	movk	w10, 0x1b8b, lsl 16
	movk	w9, 0x129, lsl 16
	movk	w8, 0x89ae, lsl 16
	movk	w7, 0x3b80, lsl 16
	.p2align 3,,7
.L6:
	cmp	w6, w5
	csel	w3, w6, w5, ge
	add	w5, w5, w2
	sub	w4, w14, w3
	sub	w6, w6, w2
	cmp	w4, w3
	csel	w4, w4, w3, ge
	sub	w3, w13, w4
	cmp	w3, w4
	csel	w3, w3, w4, ge
	add	w4, w3, w3, lsl 1
	umull	x4, w4, w12
	lsr	x4, x4, 38
	madd	w4, w4, w11, w3
	umull	x3, w4, w10
	lsr	x3, x3, 53
	msub	w3, w3, w9, w4
	add	w3, w3, w0
	add	w3, w3, 1
	smull	x0, w3, w8
	lsr	x0, x0, 32
	add	w0, w3, w0
	asr	w0, w0, 29
	sub	w0, w0, w3, asr 31
	msub	w0, w0, w7, w3
	cmp	w1, w5
	bgt	.L6
	ret
	.p2align 2,,3
.L7:
	mov	w0, 0
	ret
	.cfi_endproc
.LFE2:
	.size	loop_test, .-loop_test
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB3:
	.cfi_startproc
	stp	x29, x30, [sp, -80]!
	.cfi_def_cfa_offset 80
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	bl	getint
	mov	w19, w0
	mov	w0, 33
	bl	_sysy_starttime
	cbz	w19, .L10
	stp	x21, x22, [sp, 32]
	.cfi_offset 22, -40
	.cfi_offset 21, -48
	mov	w22, 501
	movk	w22, 0x3b80, lsl 16
	stp	x23, x24, [sp, 48]
	.cfi_offset 24, -24
	.cfi_offset 23, -32
	mov	w24, 26809
	mov	w23, 15363
	stp	x25, x26, [sp, 64]
	.cfi_offset 26, -8
	.cfi_offset 25, -16
	mov	w26, 19923
	mov	w25, 26581
	movk	w26, 0x1062, lsl 16
	movk	w25, 0x1b8b, lsl 16
	movk	w24, 0x129, lsl 16
	movk	w23, 0x89ae, lsl 16
	.p2align 3,,7
.L13:
	bl	getint
	mov	w20, w0
	bl	getint
	mov	w21, w0
	bl	getint
	mov	w4, w0
	cmp	w20, w21
	bge	.L14
	mov	w3, 2147483647
	sub	w3, w3, w20
	mov	w0, 0
	mov	w7, 1073741823
	mov	w6, 536870912
	mov	w5, 1001
	.p2align 3,,7
.L12:
	cmp	w3, w20
	csel	w1, w3, w20, ge
	add	w20, w20, w4
	sub	w2, w7, w1
	sub	w3, w3, w4
	cmp	w2, w1
	csel	w2, w2, w1, ge
	sub	w1, w6, w2
	cmp	w1, w2
	csel	w1, w1, w2, ge
	add	w2, w1, w1, lsl 1
	umull	x2, w2, w26
	lsr	x2, x2, 38
	madd	w2, w2, w5, w1
	umull	x1, w2, w25
	lsr	x1, x1, 53
	msub	w1, w1, w24, w2
	add	w1, w1, w0
	add	w1, w1, 1
	smull	x0, w1, w23
	lsr	x0, x0, 32
	add	w0, w1, w0
	asr	w0, w0, 29
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w22, w1
	cmp	w21, w20
	bgt	.L12
	bl	putint
	mov	w0, 10
	bl	putch
	subs	w19, w19, #1
	bne	.L13
.L21:
	ldp	x21, x22, [sp, 32]
	.cfi_restore 22
	.cfi_restore 21
	ldp	x23, x24, [sp, 48]
	.cfi_restore 24
	.cfi_restore 23
	ldp	x25, x26, [sp, 64]
	.cfi_restore 26
	.cfi_restore 25
.L10:
	mov	w0, 42
	bl	_sysy_stoptime
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 80
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L14:
	.cfi_def_cfa_offset 80
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	.cfi_offset 25, -16
	.cfi_offset 26, -8
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	mov	w0, 0
	bl	putint
	mov	w0, 10
	bl	putch
	subs	w19, w19, #1
	bne	.L13
	b	.L21
	.cfi_endproc
.LFE3:
	.size	main, .-main
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
