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
	.cfi_offset 19, -96
	.cfi_offset 20, -88
	.cfi_offset 21, -80
	.cfi_offset 22, -72
	bl	getint
	mov	w22, w0
	bl	getint
	mov	w20, w0
	cmp	w22, 0
	ble	.L2
	adrp	x0, A
	add	x19, x0, :lo12:A
	stp	x23, x24, [sp, 48]
	.cfi_offset 24, -56
	.cfi_offset 23, -64
	mov	x23, x19
	mov	w24, 0
	stp	x25, x26, [sp, 64]
	.cfi_offset 26, -40
	.cfi_offset 25, -48
	stp	x27, x28, [sp, 80]
	.cfi_offset 28, -24
	.cfi_offset 27, -32
	asr	w27, w22, 1
	b	.L4
.L3:
	add	x23, x23, 4096
	cmp	w22, w21
	beq	.L46
.L29:
	mov	w24, w21
.L4:
	add	w21, w24, 1
	cmp	w27, w24
	ble	.L3
	mov	x0, x23
	bl	getarray
	add	x23, x23, 4096
	cmp	w22, w21
	bne	.L29
.L46:
	adrp	x0, B
	add	x28, x0, :lo12:B
	mov	x25, x28
	mov	w23, 0
	b	.L6
.L5:
	add	x25, x25, 4096
	add	w0, w23, 1
	cmp	w23, w24
	beq	.L47
.L30:
	mov	w23, w0
.L6:
	cmp	w27, w23
	bgt	.L5
	mov	x0, x25
	bl	getarray
	add	x25, x25, 4096
	add	w0, w23, 1
	cmp	w23, w24
	bne	.L30
.L47:
	uxtw	x23, w24
	mov	w0, 25
	add	x1, x23, 1
	str	x1, [sp, 104]
	mov	x25, x1
	mov	w26, 0
	bl	_sysy_starttime
	lsl	x25, x25, 2
	mov	x6, x19
	b	.L9
.L49:
	add	x6, x6, 4096
	add	w0, w26, 1
	cmp	w26, w24
	beq	.L48
.L31:
	mov	w26, w0
.L9:
	cmp	w27, w26
	bgt	.L49
	mov	x0, x6
	mov	x2, x25
	mov	w1, 255
	bl	memset
	mov	x6, x0
	add	w0, w26, 1
	add	x6, x6, 4096
	cmp	w26, w24
	bne	.L31
.L48:
	mov	w26, 0
	b	.L10
.L51:
	add	x28, x28, 4096
	add	w0, w26, 1
	cmp	w26, w24
	beq	.L50
.L32:
	mov	w26, w0
.L10:
	cmp	w27, w26
	ble	.L51
	mov	x0, x28
	mov	x2, x25
	mov	w1, 255
	bl	memset
	add	x28, x28, 4096
	add	w0, w26, 1
	cmp	w26, w24
	bne	.L32
.L50:
	ldr	x0, [sp, 104]
	adrp	x5, C
	add	x5, x5, :lo12:C
	mov	x6, 0
	lsl	x28, x0, 12
	adrp	x0, A
	add	x4, x0, :lo12:A
	adrp	x0, B
	add	x2, x0, :lo12:B
	.p2align 3,,7
.L13:
	mov	x0, x6
	.p2align 3,,7
.L15:
	ldr	w1, [x2, x0]
	ldr	w3, [x4, x0]
	add	w1, w1, w1, lsl 1
	add	w1, w1, w3, lsl 1
	str	w1, [x5, x0]
	add	x0, x0, 4
	cmp	x0, x25
	bne	.L15
	add	x6, x6, 4096
	add	x25, x0, 4096
	cmp	x6, x28
	bne	.L13
	mov	x4, 4100
	add	x0, x5, x4
	lsl	x23, x23, 2
	add	x2, x5, 4
	mov	x6, -4
	mov	w3, 43691
	umaddl	x4, w24, w4, x0
	add	x2, x2, x23
	sub	x6, x6, x23
	movk	w3, 0xaaaa, lsl 16
	.p2align 3,,7
.L18:
	add	x1, x6, x2
	.p2align 3,,7
.L17:
	ldr	w0, [x1]
	mul	w0, w0, w0
	add	w0, w0, 7
	umull	x0, w0, w3
	lsr	x0, x0, 33
	str	w0, [x1], 4
	cmp	x1, x2
	bne	.L17
	add	x2, x1, 4096
	cmp	x2, x4
	bne	.L18
	mov	x7, 0
	mov	w8, 0
	.p2align 3,,7
.L19:
	mov	x4, x19
	mov	w6, 0
	.p2align 3,,7
.L23:
	mov	x0, 0
	mov	w1, 0
	.p2align 3,,7
.L20:
	lsl	x3, x0, 12
	ldr	w2, [x5, x0, lsl 2]
	add	x0, x0, 1
	ldr	w3, [x4, x3]
	madd	w1, w3, w2, w1
	cmp	w21, w0
	bgt	.L20
	str	w1, [x4, x7]
	add	w0, w6, 1
	add	x4, x4, 4
	cmp	w24, w6
	ble	.L21
	mov	w6, w0
	b	.L23
	.p2align 2,,3
.L21:
	add	x7, x7, 4096
	add	x5, x5, 4096
	add	w0, w8, 1
	cmp	w8, w24
	bge	.L44
	mov	w8, w0
	b	.L19
.L44:
	ldp	x23, x24, [sp, 48]
	.cfi_restore 24
	.cfi_restore 23
	ldp	x25, x26, [sp, 64]
	.cfi_restore 26
	.cfi_restore 25
	ldp	x27, x28, [sp, 80]
	.cfi_restore 28
	.cfi_restore 27
.L22:
	cmp	w20, 0
	ble	.L33
	adrp	x5, A
	add	x5, x5, :lo12:A
	add	x0, x5, 4096
	sub	w3, w22, #1
	mov	w1, 4096
	mov	w4, 0
	mov	w19, 0
	umaddl	x3, w3, w1, x0
	.p2align 3,,7
.L25:
	mov	x2, x5
	cmp	w22, 0
	ble	.L27
	.p2align 3,,7
.L28:
	mov	x0, 0
	.p2align 3,,7
.L26:
	ldr	w1, [x2, x0, lsl 2]
	add	x0, x0, 1
	madd	w19, w1, w1, w19
	cmp	w22, w0
	bgt	.L26
	add	x2, x2, 4096
	cmp	x3, x2
	bne	.L28
.L27:
	add	w4, w4, 1
	cmp	w20, w4
	bne	.L25
.L24:
	mov	w0, 105
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 112
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L2:
	.cfi_restore_state
	mov	w0, 25
	bl	_sysy_starttime
	b	.L22
.L33:
	mov	w19, 0
	b	.L24
	.cfi_endproc
.LFE0:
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
