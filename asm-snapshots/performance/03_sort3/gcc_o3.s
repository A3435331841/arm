	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	getMaxNum
	.type	getMaxNum, %function
getMaxNum:
.LFB0:
	.cfi_startproc
	mov	w4, w0
	cmp	w0, 0
	ble	.L7
	sub	w0, w0, #1
	cmp	w0, 2
	bls	.L8
	lsr	w3, w4, 2
	add	x0, x1, 16
	sub	w3, w3, #1
	mov	x2, x1
	movi	v0.4s, 0
	add	x3, x0, w3, uxtw 4
	.p2align 3,,7
.L4:
	ldr	q1, [x2], 16
	smax	v0.4s, v0.4s, v1.4s
	cmp	x2, x3
	bne	.L4
	smaxv	s0, v0.4s
	and	w2, w4, -4
	fmov	w0, s0
	tst	x4, 3
	beq	.L1
.L3:
	ldr	w5, [x1, w2, sxtw 2]
	add	w3, w2, 1
	sbfiz	x6, x2, 2, 32
	cmp	w0, w5
	csel	w0, w0, w5, ge
	cmp	w4, w3
	ble	.L1
	add	x1, x1, x6
	add	w2, w2, 2
	ldr	w3, [x1, 4]
	cmp	w0, w3
	csel	w0, w0, w3, ge
	cmp	w4, w2
	ble	.L1
	ldr	w1, [x1, 8]
	cmp	w0, w1
	csel	w0, w0, w1, ge
.L1:
	ret
	.p2align 2,,3
.L7:
	mov	w0, 0
	ret
.L8:
	mov	w2, 0
	mov	w0, 0
	b	.L3
	.cfi_endproc
.LFE0:
	.size	getMaxNum, .-getMaxNum
	.align	2
	.p2align 4,,11
	.global	getNumPos
	.type	getNumPos, %function
getNumPos:
.LFB1:
	.cfi_startproc
	cmp	w1, 0
	ble	.L12
	mov	w2, 0
	.p2align 3,,7
.L13:
	cmp	w0, 0
	add	w3, w0, 15
	csel	w0, w3, w0, lt
	add	w2, w2, 1
	asr	w0, w0, 4
	cmp	w1, w2
	bne	.L13
.L12:
	negs	w1, w0
	and	w0, w0, 15
	and	w1, w1, 15
	csneg	w0, w0, w1, mi
	ret
	.cfi_endproc
.LFE1:
	.size	getNumPos, .-getNumPos
	.align	2
	.p2align 4,,11
	.global	radixSort
	.type	radixSort, %function
