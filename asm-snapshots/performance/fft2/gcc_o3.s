	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.type	multiply.part.0, %function
multiply.part.0:
.LFB5:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	add	w19, w1, w1, lsr 31
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -16
	.cfi_offset 22, -8
	asr	w19, w19, 1
	mov	w21, w1
	mov	w22, w0
	cbz	w19, .L2
	cmp	w19, 1
	beq	.L23
	add	w20, w19, w19, lsr 31
	asr	w20, w20, 1
	cbz	w20, .L4
	cmp	w20, 1
	beq	.L24
	add	w2, w20, w20, lsr 31
	asr	w2, w2, 1
	cbz	w2, .L6
	cmp	w2, 1
	beq	.L25
	mov	w1, w2
	bl	multiply.part.0
	mov	w2, 51217
	mov	w1, 1
	movk	w2, 0x1135, lsl 16
	movk	w1, 0x3b80, lsl 16
.L21:
	lsl	w0, w0, 1
	smull	x2, w0, w2
	asr	x2, x2, 58
	sub	w2, w2, w0, asr 31
	msub	w2, w2, w1, w0
.L6:
	cmp	w20, 0
	and	w20, w20, 1
	csneg	w20, w20, w20, ge
	cmp	w20, 1
	beq	.L8
	lsl	w2, w2, 1
	mov	w20, 51217
	movk	w20, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x20, w2, w20
	asr	x20, x20, 58
	sub	w20, w20, w2, asr 31
	msub	w20, w20, w0, w2
.L4:
	cmp	w19, 0
	and	w19, w19, 1
	csneg	w19, w19, w19, ge
	cmp	w19, 1
	beq	.L9
	lsl	w20, w20, 1
	mov	w19, 51217
	movk	w19, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x19, w20, w19
	asr	x19, x19, 58
	sub	w19, w19, w20, asr 31
	msub	w19, w19, w0, w20
.L2:
	cmp	w21, 0
	and	w1, w21, 1
	csneg	w1, w1, w1, ge
	cmp	w1, 1
	bne	.L1
	add	w0, w22, w19
	mov	w19, 51217
	movk	w19, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x19, w0, w19
	asr	x19, x19, 58
	sub	w19, w19, w0, asr 31
	msub	w19, w19, w1, w0
.L1:
	mov	w0, w19
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 48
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
.L23:
	.cfi_restore_state
	mov	w19, 51217
	mov	w0, 1
	movk	w19, 0x1135, lsl 16
	movk	w0, 0x3b80, lsl 16
	smull	x2, w22, w19
	asr	x2, x2, 58
	sub	w2, w2, w22, asr 31
	msub	w2, w2, w0, w22
	lsl	w2, w2, 1
	smull	x19, w2, w19
	asr	x19, x19, 58
	sub	w19, w19, w2, asr 31
	msub	w19, w19, w0, w2
	b	.L2
	.p2align 2,,3
.L24:
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x0, w0, w1
	asr	x0, x0, 58
	sub	w0, w0, w22, asr 31
	msub	w0, w0, w2, w22
	lsl	w0, w0, 1
	smull	x20, w0, w1
	asr	x20, x20, 58
	sub	w20, w20, w0, asr 31
	msub	w20, w20, w2, w0
	b	.L4
	.p2align 2,,3
.L9:
	add	w20, w22, w20
	mov	w19, 51217
	movk	w19, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x0, w20, w19
	asr	x0, x0, 58
	sub	w0, w0, w20, asr 31
	msub	w0, w0, w1, w20
	lsl	w0, w0, 1
	smull	x19, w0, w19
	asr	x19, x19, 58
	sub	w19, w19, w0, asr 31
	msub	w19, w19, w1, w0
	b	.L2
	.p2align 2,,3
.L8:
	add	w2, w22, w2
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w2, w1
	asr	x0, x0, 58
	sub	w0, w0, w2, asr 31
	msub	w0, w0, w3, w2
	lsl	w0, w0, 1
	smull	x20, w0, w1
	asr	x20, x20, 58
	sub	w20, w20, w0, asr 31
	msub	w20, w20, w3, w0
	b	.L4
	.p2align 2,,3
.L25:
	mov	w2, 51217
	mov	w1, 1
	movk	w2, 0x1135, lsl 16
	movk	w1, 0x3b80, lsl 16
	smull	x0, w0, w2
	asr	x0, x0, 58
	sub	w0, w0, w22, asr 31
	msub	w0, w0, w1, w22
	b	.L21
	.cfi_endproc
.LFE5:
	.size	multiply.part.0, .-multiply.part.0
	.align	2
	.p2align 4,,11
	.type	fft.part.0, %function
fft.part.0:
.LFB7:
	.cfi_startproc
	stp	x29, x30, [sp, -96]!
	.cfi_def_cfa_offset 96
	.cfi_offset 29, -96
	.cfi_offset 30, -88
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -80
	.cfi_offset 20, -72
	mov	w19, w3
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -64
	.cfi_offset 22, -56
	mov	w21, w2
	mov	w22, w1
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -48
	.cfi_offset 24, -40
	mov	x23, x0
	stp	x25, x26, [sp, 64]
	cmp	w2, 0
	.cfi_offset 25, -32
	.cfi_offset 26, -24
	ble	.L36
	adrp	x2, temp
	asr	w0, w21, 1
	add	x7, x2, :lo12:temp
	add	x5, x23, w1, sxtw 2
	mov	x4, 0
	.p2align 3,,7
.L32:
	asr	w3, w4, 1
	tbz	x4, 0, .L160
	add	w3, w0, w3
.L160:
	ldr	w8, [x5, x4, lsl 2]
	add	x4, x4, 1
	str	w8, [x7, w3, sxtw 2]
	cmp	w21, w4
	bgt	.L32
	adrp	x6, temp+4
	add	x1, x6, :lo12:temp+4
	sub	x1, x5, x1
	sub	w0, w21, #1
	cmp	x1, 8
	ccmp	w0, 5, 0, hi
	bls	.L100
	lsr	w4, w21, 2
	add	x2, x2, :lo12:temp
	mov	x3, 0
	lsl	x4, x4, 4
	.p2align 3,,7
.L34:
	ldr	q0, [x2, x3]
	str	q0, [x5, x3]
	add	x3, x3, 16
	cmp	x3, x4
	bne	.L34
	and	w0, w21, -4
	tst	x21, 3
	beq	.L36
	uxtw	x3, w0
	add	w4, w22, w0
	add	w1, w0, 1
	ldr	w2, [x2, x3, lsl 2]
	str	w2, [x23, w4, sxtw 2]
	cmp	w21, w1
	ble	.L36
	add	x6, x6, :lo12:temp+4
	add	w1, w22, w1
	add	w0, w0, 2
	ldr	w2, [x6, x3, lsl 2]
	str	w2, [x23, w1, sxtw 2]
	cmp	w21, w0
	ble	.L36
	adrp	x1, temp+8
	add	x1, x1, :lo12:temp+8
	add	w0, w22, w0
	ldr	w1, [x1, x3, lsl 2]
	str	w1, [x23, w0, sxtw 2]
.L36:
	add	w20, w21, w21, lsr 31
	asr	w20, w20, 1
	cbz	w19, .L164
	cmp	w19, 1
	beq	.L39
	lsr	w26, w19, 31
	mov	w3, 0
	add	w4, w26, w19
	asr	w4, w4, 1
	cbz	w4, .L40
	cmp	w4, 1
	beq	.L165
	mov	w1, w4
	mov	w0, w19
	bl	multiply.part.0
	lsl	w0, w0, 1
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x3, w0, w1
	asr	x3, x3, 58
	sub	w3, w3, w0, asr 31
	msub	w3, w3, w2, w0
.L40:
	cmp	w19, 0
	and	w24, w19, 1
	csneg	w5, w24, w24, ge
	cmp	w5, 1
	bne	.L42
	add	w0, w19, w3
	mov	w3, 51217
	movk	w3, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x3, w0, w3
	asr	x3, x3, 58
	sub	w3, w3, w0, asr 31
	msub	w3, w3, w1, w0
.L42:
	add	w25, w22, 1
	cmp	w20, 1
	beq	.L91
	mov	w2, w20
	mov	w1, w22
	mov	x0, x23
	bl	fft.part.0
	add	w25, w22, w20
	cmp	w19, 1
	beq	.L102
	add	w4, w26, w19
	cmp	w19, 0
	csneg	w5, w24, w24, ge
	asr	w4, w4, 1
.L91:
	cbz	w4, .L45
	cmp	w4, 1
	beq	.L166
	mov	w1, w4
	mov	w0, w19
	bl	multiply.part.0
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
.L161:
	lsl	w0, w0, 1
	smull	x4, w0, w1
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w2, w0
.L45:
	cmp	w5, 1
	bne	.L44
	add	w0, w19, w4
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
.L44:
	cmp	w20, 1
	beq	.L49
.L47:
	mov	w3, w4
	mov	w1, w25
	mov	w2, w20
	mov	x0, x23
	bl	fft.part.0
	cmp	w21, 1
	ble	.L156
