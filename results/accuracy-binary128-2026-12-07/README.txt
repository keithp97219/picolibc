binary128 accuracy data for doc/math.md, measured 2026-12-07/08 on aarch64 with the method of
Gladman, Innocente, Mather, Ozaki and Zimmermann, "Accuracy of Mathematical Functions in Single,
Double, Double Extended, and Quadruple Precision" (August 2026), using the paper's own programs
(gitlab.inria.fr/zimmerma/math_accuracy 44623b5: binary64/check_sample.c, check_sample2.c,
random.c) and CORE-MATH's binary128 worst cases (gitlab.inria.fr/core-math/core-math 2a0cf1c).

Host
  AWS Graviton2 (Arm Neoverse N1, CPU part 0xd0c), 8 cores, Linux 5.10 aarch64; a Debian sid
  chroot with gcc 16.2.0 (Debian 16.2.0-4), glibc 2.43, MPFR 4.2.2, GMP 6.3.0, binutils 2.47.50.

Code measured
  new   picolibc dcc31ec499 (claude/math-accuracy), default configuration
  main  picolibc b0aa7ea78a (github.com/picolibc/picolibc main), default configuration
  Both: scripts/do-aarch64-linux-gnu-configure -Dtests=false -Dmultilib=false (meson default
  buildtype), aarch64-linux-gnu-gcc 16.2.0, ninja, in builds/build-aarch64-linux-gnu of a
  worktree per commit. main has no j0l, j1l, y0l, y1l on aarch64.

Linking picolibc into the paper's programs (harness/mkpico.sh)
  As on x86_64: objcopy --prefix-symbols=<lib>_ on the build's libc.a, so picolibc's functions
  and everything they call become <lib>_name and coexist with glibc and MPFR in one process.
  Different from x86_64: on aarch64 binary128 arithmetic is done by libgcc's soft-fp routines
  (__addtf3, __multf3, __divtf3, comparisons, conversions), which picolibc's archive calls but
  doesn't define; --prefix-symbols renames those calls too. mkpico.sh therefore maps every symbol
  the archive uses but doesn't define back to its own name (65 symbols: the soft-fp routines,
  _GLOBAL_OFFSET_TABLE_, TLS layout symbols and a few syscall wrappers the math code never calls).
  The checker is compiled unchanged with -fno-builtin and its call is renamed with
  objcopy --redefine-sym <fn>f128=<lib>_<fn>l (lgammaf128 for lgamma); long double and _Float128
  are the same type and ABI on aarch64. glibc runs use glibc's own <fn>f128.

Programs and options (harness/samp128.sh)
  gcc -O3 -fno-builtin -fopenmp -DWORST -DNUMBER=0 -DUSE_FLOAT128 -DFOO=<fn> check_sample.c
    (check_sample2.c for atan2, atan2pi, hypot, pow; plus -DUSE_INT64 for compoundn, pown, rootn;
     lgamma: -DFOO=mylgamma -DMPFR_FOO=mpfr_mylgamma; tgamma: -DMPFR_FOO=mpfr_gamma)
  linked with random.o, the prefixed libc.a, -lmpfr -lgmp -lm.
  -DWORST seeds every search with the paper's binary128 worst inputs for both libraries it has
  lists for (GNU libc and icc); binary128 has only these two lists, so NUMBER=0 (GNU libc's list
  first) for every build; the program tries all of them either way.
  One-argument functions also get -extra: the paper's binary128/trig.wc, as its binary128
  doit.icx passes for every function, concatenated with CORE-MATH's src/binary128/<fn>/<fn>q.wc
  where it exists (acos asin atan cbrt cos exp exp10 exp2 expm1 log rsqrt sin sqrt tan).
  check_sample2.c doesn't implement -extra for binary128 (the paper's doitb.icx passes none), so
  two-argument functions get only the -DWORST seeds.
  Run: OMP_NUM_THREADS=4 ./a.out -threshold <t> -nthreads 4 -seed <time> -v [-extra <file>],
  rounding to nearest. Unchanged program source; no patches.

Thresholds and time
  Pass A, every function and both builds: t = 10^4 (10^3 for erfc, lgamma, tgamma, j0, j1, y0, y1).
  Pass B, every function as time allowed, alternating new and main per function: t = 10^5
    (10^4 for the slow ones). Not reached before the 12 h budget ran out: compoundn, pown,
    rootn (both builds), which keep their t = 10^4 values.
  One run per cell and pass, 4 threads per run, two runs at a time on the 8 cores; total wall time
  about 12 h (13:00 to 00:57 PST). Each run's time, threads and t are in results.txt (last field).
  A t = 10^4 run took about 105 s, t = 10^5 about 15 min, longer for sin/cos/tan (about 70 min,
  dominated by the huge arguments of trig.wc). The paper uses t = 10^6 on many-core machines;
  that would take about 10 times pass B here, so these values are lower bounds from smaller searches.

GNU libc reproduction (this machine's glibc 2.43 binary128 functions, same programs)
  acos 1.28, erfc 4.38, exp 0.751, log1p 3.51, sin 1.52, pow 30.3: identical to the paper's
  GNU libc 2.44 column (Table 17), so the setup reproduces the paper.

Files
  results.txt        collect128.py summary, results-format.txt layout: binary128 <fn> <lib> search
                     <err> <input> <runs>; the largest error over the cell's runs (lib new, main,
                     or glibc for the reproduction check)
  SUMMARY.md         largest errors, where new is worse than main, functions over 1 ulp, full table
  paper-ref128.txt   the paper's Table 17: <format> <fn> <GNU libc 2.44> <IML 2026.1.0>
  raw-out.tar.xz     out/<lib>-<fn>-<t>.txt for every run (the result line is
                     "[NEW ]<fn> <mode> <rank> <x>[,<y>] [<ulps>] [<err, 3 digits rounded up>] <err> <err>"),
                     and sq.log, the run log (UTC)
  harness/           the scripts as run (samp128.sh, sq128.sh, drive.sh, mkpico.sh, collect128.py,
                     queues qA, qA2, qB; paths point at this machine)

Nothing in picolibc was changed.
