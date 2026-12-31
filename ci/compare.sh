#!/bin/sh
# Check that every host generated the same Forth and Fcode.
# usage: ci/compare.sh <dir>...
#	one directory per host: the examples in its package (ci/package.sh)
#	or the output of ci/test-host.sh
set -u

FILES="fcdisp.4th if_wx.4th if_em.4th fcdisp.fc if_wx.fc if_em.fc
	test-fcode.fc test-fcode.run"

sum() {
	if command -v sha256sum >/dev/null; then sha256sum < "$1" | cut -c1-16
	else shasum -a 256 < "$1" | cut -c1-16; fi
}

failed=0
for f in $FILES; do
	ref=
	for d in "$@"; do
		if [ ! -f "$d/$f" ]; then
			echo "FAIL: $d/$f missing"; failed=1; continue
		fi
		s=$(sum "$d/$f")
		printf '%-16s %s  %s\n' "$f" "$s" "$d"
		if [ -z "$ref" ]; then ref=$d
		elif ! cmp -s "$ref/$f" "$d/$f"; then
			echo "FAIL: $d/$f differs from $ref/$f"; failed=1
		fi
	done
done

[ $failed = 0 ] && echo "all hosts generated identical output" ||
	echo "hosts generated DIFFERENT output"
exit $failed
