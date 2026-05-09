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
	mov	w4, w0
	mov	x7, x1
	cmp	w0, 0
	ble	.L1
	mov	x3, x2
	add	x5, x1, 4096
	sub	w11, w0, #1
	mov	w9, 0
	fmov	s3, 1.0e+0
	mov	x10, 4100
	.p2align 3,,7
.L7:
	mov	x0, 0
	.p2align 3,,7
.L4:
	ldr	s0, [x3, x0, lsl 2]
	ldr	s1, [x7]
	fdiv	s0, s0, s1
	fadd	s0, s0, s3
	str	s0, [x3, x0, lsl 2]
	add	x0, x0, 1
	cmp	w4, w0
	bgt	.L4
	add	w9, w9, 1
	cmp	w4, w9
	beq	.L1
	sub	w6, w11, w9
	add	x8, x3, 4096
	add	x6, x6, 1
	mov	x2, 0
	lsl	x6, x6, 12
	.p2align 3,,7
.L5:
	add	x1, x8, x2
	mov	x0, 0
	.p2align 3,,7
.L6:
	ldr	s1, [x3, x0, lsl 2]
	ldr	s2, [x5, x2]
	ldr	s0, [x1, x0, lsl 2]
	fmsub	s0, s2, s1, s0
	str	s0, [x1, x0, lsl 2]
	add	x0, x0, 1
	cmp	w4, w0
	bgt	.L6
	add	x2, x2, 4096
	cmp	x6, x2
	bne	.L5
	add	x5, x5, x10
	add	x7, x7, x10
	mov	x3, x8
	b	.L7
.L1:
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
	ble	.L14
	sub	w24, w0, #1
	adrp	x26, A
	add	x21, x26, :lo12:A
	sub	w22, w0, #1
	add	x23, x21, 4096
	lsl	x24, x24, 12
	add	x25, x23, x24
	.p2align 3,,7
.L16:
	mov	x19, 0
	.p2align 3,,7
.L15:
	bl	getfloat
	str	s0, [x21, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L15
	mov	x21, x23
	cmp	x23, x25
	beq	.L33
	add	x23, x23, 4096
	b	.L16
.L14:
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
.L19:
	cmp	w20, 0
	ble	.L22
	adrp	x0, C
	mov	x19, x21
	add	x28, x0, :lo12:C
	.p2align 3,,7
.L20:
	mov	x1, x28
	mov	x0, x19
	mov	x2, x23
	add	x19, x19, 4096
	bl	memcpy
	add	x28, x28, 4096
	cmp	x19, x22
	bne	.L20
.L22:
	mov	x2, x27
	mov	x1, x26
	mov	w0, w20
	bl	trsm_optimized
	subs	w25, w25, #1
	bne	.L19
	mov	w0, 70
	bl	_sysy_stoptime
	movi	v0.2s, #0
	cmp	w20, 0
	ble	.L24
	.p2align 3,,7
.L23:
	mov	x0, 0
	.p2align 3,,7
.L25:
	ldr	s1, [x21, x0, lsl 2]
	add	x0, x0, 1
	fadd	s0, s0, s1
	cmp	w20, w0
	bgt	.L25
	mov	x21, x24
	cmp	x24, x22
	beq	.L24
	add	x24, x24, 4096
	b	.L23
.L24:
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
.L33:
	.cfi_restore_state
	adrp	x21, C
	add	x21, x21, :lo12:C
	add	x23, x21, 4096
	add	x24, x23, x24
	.p2align 3,,7
.L17:
	mov	x19, 0
	.p2align 3,,7
.L18:
	bl	getfloat
	str	s0, [x21, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L18
	mov	x21, x23
	cmp	x23, x24
	beq	.L14
	add	x23, x23, 4096
	b	.L17
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	C
	.global	B
	.global	A
	.bss
	.align	3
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
