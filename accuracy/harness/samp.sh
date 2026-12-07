#!/bin/sh
# samp.sh <lib> <fn> <TYPE> <threshold> <threads>: the paper's check_sample.c / check_sample2.c
# (TYPE FLOAT/DOUBLE/LDOUBLE, rndn, -DWORST with Newlib's list first, -extra with the
# CORE-MATH/Lefevre worst cases) on picolibc's function from <lib>.a; output in out-<TYPE>/<lib>-<fn>.txt
D=$(dirname $(readlink -f $0)); cd $D; E=$D/../ext/math_accuracy/binary64
L=$1; f=$2; TY=$3; t=$4; T=$5
case $f in atan2|atan2pi|hypot|pow) src=check_sample2.c; ex="";; powr) src=check_sample2.c; ex="-DMPFR_FOO=mpfr_powr";; pown|rootn|compoundn) src=check_sample2.c; ex=-DUSE_INT64;;
  jn|yn) src=check_sample2.c; ex="-DUSE_INT64 -DMPFR_FOO=mpfr_${f}w";; *) src=check_sample.c; ex="";; esac
case $f in jn|yn) ;; *) ex="$ex -DFOO=$f";; esac
case $f in lgamma) ex="$ex -DMPFR_FOO=mpfr_mylgamma";; tgamma) ex="$ex -DMPFR_FOO=mpfr_gamma";; esac
case $TY in FLOAT) sym=${f}f; sd=f32; tj=float;; DOUBLE) sym=$f; sd=d64; tj=double;; LDOUBLE) sym=${f}l; sd=d80; tj="long double";; esac
case $f in jn|yn) ex="$ex -DFOO=${f}w -DLIBFN=${L}_$sym -DWNAME=${f}w$(echo $sym | sed "s/^$f//") -include $D/jnshim.h";; esac
yr=""; case $f in jn|yn) yr="-ymin 0 -ymax 200";; esac
o=bin/s-$TY-$L-$f; mkdir -p out-$TY
gcc -O3 -fno-builtin -fopenmp -DNO_FLOAT128 -DWORST -DNUMBER=3 -DUSE_$TY $ex -I$E -c $E/$src -o $o.o || exit 1
objcopy --redefine-sym $sym=${L}_$sym $o.o
[ -f bin/random.o ] || gcc -O3 -c $E/random.c -o bin/random.o
gcc -no-pie -fopenmp -o $o $o.o bin/random.o $L.a -lmpfr -lgmp -lm || exit 1
xf=""; sf=$f; [ $f = compoundn ] && sf=none
[ -s ../seeds/$sd-$sf.txt ] && [ "$ex" != "-DUSE_INT64" ] && xf="-extra ../seeds/$sd-$sf.txt"
# binary80 without CORE-MATH cases: the paper's binary80 trig.wc, as its doit.icx passes for every function
[ -z "$xf" ] && [ $TY = LDOUBLE ] && [ $src = check_sample.c ] && xf="-extra $D/../ext/math_accuracy/binary80/trig.wc"
s=$(date +%s)
OMP_NUM_THREADS=$T ./$o -threshold $t -nthreads $T -seed $(( $(date +%s) % 100000 + 1 )) -v $xf $yr > out-$TY/$L-$f-$t.txt 2>&1
echo "elapsed $(( $(date +%s) - s )) s threads $T threshold $t" >> out-$TY/$L-$f-$t.txt
