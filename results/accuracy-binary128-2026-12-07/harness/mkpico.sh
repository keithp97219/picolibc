#!/bin/sh
# mkpico.sh <picolibc build dir> <out.a> <prefix>: libc.a with every symbol picolibc defines
# prefixed <prefix>_, and every symbol it uses but doesn't define (libgcc's soft-fp __addtf3 ...,
# _GLOBAL_OFFSET_TABLE_) left under its own name, so picolibc's libm links into a glibc/MPFR
# process next to glibc's libm. Run inside the chroot.
set -e
B=$(readlink -f $1); O=$(readlink -f $2); P=$3
T=$(mktemp -d)
nm -A $B/libc.a 2>/dev/null | awk '{print $NF, $(NF-1)}' > $T/all
awk '$2 ~ /^[A-TV-Z]$/ && $2 != "U" {print $1}' $T/all | sort -u > $T/def
awk '$2 == "U" {print $1}' $T/all | sort -u > $T/undef
comm -23 $T/undef $T/def | awk -v p=$P '{print p "_" $1, $1}' > $T/keep
echo "_GLOBAL_OFFSET_TABLE_" | awk -v p=$P '{print p "_" $1, $1}' >> $T/keep
objcopy --prefix-symbols=${P}_ $B/libc.a $T/pre.a
objcopy --redefine-syms=$T/keep $T/pre.a $O
echo "$O: $(wc -l < $T/def) defined symbols prefixed, $(wc -l < $T/keep) external symbols kept: $(cut -d' ' -f2 $T/keep | tr '\n' ' ')"
rm -rf $T
