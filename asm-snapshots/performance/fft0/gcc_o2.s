	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	multiply
	.type	multiply, %function
multiply:
.LFB0:
	.cfi_startproc
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	mov	w19, 0
	cbz	w1, .L1
	stp	x21, x22, [sp, 32]
	.cfi_offset 22, -8
	.cfi_offset 21, -16
	mov	w22, w1
	mov	w21, w0
	cmp	w1, 1
	beq	.L21
	add	w19, w1, w1, lsr 31
	asr	w19, w19, 1
	cbz	w19, .L4
	cmp	w19, 1
	beq	.L22
	add	w20, w19, w19, lsr 31
	asr	w20, w20, 1
	cbz	w20, .L6
	cmp	w20, 1
	beq	.L23
	add	w1, w20, w20, lsr 31
	asr	w1, w1, 1
	bl	multiply
	mov	w2, 51217
	lsl	w0, w0, 1
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	cmp	w20, 0
	movk	w3, 0x3b80, lsl 16
	smull	x1, w0, w2
	and	w20, w20, 1
	csneg	w20, w20, w20, ge
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w3, w0
	cmp	w20, 1
	beq	.L8
	lsl	w1, w1, 1
	smull	x2, w1, w2
	asr	x2, x2, 58
	sub	w20, w2, w1, asr 31
	msub	w20, w20, w3, w1
.L6:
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
.L4:
	cmp	w22, 0
	and	w1, w22, 1
	csneg	w1, w1, w1, ge
	cmp	w1, 1
	beq	.L24
.L18:
	ldp	x21, x22, [sp, 32]
	.cfi_restore 22
	.cfi_restore 21
.L1:
	mov	w0, w19
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L21:
	.cfi_def_cfa_offset 48
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	.cfi_offset 21, -16
	.cfi_offset 22, -8
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	w19, 51217
	mov	w0, 1
	movk	w19, 0x1135, lsl 16
	movk	w0, 0x3b80, lsl 16
	smull	x19, w21, w19
	asr	x19, x19, 58
	sub	w19, w19, w21, asr 31
	msub	w19, w19, w0, w21
	ldp	x21, x22, [sp, 32]
	.cfi_remember_state
	.cfi_restore 22
	.cfi_restore 21
	mov	w0, w19
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L22:
	.cfi_restore_state
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x0, w0, w1
	asr	x0, x0, 58
	sub	w0, w0, w21, asr 31
	msub	w0, w0, w2, w21
.L19:
	lsl	w0, w0, 1
	cmp	w22, 0
	smull	x19, w0, w1
	and	w1, w22, 1
	csneg	w1, w1, w1, ge
	asr	x19, x19, 58
	sub	w19, w19, w0, asr 31
	msub	w19, w19, w2, w0
	cmp	w1, 1
	bne	.L18
.L24:
	add	w0, w21, w19
	mov	w19, 51217
	movk	w19, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x19, w0, w19
	ldp	x21, x22, [sp, 32]
	.cfi_remember_state
	.cfi_restore 22
	.cfi_restore 21
	asr	x19, x19, 58
	sub	w19, w19, w0, asr 31
	msub	w19, w19, w1, w0
	mov	w0, w19
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L9:
	.cfi_restore_state
	add	w20, w21, w20
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x0, w20, w1
	asr	x0, x0, 58
	sub	w0, w0, w20, asr 31
	msub	w0, w0, w2, w20
	b	.L19
	.p2align 2,,3
.L23:
	mov	w2, 51217
	mov	w1, 1
	movk	w2, 0x1135, lsl 16
	movk	w1, 0x3b80, lsl 16
	smull	x0, w0, w2
	asr	x0, x0, 58
	sub	w0, w0, w21, asr 31
	msub	w0, w0, w1, w21
	lsl	w0, w0, 1
	smull	x20, w0, w2
	asr	x20, x20, 58
	sub	w20, w20, w0, asr 31
	msub	w20, w20, w1, w0
	b	.L6
	.p2align 2,,3
.L8:
	add	w1, w21, w1
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w1, w0, w3, w1
	lsl	w1, w1, 1
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w20, w0, w1, asr 31
	msub	w20, w20, w3, w1
	b	.L6
	.cfi_endproc
.LFE0:
	.size	multiply, .-multiply
	.align	2
	.p2align 4,,11
	.type	fft.part.0, %function
fft.part.0:
.LFB7:
	.cfi_startproc
	stp	x29, x30, [sp, -112]!
	.cfi_def_cfa_offset 112
	.cfi_offset 29, -112
	.cfi_offset 30, -104
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -96
	.cfi_offset 20, -88
	mov	w19, w3
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -80
	.cfi_offset 22, -72
	mov	w21, w2
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -64
	.cfi_offset 24, -56
	mov	x24, x0
	mov	w23, w1
	stp	x25, x26, [sp, 64]
	cmp	w2, 0
	.cfi_offset 25, -48
	.cfi_offset 26, -40
	ble	.L33
	adrp	x2, temp
	asr	w5, w21, 1
	add	x0, x2, :lo12:temp
	add	x6, x24, w1, sxtw 2
	mov	x3, 0
	.p2align 3,,7
.L31:
	asr	w4, w3, 1
	tbz	x3, 0, .L109
	add	w4, w5, w4
