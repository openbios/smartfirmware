/* Run-time test for cc-fcode: compiled to Fcode, run by "of -f", and the
   output compared with run.good.  ci/test-host.sh also compiles this with
   the host's C compiler, which must print the same.

   Forth cells may be 32 or 64 bits wide and l@ does not sign-extend, so do
   not depend on negative ints, only on negative chars and shorts.  The
   generated code keeps pointers in 32 bits, so whatever follows a pointer
   that was stored in a variable is only tested with -DPTR32, which works
   if "of" is a 32-bit program. */

#ifdef HOSTCC
#include <stdio.h>
#include <string.h>
#define pr(x)	printf("%X \n", (unsigned int)(x))
#else
inline void pr(int) { asm(". cr"); }
#endif

struct pt { int a; int b; };
struct mix { char c; struct pt p; short s; char name[4]; };
struct cp { char *p; int n; };

enum { ONE = 1, TWO = 2 };

int forty_two(void) { return 42; }
int add(int a, int b) { return a + b; }

/* initializers */
int (*g_fp)(void) = forty_two;
int (*g_fp2)(void) = &forty_two;
int (*g_ops[2])(int, int) = { add, add };
int g_five[5] = { 1, 2 };
int g_big[40] = { 7 };
char g_abc[] = "abc";
char g_pad[12] = "hello";
char g_exact[3] = "xyz";
char g_names[2][4] = { { 'a', 'b' }, { 'c', 'd', 'e' } };
struct pt g_flat[2] = { 1, 2, 3, 4 };
struct pt g_nest[3] = { { 5, 6 }, { 7 } };
struct mix g_mix = { 1, { 2, 3 }, 4, { 'a', 'b' } };
struct mix g_mix0;
char g_esc[] = "\x7Fg\x9\x99\xFFz\1\0q";
char g_long[] = "abcdefghijklmnopqrstuvwxy0abcdefghijklmnopqrstuvwxy0abcdefghijklmnopqrstuvwxy0abcdefghijklmnopqrstuvwxy0abcdefghijklmnopqrstuvwxy0abcdefghijklmnopqrst"
	"uvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmn";
char g_quote[] = "a\"b\377\t\"(41)";
char *g_str = "pointer";

struct pt x, y, arr[2];
int n;

/* %= and pointer arithmetic */
int modeq(int a, int b) { a %= b; return a; }
char *cpsub(char *p, int i) { return p - i; }
int cpdiff(char *p, char *q) { return p - q; }
int ipdiff(int *p, int *q) { return p - q; }
int *ipsub(int *p, int i) { return p - i; }

/* unsigned operators */
int ult(unsigned a, unsigned b) { return a < b; }
int ugt(unsigned a, unsigned b) { return a > b; }
int ule(unsigned a, unsigned b) { return a <= b; }
int uge(unsigned a, unsigned b) { return a >= b; }
unsigned udiv(unsigned a, unsigned b) { return a / b; }
unsigned umod(unsigned a, unsigned b) { return a % b; }
unsigned udiveq(unsigned a, unsigned b) { a /= b; return a; }
unsigned umodeq(unsigned a, unsigned b) { a %= b; return a; }

/* && and || */
int side(int v) { n++; return v; }
int land(int a, int b) { return side(a) && side(b); }
int lor(int a, int b) { return side(a) || side(b); }
int cond(int a, int b, int c)
{
	if ((a && b) || c)
		return 1;

	return !(a || b) ? 2 : 3;
}

/* sign extension */
unsigned sc2u(signed char c) { return c; }
unsigned short sc2us(signed char c) { return c; }
unsigned uc2u(unsigned char c) { return c; }
int scdiv(signed char c) { c /= 2; return c & 0xFF; }
int scshift(signed char c) { c >>= 1; return c & 0xFF; }