radixSort:
.LFB2:
	.cfi_startproc
	sub	sp, sp, #272
	.cfi_def_cfa_offset 272
	adrp	x6, :got:__stack_chk_guard
	movi	v0.4s, 0
	mov	x4, sp
	mov	w5, w0
	stp	x29, x30, [sp, 208]
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	add	x29, sp, 208
	ldr	x6, [x6, #:got_lo12:__stack_chk_guard]
	stp	x19, x20, [sp, 224]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	add	x19, sp, 72
	add	x20, sp, 136
	ldr	x0, [x6]
	str	x0, [sp, 200]
	mov	x0, 0
	stp	q0, q0, [x4]
	stp	q0, q0, [x19]
	stp	q0, q0, [x20]
	stp	q0, q0, [x19, 32]
	stp	q0, q0, [x4, 32]
	stp	q0, q0, [x20, 32]
	cmn	w5, #1
	beq	.L15
	add	w0, w2, 1
	mov	w8, w2
	mov	w7, w3
	cmp	w0, w3
	bge	.L15
	stp	x21, x22, [sp, 240]
	.cfi_offset 22, -24
	.cfi_offset 21, -32
	mov	x22, x1
	stp	x23, x24, [sp, 256]
	.cfi_offset 24, -8
	.cfi_offset 23, -16
	cmp	w2, w3
	bge	.L46
	sxtw	x9, w2
.L22:
	ldr	w0, [x22, x9, lsl 2]
	cmp	w5, 0
	ble	.L18
	mov	w1, w0
	mov	w2, 0
.L19:
	cmp	w1, 0
	add	w6, w1, 15
	csel	w1, w6, w1, lt
	mov	w3, w2
	add	w2, w2, 1
	asr	w1, w1, 4
	cmp	w5, w2
	bne	.L19
	negs	w6, w1
	and	w1, w1, 15
	and	w6, w6, 15
	mov	w2, 0
	csneg	w1, w1, w6, mi
	ldr	w6, [x20, w1, sxtw 2]
.L21:
	cmp	w0, 0
	add	w1, w0, 15
	csel	w0, w1, w0, lt
	cmp	w3, w2
	add	w2, w2, 1
	asr	w0, w0, 4
	bne	.L21
	negs	w1, w0
	and	w0, w0, 15
	and	w1, w1, 15
	csneg	w0, w0, w1, mi
	sxtw	x0, w0
.L42:
	add	w6, w6, 1
	add	x9, x9, 1
	str	w6, [x20, x0, lsl 2]
	cmp	w7, w9
	bgt	.L22
	ldr	w0, [sp, 136]
	add	w0, w8, w0
	fmov	s1, w0
.L17:
	ldr	s0, [sp, 140]
	add	x0, sp, 76
	ldr	s2, [sp, 172]
	mov	x21, x4
	ldr	s19, [sp, 188]
	mov	x9, x4
	add	v7.2s, v1.2s, v0.2s
	ldr	s0, [sp, 144]
	mov	x6, x19
	mov	w1, 0
	str	w8, [sp, 72]
	add	v18.2s, v7.2s, v0.2s
	ldr	s0, [sp, 148]
	ins	v1.s[1], v7.s[0]
	ldr	s7, [sp, 192]
	add	v6.2s, v18.2s, v0.2s
	ldr	s0, [sp, 152]
	ins	v1.s[2], v18.s[0]
	add	v3.2s, v6.2s, v0.2s
	ldr	s0, [sp, 156]
	ins	v1.s[3], v6.s[0]
	add	v21.2s, v3.2s, v0.2s
	ldr	s0, [sp, 160]
	add	v17.2s, v21.2s, v0.2s
	ldr	s0, [sp, 164]
	ins	v3.s[1], v21.s[0]
	ldr	s21, [sp, 196]
	add	v5.2s, v17.2s, v0.2s
	ldr	s0, [sp, 168]
	ins	v3.s[2], v17.s[0]
	add	v0.2s, v5.2s, v0.2s
	ins	v3.s[3], v5.s[0]
	add	v20.2s, v0.2s, v2.2s
	ldr	s2, [sp, 176]
	stp	q1, q3, [sp]
	add	v16.2s, v20.2s, v2.2s
	ldr	s2, [sp, 180]
	ins	v0.s[1], v20.s[0]
	add	v4.2s, v16.2s, v2.2s
	ldr	s2, [sp, 184]
	ins	v0.s[2], v16.s[0]
	add	v2.2s, v4.2s, v2.2s
	ins	v0.s[3], v4.s[0]
	add	v19.2s, v2.2s, v19.2s
	str	q0, [sp, 108]
	add	v7.2s, v19.2s, v7.2s
	ins	v2.s[1], v19.s[0]
	add	v21.2s, v7.2s, v21.2s
	ins	v2.s[2], v7.s[0]
	ins	v2.s[3], v21.s[0]
	stp	q0, q2, [sp, 32]
	ldp	q1, q2, [x4]
	ldr	q0, [x4, 44]
	stp	q1, q2, [x0]
	str	q0, [x0, 44]
.L23:
	ldr	w0, [x6]
	ldr	w7, [x9]
	cmp	w0, w7
	bge	.L37
	.p2align 3,,7
.L35:
	ldr	w3, [x22, w0, sxtw 2]
	cmp	w5, 0
	ble	.L32
	.p2align 3,,7
.L71:
	mov	w0, w3
	mov	w2, 0
	.p2align 3,,7
.L33:
	cmp	w0, 0
	add	w4, w0, 15
	csel	w0, w4, w0, lt
	add	w2, w2, 1
	asr	w0, w0, 4
	cmp	w5, w2
	bne	.L33
	negs	w2, w0
	and	w0, w0, 15
	and	w2, w2, 15
	csneg	w0, w0, w2, mi
	cmp	w1, w0
	beq	.L43
	mov	w0, w3
	mov	w2, 0
	.p2align 3,,7
.L25:
	cmp	w0, 0
	add	w10, w0, 15
	csel	w0, w10, w0, lt
	mov	w4, w2
	add	w2, w2, 1
	asr	w0, w0, 4
	cmp	w5, w2
	bne	.L25
	negs	w10, w0
	and	w0, w0, 15
	and	w10, w10, 15
	mov	w2, w3
	csneg	w0, w0, w10, mi
	mov	w10, 0
	ldrsw	x0, [x19, w0, sxtw 2]
	ldr	w11, [x22, x0, lsl 2]
	.p2align 3,,7
.L27:
	cmp	w2, 0
	add	w0, w2, 15
	csel	w2, w0, w2, lt
	cmp	w10, w4
	add	w10, w10, 1
	asr	w2, w2, 4
	bne	.L27
	negs	w10, w2
	and	w2, w2, 15
	and	w10, w10, 15
	mov	w0, w3
	csneg	w2, w2, w10, mi
	mov	w10, 0
	ldrsw	x2, [x19, w2, sxtw 2]
	str	w3, [x22, x2, lsl 2]
	.p2align 3,,7
.L29:
	cmp	w0, 0
	add	w2, w0, 15
	csel	w0, w2, w0, lt
	cmp	w10, w4
	add	w10, w10, 1
	asr	w0, w0, 4
	bne	.L29
	negs	w2, w0
	and	w0, w0, 15
	and	w2, w2, 15
	mov	w10, 0
	csneg	w0, w0, w2, mi
	ldr	w12, [x19, w0, sxtw 2]
	.p2align 3,,7
.L31:
	cmp	w3, 0
	add	w2, w3, 15
	csel	w2, w2, w3, lt
	cmp	w10, w4
	add	w10, w10, 1
	asr	w3, w2, 4
	bne	.L31
	negs	w0, w3
	and	w2, w3, 15
	and	w0, w0, 15
	mov	w3, w11
	csneg	w0, w2, w0, mi
.L40:
	add	w12, w12, 1
	str	w12, [x19, w0, sxtw 2]
	cmp	w5, 0
	bgt	.L71
.L32:
	negs	w0, w3
	and	w2, w3, 15
	and	w0, w0, 15
	csneg	w0, w2, w0, mi
	cmp	w1, w0
	beq	.L43
	ldr	w12, [x19, w0, sxtw 2]
	sxtw	x2, w12
	ldr	w4, [x22, x2, lsl 2]
	str	w3, [x22, x2, lsl 2]
	mov	w3, w4
	b	.L40
.L70:
	ldp	x21, x22, [sp, 240]
	.cfi_restore 22
	.cfi_restore 21
	ldp	x23, x24, [sp, 256]
	.cfi_restore 24
	.cfi_restore 23
.L15:
	adrp	x0, :got:__stack_chk_guard
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	ldr	x2, [sp, 200]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L72
	ldp	x29, x30, [sp, 208]
	ldp	x19, x20, [sp, 224]
	add	sp, sp, 272
	.cfi_restore 29
	.cfi_restore 30
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L43:
	.cfi_def_cfa_offset 272
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	.cfi_offset 23, -16
	.cfi_offset 24, -8
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	ldr	w2, [x6]
	add	w0, w2, 1
	str	w0, [x6]
	str	w3, [x22, w2, sxtw 2]
	cmp	w0, w7
	blt	.L35
.L37:
	add	w1, w1, 1
	add	x6, x6, 4
	add	x9, x9, 4
	cmp	w1, 16
	bne	.L23
	sub	w23, w5, #1
	mov	x24, 1
	str	w8, [sp, 72]
	b	.L39
.L73:
	lsl	x0, x24, 2
	ldr	w2, [x21, -4]
	add	x4, x20, x0
	add	x3, x19, x0
	mov	x1, x22
	mov	w0, w23
	ldr	w4, [x4, -4]
	str	w2, [x3, -4]
	add	w3, w2, w4
	str	w3, [x21]
	bl	radixSort
	cmp	x24, 16
	beq	.L70
.L41:
	add	x24, x24, 1
	add	x21, x21, 4
.L39:
	cmp	x24, 1
	bne	.L73
	ldr	w2, [x19]
	mov	x1, x22
	ldr	w3, [x21]
	mov	w0, w23
	bl	radixSort
	b	.L41
.L18:
	negs	w1, w0
	and	w0, w0, 15
	and	w1, w1, 15
	csneg	w0, w0, w1, mi
	sxtw	x0, w0
	ldr	w6, [x20, x0, lsl 2]
	b	.L42
.L46:
	fmov	s1, w2
	b	.L17
.L72:
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 23
	.cfi_restore 24
	stp	x21, x22, [sp, 240]
	.cfi_offset 22, -24
	.cfi_offset 21, -32
	stp	x23, x24, [sp, 256]
	.cfi_offset 24, -8
	.cfi_offset 23, -16
	bl	__stack_chk_fail
	.cfi_endproc
.LFE2:
	.size	radixSort, .-radixSort
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB3:
	.cfi_startproc
	stp	x29, x30, [sp, -96]!
	.cfi_def_cfa_offset 96
	.cfi_offset 29, -96
	.cfi_offset 30, -88
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	sub	sp, sp, #1824
	.cfi_def_cfa_offset 1920
	.cfi_offset 19, -80
	.cfi_offset 20, -72
	str	xzr, [sp, 1024]
	adrp	x1, :got:__stack_chk_guard
	adrp	x0, a
	add	x19, x0, :lo12:a
	ldr	x1, [x1, #:got_lo12:__stack_chk_guard]
	mov	x0, x19
	ldr	x2, [x1]
	str	x2, [sp, 1816]
	mov	x2, 0
	bl	getarray
	mov	w1, w0
	mov	w20, w1
	mov	w0, 90
	str	w1, [sp, 156]
	bl	_sysy_starttime
	str	wzr, [sp, 856]
	movi	v0.4s, 0
	add	x1, sp, 272
	add	x0, sp, 920
	stp	q0, q0, [x1]
	stp	q0, q0, [x0]
	stp	q0, q0, [x1, 32]
	stp	q0, q0, [x0, 32]
	cmp	w20, 1
	ble	.L75
	fmov	s1, w20
	add	x0, sp, 860
	adrp	x8, a-4
	sub	w7, w20, #1
	dup	v1.4s, v1.s[0]
	add	x8, x8, :lo12:a-4
	add	x6, sp, 856
	mov	x5, x1
	mov	w4, 1
	str	x1, [sp, 16]
	stp	q1, q1, [sp, 272]
	stp	q1, q1, [sp, 304]
	ldp	q2, q3, [x1]
	str	q1, [x0, 32]
	ldr	q0, [x1, 44]
	stp	q2, q3, [x0]
	str	q0, [x0, 44]
.L76:
	ldr	w0, [x5]
	ldr	w3, [x6]
	cmp	w3, w0
	bge	.L264
	ldr	w0, [sp, 856]
	cmp	w4, 1
	beq	.L265
	adrp	x1, a
	add	x1, x1, :lo12:a
	add	x0, x1, w0, sxtw 2
	ldr	w1, [x1, w3, sxtw 2]
.L80:
	ldr	w2, [x0]
	str	w1, [x0], 4
	mov	w1, w2
	b	.L80
.L264:
	cmp	w4, 16
	bne	.L81
	add	x0, x1, 64
	str	x0, [sp, 160]
	add	x0, sp, 924
	str	x0, [sp, 96]
	add	x0, sp, 336
	str	x0, [sp, 56]
	add	x0, sp, 400
	str	x0, [sp, 104]
	add	x0, sp, 984
	str	x0, [sp, 112]
	adrp	x0, a
	add	x15, x0, :lo12:a
	ldr	x0, [sp, 16]
	mov	x13, x15
	mov	w1, 0
.L82:
	ldp	x4, x5, [sp, 104]
	movi	v0.4s, 0
	ldr	w2, [x0]
	ldr	x3, [sp, 56]
	add	w0, w1, 1
	stp	q0, q0, [x4]
	stp	q0, q0, [x3]
	stp	q0, q0, [x5]
	stp	q0, q0, [x3, 32]
	stp	q0, q0, [x4, 32]
	stp	q0, q0, [x5, 32]
	cmp	w2, w0
	ble	.L85
	cmp	w2, w1
	ble	.L190
	mov	x6, x4
	sub	w0, w2, w1
	str	w0, [sp, 984]
.L86:
	dup	v0.4s, w2
	str	x6, [sp]
	ldr	x8, [sp, 56]
	adrp	x7, a-4
	mov	w5, 1
	add	x7, x7, :lo12:a-4
	mov	v1.16b, v0.16b
	stp	q0, q0, [sp, 368]
	stp	q0, q0, [sp, 400]
	ins	v1.s[0], w1
	stp	q0, q0, [sp, 432]
	ldr	w0, [x6]
	stp	q1, q0, [sp, 336]
	ldr	w4, [x8]
	cmp	w4, w0
	bge	.L266
.L93:
	ldr	w0, [sp, 336]
	cmp	w5, 1
	beq	.L267
	adrp	x1, a
	add	x1, x1, :lo12:a
	add	x0, x1, w0, sxtw 2
	ldr	w1, [x1, w4, sxtw 2]
.L91:
	ldr	w2, [x0]
	str	w1, [x0], 4
	mov	w1, w2
	b	.L91
.L265:
	add	w9, w0, 1
	sxtw	x2, w9
.L78:
	ldr	w10, [x19, w3, sxtw 2]
	mov	w3, w2
	str	w10, [x8, x2, lsl 2]
	add	x2, x2, 1
	sub	w10, w2, #2
	cmp	w7, w10
	bgt	.L78
	cmp	w0, w7
	sub	w0, w7, w0
	csel	w0, w0, wzr, le
	add	w0, w0, w9
	str	w0, [sp, 856]
.L81:
	add	x6, x6, 4
	add	x5, x5, 4
	add	w4, w4, 1
	b	.L76
.L267:
	add	w9, w0, 1
	sxtw	x3, w9
.L89:
	ldr	w10, [x13, w4, sxtw 2]
	mov	w4, w3
	str	w10, [x7, x3, lsl 2]
	add	x3, x3, 1
	sub	w10, w3, #1
	cmp	w10, w2
	blt	.L89
	sub	w3, w2, w0
	cmp	w0, w2
	sub	w0, w3, #1
	csel	w0, w0, wzr, lt
	add	w0, w0, w9
	str	w0, [sp, 336]
.L188:
	ldr	w0, [x6, 4]
	add	x8, x8, 4
	ldr	w4, [x8]
	add	x6, x6, 4
	add	w5, w5, 1
	cmp	w4, w0
	blt	.L93
.L266:
	cmp	w5, 16
	bne	.L188
	add	x0, sp, 1048
	str	x0, [sp, 72]
	mov	x0, 1
	str	x0, [sp, 8]
	add	x11, sp, 464
	add	x15, sp, 1112
	ldr	x0, [sp, 8]
	str	w1, [sp, 336]
	str	x27, [sp, 1904]
	.cfi_offset 27, -16
	mov	x18, x11
	str	x28, [sp, 1912]
	.cfi_offset 28, -8
	mov	x27, x15
	mov	x28, x13
	cmp	x0, 1
	beq	.L95
.L274:
	ldr	x2, [sp, 112]
	lsl	x1, x0, 2
	ldr	x0, [sp]
	add	x2, x2, x1
	ldr	x3, [sp, 56]
	movi	v0.4s, 0
	ldr	w10, [x0, -4]
	add	x1, x3, x1
	ldr	w3, [x2, -4]
	add	w2, w10, w3
	str	w2, [x0]
	ldr	x0, [sp, 72]
	str	w10, [x1, -4]
	stp	q0, q0, [x18]
	stp	q0, q0, [x27]
	stp	q0, q0, [x0]
	stp	q0, q0, [x18, 32]
	stp	q0, q0, [x27, 32]
	stp	q0, q0, [x0, 32]
	cmp	w3, 1
	ble	.L96
	str	x23, [sp, 1872]
	.cfi_offset 23, -48
	str	x24, [sp, 1880]
	.cfi_offset 24, -40
	cmp	w2, w10
	ble	.L191
.L275:
	sxtw	x3, w10
	mov	w0, w10
	mov	w5, 268435455
.L98:
	ldr	w4, [x28, x3, lsl 2]
	add	x3, x3, 1
	cmp	w4, 0
	add	w1, w4, w5
	csel	w1, w1, w4, lt
	asr	w1, w1, 28
	sxtw	x1, w1
	ldr	w4, [x27, x1, lsl 2]
	add	w4, w4, 1
	str	w4, [x27, x1, lsl 2]
	cmp	w2, w3
	bgt	.L98
	ldr	w1, [sp, 1112]
	mov	w10, w0
	ldr	s0, [sp, 1116]
	add	w0, w0, w1
	fmov	s7, w0
	add	v6.2s, v7.2s, v0.2s
	ldr	s0, [sp, 1120]
	add	v5.2s, v6.2s, v0.2s
	ldr	s0, [sp, 1124]
	add	v4.2s, v5.2s, v0.2s
	ldr	s0, [sp, 1128]
	add	v3.2s, v4.2s, v0.2s
	ldr	s0, [sp, 1132]
	add	v2.2s, v3.2s, v0.2s
	ldr	s0, [sp, 1136]
	add	v1.2s, v2.2s, v0.2s
	ldr	s0, [sp, 1140]
	add	v0.2s, v1.2s, v0.2s
.L97:
	fmov	d17, x10
	add	x30, sp, 1056
	mov	v16.16b, v4.16b
	add	x1, sp, 1072
	ins	v17.d[1], x11
	add	x3, sp, 1088
	dup	v18.4s, v0.s[0]
	add	x7, sp, 1104
	mov	x5, x18
	mov	w2, w10
	ins	v16.s[1], v3.s[0]
	mov	w0, w10
	ins	v17.s[1], v7.s[0]
	mov	w4, 0
	ldr	x6, [sp, 72]
	mov	w8, 268435455
	ins	v16.s[2], v2.s[0]
	str	x6, [sp, 48]
	ins	v17.s[2], v6.s[0]
	stp	s7, s6, [x30, -8]
	stp	s3, s2, [x1, -8]
	ins	v17.s[3], v5.s[0]
	stp	s0, s0, [x3, -8]
	ins	v16.s[3], v1.s[0]
	stp	s0, s0, [x7, -8]
	stp	s5, s4, [x30]
	stp	s1, s0, [x1]
	stp	s0, s0, [x3]
	stp	s0, s0, [x7]
	stp	q17, q16, [sp, 464]
	stp	q18, q18, [sp, 496]
.L99:
	ldr	w9, [x6]
	cmp	w2, w9
	bge	.L104
.L102:
	sxtw	x7, w2
	ldr	w3, [x28, x7, lsl 2]
	cmp	w3, 0
	add	w1, w3, w8
	csel	w1, w1, w3, lt
	asr	w1, w1, 28
	cmp	w4, w1
	beq	.L100
.L101:
	sxtw	x1, w1
	mov	w7, w3
	ldr	w2, [x18, x1, lsl 2]
	add	w3, w2, 1
	str	w3, [x18, x1, lsl 2]
	sxtw	x1, w2
	ldr	w3, [x28, x1, lsl 2]
	str	w7, [x28, x1, lsl 2]
	cmp	w3, 0
	add	w1, w3, w8
	csel	w1, w1, w3, lt
	asr	w1, w1, 28
	cmp	w4, w1
	bne	.L101
	ldr	w2, [x5]
	sxtw	x7, w2
.L100:
	add	w2, w2, 1
	str	w3, [x28, x7, lsl 2]
	str	w2, [x5]
	cmp	w2, w9
	blt	.L102
.L104:
	add	w4, w4, 1
	add	x6, x6, 4
	add	x5, x5, 4
	cmp	w4, 16
	bne	.L268
	add	x9, sp, 528
	add	x7, sp, 1240
	mov	w10, w0
	mov	x23, x9
	add	x0, sp, 1176
	str	x27, [sp, 120]
	mov	x27, x7
	str	x0, [sp, 64]
	mov	x0, 1
	str	x0, [sp, 40]
	str	x18, [sp, 80]
	str	w10, [sp, 464]
.L161:
	ldr	x0, [sp, 40]
	cmp	x0, 1
	beq	.L105
	ldr	x2, [sp, 120]
	lsl	x1, x0, 2
	ldr	x0, [sp, 48]
	add	x2, x2, x1
	ldr	x3, [sp, 80]
	ldr	w9, [x0, -4]
	ldr	w2, [x2, -4]
	add	x1, x3, x1
	movi	v0.4s, 0
	add	w3, w9, w2
	str	w3, [x0]
	ldr	x0, [sp, 64]
	str	w9, [x1, -4]
	stp	q0, q0, [x23]
	stp	q0, q0, [x27]
	stp	q0, q0, [x0]
	stp	q0, q0, [x23, 32]
	stp	q0, q0, [x27, 32]
	stp	q0, q0, [x0, 32]
	cmp	w2, 1
	ble	.L106
.L184:
	str	x25, [sp, 1888]
	.cfi_offset 25, -32
	str	x26, [sp, 1896]
	.cfi_offset 26, -24
	cmp	w9, w3
	bge	.L192
	sxtw	x4, w9
	mov	w0, w9
	mov	w5, 16777215
.L108:
	ldr	w2, [x28, x4, lsl 2]
	add	x4, x4, 1
	cmp	w2, 0
	add	w1, w2, w5
	csel	w1, w1, w2, lt
	asr	w1, w1, 24
	negs	w2, w1
	and	w1, w1, 15
	and	w2, w2, 15
	csneg	w1, w1, w2, mi
	sxtw	x1, w1
	ldr	w2, [x27, x1, lsl 2]
	add	w2, w2, 1
	str	w2, [x27, x1, lsl 2]
	cmp	w3, w4
	bgt	.L108
	ldr	w1, [sp, 1240]
	mov	w9, w0
	ldr	s0, [sp, 1244]
	add	w0, w0, w1
	fmov	s22, w0
	ldr	w1, [sp, 1300]
	add	v21.2s, v22.2s, v0.2s
	ldr	s0, [sp, 1248]
	add	v20.2s, v21.2s, v0.2s
	ldr	s0, [sp, 1252]
	add	v19.2s, v20.2s, v0.2s
	ldr	s0, [sp, 1256]
	add	v18.2s, v19.2s, v0.2s
	ldr	s0, [sp, 1260]
	add	v17.2s, v18.2s, v0.2s
	ldr	s0, [sp, 1264]
	add	v16.2s, v17.2s, v0.2s
	ldr	s0, [sp, 1268]
	add	v7.2s, v16.2s, v0.2s
	ldr	s0, [sp, 1272]
	add	v6.2s, v7.2s, v0.2s
	ldr	s0, [sp, 1276]
	add	v5.2s, v6.2s, v0.2s
	ldr	s0, [sp, 1280]
	add	v4.2s, v5.2s, v0.2s
	ldr	s0, [sp, 1284]
	add	v3.2s, v4.2s, v0.2s
	ldr	s0, [sp, 1288]
	add	v2.2s, v3.2s, v0.2s
	ldr	s0, [sp, 1292]
	add	v1.2s, v2.2s, v0.2s
	ldr	s0, [sp, 1296]
	add	v0.2s, v1.2s, v0.2s
	fmov	w0, s0
	add	w1, w0, w1
.L107:
	str	w9, [sp, 256]
	add	x24, sp, 1184
	mov	v25.16b, v19.16b
	add	x25, sp, 1200
	mov	v24.16b, v7.16b
	add	x26, sp, 1216
	mov	v23.16b, v3.16b
	mov	x6, x23
	ldr	q26, [sp, 256]
	mov	w2, w9
	ins	v25.s[1], v18.s[0]
	mov	w0, w9
	ins	v24.s[1], v6.s[0]
	mov	w5, 0
	ins	v23.s[1], v2.s[0]
	mov	w8, 16777215
	ins	v26.s[1], v22.s[0]
	str	s2, [sp, 1224]
	ins	v25.s[2], v17.s[0]
	str	s1, [sp, 1228]
	ins	v24.s[2], v5.s[0]
	str	s0, [sp, 1232]
	ins	v23.s[2], v1.s[0]
	str	w1, [sp, 1236]
	ins	v26.s[2], v21.s[0]
	stp	s22, s21, [x24, -8]
	ins	v25.s[3], v16.s[0]
	stp	s18, s17, [x25, -8]
	ins	v24.s[3], v4.s[0]
	stp	s6, s5, [x26, -8]
	ins	v23.s[3], v0.s[0]
	stp	s20, s19, [x24]
	ins	v26.s[3], v20.s[0]
	stp	s16, s7, [x25]
	ldr	x7, [sp, 64]
	str	x7, [sp, 32]
	stp	s4, s3, [x26]
	str	q26, [sp, 528]
	stp	q25, q24, [sp, 544]
	str	q23, [sp, 576]
.L109:
	ldr	w10, [x7]
	cmp	w2, w10
	bge	.L114
.L112:
	sxtw	x9, w2
	ldr	w3, [x28, x9, lsl 2]
	cmp	w3, 0
	add	w4, w3, w8
	csel	w4, w4, w3, lt
	asr	w4, w4, 24
	negs	w1, w4
	and	w4, w4, 15
	and	w1, w1, 15
	csneg	w1, w4, w1, mi
	cmp	w5, w1
	beq	.L110
.L111:
	sxtw	x1, w1
	mov	w4, w3
	ldr	w2, [x23, x1, lsl 2]
	add	w3, w2, 1
	str	w3, [x23, x1, lsl 2]
	sxtw	x1, w2
	ldr	w3, [x28, x1, lsl 2]
	str	w4, [x28, x1, lsl 2]
	cmp	w3, 0
	add	w2, w3, w8
	csel	w2, w2, w3, lt
	asr	w2, w2, 24
	negs	w1, w2
	and	w2, w2, 15
	and	w1, w1, 15
	csneg	w1, w2, w1, mi
	cmp	w1, w5
	bne	.L111
	ldr	w2, [x6]
	sxtw	x9, w2
.L110:
	add	w2, w2, 1
	str	w3, [x28, x9, lsl 2]
	str	w2, [x6]
	cmp	w2, w10
	blt	.L112
.L114:
	add	w5, w5, 1
	add	x7, x7, 4
	add	x6, x6, 4
	cmp	w5, 16
	bne	.L269
	add	x8, sp, 1368
	add	x19, sp, 592
	add	x18, sp, 1304
	mov	x26, x8
	mov	w9, w0
	mov	x0, 1
	str	x0, [sp, 24]
	str	x23, [sp, 88]
	str	x27, [sp, 128]
	str	w9, [sp, 528]
.L160:
	ldr	x0, [sp, 24]
	cmp	x0, 1
	beq	.L115
	ldr	x2, [sp, 128]
	lsl	x1, x0, 2
	ldr	x0, [sp, 32]
	add	x2, x2, x1
	ldr	x3, [sp, 88]
	movi	v0.4s, 0
	ldr	w10, [x0, -4]
	add	x1, x3, x1
	ldr	w2, [x2, -4]
	add	w3, w10, w2
	str	w3, [x0]
	str	w10, [x1, -4]
	stp	q0, q0, [x19]
	stp	q0, q0, [x18]
	stp	q0, q0, [x26]
	stp	q0, q0, [x19, 32]
	stp	q0, q0, [x18, 32]
	stp	q0, q0, [x26, 32]
	cmp	w2, 1
	ble	.L116
.L181:
	cmp	w10, w3
	bge	.L193
	sxtw	x4, w10
	mov	w0, w10
	mov	w5, 1048575
.L118:
	ldr	w2, [x28, x4, lsl 2]
	add	x4, x4, 1
	cmp	w2, 0
	add	w1, w2, w5
	csel	w1, w1, w2, lt
	asr	w1, w1, 20
	negs	w2, w1
	and	w1, w1, 15
	and	w2, w2, 15
	csneg	w1, w1, w2, mi
	sxtw	x1, w1
	ldr	w2, [x26, x1, lsl 2]
	add	w2, w2, 1
	str	w2, [x26, x1, lsl 2]
	cmp	w3, w4
	bgt	.L118
	ldr	w1, [sp, 1368]
	mov	w10, w0
	ldr	s0, [sp, 1372]
	add	w0, w0, w1
	fmov	s22, w0
	ldr	w1, [sp, 1428]
	add	v21.2s, v22.2s, v0.2s
	ldr	s0, [sp, 1376]
	add	v20.2s, v21.2s, v0.2s
	ldr	s0, [sp, 1380]
	add	v19.2s, v20.2s, v0.2s
	ldr	s0, [sp, 1384]
	add	v18.2s, v19.2s, v0.2s
	ldr	s0, [sp, 1388]
	add	v17.2s, v18.2s, v0.2s
	ldr	s0, [sp, 1392]
	add	v16.2s, v17.2s, v0.2s
	ldr	s0, [sp, 1396]
	add	v7.2s, v16.2s, v0.2s
	ldr	s0, [sp, 1400]
	add	v6.2s, v7.2s, v0.2s
	ldr	s0, [sp, 1404]
	add	v5.2s, v6.2s, v0.2s
	ldr	s0, [sp, 1408]
	add	v4.2s, v5.2s, v0.2s
	ldr	s0, [sp, 1412]
	add	v3.2s, v4.2s, v0.2s
	ldr	s0, [sp, 1416]
	add	v2.2s, v3.2s, v0.2s
	ldr	s0, [sp, 1420]
	add	v1.2s, v2.2s, v0.2s
	ldr	s0, [sp, 1424]
	add	v0.2s, v1.2s, v0.2s
	fmov	w0, s0
	add	w1, w0, w1
.L117:
	fmov	d26, x10
	add	x16, sp, 1312
	mov	v25.16b, v19.16b
	add	x17, sp, 1328
	ins	v26.d[1], x11
	add	x20, sp, 1344
	mov	v24.16b, v7.16b
	mov	x7, x18
	mov	v23.16b, v3.16b
	mov	x6, x19
	ins	v25.s[1], v18.s[0]
	mov	x8, x18
	ins	v26.s[1], v22.s[0]
	mov	w2, w10
	ins	v24.s[1], v6.s[0]
	mov	w0, w10
	ins	v23.s[1], v2.s[0]
	mov	w5, 0
	ins	v25.s[2], v17.s[0]
	mov	w9, 1048575
	ins	v26.s[2], v21.s[0]
	str	s2, [sp, 1352]
	ins	v24.s[2], v5.s[0]
	str	s1, [sp, 1356]
	ins	v23.s[2], v1.s[0]
	str	s0, [sp, 1360]
	ins	v25.s[3], v16.s[0]
	str	w1, [sp, 1364]
	ins	v26.s[3], v20.s[0]
	stp	s22, s21, [x16, -8]
	ins	v24.s[3], v4.s[0]
	stp	s18, s17, [x17, -8]
	ins	v23.s[3], v0.s[0]
	stp	s6, s5, [x20, -8]
	stp	s20, s19, [x16]
	stp	s16, s7, [x17]
	stp	s4, s3, [x20]
	stp	q26, q25, [sp, 592]
	stp	q24, q23, [sp, 624]
.L119:
	ldr	w11, [x8]
	cmp	w2, w11
	bge	.L124
.L122:
	sxtw	x10, w2
	ldr	w3, [x28, x10, lsl 2]
	cmp	w3, 0
	add	w4, w3, w9
	csel	w4, w4, w3, lt
	asr	w4, w4, 20
	negs	w1, w4
	and	w4, w4, 15
	and	w1, w1, 15
	csneg	w1, w4, w1, mi
	cmp	w5, w1
	beq	.L120
.L121:
	sxtw	x1, w1
	mov	w4, w3
	ldr	w2, [x19, x1, lsl 2]
	add	w3, w2, 1
	str	w3, [x19, x1, lsl 2]
	sxtw	x1, w2
	ldr	w3, [x28, x1, lsl 2]
	str	w4, [x28, x1, lsl 2]
	cmp	w3, 0
	add	w2, w3, w9
	csel	w2, w2, w3, lt
	asr	w2, w2, 20
	negs	w1, w2
	and	w2, w2, 15
	and	w1, w1, 15
	csneg	w1, w2, w1, mi
	cmp	w5, w1
	bne	.L121
	ldr	w2, [x6]
	sxtw	x10, w2
.L120:
	add	w2, w2, 1
	str	w3, [x28, x10, lsl 2]
	str	w2, [x6]
	cmp	w2, w11
	blt	.L122
.L124:
	add	w5, w5, 1
	add	x8, x8, 4
	add	x6, x6, 4
	cmp	w5, 16
	bne	.L270
	mov	x6, 1
	add	x20, sp, 656
	add	x27, sp, 1432
	add	x23, sp, 1496
	mov	x24, x7
	mov	x25, x6
	str	x26, [sp, 136]
	str	x18, [sp, 168]
	str	w0, [sp, 592]
.L159:
	cmp	x25, 1
	beq	.L125
	ldr	x0, [sp, 136]
	lsl	x1, x25, 2
	movi	v0.4s, 0
	ldr	w9, [x24, -4]
	add	x2, x0, x1
	add	x1, x19, x1
	ldr	w2, [x2, -4]
	str	w9, [x1, -4]
	add	w3, w9, w2
	stp	q0, q0, [x20]
	str	w3, [x24]
	stp	q0, q0, [x27]
	stp	q0, q0, [x23]
	stp	q0, q0, [x20, 32]
	stp	q0, q0, [x27, 32]
	stp	q0, q0, [x23, 32]
	cmp	w2, 1
	ble	.L126
.L178:
	str	x21, [sp, 1856]
	.cfi_offset 21, -64
	str	x22, [sp, 1864]
	.cfi_offset 22, -56
	cmp	w3, w9
	ble	.L194
	sxtw	x4, w9
	mov	w0, w9
	mov	w5, 65535
.L128:
	ldr	w2, [x28, x4, lsl 2]
	add	x4, x4, 1
	cmp	w2, 0
	add	w1, w2, w5
	csel	w1, w1, w2, lt
	asr	w1, w1, 16
	negs	w2, w1
	and	w1, w1, 15
	and	w2, w2, 15
	csneg	w1, w1, w2, mi
	sxtw	x1, w1
	ldr	w2, [x23, x1, lsl 2]
	add	w2, w2, 1
	str	w2, [x23, x1, lsl 2]
	cmp	w3, w4
	bgt	.L128
	ldr	w1, [sp, 1496]
	mov	w9, w0
	ldr	s0, [sp, 1500]
	add	w0, w0, w1
	fmov	s22, w0
	ldr	w1, [sp, 1556]
	add	v21.2s, v22.2s, v0.2s
	ldr	s0, [sp, 1504]
	add	v20.2s, v21.2s, v0.2s
	ldr	s0, [sp, 1508]
	add	v19.2s, v20.2s, v0.2s
	ldr	s0, [sp, 1512]
	add	v18.2s, v19.2s, v0.2s
	ldr	s0, [sp, 1516]
	add	v17.2s, v18.2s, v0.2s
	ldr	s0, [sp, 1520]
	add	v16.2s, v17.2s, v0.2s
	ldr	s0, [sp, 1524]
	add	v7.2s, v16.2s, v0.2s
	ldr	s0, [sp, 1528]
	add	v6.2s, v7.2s, v0.2s
	ldr	s0, [sp, 1532]
	add	v5.2s, v6.2s, v0.2s
	ldr	s0, [sp, 1536]
	add	v4.2s, v5.2s, v0.2s
	ldr	s0, [sp, 1540]
	add	v3.2s, v4.2s, v0.2s
	ldr	s0, [sp, 1544]
	add	v2.2s, v3.2s, v0.2s
	ldr	s0, [sp, 1548]
	add	v1.2s, v2.2s, v0.2s
	ldr	s0, [sp, 1552]
	add	v0.2s, v1.2s, v0.2s
	fmov	w0, s0
	add	w1, w0, w1
.L127:
	str	w9, [sp, 240]
	add	x13, sp, 1440
	mov	v25.16b, v19.16b
	add	x14, sp, 1456
	mov	v24.16b, v7.16b
	add	x15, sp, 1472
	mov	v23.16b, v3.16b
	mov	x22, x27
	ldr	q26, [sp, 240]
	mov	x6, x20
	ins	v25.s[1], v18.s[0]
	mov	x7, x27
	ins	v24.s[1], v6.s[0]
	mov	w2, w9
	ins	v23.s[1], v2.s[0]
	mov	w0, w9
	ins	v26.s[1], v22.s[0]
	mov	w5, 0
	ins	v25.s[2], v17.s[0]
	mov	w8, 65535
	ins	v24.s[2], v5.s[0]
	str	s2, [sp, 1480]
	ins	v23.s[2], v1.s[0]
	str	s1, [sp, 1484]
	ins	v26.s[2], v21.s[0]
	str	s0, [sp, 1488]
	ins	v25.s[3], v16.s[0]
	str	w1, [sp, 1492]
	ins	v24.s[3], v4.s[0]
	stp	s22, s21, [x13, -8]
	ins	v23.s[3], v0.s[0]
	stp	s18, s17, [x14, -8]
	ins	v26.s[3], v20.s[0]
	stp	s6, s5, [x15, -8]
	stp	s20, s19, [x13]
	stp	s16, s7, [x14]
	stp	s4, s3, [x15]
	str	q26, [sp, 656]
	stp	q25, q24, [sp, 672]
	str	q23, [sp, 704]
.L129:
	ldr	w9, [x7]
	cmp	w2, w9
	bge	.L134
.L132:
	sxtw	x10, w2
	ldr	w3, [x28, x10, lsl 2]
	cmp	w3, 0
	add	w4, w3, w8
	csel	w4, w4, w3, lt
	asr	w4, w4, 16
	negs	w1, w4
	and	w4, w4, 15
	and	w1, w1, 15
	csneg	w1, w4, w1, mi
	cmp	w5, w1
	beq	.L130
	.p2align 3,,7
.L131:
	sxtw	x1, w1
	mov	w4, w3
	ldr	w2, [x20, x1, lsl 2]
	add	w3, w2, 1
	str	w3, [x20, x1, lsl 2]
	sxtw	x1, w2
	ldr	w3, [x28, x1, lsl 2]
	str	w4, [x28, x1, lsl 2]
	cmp	w3, 0
	add	w2, w3, w8
	csel	w2, w2, w3, lt
	asr	w2, w2, 16
	negs	w1, w2
	and	w2, w2, 15
	and	w1, w1, 15
	csneg	w1, w2, w1, mi
	cmp	w1, w5
	bne	.L131
	ldr	w2, [x6]
	sxtw	x10, w2
.L130:
	add	w2, w2, 1
	str	w3, [x28, x10, lsl 2]
	str	w2, [x6]
	cmp	w2, w9
	blt	.L132
.L134:
	add	w5, w5, 1
	add	x7, x7, 4
	add	x6, x6, 4
	cmp	w5, 16
	bne	.L271
	mov	x21, 1
	add	x4, sp, 720
	add	x6, sp, 1560
	add	x26, sp, 1624
	movi	v0.4s, 0
	stp	x24, x25, [sp, 176]
	mov	x24, x20
	mov	x25, x28
	mov	x20, x4
	mov	x28, x21
	mov	x21, x6
	stp	x19, x27, [sp, 192]
	mov	x19, x22
	str	x23, [sp, 144]
	str	w0, [sp, 656]
.L158:
	cmp	x28, 1
	beq	.L135
	ldr	x3, [sp, 144]
	lsl	x2, x28, 2
	ldr	w0, [x19, -4]
	add	x3, x3, x2
	add	x2, x24, x2
	stp	q0, q0, [x20]
	ldr	w3, [x3, -4]
	str	w0, [x2, -4]
	add	w6, w0, w3
	stp	q0, q0, [x21]
	str	w6, [x19]
	stp	q0, q0, [x26]
	stp	q0, q0, [x20, 32]
	stp	q0, q0, [x21, 32]
	stp	q0, q0, [x26, 32]
	cmp	w3, 1
	ble	.L136
.L175:
	cmp	w6, w0
	ble	.L195
	sxtw	x7, w0
.L138:
	ldr	w2, [x25, x7, lsl 2]
	add	x7, x7, 1
	cmp	w2, 0
	add	w1, w2, 4095
	csel	w1, w1, w2, lt
	asr	w1, w1, 12
	negs	w2, w1
	and	w1, w1, 15
	and	w2, w2, 15
	csneg	w1, w1, w2, mi
	sxtw	x1, w1
	ldr	w2, [x26, x1, lsl 2]
	add	w2, w2, 1
	str	w2, [x26, x1, lsl 2]
	cmp	w6, w7
	bgt	.L138
	ldr	w2, [sp, 1624]
	ldr	s1, [sp, 1628]
	add	w2, w0, w2
	fmov	s23, w2
	ldr	w2, [sp, 1684]
	add	v22.2s, v23.2s, v1.2s
	ldr	s1, [sp, 1632]
	add	v20.2s, v22.2s, v1.2s
	ldr	s1, [sp, 1636]
	add	v21.2s, v20.2s, v1.2s
	ldr	s1, [sp, 1640]
	add	v19.2s, v21.2s, v1.2s
	ldr	s1, [sp, 1644]
	add	v18.2s, v19.2s, v1.2s
	ldr	s1, [sp, 1648]
	add	v17.2s, v18.2s, v1.2s
	ldr	s1, [sp, 1652]
	add	v16.2s, v17.2s, v1.2s
	ldr	s1, [sp, 1656]
	add	v7.2s, v16.2s, v1.2s
	ldr	s1, [sp, 1660]
	add	v6.2s, v7.2s, v1.2s
	ldr	s1, [sp, 1664]
	add	v5.2s, v6.2s, v1.2s
	ldr	s1, [sp, 1668]
	add	v4.2s, v5.2s, v1.2s
	ldr	s1, [sp, 1672]
	add	v3.2s, v4.2s, v1.2s
	ldr	s1, [sp, 1676]
	add	v2.2s, v3.2s, v1.2s
	ldr	s1, [sp, 1680]
	add	v1.2s, v2.2s, v1.2s
	fmov	w3, s1
	add	w2, w3, w2
.L137:
	fmov	d27, x0
	add	x6, sp, 1568
	mov	v26.16b, v21.16b
	add	x7, sp, 1584
	ins	v27.d[1], x1
	add	x12, sp, 1600
	mov	v25.16b, v16.16b
	mov	x22, x21
	mov	v24.16b, v4.16b
	mov	x9, x20
	ins	v26.s[1], v19.s[0]
	mov	x10, x21
	ins	v27.s[1], v23.s[0]
	mov	w3, w0
	ins	v25.s[1], v7.s[0]
	mov	w8, 0
	ins	v24.s[1], v3.s[0]
	str	s3, [sp, 1608]
	ins	v26.s[2], v18.s[0]
	str	s2, [sp, 1612]
	ins	v27.s[2], v22.s[0]
	str	s1, [sp, 1616]
	ins	v25.s[2], v6.s[0]
	str	w2, [sp, 1620]
	ins	v24.s[2], v2.s[0]
	stp	s23, s22, [x6, -8]
	ins	v27.s[3], v20.s[0]
	stp	s19, s18, [x7, -8]
	ins	v26.s[3], v17.s[0]
	stp	s7, s6, [x12, -8]
	ins	v25.s[3], v5.s[0]
	stp	s20, s21, [x6]
	ins	v24.s[3], v1.s[0]
	stp	s17, s16, [x7]
	stp	s5, s4, [x12]
	stp	q27, q26, [sp, 720]
	stp	q25, q24, [sp, 752]
.L139:
	ldr	w5, [x10]
	cmp	w5, w3
	ble	.L144
	.p2align 3,,7
.L142:
	sxtw	x6, w3
	ldr	w2, [x25, x6, lsl 2]
	cmp	w2, 0
	add	w4, w2, 4095
	csel	w4, w4, w2, lt
	asr	w4, w4, 12
	negs	w1, w4
	and	w4, w4, 15
	and	w1, w1, 15
	csneg	w1, w4, w1, mi
	cmp	w8, w1
	beq	.L140
	.p2align 3,,7
.L141:
	sxtw	x1, w1
	mov	w3, w2
	ldr	w2, [x20, x1, lsl 2]
	add	w4, w2, 1
	str	w4, [x20, x1, lsl 2]
	sxtw	x1, w2
	ldr	w2, [x25, x1, lsl 2]
	str	w3, [x25, x1, lsl 2]
	cmp	w2, 0
	add	w3, w2, 4095
	csel	w3, w3, w2, lt
	asr	w3, w3, 12
	negs	w1, w3
	and	w3, w3, 15
	and	w1, w1, 15
	csneg	w1, w3, w1, mi
	cmp	w1, w8
	bne	.L141
	ldr	w3, [x9]
	sxtw	x6, w3
.L140:
	add	w3, w3, 1
	str	w2, [x25, x6, lsl 2]
	str	w3, [x9]
	cmp	w5, w3
	bgt	.L142
.L144:
	add	w8, w8, 1
	add	x10, x10, 4
	add	x9, x9, 4
	cmp	w8, 16
	bne	.L272
	add	x6, sp, 784
	add	x8, sp, 1688
	add	x23, sp, 1752
	stp	x28, x19, [sp, 208]
	mov	x19, x20
	mov	x20, x6
	stp	x24, x21, [sp, 224]
	mov	x21, x25
	mov	x25, x22
	mov	x22, x8
	mov	x27, 1
	str	w0, [sp, 720]
.L157:
	cmp	x27, 1
	beq	.L145
	lsl	x2, x27, 2
	ldr	w0, [x25, -4]
	add	x3, x26, x2
	add	x2, x19, x2
	stp	q0, q0, [x20]
	ldr	w3, [x3, -4]
	str	w0, [x2, -4]
	add	w5, w0, w3
	stp	q0, q0, [x22]
	str	w5, [x25]
	stp	q0, q0, [x23]
	stp	q0, q0, [x20, 32]
	stp	q0, q0, [x22, 32]
	stp	q0, q0, [x23, 32]
	cmp	w3, 1
	ble	.L146
.L172:
	cmp	w5, w0
	ble	.L196
	sxtw	x6, w0
	.p2align 3,,7
.L148:
	ldr	w2, [x21, x6, lsl 2]
	add	x6, x6, 1
	cmp	w2, 0
	add	w1, w2, 255
	csel	w1, w1, w2, lt
	asr	w1, w1, 8
	negs	w2, w1
	and	w1, w1, 15
	and	w2, w2, 15
	csneg	w1, w1, w2, mi
	sxtw	x1, w1
	ldr	w2, [x23, x1, lsl 2]
	add	w2, w2, 1
	str	w2, [x23, x1, lsl 2]
	cmp	w5, w6
	bgt	.L148
	ldr	w2, [sp, 1752]
	ldr	s1, [sp, 1756]
	add	w2, w0, w2
	fmov	s23, w2
	ldr	w2, [sp, 1812]
	add	v22.2s, v23.2s, v1.2s
	ldr	s1, [sp, 1760]
	add	v20.2s, v22.2s, v1.2s
	ldr	s1, [sp, 1764]
	add	v21.2s, v20.2s, v1.2s
	ldr	s1, [sp, 1768]
	add	v19.2s, v21.2s, v1.2s
	ldr	s1, [sp, 1772]
	add	v18.2s, v19.2s, v1.2s
	ldr	s1, [sp, 1776]
	add	v17.2s, v18.2s, v1.2s
	ldr	s1, [sp, 1780]
	add	v16.2s, v17.2s, v1.2s
	ldr	s1, [sp, 1784]
	add	v7.2s, v16.2s, v1.2s
	ldr	s1, [sp, 1788]
	add	v6.2s, v7.2s, v1.2s
	ldr	s1, [sp, 1792]
	add	v5.2s, v6.2s, v1.2s
	ldr	s1, [sp, 1796]
	add	v4.2s, v5.2s, v1.2s
	ldr	s1, [sp, 1800]
	add	v3.2s, v4.2s, v1.2s
	ldr	s1, [sp, 1804]
	add	v2.2s, v3.2s, v1.2s
	ldr	s1, [sp, 1808]
	add	v1.2s, v2.2s, v1.2s
	fmov	w3, s1
	add	w2, w3, w2
.L147:
	fmov	d27, x0
	add	x4, sp, 1712
	mov	v26.16b, v21.16b
	add	x5, sp, 1728
	ins	v27.d[1], x1
	mov	x28, x22
	mov	v25.16b, v16.16b
	add	x1, sp, 1696
	mov	v24.16b, v4.16b
	mov	x9, x20
	ins	v26.s[1], v19.s[0]
	mov	x10, x22
	ins	v27.s[1], v23.s[0]
	mov	w3, w0
	ins	v25.s[1], v7.s[0]
	mov	w8, 0
	ins	v24.s[1], v3.s[0]
	str	s3, [sp, 1736]
	ins	v26.s[2], v18.s[0]
	str	s2, [sp, 1740]
	ins	v27.s[2], v22.s[0]
	str	s1, [sp, 1744]
	ins	v25.s[2], v6.s[0]
	str	w2, [sp, 1748]
	ins	v24.s[2], v2.s[0]
	stp	s23, s22, [x1, -8]
	ins	v27.s[3], v20.s[0]
	stp	s19, s18, [x4, -8]
	ins	v26.s[3], v17.s[0]
	stp	s7, s6, [x5, -8]
	ins	v25.s[3], v5.s[0]
	stp	s20, s21, [x1]
	ins	v24.s[3], v1.s[0]
	stp	s17, s16, [x4]
	stp	s5, s4, [x5]
	stp	q27, q26, [sp, 784]
	stp	q25, q24, [sp, 816]
.L149:
	ldr	w5, [x10]
	cmp	w5, w3
	ble	.L154
	.p2align 3,,7
.L152:
	sxtw	x6, w3
	ldr	w2, [x21, x6, lsl 2]
	cmp	w2, 0
	add	w4, w2, 255
	csel	w4, w4, w2, lt
	asr	w4, w4, 8
	negs	w1, w4
	and	w4, w4, 15
	and	w1, w1, 15
	csneg	w1, w4, w1, mi
	cmp	w1, w8
	beq	.L150
.L151:
	sxtw	x1, w1
	mov	w3, w2
	ldr	w2, [x20, x1, lsl 2]
	add	w4, w2, 1
	str	w4, [x20, x1, lsl 2]
	sxtw	x1, w2
	ldr	w2, [x21, x1, lsl 2]
	str	w3, [x21, x1, lsl 2]
	cmp	w2, 0
	add	w3, w2, 255
	csel	w3, w3, w2, lt
	asr	w3, w3, 8
	negs	w1, w3
	and	w3, w3, 15
	and	w1, w1, 15
	csneg	w1, w3, w1, mi
	cmp	w1, w8
	bne	.L151
	ldr	w3, [x9]
	sxtw	x6, w3
.L150:
	add	w3, w3, 1
	str	w2, [x21, x6, lsl 2]
	str	w3, [x9]
	cmp	w5, w3
	bgt	.L152
.L154:
	add	w8, w8, 1
	add	x10, x10, 4
	add	x9, x9, 4
	cmp	w8, 16
	bne	.L273
	mov	x24, 1
	str	w0, [sp, 784]
.L156:
	cmp	x24, 1
	beq	.L155
	lsl	x0, x24, 2
	ldr	w2, [x28, -4]
	add	x3, x23, x0
	add	x0, x20, x0
	mov	x1, x21
	ldr	w3, [x3, -4]
	str	w2, [x0, -4]
	mov	w0, 1
	add	w3, w2, w3
	str	w3, [x28]
	bl	radixSort
	movi	v0.4s, 0
	cmp	x24, 16
	bne	.L169
.L146:
	cmp	x27, 16
	bne	.L170
	mov	x20, x19
	mov	x25, x21
	ldp	x28, x19, [sp, 208]
	ldp	x24, x21, [sp, 224]
.L136:
	cmp	x28, 16
	bne	.L173
	mov	x20, x24
	mov	x28, x25
	ldp	x24, x25, [sp, 176]
	ldp	x19, x27, [sp, 192]
	ldr	x23, [sp, 144]
	ldr	x21, [sp, 1856]
	.cfi_restore 21
	ldr	x22, [sp, 1864]
	.cfi_restore 22
.L126:
	cmp	x25, 16
	bne	.L176
	ldr	x26, [sp, 136]
	ldr	x18, [sp, 168]
.L116:
	ldr	x0, [sp, 24]
	cmp	x0, 16
	bne	.L179
	ldr	x23, [sp, 88]
	ldr	x27, [sp, 128]
	ldr	x25, [sp, 1888]
	.cfi_restore 25
	ldr	x26, [sp, 1896]
	.cfi_restore 26
.L106:
	ldr	x0, [sp, 40]
	cmp	x0, 16
	bne	.L182
	ldr	x18, [sp, 80]
	ldr	x27, [sp, 120]
	ldr	x23, [sp, 1872]
	.cfi_restore 23
	ldr	x24, [sp, 1880]
	.cfi_restore 24
.L96:
	ldr	x0, [sp, 8]
	cmp	x0, 16
	beq	.L261
.L185:
	ldr	x0, [sp, 8]
	add	x0, x0, 1
	str	x0, [sp, 8]
	ldr	x0, [sp]
	add	x0, x0, 4
	str	x0, [sp]
	ldr	x0, [sp, 8]
	cmp	x0, 1
	bne	.L274
.L95:
	ldr	x0, [sp, 56]
	movi	v0.4s, 0
	ldr	w10, [x0]
	ldr	x0, [sp]
	add	w1, w10, 1
	stp	q0, q0, [x18]
	ldr	w2, [x0]
	ldr	x0, [sp, 72]
	stp	q0, q0, [x27]
	stp	q0, q0, [x18, 32]
	stp	q0, q0, [x0]
	stp	q0, q0, [x27, 32]
	stp	q0, q0, [x0, 32]
	cmp	w1, w2
	bge	.L185
	str	x23, [sp, 1872]
	.cfi_offset 23, -48
	str	x24, [sp, 1880]
	.cfi_offset 24, -40
	cmp	w2, w10
	bgt	.L275
.L191:
	fmov	s0, w10
	fmov	s1, w10
	fmov	s2, w10
	fmov	s3, w10
	fmov	s4, w10
	fmov	s5, w10
	fmov	s6, w10
	fmov	s7, w10
	b	.L97
.L261:
	.cfi_restore 23
	.cfi_restore 24
	mov	x13, x28
	ldr	x27, [sp, 1904]
	.cfi_restore 27
	ldr	x28, [sp, 1912]
	.cfi_restore 28
.L85:
	ldr	x0, [sp, 16]
	ldr	x1, [sp, 160]
	add	x0, x0, 4
	str	x0, [sp, 16]
	cmp	x0, x1
	beq	.L276
	ldr	x3, [sp, 96]
	mov	x2, x0
	ldr	w1, [x0, -4]
	ldr	w0, [x3], 4
	str	x3, [sp, 96]
	add	w0, w0, w1
	str	w0, [x2]
	mov	x0, x2
	b	.L82
.L190:
	mov	w2, w1
	mov	x6, x4
	b	.L86
.L276:
	adrp	x19, .LANCHOR0
.L168:
	ldr	w0, [x19, #:lo12:.LANCHOR0]
	adrp	x1, a
	add	x2, x1, :lo12:a
	mov	x3, 0
.L166:
	ldr	w5, [x2, x3, lsl 2]
	add	w4, w3, 2
	sdiv	w1, w5, w4
	msub	w1, w1, w4, w5
	madd	w0, w1, w3, w0
	ldr	w1, [sp, 156]
	add	x3, x3, 1
	add	w0, w0, 3
	cmp	w1, w3
	bgt	.L166
	str	w0, [x19, #:lo12:.LANCHOR0]
.L165:
	tbz	w0, #31, .L167
	neg	w0, w0
	str	w0, [x19, #:lo12:.LANCHOR0]
.L167:
	mov	w0, 102
	bl	_sysy_stoptime
	ldr	w0, [x19, #:lo12:.LANCHOR0]
	bl	putint
	mov	w0, 10
	bl	putch
	adrp	x0, :got:__stack_chk_guard
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	ldr	x2, [sp, 1816]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L277
	add	sp, sp, 1824
	.cfi_def_cfa_offset 96
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x29, x30, [sp], 96
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
.L268:
	.cfi_def_cfa_offset 1920
	.cfi_offset 19, -80
	.cfi_offset 20, -72
	.cfi_offset 23, -48
	.cfi_offset 24, -40
	.cfi_offset 27, -16
	.cfi_offset 28, -8
	.cfi_offset 29, -96
	.cfi_offset 30, -88
	ldr	w2, [x5]
	b	.L99
.L192:
	.cfi_offset 25, -32
	.cfi_offset 26, -24
	mov	w1, w9
	fmov	s0, w9
	fmov	s1, w9
	fmov	s2, w9
	fmov	s3, w9
	fmov	s4, w9
	fmov	s5, w9
	fmov	s6, w9
	fmov	s7, w9
	fmov	s16, w9
	fmov	s17, w9
	fmov	s18, w9
	fmov	s19, w9
	fmov	s20, w9
	fmov	s21, w9
	fmov	s22, w9
	b	.L107
.L105:
	.cfi_restore 25
	.cfi_restore 26
	ldr	x0, [sp, 80]
	movi	v0.4s, 0
	ldr	w9, [x0]
	ldr	x0, [sp, 48]
	add	w1, w9, 1
	stp	q0, q0, [x23]
	ldr	w3, [x0]
	ldr	x0, [sp, 64]
	stp	q0, q0, [x27]
	stp	q0, q0, [x23, 32]
	stp	q0, q0, [x0]
	stp	q0, q0, [x27, 32]
	stp	q0, q0, [x0, 32]
	cmp	w1, w3
	blt	.L184
.L182:
	ldr	x0, [sp, 40]
	add	x0, x0, 1
	str	x0, [sp, 40]
	ldr	x0, [sp, 48]
	add	x0, x0, 4
	str	x0, [sp, 48]
	b	.L161
.L269:
	.cfi_offset 25, -32
	.cfi_offset 26, -24
	ldr	w2, [x6]
	b	.L109
.L193:
	mov	w1, w10
	fmov	s0, w10
	fmov	s1, w10
	fmov	s2, w10
	fmov	s3, w10
	fmov	s4, w10
	fmov	s5, w10
	fmov	s6, w10
	fmov	s7, w10
	fmov	s16, w10
	fmov	s17, w10
	fmov	s18, w10
	fmov	s19, w10
	fmov	s20, w10
	fmov	s21, w10
	fmov	s22, w10
	b	.L117
.L115:
	ldr	x0, [sp, 88]
	movi	v0.4s, 0
	ldr	w10, [x0]
	ldr	x0, [sp, 32]
	add	w1, w10, 1
	stp	q0, q0, [x19]
	ldr	w3, [x0]
	stp	q0, q0, [x18]
	stp	q0, q0, [x26]
	stp	q0, q0, [x19, 32]
	stp	q0, q0, [x18, 32]
	stp	q0, q0, [x26, 32]
	cmp	w3, w1
	bgt	.L181
.L179:
	ldr	x0, [sp, 24]
	add	x0, x0, 1
	str	x0, [sp, 24]
	ldr	x0, [sp, 32]
	add	x0, x0, 4
	str	x0, [sp, 32]
	b	.L160
.L270:
	ldr	w2, [x6]
	b	.L119
.L194:
	.cfi_offset 21, -64
	.cfi_offset 22, -56
	mov	w1, w9
	fmov	s0, w9
	fmov	s1, w9
	fmov	s2, w9
	fmov	s3, w9
	fmov	s4, w9
	fmov	s5, w9
	fmov	s6, w9
	fmov	s7, w9
	fmov	s16, w9
	fmov	s17, w9
	fmov	s18, w9
	fmov	s19, w9
	fmov	s20, w9
	fmov	s21, w9
	fmov	s22, w9
	b	.L127
.L125:
	.cfi_restore 21
	.cfi_restore 22
	movi	v0.4s, 0
	ldr	w9, [x19]
	ldr	w3, [x24]
	add	w1, w9, 1
	stp	q0, q0, [x20]
	stp	q0, q0, [x27]
	stp	q0, q0, [x23]
	stp	q0, q0, [x20, 32]
	stp	q0, q0, [x27, 32]
	stp	q0, q0, [x23, 32]
	cmp	w1, w3
	blt	.L178
.L176:
	add	x25, x25, 1
	add	x24, x24, 4
	b	.L159
.L271:
	.cfi_offset 21, -64
	.cfi_offset 22, -56
	ldr	w2, [x6]
	b	.L129
.L195:
	mov	w2, w0
	fmov	s1, w0
	fmov	s2, w0
	fmov	s3, w0
	fmov	s4, w0
	fmov	s5, w0
	fmov	s6, w0
	fmov	s7, w0
	fmov	s16, w0
	fmov	s17, w0
	fmov	s18, w0
	fmov	s19, w0
	fmov	s21, w0
	fmov	s20, w0
	fmov	s22, w0
	fmov	s23, w0
	b	.L137
.L135:
	ldr	w0, [x24]
	ldr	w6, [x19]
	add	w2, w0, 1
	stp	q0, q0, [x20]
	stp	q0, q0, [x21]
	stp	q0, q0, [x26]
	stp	q0, q0, [x20, 32]
	stp	q0, q0, [x21, 32]
	stp	q0, q0, [x26, 32]
	cmp	w2, w6
	blt	.L175
.L173:
	add	x28, x28, 1
	add	x19, x19, 4
	b	.L158
.L272:
	ldr	w3, [x9]
	b	.L139
.L196:
	mov	w2, w0
	fmov	s1, w0
	fmov	s2, w0
	fmov	s3, w0
	fmov	s4, w0
	fmov	s5, w0
	fmov	s6, w0
	fmov	s7, w0
	fmov	s16, w0
	fmov	s17, w0
	fmov	s18, w0
	fmov	s19, w0
	fmov	s21, w0
	fmov	s20, w0
	fmov	s22, w0
	fmov	s23, w0
	b	.L147
.L145:
	ldr	w0, [x19]
	ldr	w5, [x25]
	add	w2, w0, 1
	stp	q0, q0, [x20]
	stp	q0, q0, [x22]
	stp	q0, q0, [x23]
	stp	q0, q0, [x20, 32]
	stp	q0, q0, [x22, 32]
	stp	q0, q0, [x23, 32]
	cmp	w5, w2
	bgt	.L172
.L170:
	add	x27, x27, 1
	add	x25, x25, 4
	b	.L157
.L273:
	ldr	w3, [x9]
	b	.L149
	.p2align 2,,3
.L155:
	ldr	w2, [x20]
	mov	x1, x21
	ldr	w3, [x28]
	mov	w0, w24
	bl	radixSort
.L169:
	add	x24, x24, 1
	add	x28, x28, 4
	b	.L156
.L75:
	.cfi_restore 21
	.cfi_restore 22
	.cfi_restore 23
	.cfi_restore 24
	.cfi_restore 25
	.cfi_restore 26
	.cfi_restore 27
	.cfi_restore 28
	adrp	x19, .LANCHOR0
	ldr	w0, [x19, #:lo12:.LANCHOR0]
	bne	.L165
	b	.L168
.L277:
	str	x21, [sp, 1856]
	.cfi_offset 21, -64
	str	x22, [sp, 1864]
	.cfi_offset 22, -56
	str	x23, [sp, 1872]
	.cfi_offset 23, -48
	str	x24, [sp, 1880]
	.cfi_offset 24, -40
	str	x25, [sp, 1888]
	.cfi_offset 25, -32
	str	x26, [sp, 1896]
	.cfi_offset 26, -24
	str	x27, [sp, 1904]
	.cfi_offset 27, -16
	str	x28, [sp, 1912]
	.cfi_offset 28, -8
	bl	__stack_chk_fail
	.cfi_endproc
.LFE3:
	.size	main, .-main
	.global	ans
	.global	a
	.bss
	.align	4
	.set	.LANCHOR0,. + 0
	.type	ans, %object
	.size	ans, 4
ans:
	.zero	4
	.zero	12
	.type	a, %object
	.size	a, 120000040
a:
	.zero	120000040
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