.L49:
	add	w13, w19, w19, lsr 31
	add	x6, x23, w22, sxtw 2
	mov	w10, 1
	and	w15, w19, 1
	asr	w14, w13, 1
	mov	w9, 51217
	add	w13, w14, w13, lsr 31
	and	w21, w14, w10
	mov	w8, 1
	sxtw	x12, w20
	asr	w18, w13, 1
	mov	w11, 0
	add	w13, w18, w13, lsr 31
	and	w23, w18, w10
	movk	w9, 0x1135, lsl 16
	movk	w8, 0x3b80, lsl 16
	asr	w22, w13, 1
	cmp	w22, 0
	and	w24, w22, w10
	csneg	w24, w24, w24, ge
	cmp	w18, 0
	add	w13, w22, w13, lsr 31
	csneg	w23, w23, w23, ge
	cmp	w14, 0
	csneg	w21, w21, w21, ge
	cmp	w19, 0
	asr	w13, w13, 1
	csneg	w15, w15, w15, ge
	.p2align 3,,7
.L48:
	ldr	w5, [x6, x12, lsl 2]
	ldr	w4, [x6]
	cbz	w5, .L50
	cmp	w5, 1
	beq	.L51
	add	w25, w5, w5, lsr 31
	asr	w25, w25, 1
	cbz	w25, .L52
	cmp	w25, 1
	beq	.L167
	add	w7, w25, w25, lsr 31
	asr	w7, w7, 1
	cbz	w7, .L55
	cmp	w7, 1
	beq	.L168
	add	w26, w7, w7, lsr 31
	asr	w26, w26, 1
	cbz	w26, .L57
	cmp	w26, 1
	beq	.L169
	add	w1, w26, w26, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L59
	cmp	w1, 1
	beq	.L170
	mov	w0, w10
	bl	multiply.part.0
	lsl	w0, w0, 1
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w8, w0
.L59:
	cmp	w26, 0
	and	w26, w26, 1
	csneg	w26, w26, w26, ge
	cmp	w26, 1
	beq	.L61
	lsl	w1, w1, 1
	smull	x26, w1, w9
	asr	x26, x26, 58
	sub	w26, w26, w1, asr 31
	msub	w26, w26, w8, w1
.L57:
	cmp	w7, 0
	and	w7, w7, 1
	csneg	w7, w7, w7, ge
	cmp	w7, 1
	beq	.L62
	lsl	w26, w26, 1
	smull	x7, w26, w9
	asr	x7, x7, 58
	sub	w7, w7, w26, asr 31
	msub	w7, w7, w8, w26
.L55:
	cmp	w25, 0
	and	w0, w25, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L63
	lsl	w7, w7, 1
	smull	x0, w7, w9
	asr	x0, x0, 58
	sub	w0, w0, w7, asr 31
	msub	w0, w0, w8, w7
.L54:
	cmp	w5, 0
	and	w7, w5, 1
	csneg	w7, w7, w7, ge
	cmp	w7, 1
	beq	.L171
.L97:
	add	w0, w4, w0
	smull	x5, w0, w9
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w8, w0
	cbz	w25, .L92
	cmp	w25, 1
	beq	.L172
.L64:
	add	w26, w25, w25, lsr 31
	asr	w26, w26, 1
	cbz	w26, .L66
	cmp	w26, 1
	beq	.L173
	add	w0, w26, w26, lsr 31
	str	x27, [sp, 80]
	.cfi_offset 27, -16
	asr	w27, w0, 1
	cbz	w27, .L68
	cmp	w27, 1
	beq	.L174
	add	w1, w27, w27, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L70
	cmp	w1, 1
	beq	.L175
	mov	w0, w10
	bl	multiply.part.0
	lsl	w0, w0, 1
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w8, w0
.L70:
	cmp	w27, 0
	and	w0, w27, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L72
.L162:
	lsl	w1, w1, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w27, w0, w1, asr 31
	msub	w27, w27, w8, w1
.L68:
	cmp	w26, 0
	and	w26, w26, 1
	csneg	w26, w26, w26, ge
	lsl	w0, w27, 1
	cmp	w26, 1
	bne	.L163
	add	w0, w10, w27
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w0, w1, w8, w0
	lsl	w0, w0, 1
.L163:
	smull	x26, w0, w9
	ldr	x27, [sp, 80]
	.cfi_restore 27
	asr	x26, x26, 58
	sub	w26, w26, w0, asr 31
	msub	w26, w26, w8, w0
.L66:
	cmp	w25, 0
	and	w25, w25, 1
	csneg	w25, w25, w25, ge
	cmp	w25, 1
	beq	.L74
	lsl	w26, w26, 1
	smull	x25, w26, w9
	asr	x25, x25, 58
	sub	w25, w25, w26, asr 31
	msub	w25, w25, w8, w26
.L65:
	cmp	w7, 1
	beq	.L75
.L92:
	sub	w4, w4, w25
	str	w5, [x6]
	add	w4, w4, w8
	smull	x0, w4, w9
	asr	x0, x0, 58
	sub	w0, w0, w4, asr 31
	msub	w0, w0, w8, w4
	str	w0, [x6, x12, lsl 2]
	cbnz	w19, .L176
.L103:
	mov	w10, 0
.L77:
	add	w11, w11, 1
	add	x6, x6, 4
	cmp	w20, w11
	bgt	.L48
.L156:
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x25, x26, [sp, 64]
	ldp	x29, x30, [sp], 96
	.cfi_remember_state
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
	.p2align 2,,3
.L39:
	.cfi_restore_state
	cmp	w20, 1
	beq	.L49
	mov	w3, w19
	mov	w2, w20
	mov	w1, w22
	mov	x0, x23
	add	w25, w22, w20
	bl	fft.part.0
.L102:
	mov	w4, 1
	b	.L44
	.p2align 2,,3
.L50:
	smull	x5, w4, w9
	asr	x5, x5, 58
	sub	w5, w5, w4, asr 31
	msub	w5, w5, w8, w4
.L76:
	add	w4, w4, w8
	str	w5, [x6]
	smull	x0, w4, w9
	asr	x0, x0, 58
	sub	w0, w0, w4, asr 31
	msub	w0, w0, w8, w4
	str	w0, [x6, x12, lsl 2]
	cbz	w19, .L103
.L176:
	cmp	w19, 1
	beq	.L77
	mov	w0, 0
	cbz	w14, .L78
	cmp	w14, 1
	beq	.L177
	mov	w0, 0
	cbz	w18, .L80
	cmp	w18, 1
	beq	.L178
	mov	w0, 0
	cbz	w22, .L82
	cmp	w22, 1
	beq	.L179
	mov	w0, 0
	cbz	w13, .L84
	cmp	w13, 1
	beq	.L180
	mov	w1, w13
	mov	w0, w10
	bl	multiply.part.0
	lsl	w1, w0, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
.L84:
	cmp	w24, 1
	beq	.L86
	lsl	w1, w0, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
.L82:
	cmp	w23, 1
	beq	.L87
	lsl	w1, w0, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
.L80:
	cmp	w21, 1
	beq	.L88
	lsl	w1, w0, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
.L78:
	cmp	w15, 1
	beq	.L181
	add	w11, w11, 1
	mov	w10, w0
	add	x6, x6, 4
	cmp	w20, w11
	bgt	.L48
	b	.L156
	.p2align 2,,3
.L51:
	add	w0, w4, w10
	sub	w4, w4, w10
	smull	x5, w0, w9
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w8, w0
	b	.L76
	.p2align 2,,3
.L52:
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w7, w5, w5, ge
	mov	w0, 0
	cmp	w7, 1
	bne	.L97
	smull	x0, w10, w9
	asr	x0, x0, 58
	sub	w0, w0, w10, asr 31
	msub	w0, w0, w8, w10
	add	w0, w0, w4
	smull	x5, w0, w9
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w8, w0
.L75:
	add	w25, w25, w10
	smull	x0, w25, w9
	asr	x0, x0, 58
	sub	w0, w0, w25, asr 31
	msub	w0, w0, w8, w25
	sub	w4, w4, w0
	b	.L76
	.p2align 2,,3
.L181:
	add	w0, w10, w0
	add	w11, w11, 1
	add	x6, x6, 4
	smull	x10, w0, w9
	asr	x10, x10, 58
	sub	w10, w10, w0, asr 31
	msub	w10, w10, w8, w0
	cmp	w20, w11
	bgt	.L48
	b	.L156
	.p2align 2,,3
.L167:
	lsl	w1, w10, 1
	cmp	w5, 0
	and	w7, w5, 1
	csneg	w7, w7, w7, ge
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	cmp	w7, 1
	bne	.L97
.L171:
	add	w0, w10, w0
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w0, w1, w8, w0
	add	w0, w0, w4
	smull	x5, w0, w9
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w8, w0
	cmp	w25, 1
	bne	.L64
.L172:
	lsl	w0, w10, 1
	smull	x25, w0, w9
	asr	x25, x25, 58
	sub	w25, w25, w0, asr 31
	msub	w25, w25, w8, w0
	b	.L65
	.p2align 2,,3
.L177:
	lsl	w1, w10, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L78
	.p2align 2,,3
