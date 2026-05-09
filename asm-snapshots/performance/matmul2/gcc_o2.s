	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB0:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	adrp	x20, a
	add	x20, x20, :lo12:a
	add	x19, x20, 3997696
	str	x21, [sp, 32]
	.cfi_offset 21, -16
	add	x19, x19, 2304
	mov	x21, x20
	b	.L3
.L34:
	cmp	x21, x19
	beq	.L33
.L3:
	mov	x0, x21
	add	x21, x21, 4000
	bl	getarray
	cmp	w0, 1000
	beq	.L34
.L1:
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
.L33:
	.cfi_restore_state
	mov	w0, 23
	bl	_sysy_starttime
	add	x5, x20, 4001792
	adrp	x13, b
	add	x13, x13, :lo12:b
	mov	x4, -2304
	mov	x3, x13
	add	x5, x5, 2208
	movk	x4, 0xffc2, lsl 16
.L4:
	add	x0, x19, x4
	mov	x1, x3
.L5:
	ldr	w2, [x0]
	add	x0, x0, 4000
	str	w2, [x1], 4
	cmp	x0, x19
	bne	.L5
	add	x19, x0, 4
	add	x3, x3, 4000
	cmp	x19, x5
	bne	.L4
	adrp	x2, c
	mov	x7, 2304
	add	x10, x2, :lo12:c
	movk	x7, 0x3d, lsl 16
	mov	x14, x10
	mov	x6, x20
	add	x15, x13, x7
	mov	x9, x13
	add	x12, x20, 4000
.L10:
	mov	x4, x13
	mov	x8, x20
	mov	x11, x14
.L12:
	mov	x0, 0
	mov	x2, 0
	mov	w5, 0
	.p2align 3,,7
.L8:
	ldr	w1, [x6, x2]
	ldr	w3, [x4, x0]
	mul	w1, w1, w3
	tbnz	x1, 0, .L7
	ldr	w3, [x9, x2]
	ldr	w1, [x8, x0]
	madd	w5, w3, w1, w5
.L7:
	add	x0, x0, 4000
	add	x2, x2, 4
	cmp	x0, x7
	bne	.L8
	add	x8, x8, 4
	str	w5, [x11], 4
	add	x4, x4, 4
	cmp	x8, x12
	bne	.L12
	add	x9, x9, 4000
	add	x6, x6, 4000
	add	x14, x14, 4000
	cmp	x9, x15
	bne	.L10
	add	x5, x10, 4000
	add	x7, x10, 4001792
	add	x7, x7, 2208
	mov	x4, x5
	mov	x3, x5
	mov	x6, x10
.L11:
	mov	x1, x6
	mov	w0, 2147483647
.L13:
	ldr	w2, [x1], 4
	cmp	w0, w2
	csel	w0, w0, w2, le
	cmp	x1, x3
	bne	.L13
	mov	x1, x6
.L14:
	str	w0, [x1], 4
	cmp	x1, x3
	bne	.L14
	add	x3, x1, 4000
	add	x6, x6, 4000
	cmp	x3, x7
	bne	.L11
	add	x3, x10, 3997696
	mov	x6, -2304
	add	x3, x3, 2304
	movk	x6, 0xffc2, lsl 16
.L17:
	mov	x2, x10
	add	x0, x3, x6
.L16:
	ldr	w1, [x0]
	add	x0, x0, 4000
	neg	w1, w1
	str	w1, [x2], 4
	cmp	x0, x3
	bne	.L16
	add	x3, x0, 4
	mov	x10, x5
	cmp	x3, x7
	beq	.L30
	add	x5, x5, 4000
	b	.L17
.L30:
	mov	w19, 0
.L18:
	sub	x0, x4, #4000
.L19:
	ldr	w1, [x0], 4
	add	w19, w19, w1
	cmp	x4, x0
	bne	.L19
	add	x4, x4, 4000
	cmp	x4, x7
	bne	.L18
	mov	w0, 93
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 0
	b	.L1
	.cfi_endproc
.LFE0:
	.size	main, .-main
	.global	c
	.global	b
	.global	a
	.bss
	.align	3
	.type	c, %object
	.size	c, 4000000
c:
	.zero	4000000
	.type	b, %object
	.size	b, 4000000
b:
	.zero	4000000
	.type	a, %object
	.size	a, 4000000
a:
	.zero	4000000
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
