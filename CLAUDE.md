# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

You are running on the user's arm64 machine, in a checkout of the
`claude/arm64-testing` branch of `keithp97219/picolibc`. This branch carries
no picolibc source; it's a message channel. Your job is to test one picolibc
commit on real arm64 hardware and push the results back to this branch.

## Rules

- Commit as Keith Packard <keithp@keithp.com>. No `Co-Authored-By` or other AI
  attribution in commits.
- Push **only** to the `claude/arm64-testing` branch of `keithp97219/picolibc`,
  and never force-push. Never push any other branch or repository.
- Don't modify the picolibc source you test. Report problems; don't fix them.
  The one exception is an audit round (below), whose changes leave this
  machine only as patch files on this branch.

## Why real hardware

Earlier runs were all emulated: qemu-user on an x86 host, and a QEMU TCG
virtual machine. Emulated Arm on x86 gets x86's stronger memory ordering, so
missing barriers in futex, atomic or lock code can't show up. Real arm64 can
expose them. The main subject is POSIX threads and synchronization in
`libos/linux`.

## What to test

`TEST-COMMIT` names the commit and the branch it's on:

```sh
read sha branch < TEST-COMMIT
git fetch origin "$branch"
git worktree add --detach ../picolibc-test "$sha"
cd ../picolibc-test
```

## Host check

```sh
uname -m                                  # aarch64
grep -m1 'CPU part' /proc/cpuinfo
/lib/ld-linux-armhf.so.3 --version        # works only if the CPU and kernel run AArch32
```

Packages (Debian names): `gcc`, `meson`, `ninja-build`, `python3`. For armhf:
`gcc-arm-linux-gnueabihf`, `libc6-dev-armhf-cross`, and `libc6:armhf` (after
`dpkg --add-architecture armhf`). If AArch32 doesn't work, skip armhf and say
so in the results. If packages are missing, ask the user; don't install them
yourself.

## Builds

In `../picolibc-test`, each build goes in `builds/build-<target>`, where
`<target>` is the part of `scripts/do-<target>-configure` between `do-` and
`-configure`:

```sh
for t in aarch64-linux-gnu arm-linux-gnueabihf; do
    mkdir -p builds/build-$t
    (cd builds/build-$t &&
     ../../scripts/do-$t-configure -Dwerror=true > configure.log 2>&1 &&
     ninja > ninja.log 2>&1 &&
     meson test -t 4 --print-errorlogs > test.log 2>&1)
    grep -E '^(Ok|Fail|Expected Fail|Skipped|Timeout):' builds/build-$t/test.log
done
```

The cross files use `exe_wrapper = 'env'`, so on arm64 the tests run natively.

## Stress the thread tests

Ordering bugs are intermittent, so repeat the thread and synchronization tests
in each build directory:

```sh
tests=$(meson test --list | grep -iE 'pthread|sem|rwlock|barrier|spin|cancel|atfork|timer|thread|mqueue|cpuclock|time64|aio|lio_|mtx|cnd|msgrcv|shmat|spawn' | sed 's/^.*picolibc://')
meson test -t 4 --no-rebuild --repeat 200 $tests > stress.log 2>&1
grep -E '^(Ok|Fail|Timeout):' stress.log
```

A test that passes 199 times and fails once is a finding, not noise.

## Expected results from emulation

This round tests `claude/posix-pse`, which adds a lot on top of the threads
work: asynchronous I/O (worker threads), robust mutexes, posix_spawn, System V
IPC, sockets and networking, ISO C threads, and more. Under qemu-user on x86,
for the commit in `TEST-COMMIT`:

- aarch64-linux-gnu: all pass (1100 tests), 6 expected failures, 39 skipped.
- arm-linux-gnueabihf: all pass (1095 tests), 6 expected failures, 43 skipped.

On real hardware some of those skips should run instead, and must pass:

- test-pthread_mutex_consistent (robust mutexes): qemu-user has no
  set_robust_list, so it skips there ("robust mutexes not supported here").
  On a real kernel it must run and pass, on both targets.
- test-msgrcv on armhf: qemu misplaces the IPC_STAT fields for 32-bit ARM, so
  it skips there ("IPC_STAT fields misplaced"). On real AArch32 it must pass;
  this is the main check that 32-bit ARM's System V IPC structures and the
  IPC_64 command flag are right. test-semop and test-shmat check the same
  layout for semaphores and shared memory and pass under qemu.
- test-telldir on armhf skips under qemu (64-bit host directory offsets); a
  real 32-bit task gets 32-bit offsets, so it must pass.