.L109:
	ldr	w1, [x6, x3, lsl 2]
	add	x3, x3, 1
	str	w1, [x0, w4, sxtw 2]
	cmp	w21, w3
	bgt	.L31
	add	x2, x2, :lo12:temp
	mov	x3, 0
	.p2align 3,,7
.L32:
	ldr	w4, [x2, x3, lsl 2]
	str	w4, [x6, x3, lsl 2]
	add	x3, x3, 1
	cmp	w21, w3
	bgt	.L32
.L33:
	add	w20, w21, w21, lsr 31
	mov	w22, 0
	asr	w20, w20, 1
	cbz	w19, .L27
	mov	w22, 1
	cmp	w19, w22
	beq	.L27
	add	w22, w19, w19, lsr 31
	asr	w22, w22, 1
	cbz	w22, .L34
	cmp	w22, 1
	beq	.L111
	add	w1, w22, w22, lsr 31
	mov	w0, w19
	asr	w1, w1, 1
	bl	multiply
	mov	w1, 51217
	lsl	w2, w0, 1
	movk	w1, 0x1135, lsl 16
	mov	w3, 1
	cmp	w22, 0
	movk	w3, 0x3b80, lsl 16
	smull	x0, w2, w1
	and	w22, w22, 1
	csneg	w22, w22, w22, ge
	asr	x0, x0, 58
	sub	w0, w0, w2, asr 31
	msub	w0, w0, w3, w2
	cmp	w22, 1
	beq	.L36
	lsl	w0, w0, 1
	smull	x1, w0, w1
	asr	x1, x1, 58
	sub	w22, w1, w0, asr 31
	msub	w22, w22, w3, w0
.L34:
	cmp	w19, 0
	and	w0, w19, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L112
.L27:
	add	w25, w23, w20
	cmp	w20, 1
	beq	.L39
	mov	w3, w22
	mov	w2, w20
	mov	w1, w23
	mov	x0, x24
	bl	fft.part.0
	mov	w3, w22
	mov	w2, w20
	mov	w1, w25
	mov	x0, x24
	bl	fft.part.0
	cmp	w21, 1
	ble	.L107
.L39:
	add	w11, w19, w19, lsr 31
	mov	w9, 1
	add	x5, x24, w23, sxtw 2
	and	w13, w19, 1
	asr	w12, w11, 1
	mov	w7, 51217
	add	w11, w12, w11, lsr 31
	and	w15, w12, w9
	mov	w6, 1
	sxtw	x10, w20
	asr	w14, w11, 1
	mov	w8, 0
	add	w11, w14, w11, lsr 31
	and	w21, w14, w9
	movk	w7, 0x1135, lsl 16
	movk	w6, 0x3b80, lsl 16
	asr	w18, w11, 1
	stp	x27, x28, [sp, 80]
	.cfi_offset 28, -24
	.cfi_offset 27, -32
	add	w11, w18, w11, lsr 31
	and	w23, w18, w9
	asr	w22, w11, 1
	cmp	w22, 0
	and	w24, w22, w9
	csneg	w24, w24, w24, ge
	cmp	w18, 0
	csneg	w23, w23, w23, ge
	cmp	w14, 0
	add	w11, w22, w11, lsr 31
	csneg	w21, w21, w21, ge
	cmp	w12, 0
	csneg	w15, w15, w15, ge
	cmp	w19, 0
	asr	w11, w11, 1
	csneg	w13, w13, w13, ge
	.p2align 3,,7
.L38:
	ldr	w26, [x5, x10, lsl 2]
	ldr	w25, [x5]
	mov	w0, w25
	cbz	w26, .L40
	cmp	w26, 1
	beq	.L113
	add	w4, w26, w26, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L42
	cmp	w4, 1
	beq	.L114
	add	w27, w4, w4, lsr 31
	asr	w27, w27, 1
	cbz	w27, .L44
	cmp	w27, 1
	beq	.L115
	add	w28, w27, w27, lsr 31
	asr	w28, w28, 1
	cbz	w28, .L46
	cmp	w28, 1
	beq	.L116
	add	w2, w28, w28, lsr 31
	asr	w2, w2, 1
	cbz	w2, .L48
	cmp	w2, 1
	beq	.L117
	add	w1, w2, w2, lsr 31
	mov	w0, w9
	str	w2, [sp, 108]
	asr	w1, w1, 1
	bl	multiply
	lsl	w1, w0, 1
	ldr	w2, [sp, 108]
	cmp	w2, 0
	and	w2, w2, 1
	smull	x0, w1, w7
	csneg	w2, w2, w2, ge
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	cmp	w2, 1
	bne	.L110
	add	w0, w0, w9
	smull	x1, w0, w7
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w0, w1, w6, w0
.L110:
	lsl	w0, w0, 1
	smull	x2, w0, w7
	asr	x2, x2, 58
	sub	w2, w2, w0, asr 31
	msub	w2, w2, w6, w0
.L48:
	cmp	w28, 0
	and	w28, w28, 1
	csneg	w28, w28, w28, ge
	cmp	w28, 1
	beq	.L51
	lsl	w2, w2, 1
	smull	x28, w2, w7
	asr	x28, x28, 58
	sub	w28, w28, w2, asr 31
	msub	w28, w28, w6, w2
