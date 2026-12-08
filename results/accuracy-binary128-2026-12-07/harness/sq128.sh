#!/bin/sh
# sq128.sh <queue> <parallel> <threads>: run samp128.sh <lib> <fn> <t> <threads> for each
# "<lib> <fn> <t>" queue line not yet done (out/<lib>-<fn>-<t>.txt exists). Run inside the chroot.
D=$(dirname $(readlink -f $0))/../run; cd $D
grep -v '^#' $1 | xargs -P ${2:-2} -L 1 sh -c 'cd '$D'; [ -f STOP ] && exit 0; [ -e out/$0-$1-$2.txt ] && exit 0; echo "$(date -u +%T) start $0 $1 $2" >> sq.log; ../harness/samp128.sh $0 $1 $2 '${3:-4}'; echo "$(date -u +%T) done $0 $1 $2 $(grep -h "\[" out/$0-$1-$2.txt | grep -v "gives" | tail -1)" >> sq.log'
echo "$(date -u +%T) queue $1 done" >> sq.log
