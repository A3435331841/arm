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
	stp	x29, x30, [sp, -112]!
	.cfi_def_cfa_offset 112
	.cfi_offset 29, -112
	.cfi_offset 30, -104
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	stp	x23, x24, [sp, 48]
	.cfi_offset 19, -96
	.cfi_offset 20, -88
	.cfi_offset 21, -80
	.cfi_offset 22, -72
	.cfi_offset 23, -64
	.cfi_offset 24, -56
	bl	getint
	mov	w20, w0
	bl	getint
	mov	w21, w0
	mov	w0, 13
	bl	_sysy_starttime
	cmp	w20, 0
	ble	.L21
	stp	x27, x28, [sp, 80]
	.cfi_offset 28, -24
	.cfi_offset 27, -32
	mov	w27, 63744
	movk	w27, 0x15, lsl 16
	adrp	x0, x
	adrp	x23, y
	smull	x1, w20, w27
	mov	x24, 63744
	add	x23, x23, :lo12:y
	sbfiz	x28, x20, 2, 32
	stp	x25, x26, [sp, 64]
	.cfi_offset 26, -40
	.cfi_offset 25, -48
	add	x26, x0, :lo12:x
	mov	x25, 0
	mov	w19, 1
	movk	x24, 0x15, lsl 16
	stp	x1, x0, [sp, 96]
	.p2align 3,,7
.L3:
	mov	x22, x26
	mov	x5, x23
	mov	w27, 0
	.p2align 3,,7
.L5:
	mov	x0, 0
	.p2align 3,,7
.L4:
	str	w19, [x22, x0, lsl 2]
	add	x0, x0, 1
	cmp	w20, w0
	bgt	.L4
	mov	x0, x5
	mov	x2, x28
	mov	w1, 0
	add	w27, w27, 1
	bl	memset
	add	x22, x22, 2400
	add	x5, x0, 2400
	cmp	w20, w27
	bne	.L5
	ldr	x0, [sp, 96]
	add	x25, x25, x24
	add	x23, x23, x24
	add	x26, x26, x24
	cmp	x25, x0
	bne	.L3
	ldp	x25, x26, [sp, 64]
	.cfi_restore 26
	.cfi_restore 25
	ldp	x27, x28, [sp, 80]
	.cfi_restore 28
	.cfi_restore 27
.L2:
	sub	w12, w20, #1
	cmp	w12, 1
	ble	.L12
	ldr	x3, [sp, 104]
	sub	w13, w20, #3
	mov	x17, -63744
	mov	x2, -61952
	movk	x17, 0xffea, lsl 16
	movk	x2, 0xffd4, lsl 16
	mov	x1, -2400
	mov	x0, -4796
	add	x16, x3, :lo12:x
	mov	x9, x17
	sub	x16, x16, #1437696
	madd	x17, x13, x17, x2
	madd	x13, x13, x1, x0
	mov	x11, 61956
	mov	x14, 612
	mov	x15, 63744
	mov	x18, x9
	sub	x16, x16, #2308
	movk	x11, 0x2b, lsl 16
	mov	x10, 4
	movk	x14, 0x16, lsl 16
	movk	x15, 0x15, lsl 16
	.p2align 3,,7
.L7:
	sub	x6, x16, x9
	mov	x8, 4800
	mov	x4, -2396
	mov	x7, 0
	.p2align 3,,7
.L11:
	add	x1, x6, x14
	mov	x2, 1
	.p2align 3,,7
.L8:
	add	x3, x9, x1
	add	x24, x1, x7
	add	x22, x1, x8
	ldr	w30, [x1]
	ldr	w5, [x1, 8]
	ldr	w0, [x3, x10]
	ldr	w23, [x3, x11]
	ldr	w3, [x24, x4]
	ldr	w22, [x22, x4]
	add	w0, w0, w23
	add	w0, w0, w3
	ldr	w3, [x6, x2, lsl 2]
	add	w0, w0, w22
	add	x2, x2, 1
	add	w0, w0, w30
	add	w0, w0, w5
	add	w0, w0, w3
	sdiv	w0, w0, w21
	str	w0, [x1, 4]!
	cmp	w12, w2
	bgt	.L8
	sub	x4, x4, #2400
	add	x7, x7, 2400
	add	x8, x8, 2400
	add	x6, x6, 2400
	cmp	x13, x4
	bne	.L11
	add	x9, x9, x18
	add	x10, x10, x15
	add	x11, x11, x15
	cmp	x17, x9
	bne	.L7
	sub	w22, w20, #2
.L6:
	ldr	x0, [sp, 104]
	mov	w21, 608
	movk	w21, 0x16, lsl 16
	add	x19, x0, :lo12:x
	mov	w0, 53
	bl	_sysy_stoptime
	mov	x1, x19
	mov	w0, w20
	bl	putarray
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
	ldp	x23, x24, [sp, 48]
	ldp	x29, x30, [sp], 112
	.cfi_remember_state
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
.L21:
	.cfi_restore_state
	adrp	x0, x
	str	x0, [sp, 104]
	b	.L2
.L12:
	mov	w22, 0
	b	.L6
	.cfi_endproc
.LFE0:
	.size	main, .-main
	.global	y
	.global	x
	.bss
	.align	3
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
