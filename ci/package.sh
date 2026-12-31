#!/bin/sh
# Package cc-fcode, SmartFirmware's host version ("of") and the sample
# drivers with the Forth and Fcode generated from them.
# usage: [RUN="qemu-ppc64 -L ..."] ci/package.sh <name> <outdir>
#	<name>: the host, e.g. linux-x86_64
#	<outdir>: the output of ci/test-host.sh
# Creates cc-fcode-<name>.tar.gz, and checks that its Makefile generates the
# same files again (which needs the same SOURCE_DATE_EPOCH, if any).
set -eu

NAME=cc-fcode-$1
OUT=$2
RUN=${RUN:-}
TOP=$(pwd)

TMP=$(mktemp -d)
PKG=$TMP/$NAME
EX=$PKG/examples
mkdir -p "$PKG/bin" "$EX"

cp bin/cc/cc-fcode bin/of/unix/of "$PKG/bin/"
cp COPYRIGHT bin/cc/README-Fcode "$PKG/"
(cd bin/of/fcode && cp fcdisp.c if_wx.c if_em.c ps2kbd.c \
	fcode.h fcpci.h fclib.h eeprom.h "$EX/")
cp bin/of/test-fcode ci/package/Makefile "$EX/"

# generated files last, so that make considers them up to date
for f in fcdisp if_wx if_em; do cp "$OUT/$f.4th" "$EX/"; done
for f in fcdisp if_wx if_em test-fcode; do cp "$OUT/$f.fc" "$EX/"; done
cp "$OUT/test-fcode.run" "$EX/"

{
	cat ci/package/README.txt
	echo
	case $1 in
	macos*)
		echo 'If macOS refuses to run the programs because they were downloaded:'
		echo '    xattr -d com.apple.quarantine bin/*'
		;;
	linux*)
		echo 'The programs need these shared libraries:'
		for b in cc-fcode of; do
			${OBJDUMP:-objdump} -p "$PKG/bin/$b" | awk -v b=$b '
				/NEEDED/ { l = l " " $2 }
				/GLIBC_[0-9.]*$/ {
					sub(/.*GLIBC_/, ""); split($0, v, ".")
					if (v[1] * 1000 + v[2] > m) {
						m = v[1] * 1000 + v[2]; g = $0
					}
				}
				END { print "    " b ":" l " (glibc " g " or newer)" }'
		done
		;;
	esac
	echo
	echo "Source code: ${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-openbios/smartfirmware}"
	[ -z "${GITHUB_SHA:-}" ] || echo "Commit: $GITHUB_SHA"
} > "$PKG/README.txt"

(cd "$TMP" && tar -czf "$TOP/$NAME.tar.gz" "$NAME")

# unpack it and rebuild the examples
mkdir "$TMP/check"
cd "$TMP/check"
tar -xzf "$TOP/$NAME.tar.gz"
cd "$NAME/examples"
make clean > /dev/null
make CCFCODE="$RUN ../bin/cc-fcode" OF="$RUN ../bin/of" > ../make.log 2>&1 ||
	{ cat ../make.log; exit 1; }
for f in fcdisp.4th if_wx.4th if_em.4th \
		fcdisp.fc if_wx.fc if_em.fc test-fcode.fc; do
	cmp "$f" "$EX/$f" || { echo "FAIL: rebuilt $f differs"; exit 1; }
done
cd "$TOP"
rm -rf "${TMP:?}"
echo "ok: $NAME.tar.gz"
