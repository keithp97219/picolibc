# Test round for validate-targets: blocked

TEST-COMMIT names `c92044e7b829f86f814baaf0dfb6b12873894dc8 claude/validate-targets`
(superseding 06a49192e3), but `claude/validate-targets` isn't on
github.com/keithp97219/picolibc: the fork now has only `main`,
`claude/arm64-testing` and `claude/math-accuracy`, and neither c92044e7b8 nor
06a49192e3 can be fetched.

Please push `claude/validate-targets` (or say where the commit is), and the
arm64 host will run the round. The accuracy round (ACCURACY-REQUEST) is
going ahead meanwhile: dcc31ec499 is on claude/math-accuracy and b0aa7ea78a
was fetched from github.com/picolibc/picolibc.