.L74:
	add	w26, w10, w26
	smull	x0, w26, w9
	asr	x0, x0, 58
	sub	w0, w0, w26, asr 31
	msub	w0, w0, w8, w26
	lsl	w0, w0, 1
	smull	x25, w0, w9
	asr	x25, x25, 58
	sub	w25, w25, w0, asr 31
	msub	w25, w25, w8, w0
	b	.L65
	.p2align 2,,3
.L63:
	add	w7, w10, w7
	smull	x1, w7, w9
	asr	x1, x1, 58
	sub	w1, w1, w7, asr 31
	msub	w1, w1, w8, w7
	lsl	w1, w1, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L54
	.p2align 2,,3
.L88:
	add	w0, w10, w0
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w8, w0
	lsl	w1, w1, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L78
	.p2align 2,,3
.L168:
	lsl	w0, w10, 1
	smull	x7, w0, w9
	asr	x7, x7, 58
	sub	w7, w7, w0, asr 31
	msub	w7, w7, w8, w0
	b	.L55
	.p2align 2,,3
.L178:
	lsl	w1, w10, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L80
	.p2align 2,,3
.L173:
	lsl	w0, w10, 1
	smull	x26, w0, w9
	asr	x26, x26, 58
	sub	w26, w26, w0, asr 31
	msub	w26, w26, w8, w0
	b	.L66
	.p2align 2,,3
.L164:
	cmp	w20, 1
	beq	.L49
	mov	w2, w20
	mov	w1, w22
	mov	x0, x23
	mov	w3, 0
	bl	fft.part.0
	add	w25, w22, w20
	mov	w4, 0
	b	.L47
	.p2align 2,,3
.L87:
	add	w0, w10, w0
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w8, w0
	lsl	w1, w1, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L80
	.p2align 2,,3
.L62:
	add	w26, w10, w26
	smull	x0, w26, w9
	asr	x0, x0, 58
	sub	w0, w0, w26, asr 31
	msub	w0, w0, w8, w26
	lsl	w0, w0, 1
	smull	x7, w0, w9
	asr	x7, x7, 58
	sub	w7, w7, w0, asr 31
	msub	w7, w7, w8, w0
	b	.L55
	.p2align 2,,3
.L166:
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x0, w19, w1
	asr	x0, x0, 58
	sub	w0, w0, w19, asr 31
	msub	w0, w0, w2, w19
	b	.L161
	.p2align 2,,3
.L165:
	mov	w0, 51217
	mov	w2, 1
	movk	w0, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x1, w19, w0
	asr	x1, x1, 58
	sub	w1, w1, w19, asr 31
	msub	w1, w1, w2, w19
	lsl	w1, w1, 1
	smull	x3, w1, w0
	asr	x3, x3, 58
	sub	w3, w3, w1, asr 31
	msub	w3, w3, w2, w1
	b	.L40
	.p2align 2,,3
.L72:
	.cfi_offset 27, -16
	add	w1, w10, w1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w1, w0, w8, w1
	b	.L162
	.p2align 2,,3
.L61:
	.cfi_restore 27
	add	w1, w10, w1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	lsl	w0, w0, 1
	smull	x26, w0, w9
	asr	x26, x26, 58
	sub	w26, w26, w0, asr 31
	msub	w26, w26, w8, w0
	b	.L57
	.p2align 2,,3
.L86:
	add	w0, w10, w0
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w8, w0
	lsl	w1, w1, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L82
	.p2align 2,,3
.L100:
	add	x2, x2, :lo12:temp
	mov	x3, 0
	.p2align 3,,7
.L33:
	ldr	w0, [x2, x3, lsl 2]
	str	w0, [x5, x3, lsl 2]
	add	x3, x3, 1
	cmp	w21, w3
	bgt	.L33
	b	.L36
	.p2align 2,,3
.L174:
	.cfi_offset 27, -16
	lsl	w1, w10, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w27, w0, w1, asr 31
	msub	w27, w27, w8, w1
	b	.L68
	.p2align 2,,3
.L169:
	.cfi_restore 27
	lsl	w0, w10, 1
	smull	x26, w0, w9
	asr	x26, x26, 58
	sub	w26, w26, w0, asr 31
	msub	w26, w26, w8, w0
	b	.L57
	.p2align 2,,3
.L179:
	lsl	w1, w10, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L82
.L170:
	lsl	w0, w10, 1
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w8, w0
	b	.L59
.L175:
	.cfi_offset 27, -16
	lsl	w0, w10, 1
	smull	x1, w0, w9
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w8, w0
	b	.L70
.L180:
	.cfi_restore 27
	lsl	w1, w10, 1
	smull	x0, w1, w9
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w8, w1
	b	.L84
	.cfi_endproc
.LFE7:
	.size	fft.part.0, .-fft.part.0
	.align	2
	.p2align 4,,11
	.type	power.part.0, %function
power.part.0:
.LFB6:
	.cfi_startproc
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	w5, 1
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	add	w20, w1, w1, lsr 31
	mov	w19, w1
	stp	x21, x22, [sp, 32]
	asr	w20, w20, 1
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	mov	w22, w0
	cbnz	w20, .L426
.L183:
	cmp	w19, 0
	and	w19, w19, 1
	csneg	w19, w19, w19, ge
	cmp	w19, 1
	beq	.L427
.L182:
	mov	w0, w5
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
	.p2align 2,,3
.L426:
	.cfi_restore_state
	add	w21, w20, w20, lsr 31
	asr	w21, w21, 1
	cbnz	w21, .L428
.L184:
	cmp	w20, 0
	and	w20, w20, 1
	csneg	w20, w20, w20, ge
	cmp	w20, 1
	bne	.L423
	cbz	w22, .L424
.L257:
	mov	w5, 1
	cmp	w22, w5
	beq	.L182
	add	w1, w22, w22, lsr 31
	cmp	w22, 0
	and	w4, w22, w5
	mov	w7, w5
	asr	w1, w1, 1
	csneg	w5, w4, w4, ge
	cbz	w1, .L429
.L249:
	mov	w0, w7
	cmp	w1, 1
	beq	.L235
	bl	multiply.part.0
.L235:
	lsl	w0, w0, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x6, w0, w1
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w2, w0
	cmp	w5, 1
	bne	.L233
	add	w7, w6, w7
	smull	x0, w7, w1
	asr	x0, x0, 58
	sub	w6, w0, w7, asr 31
	msub	w6, w6, w2, w7
	b	.L233
	.p2align 2,,3
.L427:
	cbz	w22, .L272
.L256:
	cmp	w22, 1
	beq	.L182
	and	w4, w22, 1
.L253:
	add	w1, w22, w22, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L245
	cmp	w1, 1
	beq	.L430
	mov	w0, w5
	bl	multiply.part.0
	mov	w1, 51217
	lsl	w0, w0, 1
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L245:
	cmp	w22, 0
	csneg	w0, w4, w4, ge
	cmp	w0, 1
	beq	.L431
	mov	w5, w1
	b	.L182
	.p2align 2,,3
.L428:
	add	w2, w21, w21, lsr 31
	asr	w2, w2, 1
	cmp	w2, 0
	cbnz	w2, .L432
.L185:
	cmp	w21, 0
	and	w21, w21, 1
	csneg	w21, w21, w21, ge
	cmp	w21, 1
	bne	.L184
	cbz	w22, .L424
.L258:
	cmp	w22, 1
	beq	.L211
	lsr	w0, w22, 31
	cmp	w22, 0
	add	w1, w0, w22
	and	w4, w22, 1
	csneg	w7, w4, w4, ge
	mov	w6, 1
	asr	w1, w1, 1
	cbnz	w1, .L209
	cmp	w7, w6
	beq	.L211
.L208:
	cmp	w20, 0
	and	w20, w20, 1
	csneg	w20, w20, w20, ge
	cmp	w20, 1
	beq	.L254
	.p2align 3,,7
.L424:
	mov	w5, 0
	b	.L183
	.p2align 2,,3
.L432:
	add	w1, w2, w2, lsr 31
	str	x23, [sp, 48]
	.cfi_offset 23, -16
	and	w2, w2, w5
	asr	w1, w1, 1
	csneg	w23, w2, w2, ge
	cbnz	w1, .L433
.L186:
	cmp	w23, 1
	beq	.L434
.L414:
	ldr	x23, [sp, 48]
	.cfi_restore 23
	b	.L185
.L211:
	cmp	w20, 0
	and	w20, w20, 1
	csneg	w20, w20, w20, ge
	cmp	w20, 1
	beq	.L257
	.p2align 3,,7
.L423:
	mov	w5, 1
	b	.L183
	.p2align 2,,3
.L272:
	mov	w5, 0
	mov	w0, w5
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x29, x30, [sp], 64
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L433:
	.cfi_def_cfa_offset 64
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	.cfi_offset 23, -16
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	bl	power.part.0
	mov	w5, w0
	cbnz	w0, .L187
	cmp	w23, 1
	bne	.L188
	cbz	w22, .L189
	cmp	w22, 1
	beq	.L413
	lsr	w0, w22, 31
	cmp	w22, 0
	add	w1, w0, w22
	and	w4, w22, 1
	csneg	w7, w4, w4, ge
	asr	w1, w1, 1
	cbz	w1, .L190
.L191:
	mov	w0, w5
	cmp	w1, 1
	beq	.L205
	bl	multiply.part.0
