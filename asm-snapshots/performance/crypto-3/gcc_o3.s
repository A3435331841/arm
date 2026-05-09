	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	get_random
	.type	get_random, %function
get_random:
.LFB0:
	.cfi_startproc
	adrp	x2, .LANCHOR0
	mov	w0, 131071
	ldr	w1, [x2, #:lo12:.LANCHOR0]
	adds	w1, w1, w1, lsl 13
	add	w0, w1, w0
	csel	w0, w0, w1, mi
	add	w0, w1, w0, asr 17
	add	w0, w0, w0, lsl 5
	str	w0, [x2, #:lo12:.LANCHOR0]
	ret
	.cfi_endproc
.LFE0:
	.size	get_random, .-get_random
	.align	2
	.p2align 4,,11
	.global	rotl1
	.type	rotl1, %function
rotl1:
.LFB1:
	.cfi_startproc
	cmp	w0, 0
	and	w1, w0, 1
	csneg	w1, w1, w1, ge
	add	w0, w1, w0, lsl 1
	ret
	.cfi_endproc
.LFE1:
	.size	rotl1, .-rotl1
	.align	2
	.p2align 4,,11
	.global	rotl5
	.type	rotl5, %function
rotl5:
.LFB2:
	.cfi_startproc
	negs	w1, w0
	and	w2, w0, 31
	and	w1, w1, 31
	csneg	w1, w2, w1, mi
	add	w0, w1, w0, lsl 5
	ret
	.cfi_endproc
.LFE2:
	.size	rotl5, .-rotl5
	.align	2
	.p2align 4,,11
	.global	rotl30
	.type	rotl30, %function
rotl30:
.LFB3:
	.cfi_startproc
	negs	w1, w0
	and	w2, w0, 1073741823
	and	w1, w1, 1073741823
	csneg	w1, w2, w1, mi
	add	w0, w1, w0, lsl 30
	ret
	.cfi_endproc
.LFE3:
	.size	rotl30, .-rotl30
	.align	2
	.p2align 4,,11
	.global	_and
	.type	_and, %function
_and:
.LFB4:
	.cfi_startproc
	add	w0, w0, w1
	ret
	.cfi_endproc
.LFE4:
	.size	_and, .-_and
	.align	2
	.p2align 4,,11
	.global	_not
	.type	_not, %function
_not:
.LFB5:
	.cfi_startproc
	mvn	w0, w0
	ret
	.cfi_endproc
.LFE5:
	.size	_not, .-_not
	.align	2
	.p2align 4,,11
	.global	_xor
	.type	_xor, %function
_xor:
.LFB6:
	.cfi_startproc
	add	w0, w0, w1
	neg	w0, w0
	ret
	.cfi_endproc
.LFE6:
	.size	_xor, .-_xor
	.align	2
	.p2align 4,,11
	.global	_or
	.type	_or, %function
_or:
.LFB7:
	.cfi_startproc
	mov	w0, 0
	ret
	.cfi_endproc
.LFE7:
	.size	_or, .-_or
	.align	2
	.p2align 4,,11
	.global	pseudo_md5
	.type	pseudo_md5, %function
pseudo_md5:
.LFB8:
	.cfi_startproc
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	adrp	x4, :got:__stack_chk_guard
	mov	w13, 24866
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	sub	sp, sp, #592
	.cfi_def_cfa_offset 624
	.cfi_offset 19, -16
	.cfi_offset 20, -8
	mov	w20, 8772
	ldr	x4, [x4, #:got_lo12:__stack_chk_guard]
	mov	w6, 9570
	mov	w8, 42104
	mov	w18, 46934
	mov	w17, 28891
	mov	w15, 52974
	mov	x14, x0
	mov	w3, w1
	mov	x16, x2
	ldr	x0, [x4]
	str	x0, [sp, 584]
	mov	x0, 0
	add	x11, sp, 72
	add	x12, sp, 328
	mov	x1, 1
	movk	w20, 0x429, lsl 16
	mov	w19, 6
	movk	w13, 0xd9d, lsl 16
	mov	w10, 4
	movk	w6, 0x61e, lsl 16
	mov	w5, 5
	mov	w9, 7
	movk	w8, 0x76a, lsl 16
	movk	w18, 0x8c7, lsl 16
	movk	w17, 0x420, lsl 16
	movk	w15, 0x1bd, lsl 16
	b	.L27
.L42:
	str	w5, [x2, -4]
	str	w6, [x4, -4]
.L13:
	add	w0, w0, 1
	add	x1, x1, 1
.L27:
	cmp	w0, 15
	bls	.L41
	lsl	x2, x1, 2
	add	x4, x11, x2
	add	x2, x12, x2
	cmp	w0, 31
	ble	.L42
	cmp	w0, 47
	bgt	.L15
	str	w10, [x2, -4]
	str	w13, [x4, -4]
	b	.L13
.L41:
	mov	w4, w8
	ands	w2, w0, 3
	beq	.L12
	mov	w4, w18
	cmp	w2, 1
	beq	.L12
	cmp	w2, 2
	csel	w4, w17, w15, eq
.L12:
	lsl	x2, x1, 2
	add	x7, x11, x2
	add	x2, x12, x2
	str	w4, [x7, -4]
	str	w9, [x2, -4]
	b	.L13
.L15:
	str	w19, [x2, -4]
	str	w20, [x4, -4]
	cmp	x1, 64
	bne	.L13
	add	w0, w3, 1
	mov	w2, 128
	and	w1, w0, -2147483585
	str	w2, [x14, w3, sxtw 2]
	lsl	w2, w3, 3
	cmp	w1, 56
	beq	.L16
	add	w1, w3, 2
	sub	x3, x14, #4
	sxtw	x1, w1
.L17:
	and	w4, w1, -2147483585
	str	wzr, [x3, x1, lsl 2]
	mov	w0, w1
	add	x1, x1, 1
	cmp	w4, 56
	bne	.L17
.L16:
	sbfiz	x1, x0, 2, 32
	str	w2, [x14, w0, sxtw 2]
	add	x1, x1, 4
	add	x2, x14, x1
	str	xzr, [x14, x1]
	str	wzr, [x2, 8]
	cmn	w0, #3
	blt	.L32
	add	w15, w0, 3
	add	x0, x14, 256
	mov	w1, 256
	mov	w17, 21622
	lsr	w15, w15, 6
	mov	w18, 56574
	mov	w30, 43913
	mov	w19, 8961
	mov	x13, sp
	movk	w17, 0x1032, lsl 16
	umaddl	x15, w15, w1, x0
	movk	w18, 0x98ba, lsl 16
	movk	w30, 0xefcd, lsl 16
	movk	w19, 0x6745, lsl 16
.L19:
	ldp	q0, q3, [x14]
	mov	w10, w17
	ldp	q2, q1, [x14, 32]
	mov	w7, w18
	fmov	w1, s0
	mov	w5, w30
	mov	w3, w19
	mov	w9, 7
	mov	w8, 8
	mov	w6, 6
	mov	x4, 1
	mov	w2, 0
	stp	q0, q3, [sp]
	stp	q2, q1, [sp, 32]
	.p2align 3,,7
.L26:
	lsl	x0, x4, 2
	add	w2, w2, w3
	add	x3, x11, x0
	add	x0, x12, x0
	ldr	w20, [x3, -4]
	ldr	w3, [x0, -4]
	add	w2, w2, w20
	add	w1, w2, w1
	cmp	w3, 1
	ble	.L23
	mov	w2, 1
	.p2align 3,,7
.L24:
	cmp	w1, 0
	and	w0, w1, 1
	csneg	w0, w0, w0, ge
	add	w2, w2, 1
	add	w1, w0, w1, lsl 1
	cmp	w3, w2
	bne	.L24
.L23:
	add	w20, w5, w1
	mov	w0, w4
	cmp	x4, 64
	beq	.L43
	mov	w2, 0
	cmp	x4, 15
	bls	.L20
	cmp	w0, 31
	bgt	.L21
	and	w0, w6, 15
.L20:
	mov	w3, w10
	ldr	w1, [x13, w0, sxtw 2]
	mov	w10, w7
	add	x4, x4, 1
	mov	w7, w5
	add	w6, w6, 5
	add	w8, w8, 3
	add	w9, w9, 7
	mov	w5, w20
	b	.L26
	.p2align 2,,3
.L21:
	cmp	w0, 47
	bgt	.L22
	sub	w2, w7, w1
	and	w0, w8, 15
	b	.L20
	.p2align 2,,3
.L22:
	neg	w2, w5
	and	w0, w9, 15
	b	.L20
.L43:
	add	x14, x14, 256
	add	w19, w19, w10
	add	w30, w30, w20
	add	w18, w18, w5
	add	w17, w17, w7
	cmp	x14, x15
	bne	.L19
.L18:
	adrp	x0, :got:__stack_chk_guard
	stp	w19, w30, [x16]
	stp	w18, w17, [x16, 8]
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	ldr	x2, [sp, 584]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L44
	add	sp, sp, 592
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 32
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L32:
	.cfi_restore_state
	mov	w17, 21622
	mov	w18, 56574
	mov	w30, 43913
	mov	w19, 8961
	movk	w17, 0x1032, lsl 16
	movk	w18, 0x98ba, lsl 16
	movk	w30, 0xefcd, lsl 16
	movk	w19, 0x6745, lsl 16
	b	.L18
.L44:
	bl	__stack_chk_fail
	.cfi_endproc
.LFE8:
	.size	pseudo_md5, .-pseudo_md5
	.align	2
	.p2align 4,,11
	.global	pseudo_sha1
	.type	pseudo_sha1, %function
pseudo_sha1:
.LFB9:
	.cfi_startproc
	sub	sp, sp, #400
	.cfi_def_cfa_offset 400
	adrp	x4, :got:__stack_chk_guard
	mov	w3, w1
	stp	x29, x30, [sp, 336]
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	add	x29, sp, 336
	ldr	x4, [x4, #:got_lo12:__stack_chk_guard]
	stp	x21, x22, [sp, 368]
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	mov	x21, x0
	stp	x19, x20, [sp, 352]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	add	w20, w1, 1
	and	w0, w20, -2147483585
	ldr	x5, [x4]
	str	x5, [sp, 328]
	mov	x5, 0
	mov	w1, 128
	str	w1, [x21, w3, sxtw 2]
	mov	x19, x2
	cmp	w0, 60
	beq	.L46
	add	w0, w3, 2
	sub	x2, x21, #4
	sxtw	x0, w0
	.p2align 3,,7
.L47:
	and	w1, w0, -2147483585
	str	wzr, [x2, x0, lsl 2]
	mov	w20, w0
	add	x0, x0, 1
	cmp	w1, 60
	bne	.L47
.L46:
	cmp	w3, 0
	mov	w0, 65535
	add	w2, w3, w0
	mov	w0, 16777215
	csel	w2, w2, w3, lt
	add	w0, w3, w0
	csel	w0, w0, w3, lt
	fmov	s0, w0
	asr	w2, w2, 16
	add	w1, w3, 255
	negs	w4, w2
	and	w2, w2, 255
	and	w4, w4, 255
	sshr	v0.2s, v0.2s, 24
	csneg	w2, w2, w4, mi
	cmp	w3, 0
	csel	w1, w1, w3, lt
	and	w6, w3, 255
	mov	x9, sp
	sbfiz	x5, x20, 2, 32
	asr	w1, w1, 8
	ins	v0.s[1], w2
	negs	w4, w1
	and	w1, w1, 255
	and	w4, w4, 255
	mov	x0, x9
	csneg	w4, w1, w4, mi
	negs	w3, w3
	and	w3, w3, 255
	mov	x2, 320
	ins	v0.s[2], w4
	csneg	w3, w6, w3, mi
	mov	w1, 0
	ins	v0.s[3], w3
	str	q0, [x21, x5]
	bl	memset
	mov	x9, x0
	cmn	w20, #3
	blt	.L58
	add	w15, w20, 3
	add	x0, x21, 256
	mov	w1, 256
	movi	v3.2s, 0x1
	lsr	w15, w15, 6
	mov	x14, x21
	mov	w16, 57840
	mov	w17, 21622
	mov	w18, 56574
	mov	w30, 43913
	umaddl	x15, w15, w1, x0
	mov	w20, 8961
	mov	w12, 31129
	mov	w11, 48348
	mov	w13, 49414
	mov	w10, 60289
	add	x21, sp, 64
	movk	w16, 0xc3d2, lsl 16
	movk	w17, 0x1032, lsl 16
	movk	w18, 0x98ba, lsl 16
	movk	w30, 0xefcd, lsl 16
	movk	w20, 0x6745, lsl 16
	movk	w12, 0x5a82, lsl 16
	movk	w11, 0x8f1b, lsl 16
	movk	w13, 0xca62, lsl 16
	movk	w10, 0x6ed9, lsl 16
	stp	x23, x24, [sp, 384]
	.cfi_offset 24, -8
	.cfi_offset 23, -16
	.p2align 3,,7
.L56:
	mov	x3, x14
	add	x2, x14, 128
	add	x0, x14, 192
	mov	x1, x21
	mov	w6, 0
	ld4	{v4.4s - v7.4s}, [x3], 64
	shl	v0.4s, v4.4s, 8
	add	v0.4s, v0.4s, v5.4s
	shl	v0.4s, v0.4s, 8
	add	v0.4s, v0.4s, v6.4s
	shl	v0.4s, v0.4s, 8
	add	v0.4s, v0.4s, v7.4s
	ld4	{v4.4s - v7.4s}, [x3]
	dup	d16, v0.d[1]
	str	q0, [sp]
	shl	v0.4s, v4.4s, 8
	add	v0.4s, v0.4s, v5.4s
	shl	v0.4s, v0.4s, 8
	add	v0.4s, v0.4s, v6.4s
	shl	v0.4s, v0.4s, 8
	add	v0.4s, v0.4s, v7.4s
	ld4	{v4.4s - v7.4s}, [x2]
	dup	d2, v0.d[1]
	shl	v19.4s, v4.4s, 8
	mov	v1.8b, v0.8b
	add	v19.4s, v19.4s, v5.4s
	shl	v19.4s, v19.4s, 8
	add	v19.4s, v19.4s, v6.4s
	shl	v19.4s, v19.4s, 8
	add	v19.4s, v19.4s, v7.4s
	ld4	{v4.4s - v7.4s}, [x0]
	stp	q0, q19, [sp, 16]
	mov	v17.8b, v19.8b
	shl	v0.4s, v4.4s, 8
	dup	d18, v19.d[1]
	add	v0.4s, v0.4s, v5.4s
	shl	v0.4s, v0.4s, 8
	add	v0.4s, v0.4s, v6.4s
	shl	v0.4s, v0.4s, 8
	add	v0.4s, v0.4s, v7.4s
	dup	d6, v0.d[1]
	str	q0, [sp, 48]
	mov	v4.8b, v0.8b
.L49:
	ldr	d0, [x1, -12]
	add	w6, w6, 7
	ldp	d21, d23, [x1, -64]
	add	x2, x1, 44
	add	v0.2s, v0.2s, v17.2s
	ldr	d5, [x1, -16]
	ldp	d22, d20, [x1, -48]
	add	x3, x1, 24
	ldp	d19, d7, [x1, -32]
	sub	v0.2s, v0.2s, v16.2s
	sub	x4, x1, #8
	mov	x5, x1
	add	x1, x1, 56
	add	v0.2s, v0.2s, v21.2s
	cmgt	v21.2s, v0.2s, #0
	neg	v16.2s, v0.2s
	and	v21.8b, v3.8b, v21.8b
	shl	v16.2s, v16.2s, 1
	sub	v0.2s, v21.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v21.2s
	add	v16.2s, v0.2s, v16.2s
	str	d16, [x1, -56]
	ldr	d0, [x1, -60]
	add	v0.2s, v0.2s, v18.2s
	sub	v0.2s, v0.2s, v1.2s
	add	v0.2s, v0.2s, v23.2s
	cmgt	v21.2s, v0.2s, #0
	neg	v1.2s, v0.2s
	and	v21.8b, v3.8b, v21.8b
	shl	v1.2s, v1.2s, 1
	sub	v0.2s, v21.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v21.2s
	add	v1.2s, v0.2s, v1.2s
	str	d1, [x1, -48]
	ldr	d0, [x1, -52]
	add	v0.2s, v0.2s, v4.2s
	sub	v0.2s, v0.2s, v2.2s
	add	v0.2s, v0.2s, v22.2s
	cmgt	v21.2s, v0.2s, #0
	neg	v2.2s, v0.2s
	and	v21.8b, v3.8b, v21.8b
	shl	v2.2s, v2.2s, 1
	sub	v0.2s, v21.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v21.2s
	add	v2.2s, v0.2s, v2.2s
	str	d2, [x1, -40]
	ldr	d0, [x1, -44]
	add	v0.2s, v0.2s, v6.2s
	sub	v0.2s, v0.2s, v17.2s
	add	v0.2s, v0.2s, v20.2s
	cmgt	v20.2s, v0.2s, #0
	neg	v17.2s, v0.2s
	and	v20.8b, v3.8b, v20.8b
	shl	v17.2s, v17.2s, 1
	sub	v0.2s, v20.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v20.2s
	add	v17.2s, v0.2s, v17.2s
	str	d17, [x1, -32]
	ldr	d0, [x1, -36]
	add	v0.2s, v0.2s, v16.2s
	sub	v0.2s, v0.2s, v18.2s
	add	v0.2s, v0.2s, v19.2s
	cmgt	v19.2s, v0.2s, #0
	neg	v18.2s, v0.2s
	and	v19.8b, v3.8b, v19.8b
	shl	v18.2s, v18.2s, 1
	sub	v0.2s, v19.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v19.2s
	add	v18.2s, v0.2s, v18.2s
	str	d18, [x1, -24]
	ldr	d0, [x1, -28]
	add	v0.2s, v0.2s, v1.2s
	sub	v0.2s, v0.2s, v4.2s
	add	v0.2s, v0.2s, v7.2s
	cmgt	v7.2s, v0.2s, #0
	neg	v4.2s, v0.2s
	and	v7.8b, v3.8b, v7.8b
	shl	v4.2s, v4.2s, 1
	sub	v0.2s, v7.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v7.2s
	add	v4.2s, v0.2s, v4.2s
	str	d4, [x1, -16]
	ldr	d0, [x1, -20]
	add	v0.2s, v0.2s, v2.2s
	sub	v0.2s, v0.2s, v6.2s
	add	v0.2s, v0.2s, v5.2s
	cmgt	v5.2s, v0.2s, #0
	neg	v6.2s, v0.2s
	and	v5.8b, v3.8b, v5.8b
	shl	v6.2s, v6.2s, 1
	sub	v0.2s, v5.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v5.2s
	add	v6.2s, v0.2s, v6.2s
	str	d6, [x1, -8]
	cmp	w6, 28
	bne	.L49
	mov	x0, 0
	.p2align 3,,7
.L50:
	ldr	d0, [x2, x0, lsl 3]
	ldr	d4, [x3, x0, lsl 3]
	ldr	d2, [x5, x0, lsl 3]
	ldr	d1, [x4, x0, lsl 3]
	add	v0.2s, v0.2s, v4.2s
	sub	v0.2s, v0.2s, v2.2s
	add	v0.2s, v0.2s, v1.2s
	cmgt	v1.2s, v0.2s, #0
	neg	v2.2s, v0.2s
	and	v1.8b, v3.8b, v1.8b
	shl	v2.2s, v2.2s, 1
	sub	v0.2s, v1.2s, v0.2s
	and	v0.8b, v0.8b, v3.8b
	sub	v0.2s, v0.2s, v1.2s
	add	v0.2s, v0.2s, v2.2s
	str	d0, [x1, x0, lsl 3]
	add	x0, x0, 1
	cmp	w0, 4
	bne	.L50
	mov	w22, w16
	mov	w7, w17
	mov	w8, w18
	mov	w0, w30
	mov	w3, w20
	mov	x6, 1
	mov	w5, 0
	b	.L55
	.p2align 2,,3
.L69:
	add	w0, w0, w8
	sub	w0, w0, w7
	add	w0, w0, w2
	add	w0, w0, w22
	add	w0, w0, w10
	add	w2, w0, w23
.L53:
	mov	w22, w7
	mov	w0, w3
	mov	w7, w8
	add	w5, w5, 1
	add	x6, x6, 1
	mov	w8, w1
	mov	w3, w2
.L55:
	negs	w1, w0
	and	w2, w0, 1073741823
	and	w1, w1, 1073741823
	add	x4, x9, x6, lsl 2
	csneg	w1, w2, w1, mi
	negs	w2, w3
	and	w23, w3, 31
	and	w2, w2, 31
	csneg	w2, w23, w2, mi
	add	w1, w1, w0, lsl 30
	ldr	w23, [x4, -4]
	add	w2, w2, w3, lsl 5
	cmp	w5, 19
	bls	.L59
	cmp	w5, 39
	ble	.L69
	mov	w24, w11
	mov	w4, 0
	cmp	w5, 59
	bgt	.L70
.L51:
	add	w4, w4, w2
	add	w4, w4, w22
	add	w4, w4, w24
	add	w2, w4, w23
	cmp	x6, 80
	bne	.L53
	add	x14, x14, 256
	add	w20, w20, w2
	add	w30, w30, w3
	add	w18, w18, w1
	add	w17, w17, w8
	add	w16, w16, w7
	cmp	x15, x14
	bne	.L56
	ldp	x23, x24, [sp, 384]
	.cfi_restore 24
	.cfi_restore 23
.L48:
	adrp	x0, :got:__stack_chk_guard
	stp	w20, w30, [x19]
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	stp	w18, w17, [x19, 8]
	str	w16, [x19, 16]
	ldr	x2, [sp, 328]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L71
	ldp	x29, x30, [sp, 336]
	ldp	x19, x20, [sp, 352]
	ldp	x21, x22, [sp, 368]
	add	sp, sp, 400
	.cfi_restore 29
	.cfi_restore 30
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L59:
	.cfi_def_cfa_offset 400
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	.cfi_offset 23, -16
	.cfi_offset 24, -8
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	w24, w12
	mov	w4, 0
	b	.L51
	.p2align 2,,3
.L70:
	add	w4, w0, w8
	mov	w24, w13
	sub	w4, w4, w7
	b	.L51
.L58:
	.cfi_restore 23
	.cfi_restore 24
	mov	w16, 57840
	mov	w17, 21622
	mov	w18, 56574
	mov	w30, 43913
	mov	w20, 8961
	movk	w16, 0xc3d2, lsl 16
	movk	w17, 0x1032, lsl 16
	movk	w18, 0x98ba, lsl 16
	movk	w30, 0xefcd, lsl 16
	movk	w20, 0x6745, lsl 16
	b	.L48
.L71:
	stp	x23, x24, [sp, 384]
	.cfi_offset 24, -8
	.cfi_offset 23, -16
	bl	__stack_chk_fail
	.cfi_endproc
.LFE9:
	.size	pseudo_sha1, .-pseudo_sha1
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB10:
	.cfi_startproc
	sub	sp, sp, #128
	.cfi_def_cfa_offset 128
	adrp	x0, :got:__stack_chk_guard
	stp	x29, x30, [sp, 64]
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	add	x29, sp, 64
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	stp	x19, x20, [sp, 80]
	stp	x23, x24, [sp, 112]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 23, -16
	.cfi_offset 24, -8
	adrp	x24, .LANCHOR0
	add	x19, x24, :lo12:.LANCHOR0
	ldr	x1, [x0]
	str	x1, [sp, 56]
	mov	x1, 0
	stp	xzr, xzr, [sp]
	str	wzr, [sp, 16]
	bl	getint
	str	w0, [x24, #:lo12:.LANCHOR0]
	bl	getint
	mov	w24, w0
	mov	w0, 261
	bl	_sysy_starttime
	stp	xzr, xzr, [sp, 32]
	str	wzr, [sp, 48]
	cmp	w24, 0
	ble	.L75
	adrp	x20, buffer
	stp	x21, x22, [sp, 96]
	.cfi_offset 22, -24
	.cfi_offset 21, -32
	add	x22, x20, :lo12:buffer
	mov	x21, sp
	mov	w23, 131071
.L73:
	add	x1, x20, :lo12:buffer
	ldr	w3, [x19]
	add	x4, x1, 126976
	add	x4, x4, 1024
	.p2align 3,,7
.L74:
	adds	w3, w3, w3, lsl 13
	add	w0, w3, w23
	csel	w0, w0, w3, mi
	add	w3, w3, w0, asr 17
	add	w3, w3, w3, lsl 5
	negs	w0, w3
	and	w2, w3, 255
	and	w0, w0, 255
	csneg	w0, w2, w0, mi
	str	w0, [x1], 4
	cmp	x4, x1
	bne	.L74
	mov	x0, x22
	mov	w1, 32000
	mov	x2, x21
	str	w3, [x19]
	bl	pseudo_md5
	ldr	q0, [sp]
	subs	w24, w24, #1
	ldr	q1, [sp, 32]
	ldr	w0, [sp, 48]
	ldr	w1, [sp, 16]
	add	v0.4s, v0.4s, v1.4s
	add	w0, w0, w1
	neg	w0, w0
	str	w0, [sp, 48]
	neg	v0.4s, v0.4s
	str	q0, [sp, 32]
	bne	.L73
	ldp	x21, x22, [sp, 96]
	.cfi_restore 22
	.cfi_restore 21
.L75:
	mov	w0, 284
	bl	_sysy_stoptime
	add	x1, sp, 32
	mov	w0, 5
	bl	putarray
	adrp	x0, :got:__stack_chk_guard
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	ldr	x2, [sp, 56]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L84
	mov	w0, 0
	ldp	x29, x30, [sp, 64]
	ldp	x19, x20, [sp, 80]
	ldp	x23, x24, [sp, 112]
	add	sp, sp, 128
	.cfi_remember_state
	.cfi_restore 29
	.cfi_restore 30
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L84:
	.cfi_restore_state
	stp	x21, x22, [sp, 96]
	.cfi_offset 22, -24
	.cfi_offset 21, -32
	bl	__stack_chk_fail
	.cfi_endproc
.LFE10:
	.size	main, .-main
	.global	buffer
	.global	state
	.data
	.align	2
	.set	.LANCHOR0,. + 0
	.type	state, %object
	.size	state, 4
state:
	.word	19260817
	.bss
	.align	4
	.type	buffer, %object
	.size	buffer, 131072
buffer:
	.zero	131072
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
