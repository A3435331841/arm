	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	kernel_ludcmp
	.type	kernel_ludcmp, %function
kernel_ludcmp:
.LFB0:
	.cfi_startproc
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	w10, w0
	mov	x13, x1
	mov	x29, sp
	mov	x12, x3
	mov	x11, x4
	sub	w15, w0, #1
	cmp	w0, 0
	ble	.L2
	mov	x3, 5600
	mov	x14, x2
	add	x16, x1, x3
	mov	x18, 0
	mov	w7, 0
	mov	x30, -5600
	mov	x17, 5604
	stp	x19, x20, [sp, 16]
	.cfi_offset 20, -8
	.cfi_offset 19, -16
	.p2align 3,,7
.L3:
	add	x6, x16, x30
	mov	x8, x18
	.p2align 3,,7
.L8:
	ldr	w2, [x6, x8, lsl 2]
	cbz	w7, .L6
	add	x1, x13, x8, lsl 2
	mov	x0, 0
	.p2align 3,,7
.L7:
	ldr	w5, [x6, x0, lsl 2]
	add	x0, x0, 1
	ldr	w4, [x1]
	add	x1, x1, x3
	msub	w2, w5, w4, w2
	cmp	w7, w0
	bgt	.L7
.L6:
	str	w2, [x6, x8, lsl 2]
	add	x8, x8, 1
	cmp	w10, w8
	bgt	.L8
	add	w20, w7, 1
	cmp	w10, w20
	beq	.L35
	mov	x6, x16
	mov	x8, x13
	mov	w0, 0
	mov	x9, x13
	add	w19, w0, 1
	ldr	w2, [x6], 4
	ldr	w1, [x8]
	sdiv	w2, w2, w1
	str	w2, [x6, -4]
	cmp	w0, w7
	beq	.L36
	.p2align 3,,7
.L5:
	ldr	w2, [x6]
	mov	x1, x9
	mov	x0, x16
	.p2align 3,,7
.L4:
	ldr	w4, [x1]
	add	x1, x1, x3
	ldr	w5, [x0], 4
	msub	w2, w5, w4, w2
	cmp	x0, x6
	bne	.L4
	add	x8, x8, x17
	add	x6, x6, 4
	mov	w0, w19
	add	x9, x9, 4
	add	w19, w0, 1
	ldr	w1, [x8]
	sdiv	w2, w2, w1
	str	w2, [x6, -4]
	cmp	w0, w7
	bne	.L5
.L36:
	add	x18, x18, 1
	add	x16, x16, x3
	mov	w7, w20
	b	.L3
.L35:
	mov	x4, x13
	mov	x6, 0
	mov	x7, 5600
	.p2align 3,,7
.L12:
	ldr	w1, [x14, x6, lsl 2]
	mov	w5, w6
	cbz	x6, .L10
	mov	x0, 0
	.p2align 3,,7
.L11:
	ldr	w3, [x4, x0, lsl 2]
	ldr	w2, [x11, x0, lsl 2]
	add	x0, x0, 1
	msub	w1, w3, w2, w1
	cmp	w5, w0
	bgt	.L11
.L10:
	str	w1, [x11, x6, lsl 2]
	add	x6, x6, 1
	add	x4, x4, x7
	cmp	w20, w6
	bgt	.L12
	ldp	x19, x20, [sp, 16]
	.cfi_restore 20
	.cfi_restore 19
.L16:
	mov	w7, 5604
	mov	x8, -5604
	mov	w4, 5600
	sxtw	x5, w15
	mov	w6, w10
	smaddl	x7, w10, w7, x8
	mov	x9, -5600
	smaddl	x4, w15, w4, x13
	add	x7, x13, x7
	.p2align 3,,7
.L15:
	ldr	w1, [x11, x5, lsl 2]
	cmp	w10, w6
	ble	.L13
	sxtw	x0, w6
	.p2align 3,,7
.L14:
	ldr	w3, [x4, x0, lsl 2]
	ldr	w2, [x12, x0, lsl 2]
	add	x0, x0, 1
	msub	w1, w3, w2, w1
	cmp	w10, w0
	bgt	.L14
.L13:
	ldr	w0, [x7]
	sub	w6, w6, #1
	add	x4, x4, x9
	add	x7, x7, x8
	sdiv	w1, w1, w0
	str	w1, [x12, x5, lsl 2]
	sub	x5, x5, #1
	tbz	w5, #31, .L15
	ldp	x29, x30, [sp], 32
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	ret
.L2:
	.cfi_restore_state
	tbz	w15, #31, .L16
	ldp	x29, x30, [sp], 32
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE0:
	.size	kernel_ludcmp, .-kernel_ludcmp
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB1:
	.cfi_startproc
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	adrp	x20, A
	add	x20, x20, :lo12:A
	mov	x0, x20
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	adrp	x21, b
	add	x21, x21, :lo12:b
	str	x23, [sp, 48]
	.cfi_offset 23, -16
	bl	getarray
	adrp	x19, x
	mov	x0, x21
	add	x19, x19, :lo12:x
	bl	getarray
	adrp	x22, y
	mov	x0, x19
	add	x22, x22, :lo12:y
	bl	getarray
	adrp	x23, .LANCHOR0
	mov	x0, x22
	bl	getarray
	mov	w0, 68
	bl	_sysy_starttime
	ldr	w0, [x23, #:lo12:.LANCHOR0]
	mov	x4, x22
	mov	x2, x21
	mov	x3, x19
	mov	x1, x20
	bl	kernel_ludcmp
	mov	w0, 70
	bl	_sysy_stoptime
	ldr	w0, [x23, #:lo12:.LANCHOR0]
	mov	x1, x19
	bl	putarray
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldr	x23, [sp, 48]
	ldp	x29, x30, [sp], 64
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 23
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	y
	.global	x
	.global	b
	.global	A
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
	.type	y, %object
	.size	y, 5600
y:
	.zero	5600
	.type	x, %object
	.size	x, 5600
x:
	.zero	5600
	.type	b, %object
	.size	b, 5600
b:
	.zero	5600
	.type	A, %object
	.size	A, 7840000
A:
	.zero	7840000
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