.L205:
	lsl	w0, w0, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x6, w0, w1
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w2, w0
	cmp	w7, 1
	bne	.L203
	add	w5, w6, w5
	smull	x0, w5, w1
	asr	x0, x0, 58
	sub	w6, w0, w5, asr 31
	msub	w6, w6, w2, w5
	.p2align 3,,7
.L203:
	cbnz	w6, .L206
.L188:
	cmp	w21, 0
	and	w21, w21, 1
	csneg	w21, w21, w21, ge
	cmp	w21, 1
	beq	.L435
.L421:
	ldr	x23, [sp, 48]
	.cfi_restore 23
.L207:
	cmp	w20, 0
	and	w20, w20, 1
	csneg	w20, w20, w20, ge
	cmp	w20, 1
	bne	.L424
	cmp	w22, 1
	bls	.L424
	lsr	w0, w22, 31
	and	w4, w22, 1
.L254:
	add	w1, w0, w22
	cmp	w22, 0
	csneg	w5, w4, w4, ge
	mov	w7, 0
	asr	w1, w1, 1
	cbnz	w1, .L249
.L248:
	cmp	w19, 0
	and	w19, w19, 1
	csneg	w19, w19, w19, ge
	mov	w5, 0
	cmp	w19, 1
	bne	.L182
	b	.L253
	.p2align 2,,3
.L187:
	.cfi_offset 23, -16
	cmp	w0, 1
	beq	.L186
	add	w6, w0, w0, lsr 31
	asr	w6, w6, 1
	cbz	w6, .L194
	cmp	w6, 1
	beq	.L436
	add	w4, w6, w6, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L196
	cmp	w4, 1
	beq	.L437
	add	w1, w4, w4, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L198
	cmp	w1, 1
	beq	.L438
	bl	multiply.part.0
	lsl	w0, w0, 1
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L198:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L200
	lsl	w1, w1, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w1, w4
	asr	x4, x4, 58
	sub	w4, w4, w1, asr 31
	msub	w4, w4, w0, w1
.L196:
	cmp	w6, 0
	and	w6, w6, 1
	csneg	w6, w6, w6, ge
	cmp	w6, 1
	beq	.L201
	lsl	w4, w4, 1
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x6, w4, w6
	asr	x6, x6, 58
	sub	w6, w6, w4, asr 31
	msub	w6, w6, w0, w4
.L194:
	cmp	w5, 0
	and	w0, w5, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L439
.L202:
	cmp	w23, 1
	bne	.L203
	cbz	w22, .L189
	cmp	w22, 1
	beq	.L203
	lsr	w0, w22, 31
	cmp	w22, 0
	add	w1, w0, w22
	and	w4, w22, 1
	csneg	w7, w4, w4, ge
	asr	w1, w1, 1
	cbz	w1, .L204
	mov	w5, w6
	b	.L191
	.p2align 2,,3
.L206:
	cmp	w6, 1
	beq	.L414
	add	w5, w6, w6, lsr 31
	asr	w5, w5, 1
	cbz	w5, .L212
	cmp	w5, 1
	beq	.L440
	add	w4, w5, w5, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L214
	cmp	w4, 1
	beq	.L441
	add	w1, w4, w4, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L216
	cmp	w1, 1
	beq	.L442
	mov	w0, w6
	bl	multiply.part.0
	mov	w1, 51217
	lsl	w0, w0, 1
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L216:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L218
	lsl	w1, w1, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w1, w4
	asr	x4, x4, 58
	sub	w4, w4, w1, asr 31
	msub	w4, w4, w0, w1
.L214:
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	cmp	w5, 1
	beq	.L219
	lsl	w4, w4, 1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w4, w5
	asr	x5, x5, 58
	sub	w5, w5, w4, asr 31
	msub	w5, w5, w0, w4
.L212:
	cmp	w6, 0
	and	w0, w6, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	bne	.L220
	add	w6, w6, w5
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w6, w5
	asr	x5, x5, 58
	sub	w5, w5, w6, asr 31
	msub	w5, w5, w0, w6
.L220:
	cmp	w21, 0
	and	w21, w21, 1
	csneg	w21, w21, w21, ge
	cmp	w21, 1
	beq	.L443
.L418:
	ldr	x23, [sp, 48]
	.cfi_restore 23
.L221:
	cbz	w5, .L207
	cmp	w5, 1
	beq	.L184
	add	w6, w5, w5, lsr 31
	asr	w6, w6, 1
	cbz	w6, .L224
	cmp	w6, 1
	beq	.L444
	add	w4, w6, w6, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L226
	cmp	w4, 1
	beq	.L445
	add	w1, w4, w4, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L228
	cmp	w1, 1
	beq	.L446
	mov	w0, w5
	bl	multiply.part.0
	mov	w1, 51217
	lsl	w0, w0, 1
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L228:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L230
	lsl	w1, w1, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w1, w4
	asr	x4, x4, 58
	sub	w4, w4, w1, asr 31
	msub	w4, w4, w0, w1
.L226:
	cmp	w6, 0
	and	w6, w6, 1
	csneg	w6, w6, w6, ge
	cmp	w6, 1
	beq	.L231
	lsl	w4, w4, 1
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x6, w4, w6
	asr	x6, x6, 58
	sub	w6, w6, w4, asr 31
	msub	w6, w6, w0, w4
.L224:
	cmp	w5, 0
	and	w0, w5, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	bne	.L232
	add	w5, w5, w6
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x6, w5, w6
	asr	x6, x6, 58
	sub	w6, w6, w5, asr 31
	msub	w6, w6, w0, w5
.L232:
	cmp	w20, 0
	and	w20, w20, 1
	csneg	w20, w20, w20, ge
	cmp	w20, 1
	beq	.L447
.L233:
	mov	w5, 0
	cbz	w6, .L183
	cmp	w6, 1
	beq	.L423
	add	w5, w6, w6, lsr 31
	asr	w5, w5, 1
	cbz	w5, .L236
	cmp	w5, 1
	beq	.L448
	add	w4, w5, w5, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L238
	cmp	w4, 1
	beq	.L449
	add	w1, w4, w4, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L240
	cmp	w1, 1
	beq	.L450
	mov	w0, w6
	bl	multiply.part.0
	mov	w1, 51217
	lsl	w0, w0, 1
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L240:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L242
	lsl	w1, w1, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w1, w4
	asr	x4, x4, 58
	sub	w4, w4, w1, asr 31
	msub	w4, w4, w0, w1
.L238:
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	cmp	w5, 1
	beq	.L243
	lsl	w4, w4, 1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w4, w5
	asr	x5, x5, 58
	sub	w5, w5, w4, asr 31
	msub	w5, w5, w0, w4
.L236:
	cmp	w6, 0
	and	w1, w6, 1
	csneg	w1, w1, w1, ge
	cmp	w1, 1
	bne	.L183
	add	w6, w6, w5
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w6, w5
	asr	x5, x5, 58
	sub	w5, w5, w6, asr 31
	msub	w5, w5, w0, w6
	b	.L183
	.p2align 2,,3
.L448:
	lsl	w0, w6, 1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x5, w0, w5
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w1, w0
	b	.L236
	.p2align 2,,3
.L243:
	add	w4, w6, w4
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x0, w4, w1
	asr	x0, x0, 58
	sub	w0, w0, w4, asr 31
	msub	w0, w0, w2, w4
	lsl	w0, w0, 1
	smull	x5, w0, w1
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w2, w0
	b	.L236
	.p2align 2,,3
.L443:
	.cfi_offset 23, -16
	cbz	w22, .L280
	cmp	w22, 1
	beq	.L418
	lsr	w0, w22, 31
	cmp	w22, 0
	add	w1, w0, w22
	and	w4, w22, 1
	csneg	w7, w4, w4, ge
	asr	w1, w1, 1
	cbz	w1, .L222
	ldr	x23, [sp, 48]
	.cfi_restore 23
	mov	w6, w5
.L209:
	mov	w0, w6
	cmp	w1, 1
	beq	.L223
	bl	multiply.part.0
.L223:
	lsl	w0, w0, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x5, w0, w1
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w2, w0
	cmp	w7, 1
	bne	.L221
	add	w6, w5, w6
	smull	x0, w6, w1
	asr	x0, x0, 58
	sub	w5, w0, w6, asr 31
	msub	w5, w5, w2, w6
	b	.L221
	.p2align 2,,3
.L440:
	.cfi_offset 23, -16
	lsl	w0, w6, 1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x5, w0, w5
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w1, w0
	b	.L212
	.p2align 2,,3
.L435:
	cbz	w22, .L280
	cmp	w22, 1
	beq	.L280
	lsr	w0, w22, 31
	and	w4, w22, 1
.L255:
	add	w1, w0, w22
	cmp	w22, 0
	csneg	w7, w4, w4, ge
	asr	w1, w1, 1
	cbz	w1, .L420
	mov	w6, 0
	ldr	x23, [sp, 48]
	.cfi_restore 23
	b	.L209
	.p2align 2,,3
.L445:
	lsl	w0, w5, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
	b	.L226
	.p2align 2,,3
.L450:
	lsl	w0, w6, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L240
	.p2align 2,,3
