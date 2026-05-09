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
	adrp	x19, a
	add	x19, x19, :lo12:a
	add	x20, x19, 3997696
	str	x21, [sp, 32]
	.cfi_offset 21, -16
	add	x20, x20, 2304
	mov	x21, x19
	b	.L3
.L39:
	cmp	x21, x20
	beq	.L38
.L3:
	mov	x0, x21
	add	x21, x21, 4000
	bl	getarray
	cmp	w0, 1000
	beq	.L39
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
.L38:
	.cfi_restore_state
	mov	w0, 23
	bl	_sysy_starttime
	add	x6, x19, 4001792
	adrp	x13, b
	add	x13, x13, :lo12:b
	mov	x5, -2304
	mov	x4, x13
	add	x6, x6, 2208
	mov	x3, x20
	movk	x5, 0xffc2, lsl 16
.L4:
	add	x0, x3, x5
	mov	x1, x4
.L5:
	ldr	w2, [x0]
	add	x0, x0, 4000
	str	w2, [x1], 4
	cmp	x0, x3
	bne	.L5
	add	x3, x0, 4
	add	x4, x4, 4000
	cmp	x3, x6
	bne	.L4
	adrp	x10, c
	add	x10, x10, :lo12:c
	mov	x7, 2304
	mov	x14, x10
	mov	x9, x13
	mov	x6, x19
	add	x12, x13, 4000
	movk	x7, 0x3d, lsl 16
.L10:
	mov	x8, x19
	mov	x4, x13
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
	add	x4, x4, 4
	str	w5, [x11], 4
	add	x8, x8, 4
	cmp	x4, x12
	bne	.L12
	add	x6, x6, 4000
	add	x9, x9, 4000
	add	x14, x14, 4000
	cmp	x6, x20
	bne	.L10
	add	x4, x10, 4000
	add	x12, x10, 4001792
	add	x12, x12, 2208
	mov	x3, x4
	mov	x1, x4
	mov	x2, x10
.L11:
	mvni	v0.4s, 0x80, lsl 24
	mov	x0, x2
.L13:
	ldr	q1, [x0], 16
	smin	v0.4s, v0.4s, v1.4s
	cmp	x0, x1
	bne	.L13
	sminv	s0, v0.4s
	mov	x0, x2
	dup	v0.4s, v0.s[0]
.L14:
	str	q0, [x0], 16
	cmp	x0, x1
	bne	.L14
	add	x1, x0, 4000
	add	x2, x2, 4000
	cmp	x1, x12
	bne	.L11
	add	x1, x10, 3997696
	mov	x9, -2304
	mov	x11, -3996
	movk	x9, 0xffc2, lsl 16
	sub	x11, x11, x10
	sub	x9, x9, x10
	add	x1, x1, 2304
	mov	x7, x10
	mov	x6, x10
	mov	x5, 0
	mov	x13, 16000
.L19:
	add	x2, x11, x1
	add	x0, x9, x1
	cmp	x5, x2
	add	x5, x5, 4000
	ccmp	x0, x5, 0, lt
	mov	x2, x7
	mov	x0, x6
	mov	x8, x7
	blt	.L16
.L18:
	ldr	s0, [x0]
	ldr	s3, [x0, 4000]
	ldr	s2, [x0, 8000]
	ldr	s1, [x0, 12000]
	add	x0, x0, x13
	ins	v0.s[1], v3.s[0]
	ins	v0.s[2], v2.s[0]
	ins	v0.s[3], v1.s[0]
	neg	v0.4s, v0.4s
	str	q0, [x2], 16
	cmp	x0, x1
	bne	.L18
.L17:
	add	x1, x1, 4
	add	x6, x6, 4
	add	x7, x7, 4000
	cmp	x1, x12
	bne	.L19
	mov	w19, 0
.L20:
	movi	v0.4s, 0
.L21:
	ldr	q1, [x10], 16
	add	v0.4s, v0.4s, v1.4s
	cmp	x3, x10
	bne	.L21
	addv	s0, v0.4s
	add	x3, x3, 4000
	mov	x10, x4
	fmov	w0, s0
	add	w19, w19, w0
	cmp	x3, x12
	beq	.L22
	add	x4, x4, 4000
	b	.L20
.L16:
	ldr	w2, [x0]
	add	x0, x0, 4000
	neg	w2, w2
	str	w2, [x8], 4
	cmp	x1, x0
	beq	.L17
	ldr	w2, [x0]
	add	x0, x0, 4000
	neg	w2, w2
	str	w2, [x8], 4
	cmp	x1, x0
	bne	.L16
	b	.L17
.L22:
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
	.align	4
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
