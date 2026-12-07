#!/bin/sh
# sq.sh <queue> <parallel>: run samp.sh <lib> <fn> <TYPE> <t> 3 for each queue line not yet done
D=$(dirname $(readlink -f $0)); cd $D
grep -v '^#' $1 | while read l; do echo "$l"; done | xargs -P ${2:-4} -L 1 sh -c 'D='$D'; cd $D; [ -f STOP ] && exit 0; [ -e out-$2/$0-$1-$3.txt ] && exit 0; echo "$(date -u +%T) start $0 $1 $2 $3" >> sq.log; ./samp.sh $0 $1 $2 $3 3; echo "$(date -u +%T) done $0 $1 $2 $(grep -h "\[" out-$2/$0-$1-$3.txt | tail -1)" >> sq.log'
echo "$(date -u +%T) queue $1 done" >> sq.log
