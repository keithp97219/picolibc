#!/bin/sh
# samp128.sh <lib> <fn> <threshold> <threads>: the paper's check_sample.c / check_sample2.c with
# -DUSE_FLOAT128 -DWORST (its GNU libc and icc worst inputs), rounding to nearest, on <lib>'s
# binary128 <fn>l (lib new/main: picolibc from <lib>.a with symbols prefixed <lib>_; lib glibc:
# GNU libc's <fn>f128). One-argument functions also get -extra: the paper's binary128/trig.wc
# (as its doit.icx passes for every function) plus CORE-MATH's src/binary128/<fn>/<fn>q.wc where
# it exists (seeds/q-<fn>.txt). Output in out/<lib>-<fn>-<t>.txt. Run inside the chroot.
D=$(dirname $(readlink -f $0))/../run; cd $D; E=$D/../ext/math_accuracy/binary64
L=$1; f=$2; t=$3; T=$4
src=check_sample.c; ex="-DFOO=$f"; sym=${f}f128
case $f in atan2|atan2pi|hypot|pow) src=check_sample2.c;; pown|rootn|compoundn) src=check_sample2.c; ex="$ex -DUSE_INT64";; esac
case $f in lgamma) ex="-DFOO=mylgamma -DMPFR_FOO=mpfr_mylgamma"; sym=lgammaf128;; tgamma) ex="$ex -DMPFR_FOO=mpfr_gamma";; esac
o=bin/q-$L-$f; mkdir -p out bin
gcc -O3 -fno-builtin -fopenmp -DWORST -DNUMBER=0 -DUSE_FLOAT128 $ex -I$E -c $E/$src -o $o.o || exit 1
[ $L = glibc ] || objcopy --redefine-sym $sym=${L}_${f}l $o.o
[ -f bin/random.o ] || gcc -O3 -c $E/random.c -o bin/random.o
lib=""; [ $L = glibc ] || lib=$L.a
gcc -fopenmp -o $o $o.o bin/random.o $lib -lmpfr -lgmp -lm || exit 1
xf=""
if [ $src = check_sample.c ]; then
  if [ -s ../seeds/q-$f.txt ]; then xf="-extra ../seeds/q-$f.txt"; else xf="-extra $E/../binary128/trig.wc"; fi
fi
s=$(date +%s)
OMP_NUM_THREADS=$T ./$o -threshold $t -nthreads $T -seed $(( $(date +%s) % 100000 + 1 )) -v $xf > out/$L-$f-$t.txt 2>&1
echo "elapsed $(( $(date +%s) - s )) s threads $T threshold $t" >> out/$L-$f-$t.txt
