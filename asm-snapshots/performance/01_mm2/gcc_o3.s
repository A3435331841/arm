	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	mm
	.type	mm, %function
mm:
.LFB0:
	.cfi_startproc
	cmp	w0, 0
	ble	.L32
	stp	x29, x30, [sp, -96]!
	.cfi_def_cfa_offset 96
	.cfi_offset 29, -96
	.cfi_offset 30, -88
	mov	x29, sp
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -48
	.cfi_offset 24, -40
	sub	w24, w0, #1
	mov	x23, x3
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -80
	.cfi_offset 20, -72
	mov	w20, w0
	mov	x19, x2
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -64
	.cfi_offset 22, -56
	lsl	x22, x24, 12
	sub	w21, w0, #1
	stp	x25, x26, [sp, 64]
	.cfi_offset 25, -32
	.cfi_offset 26, -24
	add	x26, x3, 4096
	mov	x25, x3
	add	x26, x26, x22
	stp	x27, x28, [sp, 80]
	.cfi_offset 27, -16
	.cfi_offset 28, -8
	mov	x27, x1
	ubfiz	x28, x20, 2, 32
	.p2align 3,,7
.L5:
	mov	x0, x25
	mov	x2, x28
	add	x25, x25, 4096
	mov	w1, 0
	bl	memset
	cmp	x25, x26
	bne	.L5
	lsr	w6, w21, 2
	and	w15, w21, -4
	sub	w6, w6, #1
	add	w17, w15, 2
	add	w30, w15, 3
	add	x6, x6, 1
	add	w18, w15, 1
	add	w10, w15, 1
	add	x9, x27, 4096
	lsl	x11, x24, 2
	add	x9, x9, x22
	mov	x16, x27
	add	x23, x23, 4
	lsl	x6, x6, 4
	sxtw	x18, w18
	sxtw	x22, w17
	sbfiz	x12, x17, 2, 32
	sxtw	x24, w30
	sbfiz	x14, x30, 2, 32
	lsl	x10, x10, 2
	sub	w13, w20, #2
	add	x8, x19, 8
	add	x5, x19, 4
	mov	x19, 0
	.p2align 3,,7
.L4:
	sub	x7, x8, #8
	mov	x1, x23
	mov	x2, x16
	.p2align 3,,7
.L14:
	ldr	w0, [x2]
	cmp	w0, 1
	beq	.L7
	ldr	w25, [x1, -4]
	sub	x3, x1, #4
	ldr	w4, [x8, -8]
	madd	w0, w0, w25, w4
	str	w0, [x1, -4]
	cmp	w20, 1
	beq	.L7
	add	x0, x2, 4
	add	x4, x1, x11
	cmp	x1, x0
	sub	x0, x1, x8
	ccmp	x2, x4, 2, cc
	ccmp	x0, 8, 0, cs
	mov	x0, 1
	ccmp	w13, 2, 0, hi
	bls	.L9
	ld1r	{v2.4s}, [x2]
	mov	x0, 0
	.p2align 3,,7
.L12:
	ldr	q1, [x1, x0]
	ldr	q0, [x5, x0]
	mla	v0.4s, v1.4s, v2.4s
	str	q0, [x1, x0]
	add	x0, x0, 16
	cmp	x0, x6
	bne	.L12
	cmp	w15, w21
	beq	.L7
	ldr	w4, [x7, x18, lsl 2]
	ldr	w25, [x3, x10]
	ldr	w0, [x2]
	madd	w0, w0, w25, w4
	str	w0, [x3, x10]
	cmp	w20, w17
	ble	.L7
	ldr	w4, [x7, x22, lsl 2]
	ldr	w25, [x3, x12]
	ldr	w0, [x2]
	madd	w0, w0, w25, w4
	str	w0, [x3, x12]
	cmp	w20, w30
	ble	.L7
	ldr	w25, [x3, x14]
	ldr	w4, [x7, x24, lsl 2]
	ldr	w0, [x2]
	madd	w0, w0, w25, w4
	str	w0, [x3, x14]
.L7:
	add	x2, x2, 4096
	add	x1, x1, 4096
	cmp	x2, x9
	bne	.L14
	add	x19, x19, 1
	add	x9, x9, 4
	add	x16, x16, 4
	add	x8, x8, 4096
	add	x5, x5, 4096
	cmp	w20, w19
	bgt	.L4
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
	.p2align 2,,3