.L46:
	cmp	w27, 0
	and	w27, w27, 1
	csneg	w27, w27, w27, ge
	cmp	w27, 1
	beq	.L52
.L124:
	lsl	w28, w28, 1
	smull	x27, w28, w7
	asr	x27, x27, 58
	sub	w27, w27, w28, asr 31
	msub	w27, w27, w6, w28
.L44:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L53
	lsl	w27, w27, 1
	smull	x4, w27, w7
	asr	x4, x4, 58
	sub	w4, w4, w27, asr 31
	msub	w4, w4, w6, w27
.L42:
	cmp	w26, 0
	and	w26, w26, 1
	csneg	w26, w26, w26, ge
	cmp	w26, 1
	beq	.L54
	sub	w0, w25, w4
	add	w25, w25, w4
.L40:
	add	w0, w0, w6
	smull	x4, w25, w7
	smull	x1, w0, w7
	asr	x4, x4, 58
	sub	w4, w4, w25, asr 31
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w4, w4, w6, w25
	str	w4, [x5]
	msub	w1, w1, w6, w0
	str	w1, [x5, x10, lsl 2]
	cbz	w19, .L72
	cmp	w19, 1
	beq	.L55
	mov	w0, 0
	cbz	w12, .L56
	cmp	w12, 1
	beq	.L118
	mov	w0, 0
	cbz	w14, .L58
	cmp	w14, 1
	beq	.L119
	mov	w0, 0
	cbz	w18, .L60
	cmp	w18, 1
	beq	.L120
	mov	w0, 0
	cbz	w22, .L62
	cmp	w22, 1
	beq	.L121
	mov	w1, w11
	mov	w0, w9
	bl	multiply
	lsl	w1, w0, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	cmp	w24, 1
	beq	.L64
	lsl	w1, w0, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
.L62:
	cmp	w23, 1
	beq	.L65
	lsl	w1, w0, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
.L60:
	cmp	w21, 1
	beq	.L66
.L125:
	lsl	w1, w0, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
.L58:
	cmp	w15, 1
	beq	.L67
	lsl	w1, w0, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
.L56:
	cmp	w13, 1
	beq	.L122
	mov	w9, w0
.L55:
	add	w8, w8, 1
	add	x5, x5, 4
	cmp	w20, w8
	bgt	.L38
.L123:
	ldp	x27, x28, [sp, 80]
	.cfi_restore 28
	.cfi_restore 27
.L107:
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x25, x26, [sp, 64]
	ldp	x29, x30, [sp], 112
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
.L72:
	.cfi_def_cfa_offset 112
	.cfi_offset 19, -96
	.cfi_offset 20, -88
	.cfi_offset 21, -80
	.cfi_offset 22, -72
	.cfi_offset 23, -64
	.cfi_offset 24, -56
	.cfi_offset 25, -48
	.cfi_offset 26, -40
	.cfi_offset 27, -32
	.cfi_offset 28, -24
	.cfi_offset 29, -112
	.cfi_offset 30, -104
	add	w8, w8, 1
	add	x5, x5, 4
	mov	w9, 0
	cmp	w20, w8
	bgt	.L38
	b	.L123
	.p2align 2,,3
.L113:
	sub	w0, w25, w9
	add	w25, w25, w9
	b	.L40
	.p2align 2,,3
.L54:
	add	w4, w9, w4
	smull	x1, w4, w7
	asr	x1, x1, 58
	sub	w1, w1, w4, asr 31
	msub	w1, w1, w6, w4
	sub	w0, w25, w1
	add	w25, w25, w1
	b	.L40
	.p2align 2,,3
.L122:
	add	w0, w9, w0
	add	w8, w8, 1
	add	x5, x5, 4
	smull	x9, w0, w7
	asr	x9, x9, 58
	sub	w9, w9, w0, asr 31
	msub	w9, w9, w6, w0
	cmp	w20, w8
	bgt	.L38
	b	.L123
	.p2align 2,,3
.L118:
	lsl	w1, w9, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	b	.L56
	.p2align 2,,3
.L114:
	lsl	w0, w9, 1
	smull	x4, w0, w7
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w6, w0
	b	.L42
	.p2align 2,,3
.L53:
	add	w27, w9, w27
	smull	x0, w27, w7
	asr	x0, x0, 58
	sub	w0, w0, w27, asr 31
	msub	w0, w0, w6, w27
	lsl	w0, w0, 1
	smull	x4, w0, w7
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w6, w0
	b	.L42
	.p2align 2,,3
.L67:
	add	w0, w9, w0
	smull	x1, w0, w7
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w6, w0
	lsl	w1, w1, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	b	.L56
	.p2align 2,,3
.L52:
	add	w28, w28, w9
	smull	x0, w28, w7
	asr	x0, x0, 58
	sub	w0, w0, w28, asr 31
	msub	w0, w0, w6, w28
	lsl	w0, w0, 1
	smull	x27, w0, w7
	asr	x27, x27, 58
	sub	w27, w27, w0, asr 31
	msub	w27, w27, w6, w0
	b	.L44
	.p2align 2,,3
.L66:
	add	w0, w9, w0
	smull	x1, w0, w7
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w6, w0
	lsl	w1, w1, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	b	.L58
	.p2align 2,,3
