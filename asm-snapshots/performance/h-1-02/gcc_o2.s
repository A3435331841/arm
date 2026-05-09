	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	fun
	.type	fun, %function
fun:
.LFB0:
	.cfi_startproc
	mov	w2, w0
	cmp	w0, 1
	beq	.L7
	adrp	x0, .LANCHOR0
	add	w1, w1, 1
	ldr	w4, [x0, #:lo12:.LANCHOR0]
	b	.L3
	.p2align 2,,3
.L13:
	asr	w2, w3, 1
	mov	w0, w1
.L5:
	add	w1, w1, 1
	cmp	w2, 1
	beq	.L1
.L3:
	add	w3, w2, w2, lsr 31
	add	w0, w2, w2, lsl 1
	tbz	x2, 0, .L13
	lsl	w2, w2, 2
	cmp	w0, w4
	bge	.L6
	add	w2, w0, 1
	mov	w0, w1
	add	w1, w1, 1
	cmp	w2, 1
	bne	.L3
.L1:
	ret
	.p2align 2,,3
.L6:
	cmp	w4, w2
	ble	.L8
	mov	w0, w1
	add	w2, w2, 1
	b	.L5
	.p2align 2,,3
.L8:
	mov	w0, 7
	ret
.L7:
	mov	w0, w1
	ret
	.cfi_endproc
.LFE0:
	.size	fun, .-fun
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB1:
	.cfi_startproc
	stp	x29, x30, [sp, -32]!
	.cfi_def_cfa_offset 32
	.cfi_offset 29, -32
	.cfi_offset 30, -24
	mov	x29, sp
	str	x19, [sp, 16]
	.cfi_offset 19, -16
	bl	getint
	mov	w1, w0
	adrp	x19, .LANCHOR0
	mov	w0, 23
	str	w1, [x19, #:lo12:.LANCHOR0]
	bl	_sysy_starttime
	ldr	w3, [x19, #:lo12:.LANCHOR0]
	cmp	w3, 0
	ble	.L23
	mov	w6, 12185
	mov	w5, 51719
	add	w7, w3, 1
	mov	w19, 0
	mov	w4, 1
	mov	w2, 0
	movk	w6, 0x44b8, lsl 16
	movk	w5, 0x3b9a, lsl 16
	.p2align 3,,7
.L16:
	add	w2, w19, w2
	add	w4, w4, 1
	smull	x19, w2, w6
	asr	x19, x19, 60
	sub	w19, w19, w2, asr 31
	msub	w19, w19, w5, w2
	cmp	w4, w7
	beq	.L15
.L25:
	mov	w0, w4
	mov	w1, 1
	add	w2, w0, w0, lsl 1
	tbnz	x0, 0, .L17
	.p2align 3,,7
.L30:
	asr	w0, w0, 1
	mov	w2, w1
	cmp	w0, 1
	beq	.L16
	add	w1, w1, 1
.L31:
	add	w2, w0, w0, lsl 1
	tbz	x0, 0, .L30
.L17:
	lsl	w0, w0, 2
	cmp	w2, w3
	bge	.L20
	add	w0, w2, 1
	add	w1, w1, 1
	b	.L31
	.p2align 2,,3
.L20:
	cmp	w0, w3
	bge	.L24
	add	w0, w0, 1
	add	w1, w1, 1
	b	.L31
	.p2align 2,,3
.L24:
	mov	w2, 7
	add	w2, w19, w2
	add	w4, w4, 1
	smull	x19, w2, w6
	asr	x19, x19, 60
	sub	w19, w19, w2, asr 31
	msub	w19, w19, w5, w2
	cmp	w4, w7
	bne	.L25
.L15:
	mov	w0, 28
	bl	_sysy_stoptime
	mov	w0, w19
	bl	putint
	mov	w0, 0
	ldr	x19, [sp, 16]
	ldp	x29, x30, [sp], 32
	.cfi_remember_state
	.cfi_restore 30
	.cfi_restore 29
	.cfi_restore 19
	.cfi_def_cfa_offset 0
	ret
.L23:
	.cfi_restore_state
	mov	w19, 0
	b	.L15
	.cfi_endproc
.LFE1:
	.size	main, .-main
	.global	lim
	.bss
	.align	2
	.set	.LANCHOR0,. + 0
	.type	lim, %object
	.size	lim, 4
lim:
	.zero	4
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
