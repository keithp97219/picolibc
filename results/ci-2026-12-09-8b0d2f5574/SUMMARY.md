# CI round: linux-arm matrix for 8b0d2f5574 (PR 1510, picolibc new-math)

Commit `8b0d2f5574e9969209b2654ce540d70982d32899` from https://github.com/picolibc/picolibc.git
`new-math` ("COPYING.picolibc: Update for the libm rework"); the request that superseded
94fab190b5 and eefd017aaa. (The eefd017aaa round, run before this request was noticed, is in
`results/ci-2026-12-09-eefd017aaa/`; 94fab190b5 wasn't run.)

## Host

- `uname -a`: `Linux 5.10.274-292.1158.amzn2int.aarch64 #1 SMP Mon Nov 30 23:30:25 UTC 2026 aarch64 aarch64 aarch64 GNU/Linux`
- CPU part `0xd0c` (Arm Neoverse N1, AWS Graviton2), 8 cores; AArch32 runs natively, so both targets ran.
- Debian sid chroot, entered with `chroot --userspec` (hard RLIMIT_CORE unlimited).
- `aarch64-linux-gnu-gcc (Debian 16.2.0-5) 16.2.0`, `arm-linux-gnueabihf-gcc (Debian 16.2.0-3) 16.2.0`,
  glibc 2.43 (Debian 2.43-7, with libubsan1:armhf for the armhf sanitizer builds), ninja 1.13.2.
- **meson:** `/opt/picolibc-ci/meson-stable/bin` doesn't exist here, so the system meson 1.12.1 was used.

## Commands

For each `<target>` × `<n>` × `<buildtype>`, in `builds/build-<target>-<n>-<buildtype>`, from scratch:

```
../../scripts/do-<target>-configure -Dwerror=true -Ddebug=false <flags n> --buildtype <buildtype> > configure.log 2>&1 &&
ninja -j4 > ninja.log 2>&1 &&
meson test -t 20 --num-processes 4 --print-errorlogs > test.log 2>&1
```

with the request's flag sets 0-2. Two configurations ran at a time, hence `-j4` and
`--num-processes 4`; otherwise as requested. No stress runs.

## Results

| Configuration | Ok | Fail | Expected Fail | Skipped | Timeout |
|---|---|---|---|---|---|
| aarch64-linux-gnu-0-release | 660 | 0 | 6 | 41 | 0 |
| aarch64-linux-gnu-0-minsize | 660 | 0 | 6 | 41 | 0 |
| aarch64-linux-gnu-1-release | 663 | 0 | 6 | 38 | 0 |
| aarch64-linux-gnu-1-minsize | 663 | 0 | 6 | 38 | 0 |
| aarch64-linux-gnu-2-release | 665 | 0 | 6 | 37 | 0 |
| aarch64-linux-gnu-2-minsize | 665 | 0 | 6 | 37 | 0 |
| arm-linux-gnueabihf-0-release | 660 | 0 | 6 | 43 | 0 |
| arm-linux-gnueabihf-0-minsize | 660 | 0 | 6 | 43 | 0 |
| arm-linux-gnueabihf-1-release | 664 | 0 | 6 | 39 | 0 |
| arm-linux-gnueabihf-1-minsize | 664 | 0 | 6 | 39 | 0 |
| arm-linux-gnueabihf-2-release | 665 | 0 | 6 | 39 | 0 |
| arm-linux-gnueabihf-2-minsize | 665 | 0 | 6 | 39 | 0 |

The 6 expected failures in every configuration are test-except, test-hosted-exit-fail and
test-abort-failure, each with its `-native` form.

## Failing tests

None. Every configuration builds and passes, with no timeouts. The glibc `-native` mismatches
seen on eefd017aaa (aarch64: acoshl 2 ulp, expl 1 ulp at a subnormal result, tgammal 3 ulp;
armhf: lround/lroundl at 0x1.fffffffe00000p+30) don't occur at this commit.