.L119:
	lsl	w1, w9, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	b	.L58
	.p2align 2,,3
.L115:
	lsl	w0, w9, 1
	smull	x27, w0, w7
	asr	x27, x27, 58
	sub	w27, w27, w0, asr 31
	msub	w27, w27, w6, w0
	b	.L44
	.p2align 2,,3
.L112:
	.cfi_restore 27
	.cfi_restore 28
	add	w0, w19, w22
	mov	w22, 51217
	movk	w22, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x22, w0, w22
	asr	x22, x22, 58
	sub	w22, w22, w0, asr 31
	msub	w22, w22, w1, w0
	b	.L27
	.p2align 2,,3
.L111:
	mov	w2, 51217
	mov	w1, 1
	movk	w2, 0x1135, lsl 16
	movk	w1, 0x3b80, lsl 16
	smull	x0, w19, w2
	asr	x0, x0, 58
	sub	w0, w0, w19, asr 31
	msub	w0, w0, w1, w19
	lsl	w0, w0, 1
	smull	x22, w0, w2
	asr	x22, x22, 58
	sub	w22, w22, w0, asr 31
	msub	w22, w22, w1, w0
	b	.L34
	.p2align 2,,3
.L65:
	.cfi_offset 27, -32
	.cfi_offset 28, -24
	add	w0, w9, w0
	smull	x1, w0, w7
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w6, w0
	lsl	w1, w1, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	b	.L60
	.p2align 2,,3
.L51:
	add	w2, w2, w9
	smull	x0, w2, w7
	asr	x0, x0, 58
	sub	w0, w0, w2, asr 31
	msub	w0, w0, w6, w2
	lsl	w0, w0, 1
	smull	x28, w0, w7
	asr	x28, x28, 58
	sub	w28, w28, w0, asr 31
	msub	w28, w28, w6, w0
	b	.L46
	.p2align 2,,3
.L116:
	lsl	w0, w9, 1
	cmp	w27, 0
	and	w27, w27, 1
	csneg	w27, w27, w27, ge
	smull	x28, w0, w7
	asr	x28, x28, 58
	sub	w28, w28, w0, asr 31
	msub	w28, w28, w6, w0
	cmp	w27, 1
	bne	.L124
	b	.L52
	.p2align 2,,3
.L120:
	lsl	w1, w9, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	cmp	w21, 1
	bne	.L125
	b	.L66
.L117:
	lsl	w0, w9, 1
	smull	x2, w0, w7
	asr	x2, x2, 58
	sub	w2, w2, w0, asr 31
	msub	w2, w2, w6, w0
	b	.L48
.L121:
	lsl	w1, w9, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	b	.L62
.L36:
	.cfi_restore 27
	.cfi_restore 28
	add	w0, w19, w0
	smull	x2, w0, w1
	asr	x2, x2, 58
	sub	w2, w2, w0, asr 31
	msub	w2, w2, w3, w0
	lsl	w2, w2, 1
	smull	x0, w2, w1
	asr	x0, x0, 58
	sub	w22, w0, w2, asr 31
	msub	w22, w22, w3, w2
	b	.L34
.L64:
	.cfi_offset 27, -32
	.cfi_offset 28, -24
	add	w0, w0, w9
	smull	x1, w0, w7
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w6, w0
	lsl	w1, w1, 1
	smull	x0, w1, w7
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w6, w1
	b	.L62
	.cfi_endproc
.LFE7:
	.size	fft.part.0, .-fft.part.0
	.align	2
	.p2align 4,,11
	.type	power.part.0, %function
power.part.0:
.LFB6:
	.cfi_startproc
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	w6, 1
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -16
	.cfi_offset 20, -8
	mov	w19, w1
	add	w1, w1, w1, lsr 31
	mov	w20, w0
	asr	w1, w1, 1
	cbnz	w1, .L164
.L127:
	cmp	w19, 0
	and	w19, w19, 1
	csneg	w19, w19, w19, ge
	cmp	w19, 1
	beq	.L165
.L126:
	mov	w0, w6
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
.L164:
	.cfi_restore_state
	bl	power.part.0
	mov	w6, w0
	cbz	w0, .L127
	cmp	w0, 1
	beq	.L127
	add	w4, w0, w0, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L128
	cmp	w4, 1
	beq	.L166
	add	w5, w4, w4, lsr 31
	asr	w5, w5, 1
	cbz	w5, .L130
	cmp	w5, 1
	beq	.L167
	add	w1, w5, w5, lsr 31
	asr	w1, w1, 1
	bl	multiply
	mov	w2, 51217
	lsl	w0, w0, 1
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	cmp	w5, 0
	movk	w3, 0x3b80, lsl 16
	smull	x1, w0, w2
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w3, w0
	cmp	w5, 1
	beq	.L132
	lsl	w1, w1, 1
	smull	x2, w1, w2
	asr	x2, x2, 58
	sub	w5, w2, w1, asr 31
	msub	w5, w5, w3, w1
.L130:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	beq	.L133
	lsl	w5, w5, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x4, w5, w4
	asr	x4, x4, 58
	sub	w4, w4, w5, asr 31
	msub	w4, w4, w0, w5
