#!/bin/sh
# mkpico.sh <picolibc build dir> <out.a> <prefix>: libc.a with every symbol prefixed <prefix>_
# (so picolibc's libm links into a glibc/MPFR process next to glibc's libm and other builds)
B=$(readlink -f $1); O=$(readlink -f $2); P=$3
x86_64-linux-gnu-objcopy --prefix-symbols=${P}_ --redefine-sym ${P}__GLOBAL_OFFSET_TABLE_=_GLOBAL_OFFSET_TABLE_ $B/libc.a $O
