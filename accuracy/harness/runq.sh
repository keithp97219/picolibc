#!/bin/sh
# runq.sh <queue> <maxthreads>: run exh.sh for each function not yet done, threads sized so
# the machine stays near 60 running threads
D=$(dirname $(readlink -f $0)); cd $D; M=${2:-40}
while read f; do
  [ -z "$f" ] && continue
  [ -e out32/$f.txt ] && continue
  [ -f STOP ] && exit 0
  busy=$(ps -eLo stat= | grep -c '^R')
  T=$((62 - busy)); [ $T -lt 24 ] && T=24; [ $T -gt $M ] && T=$M
  echo "$(date -u +%T) $f T=$T busy=$busy" >> runq.log
  ./exh.sh $f $T >> runq.log 2>&1
done < $1
echo "$(date -u +%T) queue done" >> runq.log
