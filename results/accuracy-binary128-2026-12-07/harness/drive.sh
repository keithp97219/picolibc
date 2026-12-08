#!/bin/sh
# drive.sh: wait for pass A, then run pass A2 (the Table 17 functions added later, and the GNU libc
# reproduction runs), then pass B; at the deadline (epoch $1) touch STOP so no new run starts.
D=$(dirname $(readlink -f $0)); cd $D/../run
( while [ $(date +%s) -lt $1 ]; do sleep 60; done; touch STOP; echo "$(date -u +%T) deadline: STOP" >> sq.log ) &
while pgrep -f 'sq128.sh ../harness/qA 2' > /dev/null; do sleep 30; done
$D/sq128.sh $D/qA2 2 4
$D/sq128.sh $D/qB 2 4
echo "$(date -u +%T) drive done" >> sq.log
