#!/bin/sh
# Test a tree built by ci/build-host.sh or ci/build-cross.sh.
# usage: [RUN="qemu-ppc64 -L /usr/powerpc64-linux-gnu"] ci/test-host.sh <outdir>
#	RUN: prefix to run the built programs with (for cross builds)
#	<outdir>: gets the generated Forth and Fcode, which must be identical
#	on every host (checked by ci/compare.sh)
# Exits non-zero if any test fails.
set -u

RUN=${RUN:-}
mkdir -p "$1"
OUT=$(cd "$1" && pwd)
TOP=$(pwd)
failed=0
fail() { echo "FAIL: $*"; failed=1; }
ok() { echo "ok: $*"; }

# lib/integer
(cd lib/integer && $RUN ./test > "$OUT/integer.out" 2>&1)
if cmp -s "$OUT/integer.out" lib/integer/test.std; then ok "lib/integer test"
else fail "lib/integer test differs from test.std"; fi

# lib/floatc (test6: the C library spells infinity INF or Inf)
cd "$TOP/lib/floatc"
for i in 1 2 3 4 5 6; do
	if [ $i = 2 ]; then $RUN ./test2 < test2.in > "$OUT/float2.out" 2>&1
	else $RUN ./test$i > "$OUT/float$i.out" 2>&1; fi
	if [ $i = 6 ]; then
		tr A-Z a-z < "$OUT/float6.out" > "$OUT/float6.lc"
		tr A-Z a-z < test6.std > "$OUT/float6.std.lc"
		cmp -s "$OUT/float6.lc" "$OUT/float6.std.lc"
	else
		cmp -s "$OUT/float$i.out" test$i.std
	fi && ok "lib/floatc test$i" || fail "lib/floatc test$i differs from test$i.std"
done

# cc and cpp test suite: z01.c and t06.cc are known failures
cd "$TOP/bin/cc/Tests"
ccfail=
for t in *.c; do $RUN ../cctst $t > /dev/null 2>&1 || ccfail="$ccfail $t"; done
for t in mac/*.c; do
	$RUN ../cctst -init ../mac.init $t > /dev/null 2>&1 || ccfail="$ccfail $t"
done
for t in *.cc; do $RUN ../cctst -classes $t > /dev/null 2>&1 || ccfail="$ccfail $t"; done
for t in *.h; do
	$RUN ../cpptst $t 2>&1 | cmp -s $t-good - || ccfail="$ccfail $t"
done
if [ "$ccfail" = " z01.c t06.cc" ]; then ok "cc tests (known failures: z01.c t06.cc)"
else fail "cc tests: failures:$ccfail (expected: z01.c t06.cc)"; fi

# cc-fcode: compile the Fcode drivers
cd "$TOP/bin/of/fcode"
C="$RUN $TOP/bin/cc/cc-fcode"
$C -g -DSTANDALONE fcdisp.c > "$OUT/fcdisp.4th" &&
	ok "cc-fcode fcdisp.c" || fail "cc-fcode fcdisp.c"
$C -g -DVENDOR_ID=\"8086\" -DDEVICE_ID=\"1004\" -DSUBSYSTEM_ID=\"0\" \
	-DSUBSYSTEM_VENDOR_ID=\"0\" -I../fcode if_wx.c > "$OUT/if_wx.4th" &&
	ok "cc-fcode if_wx.c" || fail "cc-fcode if_wx.c"
$C -g -I../fcode if_em.c > "$OUT/if_em.4th" &&
	ok "cc-fcode if_em.c" || fail "cc-fcode if_em.c"

# cc-fcode: these use what it does not support, so it must reject them
cd "$TOP/bin/cc/Tests/fcode"
for t in bad/*.c; do
	$C $t > /dev/null 2> "$OUT/bad.err"
	rc=$?
	# (above 100: killed by a signal)
	if [ $rc -ge 1 ] && [ $rc -le 100 ] &&
			grep -q 'Fcode .*\(not supported\|too long\)' "$OUT/bad.err"
	then ok "cc-fcode rejects $t"
	else fail "cc-fcode does not reject $t"; cat "$OUT/bad.err"; fi
done

# cc-fcode: run compiled code.  Pointers are 32-bit in the generated code,
# so the tests that need them only work if "of" is a 32-bit (ELF) program.
runtests=run
[ "$(head -c 5 "$TOP/bin/of/unix/of" | od -An -tx1 | tr -d ' ')" = 7f454c4601 ] &&
	runtests="run run32"
for t in $runtests; do
	D=; [ $t = run32 ] && D=-DPTR32
	# *.good must be what the same C program prints natively
	${HOSTCC:-cc} -w -DHOSTCC $D -o "$OUT/$t.host" run.c &&
		"$OUT/$t.host" | cmp -s - $t.good &&
		ok "native run.c $D" || fail "native run.c $D differs from $t.good"
	$C -g $D run.c > "$OUT/$t.4th" 2> /dev/null &&
		$RUN "$TOP/bin/of/unix/of" -t "$OUT/$t.4th" "$OUT/$t.fc" \
			< /dev/null > /dev/null 2>&1
	# drop the banner, and the LED status at the end
	$RUN "$TOP/bin/of/unix/of" -f "$OUT/$t.fc" < /dev/null 2>&1 |
		tr -d '\r' | sed '1,3d;/^LED=/d' > "$OUT/$t.out"
	if cmp -s "$OUT/$t.out" $t.good; then ok "cc-fcode run.c $D"
	else fail "cc-fcode run.c $D"; diff $t.good "$OUT/$t.out" | head -20; fi
done

# SOURCE_DATE_EPOCH: used if valid, else an error
echo 'char *d = __DATE__ " " __TIME__;' > "$OUT/date.c"
SOURCE_DATE_EPOCH=0 $C "$OUT/date.c" | grep -q 'Jan  1 1970  0:00:00' &&
	ok "SOURCE_DATE_EPOCH" || fail "SOURCE_DATE_EPOCH"
for d in junk 12x -1 99999999999999999999; do
	SOURCE_DATE_EPOCH=$d $C "$OUT/date.c" > /dev/null 2>&1
	[ $? = 1 ] && ok "bad SOURCE_DATE_EPOCH $d" ||
		fail "bad SOURCE_DATE_EPOCH $d"
done

# SmartFirmware host version: Forth tests, tokenizer, Fcode interpreter
cd "$TOP/bin/of"
OF="$RUN ./unix/of"
$OF -f test-forth < /dev/null > "$OUT/test-forth.out" 2>&1 &&
	ok "of -f test-forth" || fail "of -f test-forth"
for n in fcdisp if_wx if_em; do
	$OF -t "$OUT/$n.4th" "$OUT/$n.fc" < /dev/null > /dev/null 2>&1 &&
		[ -s "$OUT/$n.fc" ] && ok "of -t $n.4th" || fail "of -t $n.4th"
done
$OF -t test-fcode "$OUT/test-fcode.fc" < /dev/null > /dev/null 2>&1 &&
	[ -s "$OUT/test-fcode.fc" ] && ok "of -t test-fcode" || fail "of -t test-fcode"
$OF -f "$OUT/test-fcode.fc" < /dev/null > "$OUT/test-fcode.run" 2>&1 &&
	ok "of -f test-fcode.fc" || fail "of -f test-fcode.fc"

[ $failed = 0 ] && echo "all tests passed" || echo "some tests FAILED"
exit $failed
