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
.L43:
	str	w5, [x2, -4]
	str	w6, [x4, -4]
.L13:
	add	w0, w0, 1
	add	x1, x1, 1
.L27:
	cmp	w0, 15
	bls	.L42
	lsl	x2, x1, 2
	add	x4, x11, x2
	add	x2, x12, x2
	cmp	w0, 31
	ble	.L43
	cmp	w0, 47
	bgt	.L15
	str	w10, [x2, -4]
	str	w13, [x4, -4]
	b	.L13
.L42:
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
	add	x13, sp, 8
	movk	w17, 0x1032, lsl 16
	umaddl	x15, w15, w1, x0
	movk	w18, 0x98ba, lsl 16
	movk	w30, 0xefcd, lsl 16
	movk	w19, 0x6745, lsl 16
.L26:
	ldp	q0, q1, [x14]
	mov	w10, w17
	mov	w7, w18
	mov	w5, w30
	mov	w1, w19
	mov	w9, 7
	stp	q0, q1, [x13]
	mov	w8, 8
	mov	w6, 6
	ldp	q0, q1, [x14, 32]
	mov	x4, 1
	mov	w3, 0
	mov	w2, 0
	stp	q0, q1, [x13, 32]
	.p2align 3,,7
.L19:
	lsl	x0, x4, 2
	add	x20, x11, x0
	add	x0, x12, x0
	add	w2, w2, w1
	ldr	w1, [x13, w3, sxtw 2]
	ldr	w20, [x20, -4]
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
	add	w0, w5, w1
	mov	w3, w4
	cmp	x4, 64
	beq	.L44
	mov	w2, 0
	cmp	x4, 15
	bls	.L20
	cmp	w3, 31
	bgt	.L21
	and	w3, w6, 15
.L20:
	mov	w1, w10
	add	x4, x4, 1
	mov	w10, w7
	add	w6, w6, 5
	mov	w7, w5
	add	w8, w8, 3
	add	w9, w9, 7
	mov	w5, w0
	b	.L19
	.p2align 2,,3
.L21:
	cmp	w3, 47
	bgt	.L22
	sub	w2, w7, w1
	and	w3, w8, 15
	b	.L20
	.p2align 2,,3
.L22:
	neg	w2, w5
	and	w3, w9, 15
	b	.L20
.L44:
	add	x14, x14, 256
	add	w19, w19, w10
	add	w30, w30, w0
	add	w18, w18, w5
	add	w17, w17, w7
	cmp	x14, x15
	bne	.L26
