# binary128 accuracy: picolibc new vs main (aarch64, 2026-12-07)

Method: the paper's check_sample.c / check_sample2.c with -DUSE_FLOAT128 -DWORST, round to nearest,
on picolibc's binary128 long double functions (aarch64 long double is binary128). See README.txt.
Values are the largest error found (ulps, three digits rounded up as the paper prints them); they
are lower bounds from searches smaller than the paper's (t = 10^5 rather than 10^6, last column).

- **new** = dcc31ec499 (claude/math-accuracy, "1.8.13"); **main** = b0aa7ea78a (upstream main, "1.8.12+").
- The setup reproduces the paper's GNU libc 2.44 column exactly for the six functions checked with
  this machine's glibc 2.43: acos 1.28, erfc 4.38, exp 0.751, log1p 3.51, sin 1.52, pow 30.3.

## Largest errors for new

Every function is under 1 ulp. The largest: tan 0.904, tanpi 0.904, erf 0.841, asinpi 0.797,
cos 0.785, cospi 0.785, sin 0.784, sinpi 0.780, acos 0.776, atan2 0.773.

## Where new is worse than main

- exp2: new 0.756, main 0.751.
- compoundn: new 0.528, main 0.500 (both at t = 10^4).

Everywhere else new is equal or better, often by a lot.

## Functions over 1 ulp

- new: none.
- main: acos 1.09, acosh 4.00, asin 1.42, asinh 3.95, atanh 3.89, cosh 2.81, erf 1.42,
  erfc 6.09, exp 2.30, exp10 1.45, expm1 1.64, log 1.05, log10 2.01, log1p 3.51, log2 3.31,
  sinh 6.12, tanh 2.39, acospi 1.75, asinpi 2.19, atanpi 1.59, cospi 1.23, exp10m1 2.11,
  exp2m1 2.11, log10p1 3.47, log2p1 3.35, sinpi 1.23, tanpi 1.71, atan2 1.36, atan2pi 1.78,
  pow 30.3, pown 1.41, rootn 1.97, and:
  - sin, cos, tan 1.69e16 (huge arguments, e.g. 0x9.a6fdbee0e0d67cf170570fbeb6ep+16380 for sin and tan:
    no full argument reduction);
  - lgamma and tgamma Inf: an infinite result where the true value is finite (lgamma at -0x5.a837d1198a72e5a89695db79896cp-13792, tgamma at -0xc.c42299ea23b98p-8252).
- main has no j0l, j1l, y0l, y1l on aarch64.

## All functions

| function | new | main | GNU libc 2.44 (paper) | t (new / main) |
|---|---|---|---|---|
| acos | 0.776 | 1.09 | 1.28 | 10^5 / 10^5 |
| acosh | 0.504 | 4.00 | 4.00 | 10^5 / 10^5 |
| asin | 0.674 | 1.42 | 1.20 | 10^5 / 10^5 |
| asinh | 0.500 | 3.95 | 3.95 | 10^5 / 10^5 |
| atan | 0.767 | 0.862 | 1.41 | 10^5 / 10^5 |
| atanh | 0.509 | 3.89 | 3.89 | 10^5 / 10^5 |
| cbrt | 0.500 | 0.667 | 0.736 | 10^5 / 10^5 |
| cos | 0.785 | 1.69e16 | 1.52 | 10^5 / 10^5 |
| cosh | 0.550 | 2.81 | 1.92 | 10^5 / 10^5 |
| erf | 0.841 | 1.42 | 1.42 | 10^5 / 10^5 |
| erfc | 0.761 | 6.09 | 4.38 | 10^4 / 10^4 |
| exp | 0.758 | 2.30 | 0.751 | 10^5 / 10^5 |
| exp10 | 0.759 | 1.45 | 2.00 | 10^5 / 10^5 |
| exp2 | 0.756 | 0.751 | 1.08 | 10^5 / 10^5 |
| expm1 | 0.596 | 1.64 | 1.64 | 10^5 / 10^5 |
| j0 | 0.567 | not provided | 4.10e32 | 10^4 / - |
| j1 | 0.565 | not provided | 3.57e33 | 10^4 / - |
| lgamma | 0.500 | Inf | 13.0 | 10^4 / 10^4 |
| log | 0.501 | 1.05 | 1.05 | 10^5 / 10^5 |
| log10 | 0.500 | 2.01 | 2.01 | 10^5 / 10^5 |
| log1p | 0.501 | 3.51 | 3.51 | 10^5 / 10^5 |
| log2 | 0.527 | 3.31 | 3.31 | 10^5 / 10^5 |
| sin | 0.784 | 1.69e16 | 1.52 | 10^5 / 10^5 |
| sinh | 0.598 | 6.12 | 2.07 | 10^5 / 10^5 |
| sqrt | 0.500 | 0.500 | 0.500 | 10^5 / 10^5 |
| tan | 0.904 | 1.69e16 | 1.47 | 10^5 / 10^5 |
| tanh | 0.559 | 2.39 | 2.39 | 10^5 / 10^5 |
| tgamma | 0.646 | Inf | 10.7 | 10^4 / 10^4 |
| y0 | 0.565 | not provided | 1.69e33 | 10^4 / - |
| y1 | 0.563 | not provided | 3.47e33 | 10^4 / - |
| acospi | 0.646 | 1.75 | 1.70 | 10^5 / 10^5 |
| asinpi | 0.797 | 2.19 | 1.86 | 10^5 / 10^5 |
| atanpi | 0.732 | 1.59 | 2.32 | 10^5 / 10^5 |
| cospi | 0.785 | 1.23 | 1.79 | 10^5 / 10^5 |
| exp10m1 | 0.750 | 2.11 | 3.25 | 10^5 / 10^5 |
| exp2m1 | 0.750 | 2.11 | 2.23 | 10^5 / 10^5 |
| log10p1 | 0.750 | 3.47 | 3.47 | 10^5 / 10^5 |
| log2p1 | 0.750 | 3.35 | 3.35 | 10^5 / 10^5 |
| rsqrt | 0.500 | 0.500 | 1.50 | 10^5 / 10^5 |
| sinpi | 0.780 | 1.23 | 1.79 | 10^5 / 10^5 |
| tanpi | 0.904 | 1.71 | 3.03 | 10^5 / 10^5 |
| atan2 | 0.773 | 1.36 | 1.89 | 10^5 / 10^5 |
| atan2pi | 0.660 | 1.78 | 2.81 | 10^5 / 10^5 |
| hypot | 0.500 | 1.00 | 0.792 | 10^5 / 10^5 |
| pow | 0.751 | 30.3 | 30.3 | 10^5 / 10^5 |
| compoundn | 0.528 | 0.500 | 3.80 | 10^4 / 10^4 |
| pown | 0.752 | 1.41 | 15.7 | 10^4 / 10^4 |
| rootn | 0.500 | 1.97 | 1.97 | 10^4 / 10^4 |
