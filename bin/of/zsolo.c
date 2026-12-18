/* Glue for zlib built with Z_SOLO (see zlib.mk), which leaves out
   everything that needs a C library: give zlib SmartFirmware's
   calloc()/free(), and supply uncompress().  This file uses zlib's own
   type names, so it does not include defs.h. */

#include "stdlib.h"
#include "zlib.h"
#include "zsolo.h"

voidpf
sf_zalloc(voidpf opaque, uInt items, uInt size)
{
	(void)opaque;
	return calloc(items, size);
}

void
sf_zfree(voidpf opaque, voidpf ptr)
{
	(void)opaque;
	free(ptr);
}

#ifdef Z_SOLO
/* zlib's uncompress(): inflate a zlib-format buffer in a single call */
int
uncompress(Bytef *dest, uLongf *destLen, const Bytef *source, uLong sourceLen)
{
	z_stream stream;
	int err;

	stream.next_in = (z_const Bytef *)source;
	stream.avail_in = (uInt)sourceLen;
	stream.next_out = dest;
	stream.avail_out = (uInt)*destLen;
	stream.zalloc = sf_zalloc;
	stream.zfree = sf_zfree;
	stream.opaque = Z_NULL;

	err = inflateInit(&stream);

	if (err != Z_OK)
		return err;

	err = inflate(&stream, Z_FINISH);
	*destLen = stream.total_out;
	inflateEnd(&stream);

	if (err == Z_STREAM_END)
		return Z_OK;

	if (err == Z_NEED_DICT || (err == Z_BUF_ERROR && stream.avail_in == 0))
		return Z_DATA_ERROR;

	return (err == Z_OK) ? Z_BUF_ERROR : err;
}
#endif
