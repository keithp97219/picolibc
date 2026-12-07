Accuracy data for doc/math.md, measured 2026-12-07 with the method of Gladman, Innocente,
Mather, Ozaki and Zimmermann, "Accuracy of Mathematical Functions in Single, Double, Double
Extended, and Quadruple Precision" (August 2026), using the paper's own programs from
gitlab.inria.fr/zimmerma/math_accuracy (binary32_exhaustive/check_exhaustive.c,
binary64/check_sample.c, binary64/check_sample2.c, binary64/random.c).

Code measured
  new   picolibc 746567702c (ci-fixes tip), default configuration
  main  picolibc b0aa7ea78a (upstream main, before the math rework), default configuration
  flt   746567702c with -Dmath-float-path=float
  fix   746567702c with -Dmath-float-path=fixed (float and double in fixed point)
  All: scripts/do-x86_64-linux-gnu-configure -Dtests=false -Dmultilib=false (meson default
  buildtype minsize; cross file -march=core2 -mfpmath=sse -msse2, no fma), x86_64-linux-gnu-gcc
  16.2.0, builds in wt-acc/builds/build-x86_64-linux-gnu{,-float,-fixed} and
  wt-acc-main/builds/build-x86_64-linux-gnu (harness/build.sh).
  Host: glibc 2.43, MPFR 4.2.2, GMP, gcc 16.2.0 -O3 -fno-builtin -fopenmp for the checkers.

Linking picolibc into the paper's programs
  harness/mkpico.sh: objcopy --prefix-symbols=<lib>_ on the build's libc.a (keeping
  _GLOBAL_OFFSET_TABLE_), so picolibc's functions and everything they call (errno, fenv,
  helpers) become <lib>_name and coexist with glibc and MPFR in one process. The checker's
  object is compiled unchanged and its call to the function under test is renamed with
  objcopy --redefine-sym name=<lib>_name. -fno-builtin keeps GCC from inlining sqrt.

binary32, one argument: exhaustive (upper bounds), harness/exh.sh
  check_exhaustive_multi.c = check_exhaustive.c (GPL, not copied here) + harness/check_exhaustive_multi.diff: the
  MPFR reference (cr_foo) is computed once per input and the original per-input check runs
  for each of the four builds with per-build counters; nothing else changes. Validated: acosf
  on 'new' gives the identical result (0.505 at 0x1.2fa63ep-1, 40181 errors) run alone with
  the unmodified program; 'main' reproduces the paper's Newlib column (acos 0.899, acosh 2.01,
  asin 0.926, ...). When a build had no incorrectly rounded result the program prints 0; the
  table shows 0.500 as the paper does. out32/<fn>.txt: raw output, all four builds.

Everything else: the paper's search (lower bounds), harness/samp.sh, harness/sq.sh
  check_sample.c (one argument) / check_sample2.c (two; -DUSE_INT64 for compoundn, pown, rootn),
  -DWORST -DNUMBER=3: first the paper's worst inputs for Newlib then those of all 12 libraries;
  -extra <seeds>: CORE-MATH worst cases (core-math src/binary{32,64,80}/<fn>/*.wc; binary64
  sin/cos also sincos.wc and math_accuracy binary64/trig.wc), and for binary64 Vincent
  Lefevre's testlibm-data worst cases (seeds/vinc.py; ach acs ash asn ath atn cbr ch cos e10 em1
  ex2 exp isr(rsqrt) l10 l1p lg2 log sh sin tan th); binary80 functions without CORE-MATH cases
  get math_accuracy binary80/trig.wc as the paper's doit.icx does. compoundn/pown/rootn: no
  -extra (the files hold floating-point second arguments).
  3 threads per run: OpenMP thread 0 strategy 0 (max error), 1 strategy 1 (mean), 2 strategy 2
  (expected max), the program's own assignment; LIST_ALLOC 30 as in the program (the paper
  says "say 20"), then search_near.
  Thresholds (-threshold t, as the program defines it): two passes (harness/qA, qB).
    A, every format and build: t = 10^5; erfc, j0, j1, y0, y1, lgamma, tgamma 10^4
    B, as time allowed (stopped when the binary32 exhaustive run finished): the paper's
       t = 10^6 (10^5 for the slow ones), in qB order: binary64 new and main first
  Each result is the largest error over the runs of that cell (collect.py); results.txt lists
  every run's time, threads and t. The paper: "a threshold of at least t = 10^6 for all
  libraries, often on processors with at least 32 cores ... run multiple times"; its scripts
  use t/10 for the slow functions. Ours are single runs with 3 threads, so smaller searches.
  The first t = 10^6 runs for new acos/acosh/asin/asinh/atan double predate the -<t> file
  suffix and were renamed by hand.
  out-{FLOAT,DOUBLE,LDOUBLE}/<lib>-<fn>-<t>.txt: raw output; the result line is
  "[NEW ]<fn> <mode> <rank> <x>[,<y>] [<ulps>] [<err, 3 digits rounded up>] <err> <err>".

Not measured: jn and yn (not in the paper; MPFR's mpfr_jn/mpfr_yn exhaust memory on the
search's huge arguments), so their former survey numbers are dropped from the doc. powr is not
in the paper; measured with check_sample2.c and MPFR_FOO=mpfr_powr.

Files
  results.txt    collect.py summary: <format> <fn> <lib> <exh|search> <err> <input> <time>
  paper-ref.txt  the paper's GNU libc 2.44 and Newlib 4.6.0 columns (Tables 1, 3, 12)
  meta.txt       column shas and the 80-bit functions flagged as being fixed on ld80-accuracy
  out32/ out-*/  raw outputs
  harness/       scripts as run (paths point at the session scratchpad)

Regenerate the doc (size/perf and complex data are still those of data-5bdbc6733f):
  O=../data-5bdbc6733f
  python3 -I ../tables.py $O/Os.json $O/O2.json . $O/complex.txt $O/harness/perf ../../size/libm-perf \
    > tables.out
  (../../size/libm-perf: base.json and final.json of the 2026-12-02 survey, for the size totals)
  cp ../math-template.md doc/math.md; python3 -I ../fill.py doc/math.md tables.out
