#!/usr/bin/env bash
# Build-speed tests: run N copies of Fastify v5.12.9 at once (install, then unit tests).
# Usage: btest.sh LABEL N
set -u
LABEL=$1; N=$2
SRC=/home/orca/orca-worktrees/fastify-b1
BASE=/home/orca/btest/$LABEL
OUT=/root/orca-test/btest-results.csv
LOGDIR=/root/orca-test/btest-logs; mkdir -p $LOGDIR
[ -s $OUT ] || echo "label,copy,phase,wall_s,exit,peak_rss_kb,tests,pass,fail" > $OUT
rm -rf $BASE; sudo -u orca mkdir -p $BASE
for i in $(seq 1 $N); do sudo -u orca git clone -q --branch orca-test-base $SRC $BASE/c$i; done
# logger every ~2 s
( while true; do RUN=$LABEL WT_DIR=$BASE AGENT=claude /root/orca-test/collect.sh; sleep 1; done ) & MON=$!
note(){ echo "$(date -u +%H:%M:%S) $*" >> /root/orca-test/setup-log.txt; }
run_phase(){  # $1 = install|unit
  local phase=$1 pids=""
  note "$LABEL start $phase x$N"
  for i in $(seq 1 $N); do
    if [ $phase = install ]; then cmd="npm install --no-audit --no-fund --loglevel=error"; else cmd="npm run unit"; fi
    ( cd $BASE/c$i && /usr/bin/time -f "%e %x %M" -o $LOGDIR/$LABEL-c$i-$phase.time sudo -u orca -H bash -c "$cmd" > $LOGDIR/$LABEL-c$i-$phase.log 2>&1 ) &
    pids="$pids $!"
  done
  wait $pids
  note "$LABEL end $phase"
}
run_phase install
for i in $(seq 1 $N); do read w x m < $LOGDIR/$LABEL-c$i-install.time; echo "$LABEL,c$i,install,$w,$x,$m,,," >> $OUT; done
run_phase unit
for i in $(seq 1 $N); do
  read w x m < $LOGDIR/$LABEL-c$i-unit.time
  L=$LOGDIR/$LABEL-c$i-unit.log
  t=$(awk '/^ℹ tests /{print $3}' $L); p=$(awk '/^ℹ pass /{print $3}' $L); f=$(awk '/^ℹ fail /{print $3}' $L)
  echo "$LABEL,c$i,unit,$w,$x,$m,$t,$p,$f" >> $OUT
done
kill $MON
note "$LABEL done; disk $(du -sh $BASE | cut -f1)"
