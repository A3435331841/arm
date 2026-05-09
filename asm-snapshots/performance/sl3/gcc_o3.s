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
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	bl	getint
	mov	w20, w0
	bl	getint
	mov	w19, w0
	mov	w0, 13
	bl	_sysy_starttime
	sub	w11, w20, #1
	adrp	x30, x
	cmp	w20, 0
	ble	.L2
	lsr	w7, w20, 2
	adrp	x9, y
	sub	w7, w7, #1
	add	x9, x9, :lo12:y
	adrp	x30, x
	add	x10, x30, :lo12:x
	lsl	x7, x7, 4
	mov	x13, 32320
	movi	v1.4s, 0x1
	mov	x12, 63744
	movi	v0.4s, 0
	mov	x6, x9
	add	x7, x7, 16
	mov	x5, x10
	sub	w11, w20, #1
	and	w3, w20, -4
	mov	w8, 0
	movk	x13, 0x5, lsl 16
	mov	w4, 1
	movk	x12, 0x15, lsl 16
	.p2align 3,,7
.L3:
	sxtw	x18, w8
	mov	x15, x10
	add	x1, x7, x15
	mov	x0, x15
	mov	w2, 0
	mul	x18, x18, x13
	cmp	w11, 2
	bls	.L34
	.p2align 3,,7
.L13:
	str	q1, [x0], 16
	cmp	x0, x1
	bne	.L13
	mov	w0, w3
	cmp	w3, w20
	beq	.L14
.L9:
	sbfiz	x14, x2, 2, 32
	add	w16, w0, 1
	add	x14, x14, w2, sxtw
	lsl	x1, x14, 4
	sub	x1, x1, x14
	add	x1, x18, x1, lsl 3
	add	x14, x1, w0, sxtw
	str	w4, [x5, x14, lsl 2]
	cmp	w20, w16
	ble	.L14
	add	x16, x1, w16, sxtw
	add	w0, w0, 2
	str	w4, [x5, x16, lsl 2]
	cmp	w20, w0
	ble	.L14
	add	x0, x1, w0, sxtw
	str	w4, [x5, x0, lsl 2]
.L14:
	add	w17, w2, 1
	add	x15, x15, 2400
	cmp	w20, w17
	beq	.L35
	mov	w2, w17
	add	x1, x7, x15
	mov	x0, x15
	cmp	w11, 2
	bhi	.L13
.L34:
	mov	w0, 0
	b	.L9
	.p2align 2,,3
.L35:
	sxtw	x18, w8
	mov	x16, x9
	mov	w15, 0
	mul	x18, x18, x13
	cmp	w11, 2
	bls	.L21
	.p2align 3,,7
.L36:
	add	x1, x7, x16
	mov	x0, x16
	.p2align 3,,7
.L5:
	str	q0, [x0], 16
	cmp	x0, x1
	bne	.L5
	mov	w0, w3
	cmp	w3, w20
	beq	.L4
.L8:
	sbfiz	x14, x15, 2, 32
	add	w21, w0, 1
	add	x14, x14, w15, sxtw
	lsl	x1, x14, 4
	sub	x1, x1, x14
	add	x1, x18, x1, lsl 3
	add	x14, x1, w0, sxtw
	str	wzr, [x6, x14, lsl 2]
	cmp	w0, w2
	bge	.L4
	add	x21, x1, w21, sxtw
	add	w0, w0, 2
	str	wzr, [x6, x21, lsl 2]
	cmp	w17, w0
	ble	.L4
	add	x0, x1, w0, sxtw
	str	wzr, [x6, x0, lsl 2]
.L4:
	add	x16, x16, 2400
	add	w0, w15, 1
	cmp	w15, w2
	beq	.L7
	mov	w15, w0
	cmp	w11, 2
	bhi	.L36
.L21:
	mov	w0, 0
	b	.L8
	.p2align 2,,3
.L7:
	add	x9, x9, x12
	add	x10, x10, x12
	add	w0, w8, 1
	cmp	w8, w15
	beq	.L2
	mov	w8, w0
	b	.L3
.L2:
	cmp	w11, 1
	ble	.L24
	sub	w15, w20, #3
	mov	x21, -63744
	mov	x2, -61952
	movk	x21, 0xffea, lsl 16
	movk	x2, 0xffd4, lsl 16
	mov	x1, -2400
	mov	x0, -4800
	add	x18, x30, :lo12:x
	mov	x12, x21
	sub	x18, x18, #1437696
	madd	x21, x15, x21, x2
	mov	x14, 61952
	madd	x15, x15, x1, x0
	mov	x16, 616
	mov	x17, 63744
	mov	x22, x12
	sub	x18, x18, #2308
	movk	x14, 0x2b, lsl 16
	mov	x13, 0
	movk	x16, 0x16, lsl 16
	movk	x17, 0x15, lsl 16
	stp	x23, x24, [sp, 48]
	.cfi_offset 24, -8
	.cfi_offset 23, -16
	.p2align 3,,7
.L16:
	sub	x8, x18, x12
	mov	x10, 4800
	mov	x5, -2400
	mov	x9, 0
	.p2align 3,,7
.L20:
	add	x0, x8, 1441792
	add	x1, x8, x16
	mov	x2, 1
	ldr	w3, [x0, 612]
	.p2align 3,,7
.L17:
	add	x4, x1, x12
	add	x23, x9, x1
	add	x24, x10, x1
	ldr	w7, [x1, 4]
	ldr	w6, [x8, x2, lsl 2]
	add	x2, x2, 1
	ldr	w0, [x4, x13]
	ldr	w4, [x4, x14]
	ldr	w23, [x23, x5]
	add	w0, w0, w4
	ldr	w4, [x24, x5]
	add	w0, w0, w23
	add	w0, w0, w4
	add	w0, w0, w3
	add	w0, w0, w7
	add	w0, w0, w6
	sdiv	w3, w0, w19
	str	w3, [x1], 4
	cmp	w11, w2
	bgt	.L17
	sub	x5, x5, #2400
	add	x9, x9, 2400
	add	x10, x10, 2400
	add	x8, x8, 2400
	cmp	x5, x15
	bne	.L20
	add	x12, x12, x22
	add	x13, x13, x17
	add	x14, x14, x17
	cmp	x12, x21
	bne	.L16
	ldp	x23, x24, [sp, 48]
	.cfi_restore 24
	.cfi_restore 23
	sub	w22, w20, #2
.L15:
	add	x19, x30, :lo12:x
	mov	w0, 53
	bl	_sysy_stoptime
	mov	w21, 608
	mov	x1, x19
	mov	w0, w20
	bl	putarray
	movk	w21, 0x16, lsl 16
	add	w1, w20, w20, lsr 31
	mov	w0, w20
	asr	w1, w1, 1
	smaddl	x1, w1, w21, x19
	bl	putarray
	smaddl	x1, w22, w21, x19
	mov	w0, w20
	bl	putarray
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
.L24:
	.cfi_restore_state
	mov	w22, 0
	b	.L15
	.cfi_endproc
.LFE0:
	.size	main, .-main
	.global	y
	.global	x
	.bss
	.align	4
	.type	y, %object
	.size	y, 864000000
y:
	.zero	864000000
	.type	x, %object
	.size	x, 864000000
x:
	.zero	864000000
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
