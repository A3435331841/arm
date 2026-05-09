	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.type	read_bits.constprop.1, %function
read_bits.constprop.1:
.LFB12:
	.cfi_startproc
	adrp	x10, .LANCHOR0
	add	x1, x10, :lo12:.LANCHOR0
	ldr	w8, [x10, #:lo12:.LANCHOR0]
	ldr	w14, [x1, 4]
	cmp	w8, 0
	bgt	.L10
	neg	w11, w8
	ldrsw	x7, [x1, 12]
	ldr	w13, [x1, 8]
	add	w0, w8, 8
	and	w11, w11, -8
	adrp	x12, data
	mov	w4, w14
	add	x12, x12, :lo12:data
	add	w11, w11, w0
	mov	w0, 0
	.p2align 3,,7
.L3:
	mov	w9, w7
	cmp	w13, w7
	ble	.L20
	ldr	w1, [x12, x7, lsl 2]
	mov	w0, w4
	mov	w6, 32
	mov	w5, 1
	mov	w4, 0
	.p2align 3,,7
.L5:
	cmp	w0, 0
	and	w2, w0, 1
	csneg	w2, w2, w2, ge
	and	w3, w1, 1
	cmp	w1, 0
	add	w0, w0, w0, lsr 31
	csneg	w3, w3, w3, ge
	add	w1, w1, w1, lsr 31
	cmp	w3, 1
	add	w3, w4, w5
	ccmp	w2, 1, 4, ne
	asr	w0, w0, 1
	csel	w4, w3, w4, eq
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L5
	add	w8, w8, 8
	add	w9, w9, 1
	add	x7, x7, 1
	mov	w0, 1
	cmp	w8, w11
	bne	.L3
	add	x0, x10, :lo12:.LANCHOR0
	str	w9, [x0, 12]
.L2:
	mov	w3, 1
	mov	w1, w4
	mov	w6, w3
	mov	w5, 32
	mov	w0, 0
	.p2align 3,,7
.L9:
	cmp	w1, 0
	and	w2, w1, 1
	csneg	w2, w2, w2, ge
	add	w1, w1, w1, lsr 31
	cmp	w2, 1
	add	w2, w0, w3
	cset	w7, eq
	asr	w1, w1, 1
	tst	w7, w6
	lsl	w3, w3, 1
	csel	w0, w2, w0, ne
	mov	w6, 0
	subs	w5, w5, #1
	bne	.L9
	add	x1, x10, :lo12:.LANCHOR0
	add	w4, w4, w4, lsr 31
	sub	w8, w8, #1
	str	w8, [x10, #:lo12:.LANCHOR0]
	asr	w4, w4, 1
	str	w4, [x1, 4]
	ret
.L20:
	cbz	w0, .L10
	add	x0, x10, :lo12:.LANCHOR0
	str	w7, [x0, 12]
	b	.L2
.L10:
	mov	w4, w14
	b	.L2
	.cfi_endproc
.LFE12:
	.size	read_bits.constprop.1, .-read_bits.constprop.1
	.align	2
	.p2align 4,,11
	.global	_and
	.type	_and, %function
_and:
.LFB0:
	.cfi_startproc
	mov	w2, w0
	mov	w6, 32
	mov	w5, 1
	mov	w0, 0
	.p2align 3,,7
.L23:
	cmp	w2, 0
	and	w3, w2, 1
	csneg	w4, w3, w3, ge
	cmp	w1, 0
	and	w3, w1, 1
	add	w2, w2, w2, lsr 31
	csneg	w3, w3, w3, ge
	add	w1, w1, w1, lsr 31
	cmp	w4, 1
	add	w4, w0, w5
	ccmp	w3, 1, 0, eq
	asr	w2, w2, 1
	csel	w0, w4, w0, eq
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L23
	ret
	.cfi_endproc
.LFE0:
	.size	_and, .-_and
	.align	2
	.p2align 4,,11
	.global	_xor
	.type	_xor, %function
_xor:
.LFB1:
	.cfi_startproc
	mov	w2, w0
	mov	w6, 32
	mov	w5, 1
	mov	w0, 0
	.p2align 3,,7
.L29:
	cmp	w2, 0
	and	w3, w2, 1
	csneg	w3, w3, w3, ge
	and	w4, w1, 1
	cmp	w1, 0
	add	w2, w2, w2, lsr 31
	csneg	w4, w4, w4, ge
	add	w1, w1, w1, lsr 31
	cmp	w4, w3
	add	w3, w0, w5
	csel	w0, w3, w0, ne
	asr	w2, w2, 1
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L29
	ret
	.cfi_endproc
.LFE1:
	.size	_xor, .-_xor
	.align	2
	.p2align 4,,11
	.global	_or
	.type	_or, %function
_or:
.LFB2:
	.cfi_startproc
	mov	w2, w0
	mov	w6, 32
	mov	w5, 1
	mov	w0, 0
	.p2align 3,,7
.L33:
	cmp	w2, 0
	and	w3, w2, 1
	csneg	w4, w3, w3, ge
	cmp	w1, 0
	and	w3, w1, 1
	add	w2, w2, w2, lsr 31
	csneg	w3, w3, w3, ge
	add	w1, w1, w1, lsr 31
	cmp	w4, 1
	add	w4, w0, w5
	ccmp	w3, 1, 4, ne
	asr	w2, w2, 1
	csel	w0, w4, w0, eq
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L33
	ret
	.cfi_endproc
.LFE2:
	.size	_or, .-_or
	.align	2
	.p2align 4,,11
	.global	rotrN
	.type	rotrN, %function
rotrN:
.LFB3:
	.cfi_startproc
	cmp	w1, 1
	beq	.L47
	cmp	w1, 2
	beq	.L48
	cmp	w1, 3
	beq	.L49
	cmp	w1, 4
	beq	.L50
	cmp	w1, 5
	beq	.L51
	cmp	w1, 6
	beq	.L52
	cmp	w1, 7
	beq	.L53
	cmp	w1, 8
	beq	.L54
	ret
	.p2align 2,,3
.L47:
	add	w0, w0, w0, lsr 31
	asr	w0, w0, 1
	ret
	.p2align 2,,3
.L49:
	cmp	w0, 0
	add	w1, w0, 7
	csel	w0, w1, w0, lt
	asr	w0, w0, 3
	ret
	.p2align 2,,3
.L53:
	cmp	w0, 0
	add	w1, w0, 127
	csel	w0, w1, w0, lt
	asr	w0, w0, 7
	ret
	.p2align 2,,3
.L48:
	cmp	w0, 0
	add	w1, w0, 3
	csel	w0, w1, w0, lt
	asr	w0, w0, 2
	ret
	.p2align 2,,3
.L50:
	cmp	w0, 0
	add	w1, w0, 15
	csel	w0, w1, w0, lt
	asr	w0, w0, 4
	ret
	.p2align 2,,3
.L51:
	cmp	w0, 0
	add	w1, w0, 31
	csel	w0, w1, w0, lt
	asr	w0, w0, 5
	ret
	.p2align 2,,3
.L52:
	cmp	w0, 0
	add	w1, w0, 63
	csel	w0, w1, w0, lt
	asr	w0, w0, 6
	ret
	.p2align 2,,3
.L54:
	cmp	w0, 0
	add	w1, w0, 255
	csel	w0, w1, w0, lt
	asr	w0, w0, 8
	ret
	.cfi_endproc
.LFE3:
	.size	rotrN, .-rotrN
	.align	2
	.p2align 4,,11
	.global	rotlN
	.type	rotlN, %function
rotlN:
.LFB4:
	.cfi_startproc
	cmp	w1, 1
	beq	.L65
	cmp	w1, 2
	beq	.L66
	cmp	w1, 3
	beq	.L67
	cmp	w1, 4
	beq	.L68
	cmp	w1, 5
	beq	.L69
	cmp	w1, 6
	beq	.L70
	cmp	w1, 7
	beq	.L71
	cmp	w1, 8
	lsl	w1, w0, 8
	csel	w0, w1, w0, eq
	ret
	.p2align 2,,3
.L65:
	lsl	w0, w0, 1
	ret
	.p2align 2,,3
.L67:
	lsl	w0, w0, 3
	ret
	.p2align 2,,3
.L71:
	lsl	w0, w0, 7
	ret
	.p2align 2,,3
.L66:
	lsl	w0, w0, 2
	ret
	.p2align 2,,3
.L68:
	lsl	w0, w0, 4
	ret
	.p2align 2,,3
.L69:
	lsl	w0, w0, 5
	ret
	.p2align 2,,3
.L70:
	lsl	w0, w0, 6
	ret
	.cfi_endproc
.LFE4:
	.size	rotlN, .-rotlN
	.align	2
	.p2align 4,,11
	.global	read_bits
	.type	read_bits, %function
read_bits:
.LFB5:
	.cfi_startproc
	adrp	x10, .LANCHOR0
	add	x1, x10, :lo12:.LANCHOR0
	mov	w11, w0
	ldr	w9, [x10, #:lo12:.LANCHOR0]
	ldr	w14, [x1, 4]
	cmp	w0, w9
	ble	.L98
	ldrsw	x7, [x1, 12]
	adrp	x12, data
	ldr	w13, [x1, 8]
	add	x12, x12, :lo12:data
	mov	w4, w14
	mov	w0, 0
	.p2align 3,,7
.L74:
	mov	w8, w7
	cmp	w13, w7
	ble	.L122
	ldr	w0, [x12, x7, lsl 2]
	cmp	w9, 1
	beq	.L123
	cmp	w9, 2
	beq	.L124
	cmp	w9, 3
	beq	.L125
	cmp	w9, 4
	beq	.L126
	cmp	w9, 5
	beq	.L127
	cmp	w9, 6
	beq	.L128
	cmp	w9, 7
	beq	.L129
	cmp	w9, 8
	lsl	w1, w0, 8
	csel	w0, w1, w0, eq
	.p2align 3,,7
.L76:
	mov	w1, w4
	mov	w6, 32
	mov	w5, 1
	mov	w4, 0
	.p2align 3,,7
.L84:
	cmp	w1, 0
	and	w2, w1, 1
	csneg	w3, w2, w2, ge
	cmp	w0, 0
	and	w2, w0, 1
	add	w1, w1, w1, lsr 31
	csneg	w2, w2, w2, ge
	add	w0, w0, w0, lsr 31
	cmp	w3, 1
	add	w3, w4, w5
	ccmp	w2, 1, 4, ne
	asr	w1, w1, 1
	csel	w4, w3, w4, eq
	asr	w0, w0, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L84
	add	w9, w9, 8
	add	w8, w8, 1
	add	x7, x7, 1
	mov	w0, 1
	cmp	w9, w11
	blt	.L74
	add	x0, x10, :lo12:.LANCHOR0
	str	w8, [x0, 12]
.L73:
	mov	w3, 1
	cmp	w11, w3
	beq	.L87
	mov	w3, 3
	cmp	w11, 2
	beq	.L87
	mov	w3, 7
	cmp	w11, 3
	beq	.L87
	mov	w3, 15
	cmp	w11, 4
	beq	.L87
	mov	w3, 31
	cmp	w11, 5
	beq	.L87
	mov	w3, 63
	cmp	w11, 6
	beq	.L87
	mov	w3, 127
	cmp	w11, 7
	beq	.L87
	cmp	w11, 8
	mov	w3, 255
	csel	w3, wzr, w3, ne
.L87:
	mov	w1, w4
	mov	w6, 32
	mov	w5, 1
	mov	w0, 0
	.p2align 3,,7
.L89:
	cmp	w1, 0
	and	w2, w1, 1
	csneg	w2, w2, w2, ge
	add	w1, w1, w1, lsr 31
	cmp	w2, 1
	add	w2, w0, w5
	cset	w7, eq
	asr	w1, w1, 1
	tst	w3, w7
	lsl	w5, w5, 1
	csel	w0, w2, w0, ne
	asr	w3, w3, 1
	subs	w6, w6, #1
	bne	.L89
	cmp	w11, 1
	beq	.L130
	cmp	w11, 2
	beq	.L131
	cmp	w11, 3
	beq	.L132
	cmp	w11, 4
	beq	.L133
	cmp	w11, 5
	beq	.L134
	cmp	w11, 6
	beq	.L135
	cmp	w11, 7
	beq	.L136
	cmp	w11, 8
	bne	.L91
	cmp	w4, 0
	add	w1, w4, 255
	csel	w1, w1, w4, lt
	asr	w4, w1, 8
	b	.L91
	.p2align 2,,3
.L123:
	lsl	w0, w0, 1
	b	.L76
.L124:
	lsl	w0, w0, 2
	b	.L76
.L125:
	lsl	w0, w0, 3
	b	.L76
.L126:
	lsl	w0, w0, 4
	b	.L76
.L127:
	lsl	w0, w0, 5
	b	.L76
.L128:
	lsl	w0, w0, 6
	b	.L76
.L122:
	cbz	w0, .L98
	add	x0, x10, :lo12:.LANCHOR0
	str	w7, [x0, 12]
	b	.L73
.L129:
	lsl	w0, w0, 7
	b	.L76
.L98:
	mov	w4, w14
	b	.L73
.L130:
	add	w4, w4, w4, lsr 31
	asr	w4, w4, 1
.L91:
	add	x1, x10, :lo12:.LANCHOR0
	sub	w9, w9, w11
	str	w9, [x10, #:lo12:.LANCHOR0]
	str	w4, [x1, 4]
	ret
.L136:
	cmp	w4, 0
	add	w1, w4, 127
	csel	w1, w1, w4, lt
	asr	w4, w1, 7
	b	.L91
.L131:
	cmp	w4, 0
	add	w1, w4, 3
	csel	w1, w1, w4, lt
	sub	w9, w9, w11
	str	w9, [x10, #:lo12:.LANCHOR0]
	asr	w4, w1, 2
	add	x1, x10, :lo12:.LANCHOR0
	str	w4, [x1, 4]
	ret
.L132:
	cmp	w4, 0
	add	w1, w4, 7
	csel	w1, w1, w4, lt
	sub	w9, w9, w11
	str	w9, [x10, #:lo12:.LANCHOR0]
	asr	w4, w1, 3
	add	x1, x10, :lo12:.LANCHOR0
	str	w4, [x1, 4]
	ret
.L133:
	cmp	w4, 0
	add	w1, w4, 15
	csel	w1, w1, w4, lt
	sub	w9, w9, w11
	str	w9, [x10, #:lo12:.LANCHOR0]
	asr	w4, w1, 4
	add	x1, x10, :lo12:.LANCHOR0
	str	w4, [x1, 4]
	ret
.L134:
	cmp	w4, 0
	add	w1, w4, 31
	csel	w1, w1, w4, lt
	asr	w4, w1, 5
	b	.L91
.L135:
	cmp	w4, 0
	add	w1, w4, 63
	csel	w1, w1, w4, lt
	asr	w4, w1, 6
	b	.L91
	.cfi_endproc
.LFE5:
	.size	read_bits, .-read_bits
	.align	2
	.p2align 4,,11
	.global	decode_fixed_huffman
	.type	decode_fixed_huffman, %function
decode_fixed_huffman:
.LFB6:
	.cfi_startproc
	stp	x29, x30, [sp, -16]!
	.cfi_def_cfa_offset 16
	.cfi_offset 29, -16
	.cfi_offset 30, -8
	adrp	x15, .LANCHOR0
	mov	x29, sp
	ldr	w8, [x15, #:lo12:.LANCHOR0]
	cmp	w8, 0
	ble	.L138
	add	x18, x15, :lo12:.LANCHOR0
	.p2align 3,,7
.L139:
	bl	read_bits.constprop.1
	ldr	w8, [x18]
	cmp	w8, 0
	bgt	.L139
.L138:
	add	x0, x15, :lo12:.LANCHOR0
	adrp	x10, data
	adrp	x12, out
	add	x10, x10, :lo12:data
	add	x12, x12, :lo12:out
	mov	w16, 0
	ldp	w4, w9, [x0, 4]
	mov	w11, 0
	ldr	w13, [x0, 12]
.L140:
	cmp	w8, 4
	bgt	.L141
	sxtw	x7, w13
	.p2align 3,,7
.L142:
	mov	w14, w7
	mov	w13, w7
	cmp	w9, w7
	ble	.L141
	ldr	w0, [x10, x7, lsl 2]
	cmp	w8, 1
	beq	.L167
	cmp	w8, 2
	beq	.L168
	cmp	w8, 3
	beq	.L169
	cmp	w8, 4
	lsl	w1, w0, 4
	csel	w0, w1, w0, eq
.L144:
	mov	w1, w4
	mov	w6, 32
	mov	w5, 1
	mov	w4, 0
	.p2align 3,,7
.L148:
	cmp	w1, 0
	and	w2, w1, 1
	csneg	w2, w2, w2, ge
	and	w3, w0, 1
	cmp	w0, 0
	add	w1, w1, w1, lsr 31
	csneg	w3, w3, w3, ge
	add	w0, w0, w0, lsr 31
	cmp	w3, 1
	add	w3, w4, w5
	ccmp	w2, 1, 4, ne
	asr	w1, w1, 1
	csel	w4, w3, w4, eq
	asr	w0, w0, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L148
	add	w8, w8, 8
	add	w13, w14, 1
	add	x7, x7, 1
	mov	w16, 1
	cmp	w8, 4
	ble	.L142
.L141:
	mov	w1, w4
	mov	w7, 32
	mov	w6, 1
	mov	w5, 0
	mov	w0, 31
	.p2align 3,,7
.L151:
	cmp	w1, 0
	and	w2, w1, 1
	csneg	w2, w2, w2, ge
	and	w3, w0, 1
	cmp	w0, 0
	add	w1, w1, w1, lsr 31
	csneg	w3, w3, w3, ge
	add	w0, w0, w0, lsr 31
	cmp	w3, 1
	add	w3, w5, w6
	ccmp	w2, 1, 0, eq
	asr	w1, w1, 1
	csel	w5, w3, w5, eq
	asr	w0, w0, 1
	lsl	w6, w6, 1
	subs	w7, w7, #1
	bne	.L151
	cmp	w4, 0
	add	w1, w4, 31
	csel	w1, w1, w4, lt
	sub	w0, w5, #1
	sub	w8, w8, #5
	asr	w4, w1, 5
	cmp	w0, 79
	bls	.L170
	cmp	w13, w9
	blt	.L140
	add	x0, x15, :lo12:.LANCHOR0
	str	w8, [x15, #:lo12:.LANCHOR0]
	str	w4, [x0, 4]
	cbz	w16, .L154
	str	w13, [x0, 12]
.L154:
	add	x15, x15, :lo12:.LANCHOR0
	ldp	x29, x30, [sp], 16
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	str	w11, [x15, 16]
	ret
.L167:
	.cfi_restore_state
	lsl	w0, w0, 1
	b	.L144
.L168:
	lsl	w0, w0, 2
	b	.L144
.L169:
	lsl	w0, w0, 3
	b	.L144
.L170:
	add	w5, w5, 64
	str	w5, [x12, w11, sxtw 2]
	add	w11, w11, 1
	b	.L140
	.cfi_endproc
.LFE6:
	.size	decode_fixed_huffman, .-decode_fixed_huffman
	.align	2
	.p2align 4,,11
	.global	output_data
	.type	output_data, %function
output_data:
.LFB7:
	.cfi_startproc
	adrp	x1, .LANCHOR0+16
	ldr	w1, [x1, #:lo12:.LANCHOR0+16]
	cmp	w1, 1000
	ble	.L174
	sub	w3, w1, #1001
	mov	w2, 8999
	cmp	w3, w2
	bhi	.L173
	mov	w1, 52429
	mov	w3, 39321
	movk	w1, 0xcccc, lsl 16
	movk	w3, 0x1999, lsl 16
	mov	w2, 858993459
	madd	w1, w0, w1, w3
	cmp	w1, w2
	bcc	.L174
.L171:
	ret
	.p2align 2,,3
.L173:
	mov	w2, -10001
	add	w1, w1, w2
	mov	w2, 24463
	movk	w2, 0x1, lsl 16
	cmp	w1, w2
	mov	w1, 23593
	movk	w1, 0xc28f, lsl 16
	bls	.L178
	mov	w3, 47184
	mov	w2, 23592
	movk	w3, 0x51e, lsl 16
	movk	w2, 0x28f, lsl 16
	madd	w1, w0, w1, w3
	ror	w1, w1, 2
	cmp	w1, w2
	bhi	.L171
.L174:
	adrp	x1, out
	add	x1, x1, :lo12:out
	ldr	w0, [x1, w0, sxtw 2]
	b	putch
	.p2align 2,,3
.L178:
	mov	w2, 47184
	movk	w2, 0x51e, lsl 16
	madd	w1, w0, w1, w2
	ror	w1, w1, 1
	cmp	w1, w2
	bls	.L174
	ret
	.cfi_endproc
.LFE7:
	.size	output_data, .-output_data
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB8:
	.cfi_startproc
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	x29, sp
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -16
	.cfi_offset 24, -8
	adrp	x23, data
	add	x23, x23, :lo12:data
	mov	x0, x23
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	mov	w20, 2000
	stp	x21, x22, [sp, 32]
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	bl	getarray
	adrp	x21, .LANCHOR0
	mov	w1, w0
	add	x24, x21, :lo12:.LANCHOR0
	mov	w0, 153
	str	w1, [x24, 8]
	bl	_sysy_starttime
.L190:
	str	wzr, [x24]
	str	wzr, [x24, 12]
	bl	read_bits.constprop.1
	ldr	w7, [x24]
	mov	w19, w0
	cmp	w7, 1
	bgt	.L207
	ldp	w11, w10, [x24, 4]
	mov	w0, 0
	ldrsw	x2, [x24, 12]
	mov	w6, w11
	b	.L182
	.p2align 2,,3
.L186:
	ldr	w0, [x23, x2, lsl 2]
	cmp	w7, 1
	mov	w1, w6
	mov	w8, 32
	mov	w5, 1
	mov	w6, 0
	lsl	w3, w0, 1
	csel	w0, w3, w0, eq
.L185:
	cmp	w1, 0
	and	w3, w1, 1
	csneg	w4, w3, w3, ge
	cmp	w0, 0
	and	w3, w0, 1
	add	w1, w1, w1, lsr 31
	csneg	w3, w3, w3, ge
	add	w0, w0, w0, lsr 31
	cmp	w4, 1
	add	w4, w6, w5
	ccmp	w3, 1, 4, ne
	asr	w1, w1, 1
	csel	w6, w4, w6, eq
	asr	w0, w0, 1
	lsl	w5, w5, 1
	subs	w8, w8, #1
	bne	.L185
	add	w7, w7, 8
	add	w9, w9, 1
	add	x2, x2, 1
	mov	w0, 1
	cmp	w7, w0
	bgt	.L208
.L182:
	mov	w9, w2
	cmp	w10, w2
	bgt	.L186
	cbz	w0, .L193
	str	w2, [x24, 12]
.L181:
	mov	w1, w6
	mov	w5, 32
	mov	w4, 1
	mov	w22, 0
	mov	w0, 3
	.p2align 3,,7
.L189:
	cmp	w1, 0
	and	w2, w1, 1
	csneg	w2, w2, w2, ge
	and	w3, w0, 1
	cmp	w0, 0
	add	w1, w1, w1, lsr 31
	csneg	w3, w3, w3, ge
	add	w0, w0, w0, lsr 31
	cmp	w3, 1
	add	w3, w22, w4
	ccmp	w2, 1, 0, eq
	asr	w1, w1, 1
	csel	w22, w3, w22, eq
	asr	w0, w0, 1
	lsl	w4, w4, 1
	subs	w5, w5, #1
	bne	.L189
	cmp	w6, 0
	add	w0, w6, 3
	csel	w0, w0, w6, lt
	sub	w7, w7, #2
	asr	w0, w0, 2
	stp	w7, w0, [x24]
	bl	decode_fixed_huffman
	subs	w20, w20, #1
	bne	.L190
	mov	w0, 162
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 32
	bl	putch
	mov	w0, w22
	bl	putint
	mov	w0, 10
	bl	putch
	ldr	w0, [x24, 16]
	add	x21, x21, :lo12:.LANCHOR0
	mov	w19, 0
	cmp	w0, 0
	ble	.L192
.L191:
	mov	w0, w19
	bl	output_data
	ldr	w0, [x21, 16]
	add	w19, w19, 1
	cmp	w0, w19
	bgt	.L191
.L192:
	mov	w0, 10
	bl	putch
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
.L208:
	.cfi_restore_state
	str	w9, [x24, 12]
	b	.L181
.L193:
	mov	w6, w11
	b	.L181
.L207:
	ldr	w6, [x24, 4]
	b	.L181
	.cfi_endproc
.LFE8:
	.size	main, .-main
	.global	bits
	.global	buf
	.global	pos
	.global	out_num
	.global	out
	.global	size
	.global	data
	.bss
	.align	4
	.set	.LANCHOR0,. + 0
	.type	bits, %object
	.size	bits, 4
bits:
	.zero	4
	.type	buf, %object
	.size	buf, 4
buf:
	.zero	4
	.type	size, %object
	.size	size, 4
size:
	.zero	4
	.type	pos, %object
	.size	pos, 4
pos:
	.zero	4
	.type	out_num, %object
	.size	out_num, 4
out_num:
	.zero	4
	.zero	12
	.type	out, %object
	.size	out, 400000
out:
	.zero	400000
	.type	data, %object
	.size	data, 400000
data:
	.zero	400000
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
