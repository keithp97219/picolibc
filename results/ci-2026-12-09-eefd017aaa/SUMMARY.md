# CI round: linux-arm matrix for eefd017aaa (PR 1510, picolibc new-math)

Commit `eefd017aaa6bcc4e51be8cc70eaa78d53014b934` from https://github.com/picolibc/picolibc.git
`new-math` ("COPYING.picolibc: Update for the libm rework").

## Host

- `uname -a`: `Linux 5.10.274-292.1158.amzn2int.aarch64 #1 SMP Mon Nov 30 23:30:25 UTC 2026 aarch64 aarch64 aarch64 GNU/Linux`
- CPU part `0xd0c` (Arm Neoverse N1, AWS Graviton2), 8 cores; AArch32 runs natively, so both targets ran.
- Debian sid chroot, entered with `chroot --userspec` (hard RLIMIT_CORE unlimited).
- `aarch64-linux-gnu-gcc (Debian 16.2.0-4) 16.2.0` for the aarch64 configurations. A package
  install between the two batches moved it to 16.2.0-5; the aarch64 runs predate that.
- `arm-linux-gnueabihf-gcc (Debian 16.2.0-3) 16.2.0`, glibc 2.43 (Debian 2.43-7), ninja 1.13.2.
- **meson:** `/opt/picolibc-ci/meson-stable/bin` doesn't exist here, so the system meson 1.12.1 was used.

## Commands

For each `<target>` × `<n>` × `<buildtype>`, in `builds/build-<target>-<n>-<buildtype>`:

```
../../scripts/do-<target>-configure -Dwerror=true -Ddebug=false <flags n> --buildtype <buildtype> > configure.log 2>&1 &&
ninja -j4 > ninja.log 2>&1 &&
meson test -t 20 --num-processes 4 --print-errorlogs > test.log 2>&1
```

with the request's flag sets 0-2. Two configurations ran at a time, hence `-j4` and
`--num-processes 4`; otherwise as requested. No stress runs.

The armhf configurations with `-Dsanitize=undefined` (flag sets 0 and 1) first stopped in ninja: the
`-native` test-input generators couldn't load `libubsan.so.1`, because the chroot had no armhf
UBSan runtime. `libubsan1:armhf` was installed and those four were rerun from scratch; the
counts below are from the reruns.

## Results

| Configuration | Ok | Fail | Expected Fail | Skipped | Timeout |
|---|---|---|---|---|---|
| aarch64-linux-gnu-0-release | 657 | 3 | 6 | 41 | 0 |
| aarch64-linux-gnu-0-minsize | 657 | 3 | 6 | 41 | 0 |
| aarch64-linux-gnu-1-release | 660 | 3 | 6 | 38 | 0 |
| aarch64-linux-gnu-1-minsize | 660 | 3 | 6 | 38 | 0 |
| aarch64-linux-gnu-2-release | 662 | 3 | 6 | 37 | 0 |
| aarch64-linux-gnu-2-minsize | 662 | 3 | 6 | 37 | 0 |
| arm-linux-gnueabihf-0-release | 659 | 1 | 6 | 43 | 0 |
| arm-linux-gnueabihf-0-minsize | 659 | 1 | 6 | 43 | 0 |
| arm-linux-gnueabihf-1-release | 663 | 1 | 6 | 39 | 0 |
| arm-linux-gnueabihf-1-minsize | 663 | 1 | 6 | 39 | 0 |
| arm-linux-gnueabihf-2-release | 664 | 1 | 6 | 39 | 0 |
| arm-linux-gnueabihf-2-minsize | 664 | 1 | 6 | 39 | 0 |

The 6 expected failures in every configuration are test-except, test-hosted-exit-fail and
test-abort-failure, each with its `-native` form. There were no timeouts.

## Failing tests

All four failing tests are `-native` builds, so they are GNU libc 2.43's results compared with the
test vectors on real hardware. No picolibc-built test failed. Output copied verbatim from
`meson-logs/testlog.txt` (every got/want line, every exception or errno line, and the
`/* host */` row before each FAILED); the output was identical in every configuration listed.

### test-math-hyperbolic-native (exit status 1)

Configurations: aarch64-linux-gnu-0-minsize, aarch64-linux-gnu-0-release, aarch64-linux-gnu-1-minsize, aarch64-linux-gnu-1-release, aarch64-linux-gnu-2-minsize, aarch64-linux-gnu-2-release

```
  136 0x1.12d756cbf3710996p+0 got 0x1.867fe05a5904e1a90061b3ab467p-2 want 0x1.867fe05a5904e1a90061b3ab4672p-2 ulp 2
    { "acosh",                0, 0, 2, 2 }, /* host */
FAILED
acosh: FAILED
```

### test-math-exponential-native (exit status 1)

Configurations: aarch64-linux-gnu-0-minsize, aarch64-linux-gnu-0-release, aarch64-linux-gnu-1-minsize, aarch64-linux-gnu-1-release, aarch64-linux-gnu-2-minsize, aarch64-linux-gnu-2-release

```
  137 -0x1.62da3a097d70cc58p+13 got 0x0.de486d24f16a25c5833fb93ce4d8p-16382 want 0x0.de486d24f16a25c5833fb93ce4d7p-16382 ulp 1
    { "exp",                  1, 1, 1, 1 }, /* host */
FAILED
exp: FAILED
```

### test-math-error_gamma-native (exit status 1)

Configurations: aarch64-linux-gnu-0-minsize, aarch64-linux-gnu-0-release, aarch64-linux-gnu-1-minsize, aarch64-linux-gnu-1-release, aarch64-linux-gnu-2-minsize, aarch64-linux-gnu-2-release

```
   92 -0x1.19f45bca668b9p+5 got 0x1.fdda32f55d0b5282475088bfe2ep-133 want 0x1.fdda32f55d0b5282475088bfe2e3p-133 ulp 3
    { "tgamma",               0, 0, 2, 3 }, /* host */
FAILED
tgamma: FAILED
```

### test-math-nearest_integer-native (exit status 1)

Configurations: arm-linux-gnueabihf-0-minsize, arm-linux-gnueabihf-0-release, arm-linux-gnueabihf-1-minsize, arm-linux-gnueabihf-1-release, arm-linux-gnueabihf-2-minsize, arm-linux-gnueabihf-2-release

```
  special 13 lround( 0x1.fffffffe00000p+30 ) got -2147483648 want 2147483647
  special 14 lround( 0x1.fffffffe00001p+30 ) got -2147483648 want 2147483647
  special 13 lroundl( 0x1.fffffffe00000p+30 ) got -2147483648 want 2147483647
  special 14 lroundl( 0x1.fffffffe00001p+30 ) got -2147483648 want 2147483647
    { "lround",               0, 0, 0, 0 }, /* host */
FAILED
lround: FAILED
```

