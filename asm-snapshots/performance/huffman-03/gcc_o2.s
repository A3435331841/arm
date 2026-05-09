	.arch armv8-a
	.file	"gcc_input.c"
	.text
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
.L3:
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
	bne	.L3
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
.L10:
	cmp	w2, 0
	and	w3, w2, 1
	csneg	w4, w3, w3, ge
	cmp	w1, 0
	and	w3, w1, 1
	add	w2, w2, w2, lsr 31
	csneg	w3, w3, w3, ge
	add	w1, w1, w1, lsr 31
	cmp	w4, w3
	add	w3, w0, w5
	csel	w0, w3, w0, ne
	asr	w2, w2, 1
	asr	w1, w1, 1
	lsl	w5, w5, 1
	subs	w6, w6, #1
	bne	.L10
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
.L14:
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
	bne	.L14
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
	beq	.L28
	cmp	w1, 2
	beq	.L29
	cmp	w1, 3
	beq	.L30
	cmp	w1, 4
	beq	.L31
	cmp	w1, 5
	beq	.L32
	cmp	w1, 6
	beq	.L33
	cmp	w1, 7
	beq	.L34
	cmp	w1, 8
	beq	.L35
	ret
	.p2align 2,,3
.L28:
	add	w0, w0, w0, lsr 31
	asr	w0, w0, 1
	ret
	.p2align 2,,3
.L30:
	cmp	w0, 0
	add	w1, w0, 7
	csel	w0, w1, w0, lt
	asr	w0, w0, 3
	ret
	.p2align 2,,3
.L34:
	cmp	w0, 0
	add	w1, w0, 127
	csel	w0, w1, w0, lt
	asr	w0, w0, 7
	ret
	.p2align 2,,3
.L29:
	cmp	w0, 0
	add	w1, w0, 3
	csel	w0, w1, w0, lt
	asr	w0, w0, 2
	ret
	.p2align 2,,3
.L31:
	cmp	w0, 0
	add	w1, w0, 15
	csel	w0, w1, w0, lt
	asr	w0, w0, 4
	ret
	.p2align 2,,3
.L32:
	cmp	w0, 0
	add	w1, w0, 31
	csel	w0, w1, w0, lt
	asr	w0, w0, 5
	ret
	.p2align 2,,3
.L33:
	cmp	w0, 0
	add	w1, w0, 63
	csel	w0, w1, w0, lt
	asr	w0, w0, 6
	ret
	.p2align 2,,3
.L35:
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
	beq	.L46
	cmp	w1, 2
	beq	.L47
	cmp	w1, 3
	beq	.L48
	cmp	w1, 4
	beq	.L49
	cmp	w1, 5
	beq	.L50
	cmp	w1, 6
	beq	.L51
	cmp	w1, 7
	beq	.L52
	cmp	w1, 8
	lsl	w1, w0, 8
	csel	w0, w1, w0, eq
	ret
	.p2align 2,,3
.L46:
	lsl	w0, w0, 1
	ret
	.p2align 2,,3
.L48:
	lsl	w0, w0, 3
	ret
	.p2align 2,,3
.L52:
	lsl	w0, w0, 7
	ret
	.p2align 2,,3
.L47:
	lsl	w0, w0, 2
	ret
	.p2align 2,,3
.L49:
	lsl	w0, w0, 4
	ret
	.p2align 2,,3
.L50:
	lsl	w0, w0, 5
	ret
	.p2align 2,,3