/* switches */
int sw1(int v)
{
	int r;
	r = 100;

	switch (v)
	{
	case 1:
		r = 1;
		break;
	case 2:
		r = 2;
		r = r + 20;
		break;
	case 3:
	case ONE + 4:
	case 7:
		r = 3;
		r = r + v;
		break;
	case 9:
		return 99;
	case 10:
		{
			int t;
			t = v + 1;
			r = t;
			break;
		}
	case 11:
		if (n)
		{
			r = 11;
			break;
		}
		else
			return 12;
	case 12:
		break;
	default:
		r = 50;
	}

	return r;
}

/* default first and with other labels, and nested */
int sw2(int v, int w)
{
	int r;
	r = 0;

	switch (v)
	{
	default:
	case 8:
		r = 9;
		break;
	case 1:
		switch (w)
		{
		case 1: r = 11; break;
		case 2: r = 12; break;
		}
		r = r + 100;
		break;
	case 2:
		while (r < w)
			r++;
		break;
	}

	return r;
}

int sw3(int v) { switch (v) { case 4: return 5; } return 6; }

/* loops */
int forever(int max)
{
	int i;
	i = 0;

	for (;;)
	{
		i++;

		if (i > max)
			return i;
	}
}

int sum(int max)
{
	int i, s;
	s = 0;

	for (i = 0; i < max && s < 100; i++)
		s += i;

	do
		s++;
	while (s < 5 || s == 7);

	return s;
}

/* structs by value */
int ptsum(struct pt p) { return p.a * 16 + p.b; }
struct pt mkpt(int a, int b) { struct pt p; p.a = a; p.b = b; return p; }
struct pt ptarr(int i) { return arr[i]; }
#ifdef PTR32
struct pt ptptr(struct pt *p) { return *p; }
#endif

/* function pointers */
int call1(int (*fp)(void)) { return (*fp)(); }
int call2(int (*fp)(void)) { return fp(); }
int call3(int (*fp)(int, int), int a) { return (*fp)(a, (*fp)(a, 1)); }

#ifdef PTR32
int strsum(char *s)
{
	int r;
	r = 0;

	while (*s)
	{
		r = r * 2 + (*s & 0xFF);
		s++;
	}

	return r;
}

#pragma recursive
int fact(int v) { if (v < 2) return 1; return v * fact(v - 1); }
#endif

void test_ops(void)
{
	char *s;

	pr(modeq(17, 5));
	s = g_pad;
	pr(cpsub(s + 5, 2) - s);
	pr(cpdiff(s + 9, s));
	pr(ipdiff(&g_big[9], &g_big[2]));
	pr(ipsub(&g_big[9], 4) - ipsub(&g_big[9], 6));

	pr(ult(1, 0x80000000)); pr(ult(0x80000000, 1)); pr(ult(3, 3));
	pr(ugt(1, 0x80000000)); pr(ugt(0x80000000, 1)); pr(ugt(3, 3));
	pr(ule(1, 0x80000000)); pr(ule(0x80000000, 1)); pr(ule(3, 3));
	pr(uge(1, 0x80000000)); pr(uge(0x80000000, 1)); pr(uge(3, 3));
	pr(udiv(0x80000000, 2)); pr(umod(0x80000001, 0x10));
	pr(udiveq(0xF0000000, 0x10)); pr(umodeq(0xF0000007, 0x10));

	n = 0;
	pr(land(1, 2)); pr(land(0, 2)); pr(land(4, 0)); pr(n);
	n = 0;
	pr(lor(4, 2)); pr(lor(0, 2)); pr(lor(0, 0)); pr(n);
	pr(cond(1, 1, 0)); pr(cond(0, 0, 5)); pr(cond(0, 0, 0)); pr(cond(0, 1, 0));

	pr(sc2u(-1) == 0xFFFFFFFF);
	pr(sc2us(-2) == 0xFFFE); pr(sc2u(5)); pr(uc2u(0xFF));
	pr(scdiv(-4)); pr(scshift(-4)); pr(scdiv(9));

	pr(ONE == 1); pr(ONE != 1); pr(TWO > ONE); pr(ONE >= TWO); pr(ONE <= TWO);
}

