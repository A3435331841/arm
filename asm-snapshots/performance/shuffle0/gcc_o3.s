	.arch armv8-a
	.file	"gcc_input.c"
	.text
	.align	2
	.p2align 4,,11
	.global	hash
	.type	hash, %function
hash:
.LFB0:
	.cfi_startproc
	adrp	x1, .LANCHOR0
	ldr	w1, [x1, #:lo12:.LANCHOR0]
	sdiv	w2, w0, w1
	msub	w0, w2, w1, w0
	ret
	.cfi_endproc
.LFE0:
	.size	hash, .-hash
	.align	2
	.p2align 4,,11
	.global	insert
	.type	insert, %function
insert:
.LFB1:
	.cfi_startproc
	adrp	x8, .LANCHOR0
	mov	w4, w0
	adrp	x10, head
	add	x6, x10, :lo12:head
	ldr	w0, [x8, #:lo12:.LANCHOR0]
	add	x3, x8, :lo12:.LANCHOR0
	adrp	x5, key
	add	x5, x5, :lo12:key
	ldr	w9, [x3, 4]
	sdiv	w7, w4, w0
	add	w9, w9, 1
	msub	w7, w7, w0, w4
	sxtw	x7, w7
	ldr	w0, [x6, x7, lsl 2]
	mov	w2, w0
	cbz	w0, .L10
	adrp	x6, next
	add	x6, x6, :lo12:next
	.p2align 3,,7
.L4:
	sxtw	x2, w2
	ldr	w3, [x5, x2, lsl 2]
	cmp	w3, w4
	beq	.L11
	ldr	w2, [x6, x2, lsl 2]
	cbnz	w2, .L4
	sxtw	x2, w9
	add	x8, x8, :lo12:.LANCHOR0
	add	x10, x10, :lo12:head
	adrp	x11, value
	adrp	x3, nextvalue
	add	x11, x11, :lo12:value
	add	x3, x3, :lo12:nextvalue
	str	w0, [x6, x2, lsl 2]
	mov	w0, 0
	str	w9, [x10, x7, lsl 2]
	str	w4, [x5, x2, lsl 2]
	str	w1, [x11, x2, lsl 2]
	str	wzr, [x3, x2, lsl 2]
	str	w9, [x8, 4]
	ret
	.p2align 2,,3
.L10:
	sxtw	x2, w9
	adrp	x11, value
	adrp	x10, next
	add	x11, x11, :lo12:value
	add	x10, x10, :lo12:next
	adrp	x8, nextvalue
	add	x8, x8, :lo12:nextvalue
	str	w9, [x6, x7, lsl 2]
	str	w4, [x5, x2, lsl 2]
	str	w1, [x11, x2, lsl 2]
	str	wzr, [x10, x2, lsl 2]
	str	wzr, [x8, x2, lsl 2]
	str	w9, [x3, 4]
	ret
	.p2align 2,,3
.L11:
	adrp	x3, nextvalue
	add	x3, x3, :lo12:nextvalue
	sxtw	x5, w9
	add	x8, x8, :lo12:.LANCHOR0
	adrp	x4, value
	add	x4, x4, :lo12:value
	ldr	w6, [x3, x2, lsl 2]
	mov	w0, 1
	str	w6, [x3, x5, lsl 2]
	str	w9, [x3, x2, lsl 2]
	str	w1, [x4, x5, lsl 2]
	str	w9, [x8, 4]
	ret
	.cfi_endproc
.LFE1:
	.size	insert, .-insert
	.align	2
	.p2align 4,,11
	.global	reduce
	.type	reduce, %function
reduce:
.LFB2:
	.cfi_startproc
	adrp	x1, .LANCHOR0
	mov	w3, w0
	adrp	x0, head
	add	x0, x0, :lo12:head
	ldr	w2, [x1, #:lo12:.LANCHOR0]
	sdiv	w1, w3, w2
	msub	w1, w1, w2, w3
	ldr	w0, [x0, w1, sxtw 2]
	cbz	w0, .L12
	adrp	x4, key
	adrp	x5, next
	add	x4, x4, :lo12:key
	add	x5, x5, :lo12:next
	b	.L17
	.p2align 2,,3
.L14:
	ldr	w0, [x5, x1, lsl 2]
	cbz	w0, .L12
.L17:
	sxtw	x1, w0
	ldr	w2, [x4, x1, lsl 2]
	cmp	w2, w3
	bne	.L14
	adrp	x5, value
	adrp	x4, nextvalue
	add	x5, x5, :lo12:value
	add	x4, x4, :lo12:nextvalue
	mov	w2, 0
	.p2align 3,,7
.L15:
	ldr	w0, [x4, x1, lsl 2]
	ldr	w1, [x5, x1, lsl 2]
	add	w2, w2, w1
	sxtw	x1, w0
	cbnz	w0, .L15
	lsl	w1, w2, 1
	cmp	w3, 101
	add	w2, w1, w2
	csel	w0, w2, w1, lt
.L12:
	ret
	.cfi_endproc
.LFE2:
	.size	reduce, .-reduce
	.section	.text.startup,"ax",@progbits
	.align	2
	.p2align 4,,11
	.global	main
	.type	main, %function
main:
.LFB3:
	.cfi_startproc
	stp	x29, x30, [sp, -64]!
	.cfi_def_cfa_offset 64
	.cfi_offset 29, -64
	.cfi_offset 30, -56
	mov	x29, sp
	stp	x23, x24, [sp, 48]
	.cfi_offset 23, -16
	.cfi_offset 24, -8
	adrp	x24, .LANCHOR0
	adrp	x23, requests
	stp	x19, x20, [sp, 16]
	stp	x21, x22, [sp, 32]
	.cfi_offset 19, -48
	.cfi_offset 20, -40
	.cfi_offset 21, -32
	.cfi_offset 22, -24
	bl	getint
	adrp	x21, keys
	add	x21, x21, :lo12:keys
	str	w0, [x24, #:lo12:.LANCHOR0]
	adrp	x22, values
	mov	x0, x21
	add	x22, x22, :lo12:values
	bl	getarray
	mov	w20, w0
	mov	x0, x22
	bl	getarray
	add	x0, x23, :lo12:requests
	bl	getarray
	mov	w19, w0
	mov	w0, 81
	bl	_sysy_starttime
	cmp	w20, 0
	ble	.L25
	mov	x12, 0
	.p2align 3,,7
.L26:
	ldr	w1, [x22, x12, lsl 2]
	ldr	w0, [x21, x12, lsl 2]
	add	x12, x12, 1
	bl	insert
	cmp	w20, w12
	bgt	.L26
.L25:
	adrp	x20, ans
	cmp	w19, 0
	ble	.L27
	ldr	w10, [x24, #:lo12:.LANCHOR0]
	adrp	x13, head
	adrp	x20, ans
	adrp	x6, key
	adrp	x0, next
	adrp	x9, value
	adrp	x8, nextvalue
	add	x12, x23, :lo12:requests
	add	x13, x13, :lo12:head
	add	x1, x20, :lo12:ans
	add	x6, x6, :lo12:key
	add	x0, x0, :lo12:next
	add	x9, x9, :lo12:value
	add	x8, x8, :lo12:nextvalue
	mov	x7, 0
	.p2align 3,,7
.L33:
	ldr	w4, [x12, x7, lsl 2]
	lsl	x11, x7, 2
	sdiv	w2, w4, w10
	msub	w2, w2, w10, w4
	ldr	w2, [x13, w2, sxtw 2]
	cbnz	w2, .L32
	b	.L28
	.p2align 2,,3
.L29:
	ldr	w2, [x0, x3, lsl 2]
	cbz	w2, .L28
.L32:
	sxtw	x3, w2
	ldr	w2, [x6, x3, lsl 2]
	cmp	w4, w2
	bne	.L29
	mov	w5, 0
	.p2align 3,,7
.L30:
	ldr	w2, [x8, x3, lsl 2]
	ldr	w3, [x9, x3, lsl 2]
	add	w5, w5, w3
	sxtw	x3, w2
	cbnz	w2, .L30
	lsl	w2, w5, 1
	cmp	w4, 101
	add	w5, w2, w5
	csel	w2, w5, w2, lt
.L28:
	add	x7, x7, 1
	str	w2, [x1, x11]
	cmp	w19, w7
	bgt	.L33
.L27:
	mov	w0, 93
	bl	_sysy_stoptime
	add	x1, x20, :lo12:ans
	mov	w0, w19
	bl	putarray
	mov	w0, 0
	ldp	x19, x20, [sp, 16]
	ldp	x21, x22, [sp, 32]
	ldp	x23, x24, [sp, 48]
	ldp	x29, x30, [sp], 64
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
	.cfi_endproc
.LFE3:
	.size	main, .-main
	.global	ans
	.global	requests
	.global	values
	.global	keys
	.global	cnt
	.global	value
	.global	key
	.global	nextvalue
	.global	next
	.global	head
	.global	bucket
	.global	hashmod
	.bss
	.align	4
	.set	.LANCHOR0,. + 0
	.type	hashmod, %object
	.size	hashmod, 4
hashmod:
	.zero	4
	.type	cnt, %object
	.size	cnt, 4
cnt:
	.zero	4
	.zero	8
	.type	ans, %object
	.size	ans, 40000000
ans:
	.zero	40000000
	.type	requests, %object
	.size	requests, 40000000
requests:
	.zero	40000000
	.type	values, %object
	.size	values, 40000000
values:
	.zero	40000000
	.type	keys, %object
	.size	keys, 40000000
keys:
	.zero	40000000
	.type	value, %object
	.size	value, 40000000
value:
	.zero	40000000
	.type	key, %object
	.size	key, 40000000
key:
	.zero	40000000
	.type	nextvalue, %object
	.size	nextvalue, 40000000
nextvalue:
	.zero	40000000
	.type	next, %object
	.size	next, 40000000
next:
	.zero	40000000
	.type	head, %object
	.size	head, 40000000
head:
	.zero	40000000
	.type	bucket, %object
	.size	bucket, 40000000
bucket:
	.zero	40000000
	.ident	"GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0"
	.section	.note.GNU-stack,"",@progbits