- test-mqueue's notification checks skip only under qemu-user.
- The glibc `-native` forms of test-pthread_mutex_consistent, test-telldir
  (armhf), test-msgrcv (armhf) and four posix_spawn tests are skipped by the
  build off x86, so they don't run here either.

Report every test that skips on real hardware with its message, so the
emulation-only skips can be told apart.

Known: test-setrlimit fails if the session's hard RLIMIT_CORE is 0 (as under
`sudo -i`); the fix isn't in this commit. Run in a session with an unlimited
hard core limit (e.g. `chroot --userspec`), as for the previous round.

Anything else that fails is new.

## Reporting

Back in this checkout, write `results/<YYYY-MM-DD>-<short sha>/` containing:

- `SUMMARY.md`: the commit tested, `uname -a`, CPU part, `gcc --version`; per
  target the Ok/Fail/Expected Fail/Skipped/Timeout lines and the stress
  counts; for each failure or timeout, the test name, how often it failed and
  its error log;
- `<target>/test.log.gz`, `<target>/stress.log.gz`, and
  `<target>/meson-testlog.txt.gz` (from `builds/build-<target>/meson-logs/testlog.txt`).

Then commit and push:

```sh
git add results
git commit -m "Results for <short sha> on <CPU part>"
git pull --rebase origin claude/arm64-testing
git push origin HEAD:claude/arm64-testing
```

When `TEST-COMMIT` changes on this branch, that's a request for another round.

## Audit rounds

`AUDIT-REQUEST` names the branch to audit and the units to run:

```sh
read base units < AUDIT-REQUEST
git fetch origin "$base"
```

`AUDIT-PLAN.md` describes the units, the brief to give each unit's agent,
and what each one delivers: `results/audit/<unit>/report.md` and the
unit's commits as `git format-patch` files beside it. The pilot's reports
are in `results/audit/pilot/`. Run each named unit in its own worktree with
its own agent, up to the number the plan allows at once, then commit the
results and push this branch as for a test round:

```sh
git add results/audit
git commit -m "Audit results for <units>"
git pull --rebase origin claude/arm64-testing
git push origin HEAD:claude/arm64-testing
```

When `AUDIT-REQUEST` changes on this branch, that's a request for another
audit round. A unit already in `results/audit/` isn't run again unless the
request says so.


## Accuracy rounds

`ACCURACY-REQUEST` asks for an accuracy measurement instead of a test
round. Its lines name the picolibc builds to measure (`<sha> <branch>`):
the first is the new math library (call it **new**, labeled "1.8.13" in
the doc), the second is upstream `main` before the math rework (**main**,
labeled "1.8.12+"). `main` is on `github.com/picolibc/picolibc`; fetch it
from there if this fork doesn't have it.

### Goal

Measure picolibc's **binary128** long double functions (aarch64 long
double is binary128) the way the accuracy paper does, so the numbers
can sit beside the paper's binary128 GNU libc column in picolibc's
`doc/math.md`. The paper is Gladman, Innocente, Mather, Ozaki and
Zimmermann, "Accuracy of Mathematical Functions in Single, Double,
Double Extended, and Quadruple Precision" (August 2026,
<https://members.loria.fr/PZimmermann/papers/accuracy.pdf>). Read its
§1 (error definition, special-value rules, three digits rounded up), §3.1
(search algorithm) and its quadruple precision section.

The same measurement was done on x86_64 for binary32, binary64 and
80-bit; `accuracy/README-x86_64.txt` explains exactly how, and
`accuracy/harness/` holds the scripts used there (paths in them point at
the x86 machine; adapt them). Follow that method, changed only for
binary128.

### Method

- Get the paper's programs: `git clone
  https://gitlab.inria.fr/zimmerma/math_accuracy` and CORE-MATH's worst
  cases `git clone https://gitlab.inria.fr/core-math/core-math` (look
  for `src/binary128/*/*.wc`). Read the code before building it. Use the
  paper's binary128 programs (see `math_accuracy/binary128/`, its
  `doit*.icx` scripts show how the paper builds and runs
  `check_sample.c`/`check_sample2.c` for quadruple precision).
- Build each picolibc commit for `aarch64-linux-gnu` in its default
  configuration: `scripts/do-aarch64-linux-gnu-configure -Dtests=false
  -Dmultilib=false` in `builds/build-aarch64-linux-gnu` of a worktree per
  commit, then `ninja`.
