	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	trsm_optimized
	.type	trsm_optimized, %function
trsm_optimized:
.LFB0:
	.cfi_startproc
	cmp	w0, 0
	ble	.L31
	lsr	w4, w0, 2
	stp	x29, x30, [sp, -96]!
	.cfi_def_cfa_offset 96
	.cfi_offset 29, -96
	.cfi_offset 30, -88
	and	w8, w0, -4
	sub	w4, w4, #1
	add	w16, w8, 1
	add	w17, w8, 2
	mov	x15, x8
	add	x4, x4, 1
	mov	x29, sp
	fmov	v3.4s, 1.0e+0
	mov	w5, w0
	mov	x7, x2
	mov	x13, x1
	lsl	x4, x4, 4
	sxtw	x30, w16
	sbfiz	x11, x16, 2, 32
	sbfiz	x14, x17, 2, 32
	lsl	x8, x8, 2
	sxtw	x18, w15
	sbfiz	x12, x0, 2, 32
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -80
	.cfi_offset 20, -72
	sxtw	x19, w17
	mov	x20, 0
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -64
	.cfi_offset 22, -56
	sub	w22, w0, #1
	sub	w21, w0, #1
	stp	x25, x26, [sp, 64]
	.cfi_offset 25, -32
	.cfi_offset 26, -24
	sub	w26, w0, #2
	fmov	s4, 1.0e+0
	mov	w25, 4096
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -48
	.cfi_offset 24, -40
	mov	x24, 8188
	mov	x23, 4100
	str	x27, [sp, 80]
	.cfi_offset 27, -16
	.p2align 3,,7
.L15:
	cmp	w22, 2
	add	x1, x13, 4
	cset	w10, hi
	add	x0, x7, x12
	cmp	x7, x1
	mov	x2, x7
	ccmp	x0, x13, 0, cc
	mov	x0, 0
	ccmp	w10, 0, 4, ls
	beq	.L5
	ld1r	{v1.4s}, [x13]
	add	x1, x4, x7
	mov	x0, x7
	.p2align 3,,7
.L7:
	ldr	q0, [x0]
	fdiv	v0.4s, v0.4s, v1.4s
	fadd	v0.4s, v0.4s, v3.4s
	str	q0, [x0], 16
	cmp	x0, x1
	bne	.L7
	cmp	w15, w5
	beq	.L6
	ldr	s0, [x7, x8]
	ldr	s1, [x13]
	fdiv	s0, s0, s1
	fadd	s0, s0, s4
	str	s0, [x7, x8]
	cmp	w5, w16
	ble	.L6
	ldr	s0, [x7, x11]
	ldr	s1, [x13]
	fdiv	s0, s0, s1
	fadd	s0, s0, s4
	str	s0, [x7, x11]
	cmp	w5, w17
	ble	.L6
	ldr	s0, [x7, x14]
	ldr	s1, [x13]
	fdiv	s0, s0, s1
	fadd	s0, s0, s4
	str	s0, [x7, x14]
.L6:
	cmp	x20, x21
	beq	.L1
	sub	w9, w26, w20
	add	x7, x7, 4096
	mov	x1, x7
	add	x3, x13, 4096
	mov	x6, 4092
	umaddl	x9, w9, w25, x24
	.p2align 3,,7
.L9:
	add	x27, x1, x12
	add	x0, x3, 4
	cmp	x27, x3
	ccmp	x1, x0, 2, hi
	mov	x0, 0
	ccmp	w10, 0, 4, cs
	beq	.L11
	ld1r	{v2.4s}, [x3]
	mov	x0, 0
	.p2align 3,,7
.L13:
	ldr	q1, [x2, x0]
	ldr	q0, [x1, x0]
	fmls	v0.4s, v2.4s, v1.4s
	str	q0, [x1, x0]
	add	x0, x0, 16
	cmp	x0, x4
	bne	.L13
	cmp	w15, w5
	beq	.L12
	ldr	s1, [x2, x18, lsl 2]
	ldr	s2, [x3]
	ldr	s0, [x1, x8]
	fmsub	s0, s2, s1, s0
	str	s0, [x1, x8]
	cmp	w5, w16
	ble	.L12
	ldr	s1, [x2, x30, lsl 2]
	ldr	s2, [x3]
	ldr	s0, [x1, x11]
	fmsub	s0, s2, s1, s0
	str	s0, [x1, x11]
	cmp	w5, w17
	ble	.L12
	ldr	s1, [x2, x19, lsl 2]
	ldr	s2, [x3]
	ldr	s0, [x1, x14]
	fmsub	s0, s2, s1, s0
	str	s0, [x1, x14]
.L12:
	add	x6, x6, 4096
	add	x1, x1, 4096
	add	x3, x3, 4096
	cmp	x9, x6
	bne	.L9
	add	x20, x20, 1
	add	x13, x13, x23
	b	.L15
	.p2align 2,,3
