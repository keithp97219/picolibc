#!/bin/sh
# configure + build the three x86_64 accuracy builds (default config, float and fixed paths)
export PATH=$HOME/bin:$PATH
cd /agentic/picolibc-project/wt-acc/builds
cfg() { d=$1; shift; mkdir -p $d; (cd $d && ../../scripts/do-x86_64-linux-gnu-configure -Dtests=false -Dmultilib=false "$@" > conf.log 2>&1 && ninja -j8 > build.log 2>&1; echo "$d $?") ; }
cfg build-x86_64-linux-gnu &
cfg build-x86_64-linux-gnu-float -Dmath-float-path=float &
cfg build-x86_64-linux-gnu-fixed -Dmath-float-path=fixed &
wait
# before: upstream main
mkdir -p /agentic/picolibc-project/wt-acc-main/builds/build-x86_64-linux-gnu && cd /agentic/picolibc-project/wt-acc-main/builds/build-x86_64-linux-gnu && ../../scripts/do-x86_64-linux-gnu-configure -Dtests=false -Dmultilib=false && ninja -j8
