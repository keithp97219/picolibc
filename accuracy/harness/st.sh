#!/bin/sh
# st.sh: compact progress
cd $(dirname $(readlink -f $0))
echo "$(date -u +%T) load $(cut -d' ' -f1 /proc/loadavg) exh: $(grep -c . runq.log) started, last: $(tail -1 runq.log); search done: $(grep -c ' done ' sq.log) running: $(ps -eo args | grep -c '^/bin/sh ./samp.sh')"
