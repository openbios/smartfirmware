#
# zlib for the stand-alone (ROM) ports, included by their Makefiles.
#
# ZDIR must name a directory holding zlib 1.2 or later sources: unpack
# zlib there (or make "zlib" a symlink to it), or set ZDIR on the make
# command line.  Only the inflate side is built, with Z_SOLO so that zlib
# needs nothing from a C library: SmartFirmware hands it calloc() and
# free() (see zsolo.c) and supplies the uncompress() that Z_SOLO leaves out.
# NO_GZIP keeps zlib's crc32() out of the link, as some ports have their own.
#
ZDIR ?= zlib
ZOBJDIR = zlib-obj
ZLIB = $(ZOBJDIR)/libz.a
ZFLAGS = -DZ_SOLO -DNO_GZIP -I$(ZDIR)
ZOBJS = $(ZOBJDIR)/adler32.o $(ZOBJDIR)/inflate.o $(ZOBJDIR)/inftrees.o \
	$(ZOBJDIR)/inffast.o $(ZOBJDIR)/zutil.o
AR ?= ar

$(ZLIB): $(ZOBJS)
	rm -f $@
	$(AR) rc $@ $(ZOBJS)

$(ZOBJDIR)/%.o: $(ZDIR)/%.c
	@test -f $(ZDIR)/zlib.h || { echo "zlib sources not found in $(ZDIR) (set ZDIR)" >&2; exit 1; }
	@mkdir -p $(ZOBJDIR)
	$(CC) $(ZARCH) -O2 $(ZFLAGS) -c $< -o $@

zsolo.o: ../zsolo.c
	$(CC) $(CFLAGS) $(ZFLAGS) -c ../zsolo.c

zlib-clean:
	rm -rf $(ZOBJDIR)
