#!/bin/sh
#
# Build the CodeGen tools and libraries in place:
#	./makeworld.sh			build everything (make all)
#	./makeworld.sh export		build, then install under $CGTDIR
#	./makeworld.sh clean		remove build products
#
# CGTDIR is the install prefix used by "export" (default /cgt).  Nothing
# needs to be installed to build: cc-fcode links the libraries in this tree.
# SmartFirmware itself is built separately (see README).

set -e
set -x

CMD="all"
[ -n "$1" ] && CMD="$*"

CGT=`pwd`
export CGT

CGTDIR="${CGTDIR:-/cgt}"
export CGTDIR

MAKE="${MAKE:-make}"

case "$CMD" in
export*)
    mkdir -p "$CGTDIR/bin" "$CGTDIR/lib" "$CGTDIR/include"
    ;;
esac

# Libraries that assume 32-bit pointers or an old Unix memory layout
# (malloc replacements and AOA's garbage collector); nothing else needs
# them, so a failure is not fatal.
SKIPPED=
optional() {
    (cd "$1"; $MAKE CGTDIR="$CGTDIR" $CMD) || {
	echo "makeworld: WARNING: $1 failed to build (32-bit only?)" >&2
	SKIPPED="$SKIPPED $1"
    }
}

(cd bin/ccgen; $MAKE CGTDIR="$CGTDIR" $CMD)
(cd lib/cgt; $MAKE CGTDIR="$CGTDIR" $CMD)
(cd lib/integer; $MAKE CGTDIR="$CGTDIR" $CMD)
(cd lib/floatc; $MAKE CGTDIR="$CGTDIR" $CMD)
(cd bin/wacco; $MAKE CGTDIR="$CGTDIR" $CMD)
(cd bin/cc; $MAKE CGTDIR="$CGTDIR" $CMD)

optional lib/fmalloc
optional lib/aoa
optional lib/wfmalloc
optional lib/gcmalloc
optional lib/wgmalloc

# (cd lib/sym; $MAKE $CMD)
# (cd lib/clib; $MAKE $CMD)
# (cd lib/edit; $MAKE $CMD)

set +x
echo
echo "makeworld: $CMD done."
if [ -n "$SKIPPED" ]; then
    echo "makeworld: these optional libraries do not build on this host and"
    echo "were skipped (nothing else needs them):$SKIPPED"
fi