.L439:
	.cfi_offset 23, -16
	add	w5, w5, w6
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x6, w5, w6
	asr	x6, x6, 58
	sub	w6, w6, w5, asr 31
	msub	w6, w6, w0, w5
	b	.L202
.L434:
	cbz	w22, .L189
	cmp	w22, 1
	beq	.L193
	lsr	w0, w22, 31
	cmp	w22, 0
	add	w1, w0, w22
	and	w4, w22, 1
	mov	w5, w23
	csneg	w7, w4, w4, ge
	asr	w1, w1, 1
	cbnz	w1, .L191
	cmp	w7, 1
	beq	.L193
.L190:
	cmp	w21, 0
	and	w21, w21, 1
	csneg	w21, w21, w21, ge
	cmp	w21, 1
	beq	.L255
	ldr	x23, [sp, 48]
	.cfi_restore 23
	b	.L207
	.p2align 2,,3
.L431:
	add	w1, w5, w1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w1, w5
	asr	x5, x5, 58
	sub	w5, w5, w1, asr 31
	msub	w5, w5, w0, w1
	b	.L182
	.p2align 2,,3
.L444:
	lsl	w0, w5, 1
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x6, w0, w6
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w1, w0
	b	.L224
	.p2align 2,,3
.L449:
	lsl	w0, w6, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
	b	.L238
	.p2align 2,,3
.L430:
	lsl	w0, w5, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L245
	.p2align 2,,3
.L231:
	add	w4, w5, w4
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x0, w4, w1
	asr	x0, x0, 58
	sub	w0, w0, w4, asr 31
	msub	w0, w0, w2, w4
	lsl	w0, w0, 1
	smull	x6, w0, w1
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w2, w0
	b	.L224
	.p2align 2,,3
.L242:
	add	w1, w6, w1
	mov	w2, 51217
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w3, w1
	lsl	w0, w0, 1
	smull	x4, w0, w2
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w3, w0
	b	.L238
	.p2align 2,,3
.L189:
	.cfi_offset 23, -16
	cmp	w21, 0
	and	w21, w21, 1
	csneg	w21, w21, w21, ge
	cmp	w21, 1
	bne	.L421
	.p2align 3,,7
.L280:
	mov	w5, 0
	ldr	x23, [sp, 48]
	.cfi_remember_state
	.cfi_restore 23
	b	.L183
	.p2align 2,,3
.L219:
	.cfi_restore_state
	add	w4, w6, w4
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x0, w4, w1
	asr	x0, x0, 58
	sub	w0, w0, w4, asr 31
	msub	w0, w0, w2, w4
	lsl	w0, w0, 1
	smull	x5, w0, w1
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w2, w0
	b	.L212
	.p2align 2,,3
.L230:
	.cfi_restore 23
	add	w1, w5, w1
	mov	w2, 51217
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w3, w1
	lsl	w0, w0, 1
	smull	x4, w0, w2
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w3, w0
	b	.L226
	.p2align 2,,3
.L436:
	.cfi_offset 23, -16
	lsl	w0, w0, 1
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x6, w0, w6
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w1, w0
	b	.L194
	.p2align 2,,3
.L441:
	lsl	w0, w6, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
	b	.L214
.L446:
	.cfi_restore 23
	lsl	w0, w5, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L228
.L201:
	.cfi_offset 23, -16
	add	w4, w5, w4
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x0, w4, w1
	asr	x0, x0, 58
	sub	w0, w0, w4, asr 31
	msub	w0, w0, w2, w4
	lsl	w0, w0, 1
	smull	x6, w0, w1
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w2, w0
	b	.L194
.L222:
	cmp	w7, 1
	beq	.L418
.L420:
	ldr	x23, [sp, 48]
	.cfi_restore 23
	b	.L208
.L429:
	cmp	w5, w7
	bne	.L248
	cmp	w19, 0
	and	w19, w19, 1
	csneg	w19, w19, w19, ge
	cmp	w19, 1
	bne	.L182
	b	.L256
.L218:
	.cfi_offset 23, -16
	add	w1, w6, w1
	mov	w2, 51217
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w3, w1
	lsl	w0, w0, 1
	smull	x4, w0, w2
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w3, w0
	b	.L214
.L437:
	lsl	w0, w0, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
	b	.L196
.L442:
	lsl	w0, w6, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L216
.L200:
	add	w1, w1, w5
	mov	w2, 51217
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w3, w1
	lsl	w0, w0, 1
	smull	x4, w0, w2
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w3, w0
	b	.L196
.L413:
	ldr	x23, [sp, 48]
	.cfi_remember_state
	.cfi_restore 23
	b	.L183
.L193:
	.cfi_restore_state
	cmp	w21, 0
	and	w21, w21, 1
	csneg	w21, w21, w21, ge
	ldr	x23, [sp, 48]
	.cfi_remember_state
	.cfi_restore 23
	cmp	w21, 1
	bne	.L184
	b	.L258
.L204:
	.cfi_restore_state
	cmp	w7, 1
	bne	.L190
	cbz	w6, .L188
	b	.L206
.L438:
	lsl	w0, w0, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L198
.L447:
	.cfi_restore 23
	cbz	w22, .L424
	cmp	w22, 1
	beq	.L233
	mov	w1, 2
	cmp	w22, 0
	and	w4, w22, 1
	sdiv	w1, w22, w1
	csneg	w5, w4, w4, ge
	cbz	w1, .L234
	mov	w7, w6
	b	.L249
.L234:
	cmp	w5, 1
	bne	.L248
	b	.L233
	.cfi_endproc
.LFE6:
	.size	power.part.0, .-power.part.0
	.align	2
	.p2align 4,,11
	.global	multiply
	.type	multiply, %function
multiply:
.LFB0:
	.cfi_startproc
	cbz	w1, .L459
	mov	w6, w1
	mov	w5, w0
	cmp	w1, 1
	beq	.L470
	stp	x29, x30, [sp, -16]!
	.cfi_def_cfa_offset 16
	.cfi_offset 29, -16
	.cfi_offset 30, -8
	add	w4, w1, w1, lsr 31
	mov	x29, sp
	asr	w4, w4, 1
	cbz	w4, .L454
	cmp	w4, 1
	beq	.L471
	add	w2, w4, w4, lsr 31
	asr	w2, w2, 1
	cbz	w2, .L456
	cmp	w2, 1
	beq	.L472
	mov	w1, w2
	bl	multiply.part.0
	mov	w2, 51217
	mov	w1, 1
	movk	w2, 0x1135, lsl 16
	movk	w1, 0x3b80, lsl 16
.L469:
	lsl	w0, w0, 1
	smull	x2, w0, w2
	asr	x2, x2, 58
	sub	w2, w2, w0, asr 31
	msub	w2, w2, w1, w0
.L456:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L458
	lsl	w2, w2, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w2, w4
	asr	x4, x4, 58
	sub	w4, w4, w2, asr 31
	msub	w4, w4, w0, w2
.L454:
	cmp	w6, 0
	and	w1, w6, 1
	csneg	w1, w1, w1, ge
	cmp	w1, 1
	bne	.L451
	add	w0, w5, w4
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
.L451:
	mov	w0, w4
	ldp	x29, x30, [sp], 16
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L470:
	mov	w4, 51217
	mov	w0, 1
	movk	w4, 0x1135, lsl 16
	movk	w0, 0x3b80, lsl 16
	smull	x4, w5, w4
	asr	x4, x4, 58
	sub	w4, w4, w5, asr 31
	msub	w4, w4, w0, w5
	mov	w0, w4
	ret
	.p2align 2,,3
.L459:
	mov	w4, 0
	mov	w0, w4
	ret
	.p2align 2,,3
.L471:
	.cfi_def_cfa_offset 16
	.cfi_offset 29, -16
	.cfi_offset 30, -8
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x0, w0, w1
	asr	x0, x0, 58
	sub	w0, w0, w5, asr 31
	msub	w0, w0, w2, w5
	lsl	w0, w0, 1
	smull	x4, w0, w1
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w2, w0
	b	.L454
	.p2align 2,,3
.L458:
	add	w2, w5, w2
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w2, w1
	asr	x0, x0, 58
	sub	w0, w0, w2, asr 31
	msub	w0, w0, w3, w2
	lsl	w0, w0, 1
	smull	x4, w0, w1
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w3, w0
	b	.L454
	.p2align 2,,3
.L472:
	mov	w2, 51217
	mov	w1, 1
	movk	w2, 0x1135, lsl 16
	movk	w1, 0x3b80, lsl 16
	smull	x0, w0, w2
	asr	x0, x0, 58
	sub	w0, w0, w5, asr 31
	msub	w0, w0, w1, w5
	b	.L469
	.cfi_endproc
.LFE0:
	.size	multiply, .-multiply
	.align	2
	.p2align 4,,11
	.global	power
	.type	power, %function
power:
.LFB1:
	.cfi_startproc
	cbnz	w1, .L561
	mov	w5, 1
	mov	w0, w5
	ret
	.p2align 2,,3
