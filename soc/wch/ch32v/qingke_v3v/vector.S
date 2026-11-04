/*
 * Copyright (c) 2026 Bert Outtier
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include <zephyr/toolchain.h>

#ifndef CONFIG_VECTOR_TABLE_SIZE
#error "VECTOR_TABLE_SIZE must be defined"
#endif

/* Exports */
GTEXT(__start)

/* Imports */
GTEXT(__initialize)

SECTION_FUNC(vectors, ivt)
	.option norvc
	/* Reset entry in vector slot 0, matching the WCH startup layout. */
	j       __start
	.rept   CONFIG_VECTOR_TABLE_SIZE
	.word	_isr_wrapper
	.endr

SECTION_FUNC(vectors, __start)
	/*
	 * Core set-up done by the WCH CH32V4x7 startup code before main():
	 * clear bit 8 of CSR 0x805 and enable instruction prefetch (CSR 0xBC0).
	 * Interrupt nesting / hardware stacking (INTSYSCR, CSR 0x804) is left
	 * disabled because Zephyr saves the context in software.
	 */
	li	t0, 0x100
	csrc	0x805, t0
	li	t0, 0x21
	csrw	0xbc0, t0

	/* Vector table mode, absolute handler addresses. */
	la	a0, ivt
	ori	a0, a0, 3
	csrw	mtvec, a0
	j	__initialize
