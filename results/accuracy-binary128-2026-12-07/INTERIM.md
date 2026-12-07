# Interim: binary128 accuracy, pass A (2026-12-07)

Pass A of the accuracy round: every Table 17 function except atan2pi, compoundn, pown
and rootn (running now), for `new` (dcc31ec499) and `main` (b0aa7ea78a), at
t = 10^4 (10^3 for erfc, lgamma, tgamma, j0, j1, y0, y1), 4 OpenMP threads per run, one
run each. These are small searches (the paper uses t = 10^6), so the values are lower
bounds that pass B (t = 10^5 / 10^4, alternating new and main per function) will raise.
The final results.txt, README.txt, SUMMARY.md and raw output follow when the round ends,
about 2026-12-08 09:30 UTC.

`results-interim.txt` is in the results-format.txt layout. `main` has no j0l, j1l, y0l
or y1l on aarch64. glibc acos is a setup check (t = 10^3).