.L9:
	.cfi_restore_state
	ldr	w25, [x3, x0, lsl 2]
	ldr	w26, [x7, x0, lsl 2]
	ldr	w4, [x2]
	madd	w4, w4, w25, w26
	str	w4, [x3, x0, lsl 2]
	add	x0, x0, 1
	cmp	w20, w0
	ble	.L7
	ldr	w25, [x3, x0, lsl 2]
	ldr	w26, [x7, x0, lsl 2]
	ldr	w4, [x2]
	madd	w4, w4, w25, w26
	str	w4, [x3, x0, lsl 2]
	add	x0, x0, 1
	cmp	w20, w0
	bgt	.L9
	b	.L7
.L32:
	.cfi_def_cfa_offset 0
	.cfi_restore 19
	.cfi_restore 20
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 25
	.cfi_restore 26
	.cfi_restore 27
	.cfi_restore 28
	.cfi_restore 29
	.cfi_restore 30
	ret
	.cfi_endproc
.LFE0:
	.size	mm, .-mm
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB1:
	.cfi_startproc
	stp	x29, x30, [sp, -80]!
	.cfi_def_cfa_offset 80
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	stp	x23, x24, [sp, 48]
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	bl	getint
	adrp	x24, B
	mov	w20, w0
	adrp	x23, A
	cmp	w0, 0
	ble	.L35
	str	x25, [sp, 64]
	.cfi_offset 25, -16
	sub	w25, w0, #1
	adrp	x23, A
	add	x21, x23, :lo12:A
	add	x22, x21, 4096
	lsl	x25, x25, 12
	add	x24, x22, x25
	.p2align 3,,7
.L37:
	mov	x19, 0
	.p2align 3,,7
.L36:
	bl	getint
	str	w0, [x21, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L36
	mov	x21, x22
	cmp	x22, x24
	beq	.L54
	add	x22, x22, 4096
	b	.L37
	.p2align 2,,3
.L57:
	ldr	x25, [sp, 64]
	.cfi_restore 25
.L35:
	adrp	x22, C
	add	x23, x23, :lo12:A
	add	x19, x24, :lo12:B
	add	x22, x22, :lo12:C
	mov	w21, 5
	mov	w0, 65
	bl	_sysy_starttime
.L40:
	mov	x3, x22
	mov	x2, x19
	mov	x1, x23
	mov	w0, w20
	bl	mm
	mov	x3, x19
	mov	x2, x22
	mov	x1, x23
	mov	w0, w20
	bl	mm
	subs	w21, w21, #1
	bne	.L40
	cmp	w20, 0
	ble	.L47
	lsr	w6, w20, 2
	add	x5, x24, :lo12:B
	sub	w6, w6, #1
	sub	w9, w20, #1
	add	x6, x6, 1
	and	w7, w20, -4
	mov	x2, x19
	mov	w3, 0
	lsl	x6, x6, 4
	mov	w19, 0
	.p2align 3,,7
.L42:
	cmp	w9, 2
	bls	.L48
	movi	v0.4s, 0
	add	x1, x6, x2
	mov	x0, x2
	.p2align 3,,7
.L44:
	ldr	q1, [x0], 16
	add	v0.4s, v0.4s, v1.4s
	cmp	x0, x1
	bne	.L44
	addv	s0, v0.4s
	fmov	w0, s0
	add	w19, w19, w0
	mov	w0, w7
	cmp	w7, w20
	beq	.L43
.L46:
	sbfiz	x4, x3, 10, 32
	add	w1, w0, 1
	add	x8, x4, w0, sxtw
	ldr	w8, [x5, x8, lsl 2]
	add	w19, w19, w8
	cmp	w1, w20
	bge	.L43
	add	x1, x4, w1, sxtw
	add	w0, w0, 2
	ldr	w1, [x5, x1, lsl 2]
	add	w19, w19, w1
	cmp	w20, w0
	ble	.L43
	add	x0, x4, w0, sxtw
	ldr	w0, [x5, x0, lsl 2]
	add	w19, w19, w0
.L43:
	add	w3, w3, 1
	add	x2, x2, 4096
	cmp	w20, w3
	bne	.L42
.L41:
	mov	w0, 84
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x29, x30, [sp], 80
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
.L54:
	.cfi_def_cfa_offset 80
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	.cfi_offset 25, -16
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	adrp	x24, B
	add	x21, x24, :lo12:B
	add	x22, x21, 4096
	add	x25, x22, x25
	.p2align 3,,7
.L38:
	mov	x19, 0
	.p2align 3,,7
.L39:
	bl	getint
	str	w0, [x21, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L39
	mov	x21, x22
	cmp	x22, x25
	beq	.L57
	add	x22, x22, 4096
	b	.L38
	.p2align 2,,3
.L48:
	.cfi_restore 25
	mov	w0, 0
	b	.L46
.L47:
	mov	w19, 0
	b	.L41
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
