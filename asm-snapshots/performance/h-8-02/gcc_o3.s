	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	kernel_nussinov
	.type	kernel_nussinov, %function
kernel_nussinov:
.LFB0:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	w12, w0
	mov	x16, x2
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	subs	w20, w0, #1
	bmi	.L7
	mov	w11, 5600
	mov	w19, 1400
	mov	x30, x1
	sxtw	x18, w20
	smaddl	x11, w20, w11, x2
	mov	w13, w0
	smull	x19, w20, w19
	mov	x8, 5600
	sub	x11, x11, #4
	stp	x21, x22, [sp, 32]
	.cfi_offset 22, -8
	.cfi_offset 21, -16
	mov	x22, 5604
	mov	x21, -5600
	.p2align 3,,7
.L6:
	cmp	w12, w13
	ble	.L32
	sxtw	x14, w13
	add	x9, x19, 2800
	add	x9, x9, x14
	sub	w17, w13, #1
	mov	x6, x14
	mov	w10, w17
	add	x9, x16, x9, lsl 2
	add	x5, x11, 4
	add	x15, x11, x22
	b	.L16
	.p2align 2,,3
.L10:
	add	x6, x6, 1
	add	x9, x9, 4
	add	w10, w10, 1
	cmp	w12, w6
	ble	.L17
	.p2align 3,,7
.L16:
	ldr	w3, [x5, x6, lsl 2]
	ldr	w0, [x11, x6, lsl 2]
	cmp	w3, w0
	bge	.L8
	mov	w3, w0
	str	w0, [x5, x6, lsl 2]
.L8:
	ldr	w0, [x15, x6, lsl 2]
	cmp	w0, w3
	ble	.L9
	lsl	w3, w0, 1
	str	w3, [x5, x6, lsl 2]
.L9:
	mov	w7, w6
	cmp	w6, 0
	ble	.L10
	ldr	w1, [x15, w10, sxtw 2]
	cmp	w10, w17
	ble	.L11
	ldr	w0, [x30, x6, lsl 2]
	ldr	w2, [x30, x18, lsl 2]
	add	w0, w0, w2
	cmp	w0, 3
	csel	w0, w0, wzr, eq
	add	w0, w0, w1
	cmp	w0, w3
	ble	.L13
	mov	w3, w0
	str	w0, [x5, x6, lsl 2]
.L13:
	cmp	w13, w7
	bge	.L10
	mov	x2, x9
	mov	x1, x14
	.p2align 3,,7
.L15:
	ldr	w4, [x5, x1, lsl 2]
	add	x1, x1, 1
	ldr	w0, [x2]
	add	x2, x2, x8
	add	w0, w4, w0
	cmp	w0, w3
	ble	.L14
	add	w3, w0, w4
	str	w3, [x5, x6, lsl 2]
.L14:
	cmp	w7, w1
	bgt	.L15
	add	x6, x6, 1
	add	x9, x9, 4
	add	w10, w10, 1
	cmp	w12, w6
	bgt	.L16
.L17:
	sub	x18, x18, #1
	mov	w13, w17
	sub	x19, x19, #1400
	add	x11, x11, x21
	cbnz	w17, .L6
.L33:
	ldp	x21, x22, [sp, 32]
	.cfi_restore 22
	.cfi_restore 21
.L7:
	cmp	w12, 0
	ble	.L1
	mov	x10, 5600
	lsr	w8, w12, 2
	add	x9, x16, x10
	sub	w8, w8, #1
	adrp	x0, .LC0
	add	x8, x8, 1
	movi	v5.4s, 0xb
	mov	w6, 41705
	umaddl	x9, w20, w10, x9
	and	w7, w12, -4
	ldr	q2, [x0, #:lo12:.LC0]
	lsl	x8, x8, 4
	movk	w6, 0x2e8b, lsl 16
	mov	w5, 11
	.p2align 3,,7
.L4:
	cmp	w20, 2
	bls	.L22
	add	x1, x8, x16
	mov	x0, x16
	.p2align 3,,7
.L19:
	ldr	q1, [x0]
	smull	v0.2d, v1.2s, v2.2s
	smull2	v4.2d, v1.4s, v2.4s
	sshr	v3.4s, v1.4s, 31
	uzp2	v0.4s, v0.4s, v4.4s
	sshr	v0.4s, v0.4s, 1
	sub	v0.4s, v0.4s, v3.4s
	mls	v1.4s, v0.4s, v5.4s
	str	q1, [x0], 16
	cmp	x0, x1
	bne	.L19
	mov	w1, w7
	cmp	w7, w12
	beq	.L18
.L21:
	sxtw	x11, w1
	add	w3, w1, 1
	add	x2, x16, w1, sxtw 2
	ldr	w4, [x16, x11, lsl 2]
	smull	x0, w4, w6
	asr	x0, x0, 33
	sub	w0, w0, w4, asr 31
	msub	w0, w0, w5, w4
	str	w0, [x16, x11, lsl 2]
	cmp	w3, w12
	bge	.L18
	ldr	w3, [x2, 4]
	add	w1, w1, 2
	smull	x0, w3, w6
	asr	x0, x0, 33
	sub	w0, w0, w3, asr 31
	msub	w0, w0, w5, w3
	str	w0, [x2, 4]
	cmp	w1, w12
	bge	.L18
	ldr	w1, [x2, 8]
	smull	x0, w1, w6
	asr	x0, x0, 33
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w5, w1
	str	w0, [x2, 8]
.L18:
	add	x16, x16, x10
	cmp	x16, x9
	bne	.L4
.L1:
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L11:
	.cfi_def_cfa_offset 48
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	.cfi_offset 21, -16
	.cfi_offset 22, -8
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	cmp	w1, w3
	ble	.L13
	mov	w3, w1
	str	w1, [x5, x6, lsl 2]
	b	.L13
.L32:
	sub	w17, w13, #1
	sub	x18, x18, #1
	mov	w13, w17
	sub	x19, x19, #1400
	add	x11, x11, x21
	cbnz	w17, .L6
	b	.L33
.L22:
	.cfi_restore 21
	.cfi_restore 22
	mov	w1, 0
	b	.L21
	.cfi_endproc
.LFE0:
	.size	kernel_nussinov, .-kernel_nussinov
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
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	adrp	x20, seq
	add	x20, x20, :lo12:seq
	mov	x0, x20
	adrp	x19, table
	add	x19, x19, :lo12:table
	str	x21, [sp, 32]
	.cfi_offset 21, -16
	bl	getarray
	adrp	x21, .LANCHOR0
	mov	x0, x19
	bl	getarray
	mov	w0, 79
	bl	_sysy_starttime
	ldr	w0, [x21, #:lo12:.LANCHOR0]
	mov	x2, x19
	mov	x1, x20
	bl	kernel_nussinov
	mov	w0, 81
	bl	_sysy_stoptime
	ldr	w0, [x21, #:lo12:.LANCHOR0]
	mov	x1, x19
	mul	w0, w0, w0
	bl	putarray
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldr	x21, [sp, 32]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	table
	.global	seq
	.global	n
	.section	.rodata.cst16,"aM",@progbits,16
	.align	4
.LC0:
	.word	780903145
	.word	780903145
	.word	780903145
	.word	780903145
	.data
	.align	2
	.set	.LANCHOR0,. + 0
	.type	n, %object
	.size	n, 4
n:
	.word	1400
	.bss
	.align	4
	.type	table, %object
	.size	table, 7840000
table:
	.zero	7840000
	.type	seq, %object
	.size	seq, 5600
seq:
	.zero	5600
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
