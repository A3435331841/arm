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
	ble	.L20
	stp	x29, x30, [sp, -80]!
	.cfi_def_cfa_offset 80
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	mov	x29, sp
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	mov	w21, w0
	mov	w22, 4096
	stp	x25, x26, [sp, 64]
	.cfi_offset 25, -16
	.cfi_offset 26, -8
	sub	w25, w0, #1
	add	x0, x3, 4096
	ubfiz	x26, x21, 2, 32
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	mov	x19, x2
	umaddl	x22, w25, w22, x0
	mov	x20, x3
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	mov	x23, x1
	mov	x24, x3
	.p2align 3,,7
.L5:
	mov	x0, x24
	mov	x2, x26
	add	x24, x24, 4096
	mov	w1, 0
	bl	memset
	cmp	x24, x22
	bne	.L5
	add	x8, x23, 4
	mov	x7, x23
	mov	x6, x19
	add	x8, x8, w25, uxtw 2
	.p2align 3,,7
.L4:
	mov	x2, x20
	mov	x5, x7
	.p2align 3,,7
.L9:
	ldr	w1, [x5]
	cmp	w1, 1
	beq	.L7
	mov	x0, 0
	b	.L8
	.p2align 2,,3
.L21:
	ldr	w1, [x5]
.L8:
	ldr	w4, [x2, x0, lsl 2]
	ldr	w3, [x6, x0, lsl 2]
	madd	w1, w1, w4, w3
	str	w1, [x2, x0, lsl 2]
	add	x0, x0, 1
	cmp	w21, w0
	bgt	.L21
.L7:
	add	x2, x2, 4096
	add	x5, x5, 4096
	cmp	x2, x22
	bne	.L9
	add	x7, x7, 4
	add	x6, x6, 4096
	cmp	x7, x8
	bne	.L4
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x25, x26, [sp, 64]
	ldp	x29, x30, [sp], 80
	.cfi_restore 30
	.cfi_restore 29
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
.L20:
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
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	adrp	x21, B
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	bl	getint
	adrp	x23, A
	mov	w20, w0
	cmp	w0, 0
	ble	.L24
	str	x25, [sp, 64]
	.cfi_offset 25, -16
	sub	w25, w0, #1
	adrp	x23, A
	add	x21, x23, :lo12:A
	add	x22, x21, 4096
	lsl	x25, x25, 12
	add	x24, x22, x25
	.p2align 3,,7
.L26:
	mov	x19, 0
	.p2align 3,,7
.L25:
	bl	getint
	str	w0, [x21, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L25
	mov	x21, x22
	cmp	x22, x24
	beq	.L39
	add	x22, x22, 4096
	b	.L26
	.p2align 2,,3
.L41:
	ldr	x25, [sp, 64]
	.cfi_restore 25
.L24:
	adrp	x22, C
	add	x23, x23, :lo12:A
	add	x22, x22, :lo12:C
	add	x19, x21, :lo12:B
	mov	w21, 5
	mov	w0, 65
	bl	_sysy_starttime
.L29:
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
	bne	.L29
	cmp	w20, 0
	ble	.L33
	add	x0, x19, 4096
	sub	w3, w20, #1
	mov	w1, 4096
	mov	x2, x19
	mov	w19, 0
	umaddl	x3, w3, w1, x0
	.p2align 3,,7
.L31:
	mov	x1, 0
	.p2align 3,,7
.L32:
	ldr	w0, [x2, x1, lsl 2]
	add	x1, x1, 1
	add	w19, w19, w0
	cmp	w20, w1
	bgt	.L32
	add	x2, x2, 4096
	cmp	x3, x2
	bne	.L31
.L30:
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
.L39:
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
	adrp	x21, B
	add	x22, x21, :lo12:B
	add	x24, x22, 4096
	add	x25, x24, x25
	.p2align 3,,7
.L27:
	mov	x19, 0
	.p2align 3,,7
.L28:
	bl	getint
	str	w0, [x22, x19, lsl 2]
	add	x19, x19, 1
	cmp	w20, w19
	bgt	.L28
	mov	x22, x24
	cmp	x24, x25
	beq	.L41
	add	x24, x24, 4096
	b	.L27
.L33:
	.cfi_restore 25
	mov	w19, 0
	b	.L30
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