void test_control(void)
{
	int i;

	n = 1;
	for (i = 0; i <= 13; i++)
		pr(sw1(i));
	n = 0;
	pr(sw1(11));
	pr(sw2(1, 1)); pr(sw2(1, 2)); pr(sw2(1, 3)); pr(sw2(2, 6));
	pr(sw2(8, 0)); pr(sw2(3, 0));
	pr(sw3(4)); pr(sw3(5));
	pr(forever(3));
	pr(sum(4)); pr(sum(100)); pr(sum(0));
#ifdef PTR32
	pr(fact(5));
#endif
}

void test_structs(void)
{
	struct pt l;

	y.a = 3; y.b = 4;
	x = y;
	pr(x.a); pr(x.b);
	arr[0].a = 1; arr[0].b = 2;
	arr[1] = x;
	pr(ptsum(arr[0])); pr(ptsum(arr[1])); pr(ptsum(y));
	arr[0] = arr[1];
	pr(ptsum(arr[0]));
	l = mkpt(5, 6);
	pr(l.a); pr(l.b);
	l = ptarr(1);
	pr(ptsum(l));
	l.a = 9;
	x = y = l;
	pr(ptsum(x)); pr(ptsum(y));
#ifdef PTR32
	x = ptptr(&arr[1]);
	pr(ptsum(x));
#endif
	pr(ptsum(n ? x : y)); pr(ptsum(*&y));
	{
		struct pt k = y;
		pr(ptsum(k));
	}
}

void test_init(void)
{
	int i;
	int l5[5] = { 3, 1 };
	char ls[8] = "loc";
	struct pt lp = { 7, 8 };

	pr(g_fp()); pr((*g_fp)()); pr(g_fp2()); pr((*g_ops[1])(2, 3));
	pr(call1(forty_two)); pr(call2(&forty_two)); pr(call3(add, 2));

	for (i = 0; i < 5; i++)
		pr(g_five[i]);

	pr(g_big[0]); pr(g_big[1]); pr(g_big[39]);
	pr(sizeof g_abc);
	pr(g_abc[0]); pr(g_abc[2]); pr(g_abc[3]);
	pr(g_pad[0]); pr(g_pad[4]); pr(g_pad[5]); pr(g_pad[11]);
	pr(g_exact[0]); pr(g_exact[2]);
	pr(g_names[0][1]); pr(g_names[0][2]); pr(g_names[1][0]); pr(g_names[1][3]);
	pr(ptsum(g_flat[0])); pr(ptsum(g_flat[1]));
	pr(ptsum(g_nest[0])); pr(ptsum(g_nest[1])); pr(ptsum(g_nest[2]));
	pr(g_mix.c); pr(ptsum(g_mix.p)); pr(g_mix.s); pr(g_mix.name[1]); pr(g_mix.name[3]);
	pr(g_mix0.c); pr(ptsum(g_mix0.p));

	for (i = 0; i < 5; i++)
		pr(l5[i]);

	pr(ls[0]); pr(ls[2]); pr(ls[3]); pr(ls[7]); pr(ptsum(lp));

	for (i = 0; i < sizeof g_esc; i++)
		pr(g_esc[i] & 0xFF);

	pr('\x39'); pr('\x9' + 1);
	pr(sizeof g_long); pr(g_long[254]); pr(g_long[255]); pr(g_long[299]);
	pr(g_long[300]);

	for (i = 0; i < sizeof g_quote; i++)
		pr(g_quote[i] & 0xFF);

#ifdef PTR32
	pr(strsum(g_str)); pr(strsum(g_pad)); pr(strsum(g_names[1]));
	pr(strsum("a\"b")); pr(strsum("\"")); pr(strsum("\001\t\x7F\xFF"));
	pr(strsum("(x)\"(41)"));
#endif
}

#ifdef HOSTCC
int
#else
void
#endif
main(void)
{
	test_ops();
	test_control();
	test_structs();
	test_init();
#ifdef HOSTCC
	return 0;
#endif
}
