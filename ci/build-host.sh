#!/bin/sh
# Build the CodeGen tools and libraries and SmartFirmware's host version.
# usage: ci/build-host.sh [console]
#	console: build bin/of/unix without the X11 GUI (no X11 headers needed)
set -eu

./makeworld.sh

for b in bin/ccgen/ccgen bin/wacco/wacco bin/cc/cc-fcode bin/cc/cctst \
		bin/cc/cpptst lib/integer/test; do
	[ -x "$b" ] || { echo "missing $b" >&2; exit 1; }
done

cd bin/of/unix
if [ "${1:-}" = console ]; then
	OPTS=$(sed -n 's/^OPTS= //p' Makefile | sed 's/-DSTANDALONE_GUI //')
	make OPTS="$OPTS" X11= LIBS=-lz
else
	make
fi

cd ../misc
make