.L128:
	cmp	w6, 0
	and	w1, w6, 1
	csneg	w1, w1, w1, ge
	cmp	w1, 1
	beq	.L168
.L139:
	cmp	w19, 0
	and	w19, w19, 1
	csneg	w19, w19, w19, ge
	mov	w6, w4
	cmp	w19, 1
	bne	.L126
.L165:
	cbz	w20, .L140
	cmp	w20, 1
	beq	.L126
	add	w4, w20, w20, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L135
	cmp	w4, 1
	beq	.L169
	add	w1, w4, w4, lsr 31
	mov	w0, w6
	asr	w1, w1, 1
	bl	multiply
	mov	w2, 51217
	lsl	w0, w0, 1
	movk	w2, 0x1135, lsl 16
	mov	w3, 1
	cmp	w4, 0
	movk	w3, 0x3b80, lsl 16
	smull	x1, w0, w2
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	asr	x1, x1, 58
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w3, w0
	cmp	w4, 1
	bne	.L163
	add	w1, w6, w1
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w1, w0, w3, w1
.L163:
	lsl	w1, w1, 1
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w4, w0, w1, asr 31
	msub	w4, w4, w3, w1
.L135:
	cmp	w20, 0
	and	w1, w20, 1
	csneg	w1, w1, w1, ge
	cmp	w1, 1
	beq	.L170
	mov	w6, w4
	b	.L126
	.p2align 2,,3
.L166:
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x0, w0, w1
	asr	x0, x0, 58
	sub	w0, w0, w6, asr 31
	msub	w0, w0, w2, w6
.L162:
	lsl	w0, w0, 1
	cmp	w6, 0
	smull	x4, w0, w1
	and	w1, w6, 1
	csneg	w1, w1, w1, ge
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w2, w0
	cmp	w1, 1
	bne	.L139
.L168:
	add	w4, w4, w6
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x6, w4, w6
	asr	x6, x6, 58
	sub	w6, w6, w4, asr 31
	msub	w6, w6, w0, w4
	b	.L127
	.p2align 2,,3
.L140:
	mov	w6, 0
	b	.L126
	.p2align 2,,3
.L133:
	add	w5, w6, w5
	mov	w1, 51217
	movk	w1, 0x1135, lsl 16
	mov	w2, 1
	movk	w2, 0x3b80, lsl 16
	smull	x0, w5, w1
	asr	x0, x0, 58
	sub	w0, w0, w5, asr 31
	msub	w0, w0, w2, w5
	b	.L162
	.p2align 2,,3
.L169:
	lsl	w0, w6, 1
	mov	w4, 51217
	movk	w4, 0x1135, lsl 16
	mov	w1, 1
	movk	w1, 0x3b80, lsl 16
	smull	x4, w0, w4
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w1, w0
	b	.L135
	.p2align 2,,3
.L167:
	mov	w1, 51217
	mov	w2, 1
	movk	w1, 0x1135, lsl 16
	movk	w2, 0x3b80, lsl 16
	smull	x0, w0, w1
	asr	x0, x0, 58
	sub	w0, w0, w6, asr 31
	msub	w0, w0, w2, w6
	lsl	w0, w0, 1
	smull	x5, w0, w1
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w2, w0
	b	.L130
	.p2align 2,,3
.L170:
	add	w4, w4, w6
	mov	w6, 51217
	movk	w6, 0x1135, lsl 16
	mov	w0, 1
	movk	w0, 0x3b80, lsl 16
	smull	x6, w4, w6
	asr	x6, x6, 58
	sub	w6, w6, w4, asr 31
	msub	w6, w6, w0, w4
	b	.L126
	.p2align 2,,3
.L132:
	add	w1, w6, w1
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w1, w0, w3, w1
	lsl	w1, w1, 1
	smull	x0, w1, w2
	asr	x0, x0, 58
	sub	w5, w0, w1, asr 31
	msub	w5, w5, w3, w1
	b	.L130
	.cfi_endproc
.LFE6:
	.size	power.part.0, .-power.part.0
	.align	2
	.p2align 4,,11
	.global	power
	.type	power, %function
power:
.LFB1:
	.cfi_startproc
	cbnz	w1, .L173
	mov	w0, 1
	ret
	.p2align 2,,3
.L173:
	b	power.part.0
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
	ble	.L177
	add	x0, x0, w1, sxtw 2
	mov	x1, 0
	.p2align 3,,7
.L176:
	ldr	w4, [x2, x1, lsl 2]
	str	w4, [x0, x1, lsl 2]
	add	x1, x1, 1
	cmp	w3, w1
	bgt	.L176
	mov	w0, w3
	ret
	.p2align 2,,3
.L177:
	mov	w3, 0
	mov	w0, w3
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
	beq	.L180
	b	fft.part.0
	.p2align 2,,3