.L51:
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
	stp	x29, x30, [sp, -16]!
	.cfi_def_cfa_offset 16
	.cfi_offset 29, -16
	.cfi_offset 30, -8
	adrp	x9, .LANCHOR0
	add	x1, x9, :lo12:.LANCHOR0
	mov	x29, sp
	ldr	w7, [x9, #:lo12:.LANCHOR0]
	mov	w8, w0
	ldr	w13, [x1, 4]
	cmp	w0, w7
	ble	.L63
	sub	w12, w0, w7
	ldrsw	x10, [x1, 12]
	sub	w12, w12, #1
	ldr	w15, [x1, 8]
	add	x0, x10, 1
	adrp	x14, data
	lsr	w12, w12, 3
	add	x14, x14, :lo12:data
	mov	w4, w13
	add	x12, x12, x0
	mov	w0, 0
	.p2align 3,,7
.L55:
	mov	w11, w10
	cmp	w15, w10
	ble	.L88
	ldr	w0, [x14, x10, lsl 2]
	mov	w1, w7
	mov	w6, 32
	mov	w5, 1
	bl	rotlN
	mov	w1, w4
	mov	w4, 0
	.p2align 3,,7
.L57:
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
	bne	.L57
	add	x10, x10, 1
	add	w7, w7, 8
	add	w11, w11, 1
	mov	w0, 1
	cmp	x12, x10
	bne	.L55
	add	x0, x9, :lo12:.LANCHOR0
	str	w11, [x0, 12]
.L54:
	mov	w2, 1
	cmp	w8, w2
	beq	.L60
	mov	w2, 3
	cmp	w8, 2
	beq	.L60
	mov	w2, 7
	cmp	w8, 3
	beq	.L60
	mov	w2, 15
	cmp	w8, 4
	beq	.L60
	mov	w2, 31
	cmp	w8, 5
	beq	.L60
	mov	w2, 63
	cmp	w8, 6
	beq	.L60
	mov	w2, 127
	cmp	w8, 7
	beq	.L60
	cmp	w8, 8
	mov	w2, 255
	csel	w2, wzr, w2, ne
.L60:
	mov	w0, w4
	mov	w6, 32
	mov	w5, 1
	mov	w3, 0
	.p2align 3,,7
.L62:
	cmp	w0, 0
	and	w1, w0, 1
	csneg	w1, w1, w1, ge
	add	w0, w0, w0, lsr 31
	cmp	w1, 1
	add	w1, w3, w5
	cset	w10, eq
	asr	w0, w0, 1
	tst	w2, w10
	lsl	w5, w5, 1
	csel	w3, w1, w3, ne
	asr	w2, w2, 1
	subs	w6, w6, #1
	bne	.L62
	mov	w1, w8
	mov	w0, w4
	bl	rotrN
	mov	w2, w0
	add	x1, x9, :lo12:.LANCHOR0
	sub	w7, w7, w8
	mov	w0, w3
	str	w7, [x9, #:lo12:.LANCHOR0]
	str	w2, [x1, 4]
	ldp	x29, x30, [sp], 16
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_def_cfa_offset 0
	ret
.L88:
	.cfi_restore_state
	cbz	w0, .L63
	add	x0, x9, :lo12:.LANCHOR0
	str	w10, [x0, 12]
	b	.L54
.L63:
	mov	w4, w13
	b	.L54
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
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -16
	.cfi_offset 20, -8
	adrp	x19, .LANCHOR0
	ldr	w0, [x19, #:lo12:.LANCHOR0]
	cmp	w0, 0
	ble	.L90
	add	x18, x19, :lo12:.LANCHOR0
	.p2align 3,,7
.L91:
	mov	w0, 1
	bl	read_bits
	ldr	w0, [x18]
	cmp	w0, 0
	bgt	.L91
.L90:
	adrp	x0, out
	add	x20, x0, :lo12:out
	add	x18, x19, :lo12:.LANCHOR0
	mov	w19, 0
.L92:
	mov	w0, 5
	bl	read_bits
	sub	w1, w0, #1
	cmp	w1, 79
	bls	.L97
	ldp	w0, w1, [x18, 8]
	cmp	w1, w0
	blt	.L92
	str	w19, [x18, 16]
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
.L97:
	.cfi_restore_state
	add	w0, w0, 64
	str	w0, [x20, w19, sxtw 2]
	add	w19, w19, 1
	b	.L92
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
	ble	.L101
	sub	w3, w1, #1001
	mov	w2, 8999
	cmp	w3, w2
	bhi	.L100
	mov	w1, 52429
	mov	w3, 39321
	movk	w1, 0xcccc, lsl 16
	movk	w3, 0x1999, lsl 16
	mov	w2, 858993459
	madd	w1, w0, w1, w3
	cmp	w1, w2
	bcc	.L101
.L98:
	ret
	.p2align 2,,3
.L100:
	mov	w2, -10001
	add	w1, w1, w2
	mov	w2, 24463
	movk	w2, 0x1, lsl 16
	cmp	w1, w2
	mov	w1, 23593
	movk	w1, 0xc28f, lsl 16
	bls	.L105
	mov	w3, 47184
	mov	w2, 23592
	movk	w3, 0x51e, lsl 16
	movk	w2, 0x28f, lsl 16
	madd	w1, w0, w1, w3
	ror	w1, w1, 2
	cmp	w1, w2
	bhi	.L98
.L101:
	adrp	x1, out
	add	x1, x1, :lo12:out
	ldr	w0, [x1, w0, sxtw 2]
	b	putch
	.p2align 2,,3
.L105:
	mov	w2, 47184
	movk	w2, 0x51e, lsl 16
	madd	w1, w0, w1, w2
	ror	w1, w1, 1
	cmp	w1, w2
	bls	.L101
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
	adrp	x0, data
	add	x0, x0, :lo12:data
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	mov	w21, 2000
	str	x23, [sp, 48]
	.cfi_offset 23, -16
	bl	getarray
	adrp	x23, .LANCHOR0
	mov	w1, w0
	add	x22, x23, :lo12:.LANCHOR0
	mov	w0, 153
	str	w1, [x22, 8]
	bl	_sysy_starttime
	.p2align 3,,7
.L107:
	mov	w0, 1
	str	wzr, [x22]
	str	wzr, [x22, 12]
	bl	read_bits
	mov	w20, w0
	mov	w0, 2
	bl	read_bits
	mov	w19, w0
	bl	decode_fixed_huffman
	subs	w21, w21, #1
	bne	.L107
	mov	w0, 162
	bl	_sysy_stoptime
	mov	w0, w20
	bl	putint
	mov	w0, 32
	bl	putch
	mov	w0, w19
	bl	putint
	mov	w0, 10
	bl	putch
	ldr	w0, [x22, 16]
	cmp	w0, 0
	ble	.L108
	add	x23, x23, :lo12:.LANCHOR0
	mov	w19, 0
	.p2align 3,,7
.L109:
	mov	w0, w19
	bl	output_data
	ldr	w0, [x23, 16]
	add	w19, w19, 1
	cmp	w0, w19
	bgt	.L109
.L108:
	mov	w0, 10
	bl	putch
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
	.align	3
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
	.zero	4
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
