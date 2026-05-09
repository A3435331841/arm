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
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	w12, w0
	mov	x11, x2
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -16
	.cfi_offset 20, -8
	subs	w19, w0, #1
	bmi	.L7
	mov	w4, 5600
	mov	w30, 1400
	mov	x18, x1
	sxtw	x17, w19
	smaddl	x4, w19, w4, x2
	mov	w13, w0
	smull	x30, w19, w30
	mov	x8, 5600
	mov	x20, -5600
	.p2align 3,,7
.L6:
	cmp	w12, w13
	ble	.L31
	sxtw	x14, w13
	add	x9, x30, 2800
	add	x9, x9, x14
	mov	x5, x14
	add	x15, x4, x8
	mov	w10, w17
	add	x9, x11, x9, lsl 2
	sub	w16, w13, #1
	.p2align 3,,7
.L14:
	ldr	w0, [x4, x5, lsl 2]
	mov	w7, w5
	cmp	w5, 0
	ble	.L8
	sxtw	x2, w10
	ldr	w1, [x4, x2, lsl 2]
	cmp	w1, w0
	ble	.L9
	mov	w0, w1
	str	w1, [x4, x5, lsl 2]
.L9:
	ldr	w1, [x15, x5, lsl 2]
	cmp	w0, w1
	bge	.L20
	lsl	w1, w1, 1
	str	w1, [x4, x5, lsl 2]
.L20:
	ldr	w1, [x15, x2, lsl 2]
	ldr	w2, [x4, x5, lsl 2]
	cmp	w10, w16
	ble	.L10
	ldr	w0, [x18, x17, lsl 2]
	ldr	w3, [x18, x5, lsl 2]
	add	w0, w0, w3
	cmp	w0, 3
	csel	w0, w0, wzr, eq
	add	w0, w0, w1
	cmp	w0, w2
	ble	.L12
	str	w0, [x4, x5, lsl 2]
.L12:
	cmp	w7, w13
	ble	.L17
	mov	x3, x9
	mov	x2, x14
	.p2align 3,,7
.L13:
	ldr	w1, [x4, x2, lsl 2]
	add	x2, x2, 1
	ldr	w0, [x3]
	add	x3, x3, x8
	ldr	w6, [x4, x5, lsl 2]
	add	w0, w1, w0
	add	w1, w1, w0
	cmp	w6, w0
	bge	.L16
	str	w1, [x4, x5, lsl 2]
.L16:
	cmp	w7, w2
	bgt	.L13
.L17:
	add	x5, x5, 1
	add	w10, w10, 1
	add	x9, x9, 4
	cmp	w12, w5
	bgt	.L14
.L15:
	sub	x17, x17, #1
	mov	w13, w16
	add	x4, x4, x20
	sub	x30, x30, #1400
	cbnz	w16, .L6
.L7:
	cmp	w12, 0
	ble	.L1
	mov	x7, 5600
	add	x6, x11, x7
	mov	w5, 41705
	mov	x3, x11
	movk	w5, 0x2e8b, lsl 16
	mov	w4, 11
	umaddl	x6, w19, w7, x6
	.p2align 3,,7
.L4:
	mov	x1, 0
	.p2align 3,,7
.L18:
	ldr	w2, [x3, x1, lsl 2]
	smull	x0, w2, w5
	asr	x0, x0, 33
	sub	w0, w0, w2, asr 31
	msub	w0, w0, w4, w2
	str	w0, [x3, x1, lsl 2]
	add	x1, x1, 1
	cmp	w12, w1
	bgt	.L18
	add	x3, x3, x7
	cmp	x6, x3
	bne	.L4
.L1:
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 32
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L8:
	.cfi_restore_state
	ldr	w1, [x15, x5, lsl 2]
	cmp	w1, w0
	ble	.L17
	lsl	w1, w1, 1
	str	w1, [x4, x5, lsl 2]
	add	x5, x5, 1
	add	w10, w10, 1
	add	x9, x9, 4
	cmp	w12, w5
	bgt	.L14
	b	.L15
	.p2align 2,,3
.L10:
	cmp	w2, w1
	bge	.L12
	str	w1, [x4, x5, lsl 2]
	b	.L12
.L31:
	sub	w16, w13, #1
	sub	x17, x17, #1
	mov	w13, w16
	add	x4, x4, x20
	sub	x30, x30, #1400
	cbnz	w16, .L6
	b	.L7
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
	.data
	.align	2
	.set	.LANCHOR0,. + 0
	.type	n, %object
	.size	n, 4
n:
	.word	1400
	.bss
	.align	3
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