.L5:
	ldr	s0, [x7, x0, lsl 2]
	ldr	s1, [x13]
	fdiv	s0, s0, s1
	fadd	s0, s0, s4
	str	s0, [x7, x0, lsl 2]
	add	x0, x0, 1
	cmp	w5, w0
	ble	.L6
	ldr	s0, [x7, x0, lsl 2]
	ldr	s1, [x13]
	fdiv	s0, s0, s1
	fadd	s0, s0, s4
	str	s0, [x7, x0, lsl 2]
	add	x0, x0, 1
	cmp	w5, w0
	bgt	.L5
	b	.L6
	.p2align 2,,3
.L11:
	ldr	s1, [x2, x0, lsl 2]
	ldr	s2, [x3]
	ldr	s0, [x1, x0, lsl 2]
	fmsub	s0, s2, s1, s0
	str	s0, [x1, x0, lsl 2]
	add	x0, x0, 1
	cmp	w5, w0
	ble	.L12
	ldr	s1, [x2, x0, lsl 2]
	ldr	s2, [x3]
	ldr	s0, [x1, x0, lsl 2]
	fmsub	s0, s2, s1, s0
	str	s0, [x1, x0, lsl 2]
	add	x0, x0, 1
	cmp	w5, w0
	bgt	.L11
	b	.L12
.L1:
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x25, x26, [sp, 64]
	ldr	x27, [sp, 80]
	ldp	x29, x30, [sp], 96
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 27
	.cfi_restore 25
	.cfi_restore 26
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L31:
	ret
	.cfi_endproc
.LFE0:
	.size	trsm_optimized, .-trsm_optimized
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB1:
	.cfi_startproc
	stp	x29, x30, [sp, -96]!
	.cfi_def_cfa_offset 96
	.cfi_offset 29, -96
	.cfi_offset 30, -88
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	stp	x23, x24, [sp, 48]
	stp	x25, x26, [sp, 64]
	.cfi_offset 19, -80
	.cfi_offset 20, -72
	.cfi_offset 21, -64
	.cfi_offset 22, -56
	.cfi_offset 23, -48
	.cfi_offset 24, -40
	.cfi_offset 25, -32
	.cfi_offset 26, -24
	adrp	x26, A
	stp	x27, x28, [sp, 80]
	.cfi_offset 27, -16
	.cfi_offset 28, -8
	bl	getint
	mov	w20, w0
	sub	w22, w0, #1
	cmp	w0, 0
	ble	.L34
	sub	w24, w0, #1
	adrp	x26, A
	add	x21, x26, :lo12:A
	sub	w22, w0, #1
	add	x23, x21, 4096
	lsl	x24, x24, 12
	add	x25, x23, x24
	.p2align 3,,7
.L36:
	mov	x19, 0
	.p2align 3,,7
.L35:
	bl	getfloat
	str	s0, [x21, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L35
	mov	x21, x23
	cmp	x23, x25
	beq	.L53
	add	x23, x23, 4096
	b	.L36
.L34:
	adrp	x21, B
	add	x21, x21, :lo12:B
	mov	w0, 55
	add	x24, x21, 4096
	bl	_sysy_starttime
	ubfiz	x23, x22, 2, 32
	mov	w0, 4096
	add	x26, x26, :lo12:A
	add	x23, x23, 4
	mov	x27, x21
	umaddl	x22, w22, w0, x24
	mov	w25, 5
.L39:
	cmp	w20, 0
	ble	.L42
	adrp	x0, C
	mov	x19, x21
	add	x28, x0, :lo12:C
	.p2align 3,,7
.L40:
	mov	x1, x28
	mov	x0, x19
	mov	x2, x23
	add	x19, x19, 4096
	bl	memcpy
	add	x28, x28, 4096
	cmp	x19, x22
	bne	.L40
.L42:
	mov	x2, x27
	mov	x1, x26
	mov	w0, w20
	bl	trsm_optimized
	subs	w25, w25, #1
	bne	.L39
	mov	w0, 70
	bl	_sysy_stoptime
	movi	v0.2s, #0
	cmp	w20, 0
	ble	.L44
	.p2align 3,,7
.L43:
	mov	x0, 0
	.p2align 3,,7
.L45:
	ldr	s1, [x21, x0, lsl 2]
	add	x0, x0, 1
	fadd	s0, s0, s1
	cmp	w20, w0
	bgt	.L45
	mov	x21, x24
	cmp	x24, x22
	beq	.L44
	add	x24, x24, 4096
	b	.L43
.L44:
	bl	putfloat
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x25, x26, [sp, 64]
	ldp	x27, x28, [sp, 80]
	ldp	x29, x30, [sp], 96
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 27
	.cfi_restore 28
	.cfi_restore 25
	.cfi_restore 26
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L53:
	.cfi_restore_state
	adrp	x21, C
	add	x21, x21, :lo12:C
	add	x23, x21, 4096
	add	x24, x23, x24
	.p2align 3,,7
.L37:
	mov	x19, 0
	.p2align 3,,7
.L38:
	bl	getfloat
	str	s0, [x21, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L38
	mov	x21, x23
	cmp	x23, x24
	beq	.L34
	add	x23, x23, 4096
	b	.L37
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	C
	.global	B
	.global	A
	.bss
	.align	4
	.type	C, %object
	.size	C, 4194304
C:
	.zero	4194304
	.type	B, %object
	.size	B, 4194304
B:
	.zero	4194304
	.type	A, %object
	.size	A, 4194304
A:
	.zero	4194304
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
