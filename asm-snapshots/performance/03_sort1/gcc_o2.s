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
	ble	.L4
	mov	x2, 0
	mov	w0, 0
	.p2align 3,,7
.L3:
	ldr	w3, [x1, x2, lsl 2]
	add	x2, x2, 1
	cmp	w0, w3
	csel	w0, w0, w3, ge
	cmp	w4, w2
	bgt	.L3
	ret
	.p2align 2,,3
.L4:
	mov	w0, 0
	ret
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
	ble	.L8
	mov	w2, 0
	.p2align 3,,7
.L9:
	cmp	w0, 0
	add	w3, w0, 15
	csel	w0, w3, w0, lt
	add	w2, w2, 1
	asr	w0, w0, 4
	cmp	w1, w2
	bne	.L9
.L8:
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
	adrp	x4, :got:__stack_chk_guard
	movi	v0.4s, 0
	add	x5, sp, 72
	mov	w6, w0
	stp	x29, x30, [sp, 208]
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	add	x29, sp, 208
	ldr	x4, [x4, #:got_lo12:__stack_chk_guard]
	stp	x19, x20, [sp, 224]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	add	x19, sp, 8
	add	x20, sp, 136
	ldr	x0, [x4]
	str	x0, [sp, 200]
	mov	x0, 0
	stp	q0, q0, [x5]
	stp	q0, q0, [x19]
	stp	q0, q0, [x20]
	stp	q0, q0, [x19, 32]
	stp	q0, q0, [x5, 32]
	stp	q0, q0, [x20, 32]
	cmn	w6, #1
	beq	.L11
	add	w0, w2, 1
	mov	w8, w2
	mov	w7, w3
	cmp	w0, w3
	bge	.L11
	stp	x21, x22, [sp, 240]
	.cfi_offset 22, -24
	.cfi_offset 21, -32
	mov	x21, x1
	stp	x23, x24, [sp, 256]
	.cfi_offset 24, -8
	.cfi_offset 23, -16
	cmp	w2, w3
	bge	.L43
	sxtw	x9, w2
.L18:
	ldr	w0, [x21, x9, lsl 2]
	cmp	w6, 0
	ble	.L14
	mov	w1, w0
	mov	w2, 0
.L15:
	cmp	w1, 0
	add	w4, w1, 15
	csel	w1, w4, w1, lt
	mov	w3, w2
	add	w2, w2, 1
	asr	w1, w1, 4
	cmp	w6, w2
	bne	.L15
	negs	w4, w1
	and	w1, w1, 15
	and	w4, w4, 15
	mov	w2, 0
	csneg	w1, w1, w4, mi
	ldr	w4, [x20, w1, sxtw 2]
.L17:
	cmp	w0, 0
	add	w1, w0, 15
	csel	w0, w1, w0, lt
	cmp	w3, w2
	add	w2, w2, 1
	asr	w0, w0, 4
	bne	.L17
	negs	w1, w0
	and	w0, w0, 15
	and	w1, w1, 15
	csneg	w0, w0, w1, mi
	sxtw	x0, w0
.L39:
	add	w4, w4, 1
	add	x9, x9, 1
	str	w4, [x20, x0, lsl 2]
	cmp	w7, w9
	bgt	.L18
	ldp	w7, w2, [sp, 136]
	add	w7, w8, w7
.L13:
	mov	w1, w7
	mov	x0, 0
	str	w8, [sp, 8]
	str	w7, [sp, 72]
	b	.L20
.L71:
	add	x2, x20, x0
	add	x0, x0, 4
	ldr	w2, [x2, 8]
.L20:
	add	x4, x19, x0
	add	x3, x0, x5
	str	w1, [x4, 4]
	add	w1, w1, w2
	str	w1, [x3, 4]
	cmp	x0, 56
	bne	.L71
	mov	w0, w8
	mov	x1, 0
.L70:
	cmp	w0, w7
	bge	.L72
	.p2align 3,,7
.L32:
	ldr	w3, [x21, w0, sxtw 2]
	cmp	w6, 0
	ble	.L29
	.p2align 3,,7
.L73:
	mov	w0, w3
	mov	w2, 0
	.p2align 3,,7
.L30:
	cmp	w0, 0
	add	w4, w0, 15
	csel	w0, w4, w0, lt
	add	w2, w2, 1
	asr	w0, w0, 4
	cmp	w6, w2
	bne	.L30
	negs	w2, w0
	and	w0, w0, 15
	and	w2, w2, 15
	csneg	w0, w0, w2, mi
	cmp	w0, w1
	beq	.L40
	mov	w0, w3
	mov	w2, 0
	.p2align 3,,7
.L22:
	cmp	w0, 0
	add	w9, w0, 15
	csel	w0, w9, w0, lt
	mov	w4, w2
	add	w2, w2, 1
	asr	w0, w0, 4
	cmp	w6, w2
	bne	.L22
	negs	w9, w0
	and	w0, w0, 15
	and	w9, w9, 15
	mov	w2, w3
	csneg	w0, w0, w9, mi
	mov	w9, 0
	ldrsw	x0, [x19, w0, sxtw 2]
	ldr	w10, [x21, x0, lsl 2]
	.p2align 3,,7
.L24:
	cmp	w2, 0
	add	w0, w2, 15
	csel	w2, w0, w2, lt
	cmp	w9, w4
	add	w9, w9, 1
	asr	w2, w2, 4
	bne	.L24
	negs	w9, w2
	and	w2, w2, 15
	and	w9, w9, 15
	mov	w0, w3
	csneg	w2, w2, w9, mi
	mov	w9, 0
	ldrsw	x2, [x19, w2, sxtw 2]
	str	w3, [x21, x2, lsl 2]
	.p2align 3,,7
.L26:
	cmp	w0, 0
	add	w2, w0, 15
	csel	w0, w2, w0, lt
	cmp	w9, w4
	add	w9, w9, 1
	asr	w0, w0, 4
	bne	.L26
	negs	w2, w0
	and	w0, w0, 15
	and	w2, w2, 15
	mov	w9, 0
	csneg	w0, w0, w2, mi
	ldr	w11, [x19, w0, sxtw 2]
	.p2align 3,,7
.L28:
	cmp	w3, 0
	add	w2, w3, 15
	csel	w2, w2, w3, lt
	cmp	w9, w4
	add	w9, w9, 1
	asr	w3, w2, 4
	bne	.L28
	negs	w0, w3
	and	w2, w3, 15
	and	w0, w0, 15
	mov	w3, w10
	csneg	w0, w2, w0, mi
.L37:
	add	w11, w11, 1
	str	w11, [x19, w0, sxtw 2]
	cmp	w6, 0
	bgt	.L73
.L29:
	negs	w0, w3
	and	w2, w3, 15
	and	w0, w0, 15
	csneg	w0, w2, w0, mi
	cmp	w0, w1
	beq	.L40
	ldr	w11, [x19, w0, sxtw 2]
	sxtw	x2, w11
	ldr	w4, [x21, x2, lsl 2]
	str	w3, [x21, x2, lsl 2]
	mov	w3, w4
	b	.L37
.L68:
	ldp	x21, x22, [sp, 240]
	.cfi_restore 22
	.cfi_restore 21
	ldp	x23, x24, [sp, 256]
	.cfi_restore 24
	.cfi_restore 23
.L11:
	adrp	x0, :got:__stack_chk_guard
	ldr	x0, [x0, #:got_lo12:__stack_chk_guard]
	ldr	x2, [sp, 200]
	ldr	x1, [x0]
	subs	x2, x2, x1
	mov	x1, 0
	bne	.L74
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
.L40:
	.cfi_def_cfa_offset 272
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	.cfi_offset 23, -16
	.cfi_offset 24, -8
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	ldr	w2, [x19, x1, lsl 2]
	add	w0, w2, 1
	str	w0, [x19, x1, lsl 2]
	str	w3, [x21, w2, sxtw 2]
	cmp	w0, w7
	blt	.L32
.L72:
	cmp	x1, 15
	beq	.L33
	lsl	x0, x1, 2
	add	x1, x1, 1
	add	x2, x0, x5
	add	x3, x19, x0
	ldr	w7, [x2, 4]
	ldr	w0, [x3, 4]
	b	.L70
.L14:
	negs	w1, w0
	and	w0, w0, 15
	and	w1, w1, 15
	csneg	w0, w0, w1, mi
	sxtw	x0, w0
	ldr	w4, [x20, x0, lsl 2]
	b	.L39
.L33:
	sub	w22, w6, #1
	mov	x23, x5
	mov	x24, 1
	str	w8, [sp, 8]
	b	.L36
.L75:
	lsl	x0, x24, 2
	ldr	w2, [x23, -4]
	add	x4, x20, x0
	add	x3, x19, x0
	mov	x1, x21
	mov	w0, w22
	ldr	w4, [x4, -4]
	str	w2, [x3, -4]
	add	w3, w2, w4
	str	w3, [x23]
	bl	radixSort
	cmp	x24, 16
	beq	.L68
.L38:
	add	x24, x24, 1
	add	x23, x23, 4
.L36:
	cmp	x24, 1
	bne	.L75
	ldr	w2, [x19]
	mov	x1, x21
	ldr	w3, [x23]
	mov	w0, w22
	bl	radixSort
	b	.L38
.L43:
	mov	w7, w2
	mov	w2, 0
	b	.L13
.L74:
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
	stp	x29, x30, [sp, -48]!
	.cfi_def_cfa_offset 48
	.cfi_offset 29, -48
	.cfi_offset 30, -40
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	.cfi_offset 19, -32
	.cfi_offset 20, -24
	adrp	x20, a
	add	x20, x20, :lo12:a
	mov	x0, x20
	str	x21, [sp, 32]
	.cfi_offset 21, -16
	bl	getarray
	adrp	x21, .LANCHOR0
	mov	w19, w0
	mov	w0, 90
	bl	_sysy_starttime
	mov	w3, w19
	mov	x1, x20
	mov	w2, 0
	mov	w0, 9
	bl	radixSort
	ldr	w4, [x21, #:lo12:.LANCHOR0]
	cmp	w19, 0
	ble	.L78
	ldr	w4, [x21, #:lo12:.LANCHOR0]
	mov	x2, 0
	.p2align 3,,7
.L79:
	ldr	w7, [x20, x2, lsl 2]
	add	w6, w2, 2
	sdiv	w5, w7, w6
	msub	w5, w5, w6, w7
	madd	w4, w5, w2, w4
	add	x2, x2, 1
	add	w4, w4, 3
	cmp	w19, w2
	bgt	.L79
	str	w4, [x21, #:lo12:.LANCHOR0]
.L78:
	tbz	w4, #31, .L80
	neg	w4, w4
	str	w4, [x21, #:lo12:.LANCHOR0]
.L80:
	mov	w0, 102
	bl	_sysy_stoptime
	ldr	w0, [x21, #:lo12:.LANCHOR0]
	bl	putint
	mov	w0, 10
	bl	putch
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldr	x21, [sp, 32]
	ldp	x29, x30, [sp], 48
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 21
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE3:
	.size	main, .-main
	.global	ans
	.global	a
	.bss
	.align	3
	.set	.LANCHOR0,. + 0
	.type	ans, %object
	.size	ans, 4
ans:
	.zero	4
	.zero	4
	.type	a, %object
	.size	a, 120000040
a:
	.zero	120000040
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
