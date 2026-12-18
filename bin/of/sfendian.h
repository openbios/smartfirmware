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

#ifndef __SFENDIAN_H_
#define __SFENDIAN_H_

/* Byte order of the machine SmartFirmware is compiled for.  Exactly one of
   SF_LITTLE_ENDIAN and SF_BIG_ENDIAN is defined.  A port may force one of
   them in its machdep.h or Makefile; otherwise the compiler is asked.

   Do not test LITTLE_ENDIAN or BIG_ENDIAN instead: BSD, macOS and glibc
   system headers define both, as the constants 1234 and 4321, on every
   host, whatever its byte order. */

#if defined(SF_LITTLE_ENDIAN) && defined(SF_BIG_ENDIAN)
#  error Only one of SF_LITTLE_ENDIAN and SF_BIG_ENDIAN may be defined.
#endif

#if !defined(SF_LITTLE_ENDIAN) && !defined(SF_BIG_ENDIAN)
#  if defined(__BYTE_ORDER__) && defined(__ORDER_LITTLE_ENDIAN__) && \
	defined(__ORDER_BIG_ENDIAN__)
#    if __BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__
#      define SF_LITTLE_ENDIAN
#    elif __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
#      define SF_BIG_ENDIAN
#    else
#      error Unsupported byte order: define SF_LITTLE_ENDIAN or SF_BIG_ENDIAN.
#    endif
#  elif defined(i386) || defined(__i386__) || defined(__x86_64__) || \
	defined(__amd64__) || defined(_M_IX86) || defined(_M_X64) || \
	defined(__ARMEL__) || defined(__AARCH64EL__) || defined(__MIPSEL__) || \
	((defined(mips) || defined(__mips__)) && defined(__OpenBSD__))
#    define SF_LITTLE_ENDIAN
#  elif defined(__m68k__) || defined(mc68000) || defined(__mcoldfire__) || \
	defined(__powerpc__) || defined(__ppc__) || defined(__POWERPC__) || \
	defined(__sparc__) || defined(sparc) || defined(__ARMEB__) || \
	defined(__AARCH64EB__) || defined(__MIPSEB__)
#    define SF_BIG_ENDIAN
#  else
#    error Unknown byte order: define SF_LITTLE_ENDIAN or SF_BIG_ENDIAN.
#  endif
#endif

#endif /* __SFENDIAN_H_ */