.L18:
	adrp	x0, :got:__stack_chk_guard
	stp	w19, w30, [x16]
	stp	w18, w17, [x16, 8]
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	ldr	x2, [sp, 584]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L45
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
.L45:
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
	sub	sp, sp, #416
	.cfi_def_cfa_offset 416
	adrp	x4, :got:__stack_chk_guard
	mov	w3, w1
	stp	x29, x30, [sp, 336]
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	add	x29, sp, 336
	ldr	x4, [x4, #:got_lo12:__stack_chk_guard]
	stp	x21, x22, [sp, 368]
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	mov	x21, x0
	stp	x19, x20, [sp, 352]
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	add	w19, w1, 1
	and	w0, w19, -2147483585
	ldr	x5, [x4]
	str	x5, [sp, 328]
	mov	x5, 0
	mov	w1, 128
	str	w1, [x21, w3, sxtw 2]
	mov	x20, x2
	cmp	w0, 60
	beq	.L47
	add	w0, w3, 2
	sub	x2, x21, #4
	sxtw	x0, w0
	.p2align 3,,7
.L48:
	and	w1, w0, -2147483585
	str	wzr, [x2, x0, lsl 2]
	mov	w19, w0
	add	x0, x0, 1
	cmp	w1, 60
	bne	.L48
.L47:
	cmp	w3, 0
	mov	w0, 65535
	add	w1, w3, w0
	mov	w2, 16777215
	csel	w1, w1, w3, lt
	add	w2, w3, w2
	csel	w2, w2, w3, lt
	add	w0, w3, 255
	asr	w1, w1, 16
	add	x6, x21, w19, sxtw 2
	negs	w4, w1
	and	w1, w1, 255
	and	w4, w4, 255
	add	x5, sp, 8
	csneg	w4, w1, w4, mi
	cmp	w3, 0
	csel	w0, w0, w3, lt
	asr	w1, w2, 24
	str	w1, [x21, w19, sxtw 2]
	and	w2, w3, 255
	asr	w0, w0, 8
	add	w19, w19, 4
	negs	w1, w0
	and	w0, w0, 255
	and	w1, w1, 255
	csneg	w1, w0, w1, mi
	negs	w0, w3
	and	w0, w0, 255
	stp	w4, w1, [x6, 4]
	csneg	w0, w2, w0, mi
	str	w0, [x6, 12]
	mov	x2, 320
	mov	x0, x5
	mov	w1, 0
	bl	memset
	mov	x5, x0
	cmp	w19, 0
	ble	.L59
	mov	w13, 57840
	mov	w14, 21622
	mov	w15, 56574
	mov	w16, 43913
	mov	w17, 8961
	mov	w9, 31129
	mov	w8, 48348
	mov	w11, 49414
	mov	w7, 60289
	mov	x12, x21
	add	x10, sp, 72
	add	x6, sp, 264
	mov	w18, 0
	movk	w13, 0xc3d2, lsl 16
	movk	w14, 0x1032, lsl 16
	movk	w15, 0x98ba, lsl 16
	movk	w16, 0xefcd, lsl 16
	movk	w17, 0x6745, lsl 16
	movk	w9, 0x5a82, lsl 16
	movk	w8, 0x8f1b, lsl 16
	movk	w11, 0xca62, lsl 16
	movk	w7, 0x6ed9, lsl 16
	stp	x23, x24, [sp, 384]
	.cfi_offset 24, -24
	.cfi_offset 23, -32
	stp	x25, x26, [sp, 400]
	.cfi_offset 26, -8
	.cfi_offset 25, -16
	.p2align 3,,7
.L57:
	mov	x1, x5
	mov	x3, x5
	mov	x2, x12
	.p2align 3,,7
.L50:
	ldp	w0, w22, [x2]
	ldp	w21, w4, [x2, 8]
	add	x2, x2, 16
	add	w0, w22, w0, lsl 8
	add	w0, w21, w0, lsl 8
	add	w0, w4, w0, lsl 8
	str	w0, [x3], 4
	cmp	x10, x3
	bne	.L50
	.p2align 3,,7
.L51:
	ldr	w3, [x1, 32]
	add	x1, x1, 4
	ldr	w2, [x1, 48]
	ldr	w0, [x1, 4]
	add	w2, w2, w3
	ldr	w3, [x1, -4]
	sub	w0, w0, w2
	subs	w0, w0, w3
	and	w2, w0, 1
	csneg	w2, w2, w2, pl
	add	w0, w2, w0, lsl 1
	str	w0, [x1, 60]
	cmp	x6, x1
	bne	.L51
	mov	w24, w13
	mov	w22, w14
	mov	w23, w15
	mov	w0, w16
	mov	w3, w17
	mov	x21, 1
	mov	w4, 0
	b	.L56
	.p2align 2,,3
.L70:
	add	w0, w0, w23
	sub	w0, w0, w22
	add	w0, w0, w2
	add	w0, w0, w24
	add	w0, w0, w7
	add	w25, w0, w25
.L54:
	mov	w24, w22
	mov	w0, w3
	mov	w22, w23
	add	w4, w4, 1
	add	x21, x21, 1
	mov	w23, w1
	mov	w3, w25
.L56:
	negs	w1, w0
	and	w2, w0, 1073741823
	and	w1, w1, 1073741823
	add	x30, x5, x21, lsl 2
	csneg	w1, w2, w1, mi
	negs	w2, w3
	and	w25, w3, 31
	and	w2, w2, 31
	csneg	w2, w25, w2, mi
	add	w1, w1, w0, lsl 30
	ldr	w25, [x30, -4]
	add	w2, w2, w3, lsl 5
	cmp	w4, 19
	bls	.L60
	cmp	w4, 39
	ble	.L70
	mov	w26, w8
	mov	w30, 0
	cmp	w4, 59
	bgt	.L71
.L52:
	add	w30, w30, w2
	add	w30, w30, w24
	add	w30, w30, w26
	add	w25, w30, w25
	cmp	x21, 80
	bne	.L54
	add	w18, w18, 64
	add	w17, w17, w25
	add	w16, w16, w3
	add	w15, w15, w1
	add	w14, w14, w23
	add	w13, w13, w22
	add	x12, x12, 256
	cmp	w19, w18
	bgt	.L57
	ldp	x23, x24, [sp, 384]
	.cfi_restore 24
	.cfi_restore 23
	ldp	x25, x26, [sp, 400]
	.cfi_restore 26
	.cfi_restore 25
.L49:
	adrp	x0, :got:__stack_chk_guard
	stp	w17, w16, [x20]
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	stp	w15, w14, [x20, 8]
	str	w13, [x20, 16]
	ldr	x2, [sp, 328]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L72
	ldp	x29, x30, [sp, 336]
	ldp	x19, x20, [sp, 352]
	ldp	x21, x22, [sp, 368]
	add	sp, sp, 416
	.cfi_restore 29
	.cfi_restore 30
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L60:
	.cfi_def_cfa_offset 416
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	.cfi_offset 21, -48
	.cfi_offset 22, -40
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	.cfi_offset 25, -16
	.cfi_offset 26, -8
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	mov	w26, w9
	mov	w30, 0
	b	.L52
	.p2align 2,,3
.L71:
	add	w30, w0, w23
	mov	w26, w11
	sub	w30, w30, w22
	b	.L52
.L59:
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 25
	.cfi_restore 26
	mov	w13, 57840
	mov	w14, 21622
	mov	w15, 56574
	mov	w16, 43913
	mov	w17, 8961
	movk	w13, 0xc3d2, lsl 16
	movk	w14, 0x1032, lsl 16
	movk	w15, 0x98ba, lsl 16
	movk	w16, 0xefcd, lsl 16
	movk	w17, 0x6745, lsl 16
	b	.L49
.L72:
	stp	x23, x24, [sp, 384]
	.cfi_offset 24, -24
	.cfi_offset 23, -32
	stp	x25, x26, [sp, 400]
	.cfi_offset 26, -8
	.cfi_offset 25, -16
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
	sub	sp, sp, #144
	.cfi_def_cfa_offset 144
	adrp	x0, :got:__stack_chk_guard
	stp	x29, x30, [sp, 64]
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	add	x29, sp, 64
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	stp	x19, x20, [sp, 80]
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	add	x20, sp, 32
	stp	x23, x24, [sp, 112]
	.cfi_offset 23, -32
	.cfi_offset 24, -24
	adrp	x24, .LANCHOR0
	add	x19, x24, :lo12:.LANCHOR0
	ldr	x1, [x0]
	str	x1, [sp, 56]
	mov	x1, 0
	stp	xzr, xzr, [sp, 8]
	str	wzr, [sp, 24]
	bl	getint
	str	w0, [x24, #:lo12:.LANCHOR0]
	bl	getint
	mov	w24, w0
	mov	w0, 261
	bl	_sysy_starttime
	stp	xzr, xzr, [sp, 32]
	str	wzr, [sp, 48]
	cmp	w24, 0
	ble	.L77
	stp	x21, x22, [sp, 96]
	.cfi_offset 22, -40
	.cfi_offset 21, -48
	adrp	x21, buffer
	add	x22, x21, :lo12:buffer
	str	x25, [sp, 128]
	.cfi_offset 25, -16
	add	x25, sp, 8
	mov	w23, 131071
.L74:
	add	x1, x21, :lo12:buffer
	ldr	w3, [x19]
	add	x5, x1, 126976
	add	x5, x5, 1024
	.p2align 3,,7
.L75:
	adds	w3, w3, w3, lsl 13
	add	w0, w3, w23
	csel	w0, w0, w3, mi
	add	w3, w3, w0, asr 17
	add	w3, w3, w3, lsl 5
	negs	w0, w3
	and	w4, w3, 255
	and	w0, w0, 255
	csneg	w0, w4, w0, mi
	str	w0, [x1], 4
	cmp	x5, x1
	bne	.L75
	mov	w1, 32000
	mov	x2, x25
	mov	x0, x22
	str	w3, [x19]
	bl	pseudo_md5
	mov	x3, x20
	mov	x1, 1
.L76:
	add	x4, x25, x1, lsl 2
	ldr	w0, [x3]
	add	x1, x1, 1
	ldr	w4, [x4, -4]
	add	w0, w0, w4
	neg	w0, w0
	str	w0, [x3], 4
	cmp	x1, 6
	bne	.L76
	subs	w24, w24, #1
	bne	.L74
	ldp	x21, x22, [sp, 96]
	.cfi_restore 22
	.cfi_restore 21
	ldr	x25, [sp, 128]
	.cfi_restore 25
.L77:
	mov	w0, 284
	bl	_sysy_stoptime
	mov	x1, x20
	mov	w0, 5
	bl	putarray
	adrp	x0, :got:__stack_chk_guard
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	ldr	x2, [sp, 56]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L87
	mov	w0, 0
	ldp	x29, x30, [sp, 64]
	ldp	x19, x20, [sp, 80]
	ldp	x23, x24, [sp, 112]
	add	sp, sp, 144
	.cfi_remember_state
	.cfi_restore 29
	.cfi_restore 30
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L87:
	.cfi_restore_state
	stp	x21, x22, [sp, 96]
	.cfi_offset 22, -40
	.cfi_offset 21, -48
	str	x25, [sp, 128]
	.cfi_offset 25, -16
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
	.align	3
	.type	buffer, %object
	.size	buffer, 131072
buffer:
	.zero	131072
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