.L561:
	stp	x29, x30, [sp, -16]!
	.cfi_def_cfa_offset 16
	.cfi_offset 29, -16
	.cfi_offset 30, -8
	add	w2, w1, w1, lsr 31
	mov	w8, w1
	mov	x29, sp
	asr	w2, w2, 1
	mov	w10, w0
	cmp	w2, 0
	mov	w5, 1
	cbz	w2, .L475
	add	w1, w2, w2, lsr 31
	and	w2, w2, w5
	csneg	w9, w2, w2, ge
	asr	w1, w1, 1
	cbnz	w1, .L562
.L476:
	mov	w5, 1
	cmp	w9, w5
	beq	.L563
	.p2align 3,,7
.L475:
	cmp	w8, 0
	and	w8, w8, 1
	csneg	w8, w8, w8, ge
	cmp	w8, 1
	beq	.L564
.L473:
	mov	w0, w5
	ldp	x29, x30, [sp], 16
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L562:
	.cfi_restore_state
	bl	power.part.0
	mov	w5, w0
	cbnz	w0, .L477
	cmp	w9, 1
	bne	.L475
	cmp	w10, 1
	bls	.L475
	lsr	w0, w10, 31
	cmp	w10, 0
	add	w1, w0, w10
	and	w7, w10, 1
	csneg	w6, w7, w7, ge
	asr	w1, w1, 1
	cbz	w1, .L478
.L479:
	mov	w0, w5
	cmp	w1, 1
	beq	.L493
	bl	multiply.part.0
.L493:
	lsl	w0, w0, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x4, w0, w1
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w2, w0
	cmp	w6, 1
	bne	.L491
	add	w5, w4, w5
	smull	x0, w5, w1
	asr	x0, x0, 58
	sub	w4, w0, w5, asr 31
	msub	w4, w4, w2, w5
	b	.L491
	.p2align 2,,3
.L564:
	cbz	w10, .L514
.L503:
	cmp	w10, 1
	beq	.L473
	lsr	w0, w10, 31
	and	w7, w10, 1
.L502:
	add	w1, w0, w10
	asr	w1, w1, 1
	cbz	w1, .L499
	cmp	w1, 1
	beq	.L565
	mov	w0, w5
	bl	multiply.part.0
	mov	w1, 51217
	lsl	w0, w0, 1
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L499:
	cmp	w10, 0
	csneg	w0, w7, w7, ge
	cmp	w0, 1
	beq	.L566
	mov	w5, w1
	b	.L473
	.p2align 2,,3
.L477:
	cmp	w0, 1
	beq	.L476
	add	w4, w0, w0, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L482
	cmp	w4, 1
	beq	.L567
	add	w6, w4, w4, lsr 31
	asr	w6, w6, 1
	cbz	w6, .L484
	cmp	w6, 1
	beq	.L568
	add	w1, w6, w6, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L486
	cmp	w1, 1
	beq	.L569
	bl	multiply.part.0
	lsl	w0, w0, 1
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L486:
	cmp	w6, 0
	and	w6, w6, 1
	csneg	w6, w6, w6, ge
	cmp	w6, 1
	beq	.L488
	lsl	w1, w1, 1
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x6, w1, w6
	asr	x6, x6, 58
	sub	w6, w6, w1, asr 31
	msub	w6, w6, w0, w1
.L484:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L489
	lsl	w6, w6, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w6, w4
	asr	x4, x4, 58
	sub	w4, w4, w6, asr 31
	msub	w4, w4, w0, w6
.L482:
	cmp	w5, 0
	and	w0, w5, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	bne	.L490
	add	w5, w4, w5
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w5, w4
	asr	x4, x4, 58
	sub	w4, w4, w5, asr 31
	msub	w4, w4, w0, w5
.L490:
	cmp	w9, 1
	beq	.L570
.L491:
	mov	w5, 0
	cbz	w4, .L475
	cmp	w4, 1
	beq	.L513
	add	w5, w4, w4, lsr 31
	asr	w5, w5, 1
	cbz	w5, .L494
	cmp	w5, 1
	beq	.L571
	add	w1, w5, w5, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L496
	cmp	w1, 1
	beq	.L572
	mov	w0, w4
	bl	multiply.part.0
	mov	w1, 51217
	lsl	w0, w0, 1
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
.L496:
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	cmp	w5, 1
	beq	.L498
	lsl	w1, w1, 1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w1, w5
	asr	x5, x5, 58
	sub	w5, w5, w1, asr 31
	msub	w5, w5, w0, w1
.L494:
	cmp	w4, 0
	and	w0, w4, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	bne	.L475
	add	w4, w4, w5
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w4, w5
	asr	x5, x5, 58
	sub	w5, w5, w4, asr 31
	msub	w5, w5, w0, w4
	b	.L475
	.p2align 2,,3
.L514:
	mov	w5, 0
	b	.L473
	.p2align 2,,3
.L566:
	add	w1, w5, w1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x5, w1, w5
	asr	x5, x5, 58
	sub	w5, w5, w1, asr 31
	msub	w5, w5, w0, w1
	b	.L473
	.p2align 2,,3
.L567:
	lsl	w0, w0, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
	b	.L482
	.p2align 2,,3
.L572:
	lsl	w0, w4, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L496
	.p2align 2,,3
.L563:
	cbz	w10, .L510
	cmp	w10, w5
	beq	.L473
	lsr	w0, w10, 31
	cmp	w10, 0
	add	w1, w0, w10
	and	w7, w10, w5
	csneg	w6, w7, w7, ge
	asr	w1, w1, 1
	cbnz	w1, .L479
	cmp	w6, w5
	beq	.L573
.L478:
	cmp	w8, 0
	and	w8, w8, 1
	csneg	w8, w8, w8, ge
	mov	w5, 0
	cmp	w8, 1
	bne	.L473
	b	.L502
	.p2align 2,,3
.L571:
	lsl	w0, w4, 1
	mov	w5, 51217
	movk	w5, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x5, w0, w5
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w1, w0
	b	.L494
	.p2align 2,,3
.L570:
	cbz	w10, .L510
	cmp	w10, 1
	beq	.L491
	lsr	w0, w10, 31
	cmp	w10, 0
	add	w1, w0, w10
	and	w7, w10, 1
	csneg	w6, w7, w7, ge
	asr	w1, w1, 1
	cbz	w1, .L492
	mov	w5, w4
	b	.L479
	.p2align 2,,3
.L498:
	add	w1, w4, w1
	mov	w2, 51217
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w3, w1
	lsl	w0, w0, 1
	smull	x5, w0, w2
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w3, w0
	b	.L494
	.p2align 2,,3
.L510:
	mov	w5, 0
	b	.L475
	.p2align 2,,3
.L565:
	lsl	w0, w5, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L499
	.p2align 2,,3
.L489:
	add	w6, w6, w5
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x0, w6, w1
	asr	x0, x0, 58
	sub	w0, w0, w6, asr 31
	msub	w0, w0, w2, w6
	lsl	w0, w0, 1
	smull	x4, w0, w1
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w2, w0
	b	.L482
	.p2align 2,,3
.L568:
	lsl	w0, w0, 1
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x6, w0, w6
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w1, w0
	b	.L484
.L513:
	mov	w5, w4
	b	.L475
.L488:
	add	w1, w5, w1
	mov	w2, 51217
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	movk	w3, 0x3b80, lsl 16
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w3, w1
	lsl	w0, w0, 1
	smull	x6, w0, w2
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w3, w0
	b	.L484
.L569:
	lsl	w0, w0, 1
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w2, w0
	b	.L486
.L492:
	cmp	w6, 1
	bne	.L478
	b	.L491
.L573:
	cmp	w8, 0
	and	w8, w8, 1
	csneg	w5, w8, w8, ge
	cmp	w5, 1
	beq	.L503
	mov	w5, w9
	b	.L473
	.cfi_endproc
.LFE1:
	.size	power, .-power
	.align	2
	.p2align 4,,11
	.global	memmove
	.type	memmove, %function
memmove:
.LFB2:
	.cfi_startproc
	cmp	w3, 0
	ble	.L580
	add	x6, x0, w1, sxtw 2
	add	x5, x2, 4
	sub	x5, x6, x5
	sub	w4, w3, #1
	cmp	x5, 8
	ccmp	w4, 5, 0, hi
	bls	.L581
	lsr	w5, w3, 2
	mov	x4, 0
	lsl	x5, x5, 4
	.p2align 3,,7
.L577:
	ldr	q0, [x2, x4]
	str	q0, [x6, x4]
	add	x4, x4, 16
	cmp	x4, x5
	bne	.L577
	and	w4, w3, -4
	tst	x3, 3
	beq	.L579
	uxtw	x5, w4
	add	w7, w1, w4
	add	w6, w4, 1
	lsl	x8, x5, 2
	ldr	w5, [x2, x5, lsl 2]
	str	w5, [x0, w7, sxtw 2]
	cmp	w3, w6
	ble	.L579
	add	x2, x2, x8
	add	w6, w1, w6
	add	w4, w4, 2
	ldr	w5, [x2, 4]
	str	w5, [x0, w6, sxtw 2]
	cmp	w3, w4
	ble	.L579
	add	w1, w1, w4
	ldr	w2, [x2, 8]
	str	w2, [x0, w1, sxtw 2]
.L579:
	mov	w0, w3
.L574:
	ret
	.p2align 2,,3
.L581:
	mov	x0, 0
	.p2align 3,,7
