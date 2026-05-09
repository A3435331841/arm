	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	rand
	.type	rand, %function
rand:
.LFB0:
	.cfi_startproc
	adrp	x2, .LANCHOR0
	mov	w5, 57186
	movk	w5, 0x130, lsl 16
	mov	w4, 23333
	ldr	w1, [x2, #:lo12:.LANCHOR0]
	mov	w0, 36553
	movk	w0, 0x1579, lsl 16
	mov	w3, 57607
	movk	w3, 0x5f5, lsl 16
	madd	w1, w1, w5, w4
	smull	x0, w1, w0
	asr	x0, x0, 55
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w3, w1
	tbz	w0, #31, .L4
	add	w0, w0, w3
.L4:
	str	w0, [x2, #:lo12:.LANCHOR0]
	ret
	.cfi_endproc
.LFE0:
	.size	rand, .-rand
	.align	2
	.p2align 4,,11
	.global	gcd
	.type	gcd, %function
gcd:
.LFB1:
	.cfi_startproc
	mov	w2, w0
	cbz	w1, .L6
	.p2align 3,,7
.L8:
	sdiv	w3, w2, w1
	mov	w0, w1
	msub	w1, w3, w1, w2
	mov	w2, w0
	cbnz	w1, .L8
.L6:
	ret
	.cfi_endproc
.LFE1:
	.size	gcd, .-gcd
	.align	2
	.p2align 4,,11
	.global	prime_factors
	.type	prime_factors, %function
prime_factors:
.LFB2:
	.cfi_startproc
	mov	w3, 0
	tbnz	x0, 0, .L12
	.p2align 3,,7
.L13:
	add	w1, w0, w0, lsr 31
	add	w3, w3, 1
	asr	w0, w1, 1
	tbz	x1, 1, .L13
.L12:
	mov	w2, 3
	cmp	w0, 8
	ble	.L15
	.p2align 3,,7
.L14:
	udiv	w1, w0, w2
	msub	w1, w1, w2, w0
	cbnz	w1, .L17
	sdiv	w1, w0, w2
	.p2align 3,,7
.L16:
	mov	w0, w1
	add	w3, w3, 1
	sdiv	w1, w1, w2
	msub	w4, w1, w2, w0
	cbz	w4, .L16
.L17:
	add	w2, w2, 2
	mul	w1, w2, w2
	cmp	w1, w0
	ble	.L14
.L15:
	cmp	w0, 2
	cinc	w0, w3, gt
	ret
	.cfi_endproc
.LFE2:
	.size	prime_factors, .-prime_factors
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB3:
	.cfi_startproc
	stp	x29, x30, [sp, -80]!
	.cfi_def_cfa_offset 80
	.cfi_offset 29, -80
	.cfi_offset 30, -72
	mov	x29, sp
	stp	x19, x20, [sp, 16]
	stp	x25, x26, [sp, 64]
	.cfi_offset 19, -64
	.cfi_offset 20, -56
	.cfi_offset 25, -16
	.cfi_offset 26, -8
	bl	getint
	mov	w20, w0
	bl	getint
	mov	w1, w0
	adrp	x25, .LANCHOR0
	mov	w0, 52
	str	w1, [x25, #:lo12:.LANCHOR0]
	bl	_sysy_starttime
	cmp	w20, 0
	ble	.L47
	mov	w19, 57607
	add	x25, x25, :lo12:.LANCHOR0
	stp	x21, x22, [sp, 32]
	.cfi_offset 22, -40
	.cfi_offset 21, -48
	mov	w22, 36553
	mov	w21, 50349
	stp	x23, x24, [sp, 48]
	.cfi_offset 24, -24
	.cfi_offset 23, -32
	mov	w23, 57186
	mov	w24, 0
	mov	w26, 0
	movk	w23, 0x130, lsl 16
	movk	w22, 0x1579, lsl 16
	movk	w19, 0x5f5, lsl 16
	movk	w21, 0x68c8, lsl 16
	.p2align 3,,7
.L28:
	ldr	w0, [x25]
	mov	w1, 23333
	tbnz	x24, 0, .L29
	madd	w1, w0, w23, w1
	smull	x0, w1, w22
	asr	x0, x0, 55
	sub	w0, w0, w1, asr 31
	msub	w0, w0, w19, w1
	tbz	w0, #31, .L69
	add	w0, w0, w19
.L69:
	smull	x1, w0, w21
	str	w0, [x25]
	asr	w0, w0, 31
	asr	x1, x1, 44
	sub	w0, w0, w1
	add	w5, w0, w26
	mov	w0, 0
	mov	w2, w5
	tbnz	x5, 0, .L32
	.p2align 3,,7
.L33:
	add	w1, w2, w2, lsr 31
	add	w0, w0, 1
	asr	w2, w1, 1
	tbz	x1, 1, .L33
.L32:
	mov	w3, 3
	cmp	w2, 8
	ble	.L44
	.p2align 3,,7
.L34:
	udiv	w1, w2, w3
	msub	w1, w1, w3, w2
	cbnz	w1, .L37
	sdiv	w1, w2, w3
	.p2align 3,,7
.L36:
	mov	w2, w1
	add	w0, w0, 1
	sdiv	w1, w1, w3
	msub	w4, w1, w3, w2
	cbz	w4, .L36
.L37:
	add	w3, w3, 2
	mul	w1, w3, w3
	cmp	w1, w2
	ble	.L34
.L44:
	cmp	w2, 2
	add	w24, w24, 1
	cinc	w0, w0, gt
	add	w0, w5, w0
	negs	w26, w0
	and	w0, w0, 255
	and	w26, w26, 255
	csneg	w26, w0, w26, mi
	mov	w0, w26
	bl	putint
	mov	w0, 10
	bl	putch
	cmp	w20, w24
	bne	.L28
	ldp	x21, x22, [sp, 32]
	.cfi_restore 22
	.cfi_restore 21
	ldp	x23, x24, [sp, 48]
	.cfi_restore 24
	.cfi_restore 23
.L47:
	mov	w0, 76
	bl	_sysy_stoptime
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x25, x26, [sp, 64]
	ldp	x29, x30, [sp], 80
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 25
	.cfi_restore 26
	.cfi_restore 19
	.cfi_restore 20
	.cfi_def_cfa_offset 0
	ret
	.p2align 2,,3
.L29:
	.cfi_def_cfa_offset 80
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
	madd	w0, w0, w23, w1
	smull	x1, w0, w22
	asr	x1, x1, 55
	sub	w1, w1, w0, asr 31
	msub	w1, w1, w19, w0
	tbz	w1, #31, .L70
	add	w1, w1, w19
.L70:
	umull	x0, w1, w21
	mov	w2, 10007
	str	w1, [x25]
	lsr	x0, x0, 44
	msub	w0, w0, w2, w1
	add	w5, w0, w26
	mov	w0, 0
	mov	w2, w5
	tbnz	x5, 0, .L41
	.p2align 3,,7
.L42:
	add	w1, w2, w2, lsr 31
	add	w0, w0, 1
	asr	w2, w1, 1
	tbz	x1, 1, .L42
.L41:
	mov	w3, 3
	cmp	w2, 8
	ble	.L44
	.p2align 3,,7
.L43:
	udiv	w1, w2, w3
	msub	w1, w1, w3, w2
	cbnz	w1, .L46
	sdiv	w1, w2, w3
	.p2align 3,,7
.L45:
	mov	w2, w1
	add	w0, w0, 1
	sdiv	w1, w1, w3
	msub	w4, w1, w3, w2
	cbz	w4, .L45
.L46:
	add	w3, w3, 2
	mul	w1, w3, w3
	cmp	w1, w2
	ble	.L43
	b	.L44
	.cfi_endproc
.LFE3:
	.size	main, .-main
	.global	seed
	.bss
	.align	2
	.set	.LANCHOR0,. + 0
	.type	seed, %object
	.size	seed, 4
seed:
	.zero	4
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
