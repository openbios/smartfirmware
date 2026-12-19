#!/bin/sh
# Cross-compile the CodeGen tools and libraries and SmartFirmware's host
# version (console-only) for another Linux, to run them under qemu-user.
# usage: ci/build-cross.sh <triple> <zlib-source-dir>
#	e.g. ci/build-cross.sh powerpc64-linux-gnu /tmp/zlib-1.3.1
# needs g++-<triple> and a native g++ (ccgen runs during the build)
set -eu

T=$1
ZSRC=$2
CXX=$T-g++
CC=$T-gcc
TOP=$(pwd)
ZINST=$TOP/ci-zlib-$T

# ccgen generates sources during the build, so it stays a native program
(cd bin/ccgen && make ccgen)
CCGEN=$TOP/bin/ccgen/ccgen

(cd lib/cgt && make CXX=$CXX CCGEN=$CCGEN all)
# ("make test" also runs the test program, which cannot work here)
(cd lib/integer && make CXX=$CXX libinteger.a test.o &&
	{ make CXX=$CXX test || [ -x test ]; })
(cd lib/floatc && make CXX=$CXX libfloat.a test1 test2 test3 test4 test5 test6)
(cd bin/wacco && make CXX=$CXX CC=$CC wacco)
(cd bin/cc && make CXX=$CXX cc-fcode cctst cpptst)

# zlib for the target, then SmartFirmware's host version without X11
(cd "$ZSRC" && CC=$CC ./configure --static --prefix="$ZINST" && make install)
cd bin/of/unix
OPTS=$(sed -n 's/^OPTS= //p' Makefile | sed 's/-DSTANDALONE_GUI //')
make CC=$CC SIZE=$T-size OPTS="$OPTS" X11= EXTRA=-I"$ZINST/include" \
	LIBS="-L$ZINST/lib -lz"