.L180:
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
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -16
	.cfi_offset 24, -8
	bl	getarray
	mov	w19, w0
	add	x0, x22, :lo12:b
	bl	getarray
	mov	w23, w0
	mov	w0, 60
	add	w19, w19, w23
	bl	_sysy_starttime
	mov	w7, 1
	sub	w19, w19, #1
	str	w7, [x21, #:lo12:.LANCHOR0]
	cmp	w19, w7
	ble	.L182
	.p2align 3,,7
.L183:
	lsl	w7, w7, 1
	cmp	w7, w19
	blt	.L183
	mov	w1, 998244352
	str	w7, [x21, #:lo12:.LANCHOR0]
	mov	w3, 1
	udiv	w1, w1, w7
	cbz	w1, .L234
	mov	w0, 5
	bl	power.part.0
	mov	w3, w0
.L234:
	mov	w2, w7
	add	x0, x20, :lo12:a
	mov	w1, 0
	bl	fft.part.0
.L235:
	ldr	w10, [x21, #:lo12:.LANCHOR0]
	mov	w1, 998244352
	mov	w3, 1
	sdiv	w1, w1, w10
	cbz	w1, .L185
	mov	w0, 5
	bl	power.part.0
	mov	w3, w0
.L185:
	cmp	w10, 1
	beq	.L186
	mov	w2, w10
	add	x0, x22, :lo12:b
	mov	w1, 0
	bl	fft.part.0
	ldr	w10, [x21, #:lo12:.LANCHOR0]
	cmp	w10, 0
	ble	.L187
.L186:
	mov	w14, 51217
	mov	w12, 1
	add	x13, x22, :lo12:b
	add	x9, x20, :lo12:a
	mov	x5, 0
	movk	w14, 0x1135, lsl 16
	movk	w12, 0x3b80, lsl 16
	mov	w15, 2
	.p2align 3,,7
.L199:
	ldr	w4, [x13, x5, lsl 2]
	lsl	x11, x5, 2
	ldr	w7, [x9, x5, lsl 2]
	cbz	w4, .L188
	cmp	w4, 1
	beq	.L322
	add	w6, w4, w4, lsr 31
	asr	w6, w6, 1
	cbz	w6, .L190
	cmp	w6, 1
	beq	.L326
	add	w8, w6, w6, lsr 31
	asr	w8, w8, 1
	cbz	w8, .L192
	cmp	w8, 1
	beq	.L327
	sdiv	w18, w8, w15
	cbz	w18, .L194
	cmp	w18, 1
	beq	.L328
	sdiv	w22, w18, w15
	cbz	w22, .L196
	cmp	w22, 1
	beq	.L329
	sdiv	w1, w22, w15
	mov	w0, w7
	bl	multiply
	lsl	w0, w0, 1
	cmp	w22, 0
	and	w1, w22, 1
	csneg	w1, w1, w1, ge
	sdiv	w22, w0, w12
	msub	w22, w22, w12, w0
	cmp	w1, 1
	beq	.L330
.L196:
	lsl	w22, w22, 1
	cmp	w18, 0
	and	w0, w18, 1
	csneg	w0, w0, w0, ge
	sdiv	w1, w22, w12
	msub	w18, w1, w12, w22
	cmp	w0, 1
	beq	.L331
.L194:
	lsl	w18, w18, 1
	cmp	w8, 0
	and	w0, w8, 1
	csneg	w0, w0, w0, ge
	sdiv	w8, w18, w12
	msub	w8, w8, w12, w18
	cmp	w0, 1
	beq	.L332
.L192:
	lsl	w8, w8, 1
	cmp	w6, 0
	and	w6, w6, 1
	csneg	w6, w6, w6, ge
	smull	x0, w8, w14
	asr	x0, x0, 58
	sub	w0, w0, w8, asr 31
	msub	w0, w0, w12, w8
	cmp	w6, 1
	beq	.L198
.L321:
	lsl	w0, w0, 1
	smull	x6, w0, w14
	asr	x6, x6, 58
	sub	w6, w6, w0, asr 31
	msub	w6, w6, w12, w0
.L190:
	cmp	w4, 0
	and	w0, w4, 1
	csneg	w0, w0, w0, ge
	mov	w4, w6
	cmp	w0, 1
	beq	.L333
.L188:
	add	x5, x5, 1
	str	w4, [x9, x11]
	cmp	w10, w5
	bgt	.L199
.L187:
	mov	w1, -998244352
	mov	w0, 998244352
	mov	w3, 1
	sdiv	w1, w1, w10
	adds	w1, w1, w0
	beq	.L200
	mov	w0, 5
	bl	power.part.0
	mov	w3, w0
.L200:
	cmp	w10, 1
	beq	.L201
	mov	w2, w10
	add	x0, x20, :lo12:a
	mov	w1, 0
	bl	fft.part.0
	ldr	w8, [x21, #:lo12:.LANCHOR0]
	cmp	w8, 0
	ble	.L232
.L202:
	mov	w12, 51217
	mov	w9, 1
	asr	w13, w8, 1
	asr	w15, w8, 2
	asr	w21, w8, 3
	ubfx	x18, x8, 2, 1
	ubfx	x14, x8, 1, 1
	add	x11, x20, :lo12:a
	mov	x7, 0
	movk	w12, 0x1135, lsl 16
	movk	w9, 0x3b80, lsl 16
	.p2align 3,,7
.L231:
	mov	w0, w8
	mov	w1, 499122175
	lsl	x22, x7, 2
	bl	power.part.0
	ldr	w10, [x11, x7, lsl 2]
	mov	w5, w0
	cbz	w0, .L203
	cmp	w0, 1
	beq	.L204
	add	w4, w0, w0, lsr 31
	asr	w4, w4, 1
	cbz	w4, .L334
	cmp	w4, 1
	beq	.L335
	add	w1, w4, w4, lsr 31
	asr	w23, w1, 1
	cbz	w23, .L211
	cmp	w23, 1
	beq	.L336
	mov	w0, 2
	sdiv	w6, w23, w0
	cbz	w6, .L213
	cmp	w6, 1
	beq	.L337
	sdiv	w24, w6, w0
	cbz	w24, .L215
	cmp	w24, 1
	beq	.L338
	mov	w1, 2
	mov	w0, w5
	sdiv	w1, w24, w1
	bl	multiply
	lsl	w2, w0, 1
	cmp	w24, 0
	and	w1, w24, 1
	csneg	w1, w1, w1, ge
	sdiv	w0, w2, w9
	msub	w0, w0, w9, w2
	cmp	w1, 1
	beq	.L339
	mov	w24, w0
.L215:
	lsl	w0, w24, 1
	cmp	w6, 0
	and	w1, w6, 1
	csneg	w1, w1, w1, ge
	sdiv	w2, w0, w9
	msub	w6, w2, w9, w0
	cmp	w1, 1
	beq	.L340
.L213:
	lsl	w6, w6, 1
	cmp	w23, 0
	and	w0, w23, 1
	csneg	w0, w0, w0, ge
	sdiv	w1, w6, w9
	msub	w1, w1, w9, w6
	cmp	w0, 1
	beq	.L341
	mov	w23, w1
.L211:
	lsl	w1, w23, 1
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	smull	x0, w1, w12
	asr	x0, x0, 58
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w9, w1
	cmp	w4, 1
	beq	.L217
.L323:
	lsl	w0, w0, 1
	smull	x4, w0, w12
	asr	x4, x4, 58
	sub	w4, w4, w0, asr 31
	msub	w4, w4, w9, w0
.L210:
	cmp	w5, 0
	and	w0, w5, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L206
.L218:
	cmp	w8, 1
	beq	.L221
	mov	w5, w4
	b	.L208
	.p2align 2,,3
.L333:
	add	w7, w7, w6
.L322:
	smull	x4, w7, w14
	asr	x4, x4, 58
	sub	w4, w4, w7, asr 31
	msub	w4, w4, w12, w7
	b	.L188
	.p2align 2,,3
.L203:
	cmp	w8, 1
	beq	.L207
.L208:
	mov	w0, w5
	cmp	w13, 1
	beq	.L219
	cmp	w15, 1
	beq	.L246
	mov	w1, w21
	bl	multiply
	lsl	w0, w0, 1
	sdiv	w1, w0, w9
	msub	w1, w1, w9, w0
	cbz	w18, .L220
	add	w1, w1, w5
	sdiv	w0, w1, w9
	msub	w1, w0, w9, w1
	b	.L220
	.p2align 2,,3
.L204:
	cmp	w8, 1
	bne	.L208
.L325:
	smull	x5, w10, w12
	asr	x5, x5, 58
	sub	w5, w5, w10, asr 31
	msub	w5, w5, w9, w10
.L222:
	add	x7, x7, 1
	str	w5, [x11, x22]
	cmp	w8, w7
	bgt	.L231
	b	.L232
.L246:
	mov	w1, w5
.L220:
	lsl	w1, w1, 1
	sdiv	w0, w1, w9
	msub	w0, w0, w9, w1
	cbz	w14, .L219
	add	w0, w0, w5
	sdiv	w1, w0, w9
	msub	w0, w1, w9, w0
.L219:
	lsl	w0, w0, 1
	sdiv	w4, w0, w9
	msub	w4, w4, w9, w0
	tbnz	x8, 0, .L342
.L221:
	cbz	w4, .L247
	cmp	w4, 1
	beq	.L325
	add	w5, w4, w4, lsr 31
	asr	w5, w5, 1
	cbz	w5, .L224
	cmp	w5, 1
	beq	.L343
	add	w6, w5, w5, lsr 31
	asr	w6, w6, 1
	cbz	w6, .L226
	cmp	w6, 1
	beq	.L344
	mov	w1, 2
	sdiv	w23, w6, w1
	cbz	w23, .L228
	cmp	w23, 1
	beq	.L345
	sdiv	w1, w23, w1
	mov	w0, w10
	bl	multiply
	lsl	w2, w0, 1
	cmp	w23, 0
	and	w1, w23, 1
	csneg	w1, w1, w1, ge
	sdiv	w0, w2, w9
	msub	w23, w0, w9, w2
	cmp	w1, 1
	beq	.L346
.L228:
	lsl	w23, w23, 1
	cmp	w6, 0
	and	w0, w6, 1
	csneg	w0, w0, w0, ge
	sdiv	w6, w23, w9
	msub	w6, w6, w9, w23
	cmp	w0, 1
	beq	.L347
.L226:
	lsl	w6, w6, 1
	cmp	w5, 0
	and	w5, w5, 1
	csneg	w5, w5, w5, ge
	smull	x0, w6, w12
	asr	x0, x0, 58
	sub	w0, w0, w6, asr 31
	msub	w0, w0, w9, w6
	cmp	w5, 1
	beq	.L230
.L324:
	lsl	w0, w0, 1
	smull	x5, w0, w12
	asr	x5, x5, 58
	sub	w5, w5, w0, asr 31
	msub	w5, w5, w9, w0
.L224:
	cmp	w4, 0
	and	w4, w4, 1
	csneg	w4, w4, w4, ge
	cmp	w4, 1
	bne	.L222
	add	w10, w10, w5
	b	.L325
	.p2align 2,,3
.L206:
	add	w5, w4, w5
	smull	x4, w5, w12
	asr	x4, x4, 58
	sub	w4, w4, w5, asr 31
	msub	w4, w4, w9, w5
	b	.L218
	.p2align 2,,3
.L334:
	cmp	w0, 0
	and	w0, w0, 1
	csneg	w0, w0, w0, ge
	cmp	w0, 1
	beq	.L206
	cmp	w8, 1
	beq	.L207
	mov	w5, 0
	b	.L208
	.p2align 2,,3
.L207:
	add	x0, x20, :lo12:a
	str	wzr, [x0, x7, lsl 2]
.L232:
	mov	w0, 79
	bl	_sysy_stoptime
	add	x1, x20, :lo12:a
	mov	w0, w19
	bl	putarray
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x29, x30, [sp], 64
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
	.p2align 2,,3
.L335:
	.cfi_restore_state
	smull	x0, w0, w12
	asr	x0, x0, 58
	sub	w0, w0, w5, asr 31
	msub	w0, w0, w9, w5
	b	.L323
	.p2align 2,,3
.L326:
	smull	x0, w7, w14
	asr	x0, x0, 58
	sub	w0, w0, w7, asr 31
	msub	w0, w0, w12, w7
	b	.L321
	.p2align 2,,3
.L343:
	smull	x0, w10, w12
	asr	x0, x0, 58
	sub	w0, w0, w10, asr 31
	msub	w0, w0, w9, w10
	b	.L324
.L230:
	add	w0, w10, w0
	sdiv	w1, w0, w9
	msub	w0, w1, w9, w0
	lsl	w0, w0, 1
	sdiv	w5, w0, w9
	msub	w5, w5, w9, w0
	b	.L224
.L217:
	add	w0, w5, w0
	sdiv	w1, w0, w9
	msub	w0, w1, w9, w0
	lsl	w0, w0, 1
	sdiv	w4, w0, w9
	msub	w4, w4, w9, w0
	b	.L210
.L198:
	add	w0, w7, w0
	sdiv	w1, w0, w12
	msub	w0, w1, w12, w0
	lsl	w0, w0, 1
	sdiv	w6, w0, w12
	msub	w6, w6, w12, w0
	b	.L190
.L347:
	add	w6, w10, w6
	sdiv	w0, w6, w9
	msub	w6, w0, w9, w6
	b	.L226
.L332:
	add	w8, w7, w8
	sdiv	w0, w8, w12
	msub	w8, w0, w12, w8
	b	.L192
.L341:
	add	w1, w5, w1
	sdiv	w0, w1, w9
	msub	w23, w0, w9, w1
	b	.L211
.L342:
	add	w5, w4, w5
	sdiv	w4, w5, w9
	msub	w4, w4, w9, w5
	b	.L221
.L344:
	sdiv	w6, w10, w9
	msub	w6, w6, w9, w10
	b	.L226
.L327:
	sdiv	w8, w7, w12
	msub	w8, w8, w12, w7
	b	.L192
.L336:
	sdiv	w1, w0, w9
	msub	w23, w1, w9, w0
	b	.L211
.L201:
	ldr	w8, [x21, #:lo12:.LANCHOR0]
	b	.L202
.L331:
	add	w18, w7, w18
	sdiv	w0, w18, w12
	msub	w18, w0, w12, w18
	b	.L194
.L340:
	add	w6, w5, w6
	sdiv	w0, w6, w9
	msub	w6, w0, w9, w6
	b	.L213
.L346:
	add	w23, w10, w23
	sdiv	w0, w23, w9
	msub	w23, w0, w9, w23
	b	.L228
.L328:
	sdiv	w18, w7, w12
	msub	w18, w18, w12, w7
	b	.L194
.L345:
	sdiv	w23, w10, w9
	msub	w23, w23, w9, w10
	b	.L228
.L337:
	sdiv	w6, w5, w9
	msub	w6, w6, w9, w5
	b	.L213
.L182:
	mov	w1, 998244352
	mov	w0, 5
	bl	power.part.0
	b	.L235
.L247:
	mov	w5, 0
	b	.L222
.L329:
	sdiv	w22, w7, w12
	msub	w22, w22, w12, w7
	b	.L196
.L338:
	sdiv	w0, w5, w9
	msub	w24, w0, w9, w5
	b	.L215
.L330:
	add	w22, w7, w22
	sdiv	w0, w22, w12
	msub	w22, w0, w12, w22
	b	.L196
.L339:
	add	w0, w5, w0
	sdiv	w1, w0, w9
	msub	w24, w1, w9, w0
	b	.L215
	.cfi_endproc
.LFE4:
	.size	main, .-main
	.global	c
	.global	b
	.global	a
	.global	temp
	.global	d
	.bss
	.align	3
	.set	.LANCHOR0,. + 0
	.type	d, %object
	.size	d, 4
d:
	.zero	4
	.zero	4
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
