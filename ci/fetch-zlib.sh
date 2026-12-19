#!/bin/sh
# Download and unpack the zlib sources that the SmartFirmware ROM ports and
# the cross-compiled host builds need.
# usage: ci/fetch-zlib.sh <directory>	(creates <directory>/zlib-1.3.1)
set -eu

VERSION=1.3.1
SHA256=9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23
URL=https://github.com/madler/zlib/releases/download/v$VERSION/zlib-$VERSION.tar.gz

mkdir -p "$1"
cd "$1"
curl -fsSL -o zlib.tar.gz "$URL"
if command -v sha256sum >/dev/null; then
	sum=$(sha256sum zlib.tar.gz | cut -c1-64)
else
	sum=$(shasum -a 256 zlib.tar.gz | cut -c1-64)
fi
[ "$sum" = "$SHA256" ] || { echo "zlib.tar.gz: bad checksum $sum" >&2; exit 1; }
tar -xzf zlib.tar.gz
rm zlib.tar.gz
echo "zlib $VERSION in $(pwd)/zlib-$VERSION"