.L576:
	ldr	w1, [x2, x0, lsl 2]
	str	w1, [x6, x0, lsl 2]
	add	x0, x0, 1
	cmp	w3, w0
	bgt	.L576
	mov	w0, w3
	b	.L574
	.p2align 2,,3
.L580:
	mov	w0, 0
	ret
	.cfi_endproc
.LFE2:
	.size	memmove, .-memmove
	.align	2
	.p2align 4,,11
	.global	fft
	.type	fft, %function
fft:
.LFB3:
	.cfi_startproc
	cmp	w2, 1
	beq	.L585
	b	fft.part.0
	.p2align 2,,3
.L585:
	mov	w0, w2
	ret
	.cfi_endproc
.LFE3:
	.size	fft, .-fft
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB4:
	.cfi_startproc
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	adrp	x20, a
	add	x0, x20, :lo12:a
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	adrp	x22, b
	adrp	x21, .LANCHOR0
	str	x23, [sp, 48]
	.cfi_offset 23, -16
	bl	getarray
	mov	w19, w0
	add	x0, x22, :lo12:b
	bl	getarray
	mov	w23, w0
	add	w19, w19, w23
	mov	w0, 60
	bl	_sysy_starttime
	sub	w19, w19, #1
	mov	w8, 1
	str	w8, [x21, #:lo12:.LANCHOR0]
	cmp	w19, w8
	ble	.L587
	.p2align 3,,7
.L588:
	lsl	w8, w8, 1
	cmp	w8, w19
	blt	.L588
	mov	w1, 998244352
	str	w8, [x21, #:lo12:.LANCHOR0]
	mov	w3, 1
	udiv	w1, w1, w8
	cbz	w1, .L657
	mov	w0, 5
	bl	power.part.0
	mov	w3, w0
.L657:
	mov	w2, w8
	add	x0, x20, :lo12:a
	mov	w1, 0
	bl	fft.part.0
.L661:
	ldr	w10, [x21, #:lo12:.LANCHOR0]
	mov	w1, 998244352
	mov	w3, 1
	sdiv	w1, w1, w10
	cbz	w1, .L590
	mov	w0, 5
	bl	power.part.0
	mov	w3, w0
.L590:
	cmp	w10, 1
	beq	.L591
	mov	w2, w10
	add	x0, x22, :lo12:b
	mov	w1, 0
	bl	fft.part.0
	ldr	w10, [x21, #:lo12:.LANCHOR0]
	cmp	w10, 0
	ble	.L592
.L591:
	mov	w14, 51217
	mov	w13, 1
	add	x22, x22, :lo12:b
	add	x9, x20, :lo12:a
	mov	x5, 0
	movk	w14, 0x1135, lsl 16
	movk	w13, 0x3b80, lsl 16
	mov	w15, 2
	.p2align 3,,7
.L602:
	ldr	w4, [x22, x5, lsl 2]
	lsl	x11, x5, 2
	ldr	w7, [x9, x5, lsl 2]
	cbz	w4, .L593
	cmp	w4, 1
	beq	.L803
	add	w6, w4, w4, lsr 31
	asr	w6, w6, 1
	cbz	w6, .L595
	cmp	w6, 1
	beq	.L806
	add	w8, w6, w6, lsr 31
	asr	w8, w8, 1
	cbz	w8, .L597
	cmp	w8, 1
	beq	.L807
	sdiv	w1, w8, w15
	cbz	w1, .L599
	cmp	w1, 1
	beq	.L808
	mov	w0, w7
	bl	multiply.part.0
	mov	w1, w0
.L599:
	lsl	w1, w1, 1
	cmp	w8, 0
	and	w0, w8, 1
	csneg	w0, w0, w0, ge
	sdiv	w8, w1, w13
	msub	w8, w8, w13, w1
	cmp	w0, 1
	beq	.L809
.L597:
	lsl	w8, w8, 1
	cmp	w6, 0
	and	w6, w6, 1
	csneg	w6, w6, w6, ge
	smull	x0, w8, w14
	asr	x0, x0, 58
	sub	w0, w0, w8, asr 31
	msub	w0, w0, w13, w8
	cmp	w6, 1
	beq	.L601
.L802:
	lsl	w0, w0, 1
	smull	x6, w0, w14
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w13, w0
.L595:
	cmp	w4, 0
	and	w0, w4, 1
	csneg	w0, w0, w0, ge
	mov	w4, w6
	cmp	w0, 1
	beq	.L810
.L593:
	add	x5, x5, 1
	str	w4, [x9, x11]
	cmp	w10, w5
	bgt	.L602
.L592:
	mov	w1, -998244352
	mov	w0, 998244352
	mov	w3, 1
	sdiv	w1, w1, w10
	adds	w1, w1, w0
	beq	.L603
	mov	w0, 5
	bl	power.part.0
	mov	w3, w0
.L603:
	cmp	w10, 1
	beq	.L604
	mov	w2, w10
	add	x0, x20, :lo12:a
	mov	w1, 0
	bl	fft.part.0
	ldr	w10, [x21, #:lo12:.LANCHOR0]
	cmp	w10, 0
	ble	.L645
.L605:
	mov	w9, 1
	mov	w12, 51217
	asr	w13, w10, 1
	and	w14, w10, 1
	asr	w15, w10, 2
	add	x11, x20, :lo12:a
	mov	x8, 0
	movk	w9, 0x3b80, lsl 16
	movk	w12, 0x1135, lsl 16
	.p2align 3,,7
.L644:
	mov	w0, w10
	mov	w1, 62390271
	bl	power.part.0
	lsl	x18, x8, 2
	ldr	w6, [x11, x8, lsl 2]
	mov	w4, w0
	cbz	w0, .L811
	cmp	w0, 1
	beq	.L812
	mov	w1, 2
	sdiv	w1, w0, w1
	cbz	w1, .L611
	cmp	w1, 1
	beq	.L813
	bl	multiply.part.0
	mov	w1, w0
.L611:
	lsl	w1, w1, 1
	and	w0, w4, 1
	cmp	w4, 0
	csneg	w2, w0, w0, ge
	sdiv	w0, w1, w9
	msub	w0, w0, w9, w1
	cmp	w2, 1
	beq	.L814
	mov	w4, w0
.L613:
	cmp	w10, 1
	beq	.L815
.L608:
	mov	w0, w4
	mov	w1, w10
	bl	multiply.part.0
	mov	w4, w0
	cbz	w0, .L614
	cmp	w0, 1
	beq	.L816
.L654:
	add	w5, w4, w4, lsr 31
	mov	w1, 0
	asr	w5, w5, 1
	cbz	w5, .L616
	cmp	w5, 1
	beq	.L671
	mov	w1, 2
	sdiv	w1, w5, w1
	cbz	w1, .L617
	cmp	w1, 1
	beq	.L672
	mov	w0, w4
	bl	multiply.part.0
	mov	w1, w0
.L617:
	lsl	w0, w1, 1
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	sdiv	w1, w0, w9
	msub	w1, w1, w9, w0
	cmp	w5, 1
	bne	.L616
	add	w1, w1, w4
	sdiv	w0, w1, w9
	msub	w1, w0, w9, w1
	.p2align 3,,7
.L616:
	lsl	w1, w1, 1
	and	w0, w4, 1
	cmp	w4, 0
	csneg	w2, w0, w0, ge
	smull	x0, w1, w12
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w9, w1
	cmp	w2, 1
	beq	.L817
	mov	w4, w0
.L618:
	cmp	w10, 1
	beq	.L818
.L614:
	mov	w0, w4
	mov	w1, w10
	bl	multiply.part.0
	mov	w4, w0
	cbz	w0, .L819
	cmp	w4, 1
	beq	.L820
.L663:
	add	w5, w4, w4, lsr 31
	mov	w0, 0
	asr	w5, w5, 1
	cbz	w5, .L619
	mov	w0, w4
	cmp	w5, 1
	beq	.L619
	add	w1, w5, w5, lsr 31
	asr	w1, w1, 1
	cbz	w1, .L620
	cmp	w1, 1
	beq	.L676
	bl	multiply.part.0
	mov	w1, w0
.L620:
	lsl	w1, w1, 1
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	smull	x0, w1, w12
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w9, w1
	cmp	w5, 1
	bne	.L619
	add	w0, w0, w4
	sdiv	w1, w0, w9
	msub	w0, w1, w9, w0
	.p2align 3,,7
.L619:
	lsl	w0, w0, 1
	cmp	w4, 0
	and	w1, w4, 1
	csneg	w1, w1, w1, ge
	smull	x7, w0, w12
	asr	x7, x7, 58
	sub	w7, w7, w0, asr 31
	msub	w7, w7, w9, w0
	cmp	w1, 1
	bne	.L621
	add	w7, w7, w4
	sdiv	w0, w7, w9
	msub	w7, w0, w9, w7
.L621:
	cmp	w10, 1
	beq	.L821
.L651:
	cmp	w13, 1
	beq	.L822
	mov	w1, w13
	mov	w0, w7
	bl	multiply.part.0
.L648:
	lsl	w0, w0, 1
	sdiv	w5, w0, w9
	msub	w5, w5, w9, w0
	cbnz	w14, .L823
.L622:
	cbz	w5, .L625
	cmp	w5, 1
	beq	.L625
.L647:
	add	w4, w5, w5, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L824
	cmp	w4, 1
	beq	.L825
	add	w7, w4, w4, lsr 31
	mov	w1, 0
	asr	w7, w7, 1
	cbz	w7, .L628
	mov	w1, w5
	cmp	w7, 1
	beq	.L628
	mov	w1, 2
	sdiv	w1, w7, w1
	cbz	w1, .L629
	cmp	w1, 1
	beq	.L679
	mov	w0, w5
	bl	multiply.part.0
	mov	w1, w0
.L629:
	lsl	w0, w1, 1
	cmp	w7, 0
	and	w7, w7, 1
	csneg	w7, w7, w7, ge
	sdiv	w1, w0, w9
	msub	w1, w1, w9, w0
	cmp	w7, 1
	bne	.L628
	add	w1, w1, w5
	sdiv	w0, w1, w9
	msub	w1, w0, w9, w1
	.p2align 3,,7
.L628:
	lsl	w1, w1, 1
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	smull	x0, w1, w12
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w9, w1
	cmp	w4, 1
	beq	.L630
	lsl	w0, w0, 1
	smull	x4, w0, w12
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w9, w0
.L627:
	cmp	w5, 0
	and	w0, w5, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L624
.L631:
	mov	w5, w4
	cmp	w10, 1
	beq	.L634
.L625:
	mov	w0, w5
	cmp	w13, 1
	beq	.L633
	cmp	w15, 1
	beq	.L680
	mov	w1, w15
	mov	w0, w5
	bl	multiply.part.0
.L632:
	lsl	w1, w0, 1
	sdiv	w0, w1, w9
	msub	w0, w0, w9, w1
	tbz	x13, 0, .L633
	add	w0, w0, w5
	sdiv	w1, w0, w9
	msub	w0, w1, w9, w0
.L633:
	lsl	w0, w0, 1
	smull	x4, w0, w12
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w9, w0
	cbnz	w14, .L826
.L634:
	cbz	w4, .L681
.L827:
	cmp	w4, 1
	bne	.L636
.L805:
	smull	x5, w6, w12
	asr	x5, x5, 58
	sub	w5, w5, w6, asr 31
	msub	w5, w5, w9, w6
.L635:
	add	x8, x8, 1
	str	w5, [x11, x18]
	cmp	w10, w8
	bgt	.L644
.L645:
	mov	w0, 79
	bl	_sysy_stoptime
	add	x1, x20, :lo12:a
	mov	w0, w19
	bl	putarray
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldr	x23, [sp, 48]
	ldp	x29, x30, [sp], 64
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 23
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L810:
	.cfi_restore_state
	add	w7, w7, w6
.L803:
	smull	x4, w7, w14
	asr	x4, x4, 58
	sub	w4, w4, w7, asr 31
	msub	w4, w4, w13, w7
	b	.L593
	.p2align 2,,3
.L806:
	smull	x0, w7, w14
	asr	x0, x0, 58
	sub	w0, w0, w7, asr 31
	msub	w0, w0, w13, w7
	b	.L802
.L601:
	add	w0, w7, w0
	sdiv	w1, w0, w13
	msub	w0, w1, w13, w0
	lsl	w0, w0, 1
	sdiv	w6, w0, w13
	msub	w6, w6, w13, w0
	b	.L595
.L809:
	add	w8, w7, w8
	sdiv	w0, w8, w13
	msub	w8, w0, w13, w8
	b	.L597
.L807:
	sdiv	w8, w7, w13
	msub	w8, w8, w13, w7
	b	.L597
.L811:
	cmp	w10, 1
	bne	.L608
.L607:
	add	x0, x20, :lo12:a
	str	wzr, [x0, x18]
	b	.L645
.L604:
	ldr	w10, [x21, #:lo12:.LANCHOR0]
	b	.L605
.L826:
	add	w5, w4, w5
	sdiv	w4, w5, w9
	msub	w4, w4, w9, w5
	cbnz	w4, .L827
.L681:
	mov	w5, 0
	b	.L635
.L823:
	add	w7, w5, w7
	sdiv	w5, w7, w9
	msub	w5, w5, w9, w7
	b	.L622
.L813:
	sdiv	w1, w0, w9
	msub	w1, w1, w9, w0
	b	.L611
	.p2align 2,,3
.L636:
	add	w5, w4, w4, lsr 31
	asr	w5, w5, 1
	cbz	w5, .L637
	cmp	w5, 1
	beq	.L828
	add	w7, w5, w5, lsr 31
	asr	w7, w7, 1
	cbz	w7, .L639
	cmp	w7, 1
	beq	.L829
	mov	w1, 2
	sdiv	w1, w7, w1
	cbz	w1, .L641
	cmp	w1, 1
	beq	.L830
	mov	w0, w6
	bl	multiply.part.0
	mov	w1, w0
.L641:
	lsl	w1, w1, 1
	cmp	w7, 0
	and	w0, w7, 1
	csneg	w0, w0, w0, ge
	sdiv	w7, w1, w9
	msub	w7, w7, w9, w1
	cmp	w0, 1
	bne	.L639
	add	w7, w6, w7
	sdiv	w0, w7, w9
	msub	w7, w0, w9, w7
	.p2align 3,,7
.L639:
	lsl	w7, w7, 1
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	smull	x0, w7, w12
	asr	x0, x0, 58
	sub	w0, w0, w7, asr 31
	msub	w0, w0, w9, w7
	cmp	w5, 1
	beq	.L643
.L804:
	lsl	w0, w0, 1
	smull	x5, w0, w12
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w9, w0
.L637:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	bne	.L635
	add	w6, w6, w5
	b	.L805
	.p2align 2,,3
.L624:
	add	w5, w4, w5
	smull	x4, w5, w12
	asr	x4, x4, 58
	sub	w4, w4, w5, asr 31
	msub	w4, w4, w9, w5
	b	.L631
	.p2align 2,,3
.L824:
	cmp	w5, 0
	and	w0, w5, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L624
	cmp	w10, 1
	beq	.L607
	mov	w5, 0
	b	.L625
	.p2align 2,,3
.L825:
	lsl	w0, w5, 1
	smull	x4, w0, w12
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w9, w0
	b	.L627
	.p2align 2,,3
.L828:
	smull	x0, w6, w12
	asr	x0, x0, 58
	sub	w0, w0, w6, asr 31
	msub	w0, w0, w9, w6
	b	.L804
.L630:
	add	w0, w0, w5
	sdiv	w1, w0, w9
	msub	w0, w1, w9, w0
	lsl	w0, w0, 1
	sdiv	w4, w0, w9
	msub	w4, w4, w9, w0
	b	.L627
.L643:
	add	w0, w6, w0
	sdiv	w1, w0, w9
	msub	w0, w1, w9, w0
	lsl	w0, w0, 1
	sdiv	w5, w0, w9
	msub	w5, w5, w9, w0
	b	.L637
.L821:
	cbz	w7, .L607
	cmp	w7, 1
	beq	.L805
	mov	w5, w7
	b	.L647
.L829:
	sdiv	w7, w6, w9
	msub	w7, w7, w9, w6
	b	.L639
.L816:
	cmp	w10, 1
	bne	.L614
	b	.L805
.L817:
	add	w0, w0, w4
	sdiv	w4, w0, w9
	msub	w4, w4, w9, w0
	b	.L618
.L818:
	cbz	w4, .L607
	cmp	w4, 1
	bne	.L663
	b	.L805
.L819:
	mov	w7, 0
	b	.L651
.L671:
	mov	w1, w4
	b	.L616
.L680:
	mov	w0, w5
	b	.L632
.L676:
	mov	w1, w4
	b	.L620
.L679:
	mov	w1, w5
	b	.L629
.L830:
	sdiv	w1, w6, w9
	msub	w1, w1, w9, w6
	b	.L641
.L808:
	sdiv	w1, w7, w13
	msub	w1, w1, w13, w7
	b	.L599
.L814:
	add	w0, w4, w0
	sdiv	w4, w0, w9
	msub	w4, w4, w9, w0
	b	.L613
.L822:
	mov	w0, w7
	b	.L648
.L587:
	mov	w1, 998244352
	mov	w0, 5
	bl	power.part.0
	b	.L661
.L672:
	mov	w1, w4
	b	.L617
.L812:
	cmp	w10, 1
	bne	.L608
	b	.L805
.L815:
	cbz	w4, .L607
	cmp	w4, 1
	bne	.L654
	b	.L805
.L820:
	mov	w7, w4
	b	.L651
	.cfi_endproc
.LFE4:
	.size	main, .-main
	.global	c
	.global	b
	.global	a
	.global	temp
	.global	d
	.bss
	.align	4
	.set	.LANCHOR0,. + 0
	.type	d, %object
	.size	d, 4
d:
	.zero	4
	.zero	12
	.type	c, %object
	.size	c, 8388608
c:
	.zero	8388608
	.type	b, %object
	.size	b, 8388608
b:
	.zero	8388608
	.type	a, %object
	.size	a, 8388608
a:
	.zero	8388608
	.type	temp, %object
	.size	temp, 8388608
temp:
	.zero	8388608
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