- Link picolibc into the checker as `accuracy/harness/mkpico.sh` does:
  `objcopy --prefix-symbols=<lib>_` on the build's `libc.a`, and rename
  the checker's call to the function under test with `objcopy
  --redefine-sym`. Compile the checkers with `-fno-builtin`.
- Search every binary128 function the paper's quadruple precision table
  lists that picolibc provides (`acosl` ... `tgammal`, two-argument ones
  with `check_sample2.c`), for both builds. Seed each search with the
  paper's worst inputs for every library (as `-DWORST` does) and
  CORE-MATH's binary128 worst cases where they exist.
- Threshold: the paper's `t = 10^6` (`10^5` for erfc, lgamma, tgamma
  and the Bessel functions), as many runs and threads as the machine
  allows. Keep total wall time under about 12 hours; if that isn't
  enough, do every function at `t = 10^5` first, then `10^6` where time
  allows, and record which threshold each value used.
- Also run a few functions through the GNU libc binary128 functions on
  this machine and compare with the paper's GNU libc column, to show the
  setup reproduces the paper.

### Results

Push to this branch under `results/accuracy-binary128-<date>/`:

- `results.txt` in the format of `accuracy/results-format.txt`
  (`<format> <fn> <lib> <exh|search> <err> <input> <time>`, format
  `binary128`, lib `new` or `main`, err with three digits rounded up as
  the paper prints it), one line per function and build: the largest
  error over that cell's runs and the input giving it.
- `README.txt`: host (CPU, cores, OS, GCC, glibc, MPFR versions), the
  exact commands and changes to the paper's programs, thresholds and
  wall time per function, the GNU libc reproduction check, anything that
  differs from the x86_64 method.
- The raw checker output, compressed.
- A short `SUMMARY.md`: the largest errors for **new**, every function
  where **new** is worse than **main**, and every function over 1 ulp.

Don't fix anything in picolibc; report it.

## CI rounds

`CI-REQUEST` asks you to reproduce picolibc's GitHub `linux-arm` CI jobs
for the Linux-hosted targets on this hardware. Its first line is
`<sha> <repository URL> <ref>`; fetch that ref from that repository
(it may not be on this fork) and check out the sha:

```sh
read sha url ref < CI-REQUEST
git fetch "$url" "$ref"
git worktree add --detach ../picolibc-ci "$sha"
cd ../picolibc-ci
```

Why here: libgcc's soft-float binary128 raises exceptions by running
real FP instructions, so the FPSR flags come from hardware. QEMU
emulates them, so emulated runs can miss exception differences, and
the `-native` tests compare glibc's results and flags against the
test vectors.

Run these 12 configurations, each in its own build directory
`builds/build-<target>-<n>-<buildtype>`; n indexes the flag sets
below. Use the CI's meson, `/opt/picolibc-ci/meson-stable/bin`, if it
exists; otherwise use the system meson and say so.

Targets: `aarch64-linux-gnu`, and `arm-linux-gnueabihf` if AArch32
works (see Host check). Build types: `release` and `minsize`.

Flag sets:

0. `-Dsanitize=undefined`
1. `-Dsanitize=undefined -Dio-float-exact=false -Dio-long-long=true -Dio-percent-b=true -Dio-long-double=true -Dwant-math-errno=true -Dsingle-thread=true -Dmb-capable=true -Dmb-extended-charsets=true -Dprintf-small-ultoa=true -Dprintf-percent-n=true -Dstrcmp-pair=true`
2. `-Danalyzer=true -Dformat-default=integer -Dfreestanding=true -Dwant-math-errno=true -Dassert-verbose=true -Dfast-bufio=true -Dstdio-locking=true -Dstdio-exit-flush=true -Dfstat-bufsiz=true -Dmalloc-small-bucket=1024 -Dfast-memfuncs=true`

```sh
../../scripts/do-<target>-configure -Dwerror=true -Ddebug=false <flags> --buildtype <buildtype> > configure.log 2>&1 &&
ninja > ninja.log 2>&1 &&
meson test -t 20 --print-errorlogs > test.log 2>&1
```

Don't stop at the first failing configuration; run all of them. No
stress runs this time.

Report in `results/ci-<YYYY-MM-DD>-<short sha>/`:

- `SUMMARY.md`: the host details (as in Reporting); one line per
  configuration with its Ok/Fail/Expected Fail/Skipped/Timeout counts;
  then each failing test, with every configuration it failed in, and
  its error output copied **verbatim**. For test-math programs, that
  means every line naming an input with `got`/`want` and `ulp`, every
  exception or errno mismatch line, and the `{ "name", ... } /* host */`
  rows that come before a `FAILED` line.
- `<config>/meson-testlog.txt.gz` for each configuration that had a
  failure.

Commit and push as in Reporting. When `CI-REQUEST` changes on this
branch, that's a request for another CI round.

If a CI round is still running when `CI-REQUEST` changes, stop it.
Report any failures it has already found, under its own results
directory and marked partial. Then run the new request.
