/*  Copyright (c) 1992-2005 CodeGen, Inc.  All rights reserved.
 *
 *  Redistribution and use in source and binary forms, with or without
 *  modification, are permitted provided that the following conditions
 *  are met:
 *  1. Redistributions of source code must retain the above copyright
 *     notice, this list of conditions and the following disclaimer.
 *  2. Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in the
 *     documentation and/or other materials provided with the distribution.
 *  3. Redistributions in any form must be accompanied by information on
 *     how to obtain complete source code for the CodeGen software and any
 *     accompanying software that uses the CodeGen software.  The source code
 *     must either be included in the distribution or be available for no
 *     more than the cost of distribution plus a nominal fee, and must be
 *     freely redistributable under reasonable conditions.  For an
 *     executable file, complete source code means the source code for all
 *     modules it contains.  It does not include source code for modules or
 *     files that typically accompany the major components of the operating
 *     system on which the executable file runs.  It does not include
 *     source code generated as output by a CodeGen compiler.
 *
 *  THIS SOFTWARE IS PROVIDED BY CODEGEN AS IS AND ANY EXPRESS OR IMPLIED
 *  WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
 *  OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
 *  IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT,
 *  INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
 *  NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 *  DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 *  THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 *  (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
 *  THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 *
 *  (Commercial source/binary licensing and support is also available.
 *   Please contact CodeGen for details. http://www.codegen.com/)
 */

/* (c) Copyright 1996,1998,2000 by CodeGen, Inc.  All Rights Reserved.
 * Some code cribbed from OpenBSD i386 biosboot.S to setup flat 32-bit mode.
 *
 * CPU reset code at the very top of the ROM: switch to flat 32-bit
 * protected mode and jump to the 32-bit start.S code (_start) at STARTADDR.
 * This was as86 source; it is now GNU as (AT&T syntax) and assembles to
 * the same bytes.  The image covers BASE..0xFFFFFFFA and is appended to
 * the end of the ROM image (see the Makefile).  Nothing here is
 * relocated: label addresses are computed as BASE + offset.
 */

#define BASE		0xFFFFFF00	/* where the first byte ends up */
#define STARTADDR	0xFFFF7000	/* start of the 32-bit C image */
#define ABS(label)	(BASE + ((label) - gtab))

	.text
	.code16

/* global segment table */
gtab:
						/* segment 0x00 : null */
	.long	0, 0
						/* segment 0x08 : flat code */
	.word	0xFFFF				/* lolimit */
	.word	0				/* lobase */
	.byte	0				/* midbase */
	.byte	31 | 0 | 0x80			/* RWXAC, dpl = 0, present */
	.byte	0xf | 0 | 0x40 | 0x80		/* hilimit, xx, 32bit, 4k granularity */
	.byte	0				/* hibase */
						/* segment 0x10 : flat data */
	.word	0xFFFF				/* lolimit */
	.word	0				/* lobase */
	.byte	0				/* midbase */
	.byte	19 | 0 | 0x80			/* RWA, dpl = 0, present */
	.byte	0xf | 0 | 0x40 | 0x80		/* hilimit, xx, 32bit, 4k granularity */
	.byte	0				/* hibase */
						/* segment 0x18 : null */
	.long	0, 0

Gdtr:
	.word	4 * 8 - 1
	.long	ABS(gtab)


/* hard reset - the cpureset vector (below) jumps here to start things off */
reset:
	/* needed for some processors? */
	nop
	nop
	nop

	/* disable all interrupts */
	cli
	cld

	/* invalidate the TLB */
	xorl	%eax, %eax
	movl	%eax, %cr3

	/* invalidate cache and make sure it is turned off */
	invd
	movl	%cr0, %eax
	orl	$0x60000000, %eax
	movl	%eax, %cr0

	/* init segment regs to point to CS for now (no RAM yet)
	   (leave ss pointing to low-RAM) */
	movw	%cs, %bx
	movw	%bx, %ds
	xorw	%bx, %bx
	movw	%bx, %es
	movw	%ax, %fs
	movw	%dx, %gs

	/* load the gdtr.  We run in real mode with CS = DS = 0xF000 here
	   (the top 64k of the ROM, as aliased below 1MB), so the operand
	   must be the 16-bit offset of Gdtr in that segment.  (as86 encoded
	   "lgdt [Gdtr]" with the 32-bit address 0xFFFFFF20, which exceeds
	   the 64k real-mode segment limit and does not load our GDT.)
	   data32 makes lgdt load all 32 bits of the GDT base. */
	lgdtl	(ABS(Gdtr) & 0xFFFF)

	/* set the PE bit of CR0 */
	movl	%cr0, %eax
	orl	$0x01, %eax			/* CR0 PE */
	movl	%eax, %cr0

	/* intersegment jump to flush the pipeline and reload CS */
	ljmpl	$0x8, $ABS(mode32)


/* running in 32-bit flat memory-space - init stuff before jumping to C */
	.code32
mode32:
	/* set up ds, ss, es, etc */
	movl	$0x10, %eax
	movw	%ax, %ds
	movw	%ax, %ss
	movw	%ax, %es
	movw	%ax, %fs
	movw	%ax, %gs

	/* set up our stack at the top of DOS mem (640k) */
	movl	$0x0A0000, %esp

	ljmp	$0x8, $STARTADDR		/* 32-bit start.S code (_start) */


/* reset vector must end up at 0xFFFFFFF0 (0xF000:FFF0) phys addr */
	.org	0xF0
cpureset:
	.code16
	ljmp	$0xF000, $(ABS(reset) & 0xFFFF)
	nop
	nop
	nop

	nop
	nop
	nop
