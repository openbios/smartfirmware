/* zlib glue for the stand-alone ports (see zsolo.c and zlib.mk).
   Include after zlib.h. */

#ifndef __ZSOLO_H_
#define	__ZSOLO_H_

extern voidpf sf_zalloc(voidpf opaque, uInt items, uInt size);
extern void sf_zfree(voidpf opaque, voidpf ptr);

#ifdef Z_SOLO
/* zlib.h leaves this out with Z_SOLO; zsolo.c supplies it */
extern int uncompress(Bytef *dest, uLongf *destLen, const Bytef *source,
		uLong sourceLen);
#endif

#endif /* __ZSOLO_H_ */
