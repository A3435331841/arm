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
	stp	x29, x30, [sp, -80]!
	.cfi_def_cfa_offset 80
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	bl	getint
	mov	w21, w0
	bl	getint
	mov	w19, w0
	cmp	w21, 0
	ble	.L2
	stp	x23, x24, [sp, 48]
	.cfi_offset 24, -24
	.cfi_offset 23, -32
	asr	w23, w21, 1
	stp	x25, x26, [sp, 64]
	.cfi_offset 26, -8
	.cfi_offset 25, -16
	cbz	w23, .L47
	cmp	w23, w21
	adrp	x24, A
	csel	w25, w23, w21, le
	add	x22, x24, :lo12:A
	mov	w20, 0
	.p2align 3,,7
.L4:
	mov	x0, x22
	add	w20, w20, 1
	bl	getarray
	add	x22, x22, 4096
	cmp	w25, w20
	bgt	.L4
	cmp	w23, w21
	csel	w2, w23, w21, le
	cmp	w2, 0
	csinc	w3, w2, wzr, gt
	cmp	w2, 3
	ble	.L80
	adrp	x0, .LC0
	lsr	w1, w3, 2
	movi	v3.4s, 0x4
	movi	v2.4s, 0x1
	ldr	q1, [x0, #:lo12:.LC0]
	mov	w0, 0
.L6:
	mov	v0.16b, v1.16b
	add	w0, w0, 1
	add	v1.4s, v1.4s, v3.4s
	add	v0.4s, v0.4s, v2.4s
	cmp	w1, w0
	bne	.L6
	umov	w22, v0.s[3]
	and	w0, w3, -4
	tst	x3, 3
	beq	.L7
.L45:
	add	w22, w0, 1
	cmp	w2, w22
	ble	.L7
	add	w22, w0, 2
	cmp	w2, w22
	ble	.L7
	add	w22, w0, 3
.L7:
	cmp	w21, w22
	ble	.L81
.L3:
	sbfiz	x25, x22, 12, 32
	adrp	x20, B
	add	x0, x20, :lo12:B
	add	x25, x25, x0
	.p2align 3,,7
.L8:
	mov	x0, x25
	add	w22, w22, 1
	bl	getarray
	add	x25, x25, 4096
	cmp	w21, w22
	bgt	.L8
	mov	w0, 25
	bl	_sysy_starttime
	cbnz	w23, .L44
	mov	w22, 0
.L16:
	sbfiz	x3, x22, 12, 32
	add	x0, x24, :lo12:A
	add	x3, x3, x0
	sxtw	x25, w21
	sbfiz	x26, x21, 2, 32
	.p2align 3,,7
.L11:
	mov	x0, x3
	mov	x2, x26
	mov	w1, 255
	add	w22, w22, 1
	bl	memset
	add	x3, x0, 4096
	cmp	w21, w22
	bgt	.L11
	cbz	w23, .L18
.L17:
	cmp	w23, w21
	lsl	x25, x25, 2
	csel	w23, w23, w21, le
	add	x3, x20, :lo12:B
	mov	w22, 0
	.p2align 3,,7
.L19:
	mov	x0, x3
	mov	x2, x25
	mov	w1, 255
	add	w22, w22, 1
	bl	memset
	add	x3, x0, 4096
	cmp	w22, w23
	blt	.L19
.L18:
	lsr	w4, w21, 2
	add	x9, x24, :lo12:A
	sub	w4, w4, #1
	add	x1, x20, :lo12:B
	add	x4, x4, 1
	adrp	x16, C
	sub	w7, w21, #1
	add	x6, x16, :lo12:C
	mov	x3, x9
	lsl	x4, x4, 4
	mov	x2, x6
	mov	x15, x6
	mov	x14, x1
	and	w10, w21, -4
	mov	w8, 0
	cmp	w7, 2
	bls	.L50
	.p2align 3,,7
.L82:
	mov	x0, 0
	.p2align 3,,7
.L22:
	ldr	q2, [x1, x0]
	ldr	q0, [x3, x0]
	shl	v1.4s, v2.4s, 1
	shl	v0.4s, v0.4s, 1
	add	v1.4s, v1.4s, v2.4s
	add	v0.4s, v0.4s, v1.4s
	str	q0, [x2, x0]
	add	x0, x0, 16
	cmp	x0, x4
	bne	.L22
	mov	w0, w10
	cmp	w21, w10
	beq	.L21
.L25:
	sbfiz	x17, x8, 10, 32
	add	w5, w0, 1
	add	x12, x17, w0, sxtw
	ldr	w11, [x14, x12, lsl 2]
	ldr	w13, [x9, x12, lsl 2]
	add	w11, w11, w11, lsl 1
	add	w11, w11, w13, lsl 1
	str	w11, [x15, x12, lsl 2]
	cmp	w5, w21
	bge	.L21
	add	x5, x17, w5, sxtw
	add	w0, w0, 2
	ldr	w11, [x14, x5, lsl 2]
	ldr	w12, [x9, x5, lsl 2]
	add	w11, w11, w11, lsl 1
	add	w11, w11, w12, lsl 1
	str	w11, [x15, x5, lsl 2]
	cmp	w21, w0
	ble	.L21
	add	x0, x17, w0, sxtw
	ldr	w5, [x14, x0, lsl 2]
	ldr	w11, [x9, x0, lsl 2]
	add	w5, w5, w5, lsl 1
	add	w5, w5, w11, lsl 1
	str	w5, [x15, x0, lsl 2]
.L21:
	add	w5, w8, 1
	add	x3, x3, 4096
	add	x1, x1, 4096
	add	x2, x2, 4096
	cmp	w21, w5
	beq	.L49
	mov	w8, w5
	cmp	w7, 2
	bhi	.L82
.L50:
	mov	w0, 0
	b	.L25
.L81:
	mov	w0, 25
	adrp	x20, B
	bl	_sysy_starttime
.L44:
	cmp	w23, w21
	csel	w2, w23, w21, le
	cmp	w2, 0
	csinc	w3, w2, wzr, gt
	cmp	w2, 3
	ble	.L48
	adrp	x0, .LC0
	lsr	w1, w3, 2
	movi	v3.4s, 0x4
	movi	v2.4s, 0x1
	ldr	q1, [x0, #:lo12:.LC0]
	mov	w0, 0
.L15:
	mov	v0.16b, v1.16b
	add	w0, w0, 1
	add	v1.4s, v1.4s, v3.4s
	add	v0.4s, v0.4s, v2.4s
	cmp	w1, w0
	bne	.L15
	umov	w22, v0.s[3]
	and	w0, w3, -4
	tst	x3, 3
	beq	.L10
.L13:
	add	w22, w0, 1
	cmp	w2, w22
	ble	.L10
	add	w22, w0, 2
	cmp	w2, w22
	ble	.L10
	add	w22, w0, 3
.L10:
	sxtw	x25, w21
	cmp	w21, w22
	bgt	.L16
	b	.L17
.L47:
	mov	w22, 0
	adrp	x24, A
	b	.L3
.L49:
	adrp	x0, .LC1
	mov	w12, 43691
	movi	v3.4s, 0x7
	add	x2, x16, :lo12:C
	ldr	q2, [x0, #:lo12:.LC1]
	mov	x3, x6
	mov	w11, 0
	movk	w12, 0xaaaa, lsl 16
	cmp	w7, 2
	bls	.L52
	.p2align 3,,7
.L84:
	add	x1, x3, x4
	mov	x0, x3
	.p2align 3,,7
.L27:
	mov	v0.16b, v3.16b
	ldr	q1, [x0]
	mla	v0.4s, v1.4s, v1.4s
	smull	v1.2d, v0.2s, v2.2s
	smull2	v0.2d, v0.4s, v2.4s
	uzp2	v0.4s, v1.4s, v0.4s
	str	q0, [x0], 16
	cmp	x0, x1
	bne	.L27
	mov	w1, w10
	cmp	w21, w10
	beq	.L26
.L30:
	sbfiz	x14, x11, 10, 32
	add	w13, w1, 1
	add	x15, x14, w1, sxtw
	ldr	w0, [x2, x15, lsl 2]
	mul	w0, w0, w0
	add	w0, w0, 7
	umull	x0, w0, w12
	lsr	x0, x0, 33
	str	w0, [x2, x15, lsl 2]
	cmp	w1, w8
	bge	.L26
	add	x13, x14, w13, sxtw
	add	w1, w1, 2
	ldr	w0, [x2, x13, lsl 2]
	mul	w0, w0, w0
	add	w0, w0, 7
	umull	x0, w0, w12
	lsr	x0, x0, 33
	str	w0, [x2, x13, lsl 2]
	cmp	w1, w5
	bge	.L26
	add	x1, x14, w1, sxtw
	ldr	w0, [x2, x1, lsl 2]
	mul	w0, w0, w0
	add	w0, w0, 7
	umull	x0, w0, w12
	lsr	x0, x0, 33
	str	w0, [x2, x1, lsl 2]
.L26:
	add	x3, x3, 4096
	add	w0, w11, 1
	cmp	w8, w11
	beq	.L83
	mov	w11, w0
	cmp	w7, 2
	bhi	.L84
.L52:
	mov	w1, 0
	b	.L30
.L83:
	add	x8, x9, 4
	ubfiz	x10, x21, 12, 32
	add	x8, x8, w7, uxtw 2
	mov	x7, 0
	.p2align 3,,7
.L29:
	mov	x4, x9
	.p2align 3,,7
.L34:
	mov	x0, 0
	mov	w1, 0
	.p2align 3,,7
.L31:
	lsl	x3, x0, 12
	ldr	w2, [x6, x0, lsl 2]
	add	x0, x0, 1
	ldr	w3, [x4, x3]
	madd	w1, w3, w2, w1
	cmp	w5, w0
	bgt	.L31
	str	w1, [x4, x7]
	add	x4, x4, 4
	cmp	x4, x8
	bne	.L34
	add	x7, x7, 4096
	add	x6, x6, 4096
	cmp	x7, x10
	bne	.L29
	ldp	x23, x24, [sp, 48]
	.cfi_restore 24
	.cfi_restore 23
	ldp	x25, x26, [sp, 64]
	.cfi_restore 26
	.cfi_restore 25
.L33:
	cmp	w19, 0
	ble	.L53
	lsr	w9, w21, 2
	adrp	x11, A
	sub	w9, w9, #1
	add	x6, x11, :lo12:A
	add	x9, x9, 1
	sub	w8, w21, #1
	and	w7, w21, -4
	mov	w10, 0
	lsl	x9, x9, 4
	mov	w20, 0
	.p2align 3,,7
.L36:
	cmp	w21, 0
	ble	.L40
	add	x2, x11, :lo12:A
	mov	w3, 0
	.p2align 3,,7
.L42:
	cmp	w8, 2
	bls	.L54
	movi	v0.4s, 0
	add	x1, x9, x2
	mov	x0, x2
	.p2align 3,,7
.L38:
	ldr	q1, [x0], 16
	mla	v0.4s, v1.4s, v1.4s
	cmp	x1, x0
	bne	.L38
	addv	s0, v0.4s
	fmov	w0, s0
	add	w20, w20, w0
	mov	w0, w7
	cmp	w21, w7
	beq	.L37
.L41:
	sbfiz	x4, x3, 10, 32
	add	w1, w0, 1
	add	x5, x4, w0, sxtw
	ldr	w5, [x6, x5, lsl 2]
	madd	w20, w5, w5, w20
	cmp	w21, w1
	ble	.L37
	add	x1, x4, w1, sxtw
	add	w0, w0, 2
	ldr	w1, [x6, x1, lsl 2]
	madd	w20, w1, w1, w20
	cmp	w21, w0
	ble	.L37
	add	x0, x4, w0, sxtw
	ldr	w0, [x6, x0, lsl 2]
	madd	w20, w0, w0, w20
.L37:
	add	w3, w3, 1
	add	x2, x2, 4096
	cmp	w21, w3
	bne	.L42
.L40:
	add	w10, w10, 1
	cmp	w19, w10
	bne	.L36
.L35:
	mov	w0, 105
	bl	_sysy_stoptime
	mov	w0, w20
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 80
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
.L54:
	.cfi_restore_state
	mov	w0, 0
	b	.L41
.L53:
	mov	w20, 0
	b	.L35
.L2:
	mov	w0, 25
	bl	_sysy_starttime
	b	.L33
.L48:
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	.cfi_offset 25, -16
	.cfi_offset 26, -8
	mov	w0, 0
	b	.L13
.L80:
	mov	w0, 0
	b	.L45
	.cfi_endproc
.LFE0:
	.size	main, .-main
	.global	C
	.global	B
	.global	A
	.section	.rodata.cst16,"aM",@progbits,16
	.align	4
.LC0:
	.word	0
	.word	1
	.word	2
	.word	3
	.align	4
.LC1:
	.word	1431655766
	.word	1431655766
	.word	1431655766
	.word	1431655766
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
