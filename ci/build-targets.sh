#!/bin/sh
# Cross-compile the SmartFirmware ROM ports.  Needs the host tools from
# ci/build-host.sh and the i686-elf, x86_64-elf, m68k-elf and
# arm-none-eabi gcc toolchains.
# usage: ci/build-targets.sh <zlib-source-dir> <imagedir>
set -eu

ZDIR=$(cd "$1" && pwd)
mkdir -p "$2"
IMAGES=$(cd "$2" && pwd)
cd bin/of

build() {
	port=$1; shift
	echo "=== $port: $*"
	(cd $port && make ZDIR="$ZDIR" "$@")
	mkdir -p "$IMAGES/$port"
	for f in "$@"; do cp "$port/$f" "$IMAGES/$port/"; done
}

build i386 of of.rom
build amd64 of of.rom of.upd of.ram of32 of32.ram
build coldfire of of.rom
build edb7312 of of.wig of.ram of.ram2

ls -l "$IMAGES"/*
