#!/bin/bash
# run.sh LIMIT ARGS...: runs the gNMI tests, prints the stacks if they hang
limit=$1; shift
python3 /stall.py > /tmp/stall & s=$!
./test_server_gnmi "$@" > /tmp/out 2>&1 &
p=$!
for ((i = 0; i < limit; i++)); do kill -0 $p 2>/dev/null || break; sleep 1; done
if kill -0 $p 2>/dev/null; then
  echo "HANG after $limit s, last test: $(grep '\[ RUN' /tmp/out | tail -1)"
  gdb -p $p -batch -ex 'thread apply all bt 25' 2>/dev/null | grep -E '^Thread|Finish|TearDown|Subscri|sr_' | cut -c1-190
  kill -9 $p; r=1
else
  wait $p; r=$?; echo "FINISHED status $r"
fi
kill $s
grep -E 'MEASURE|\[  FAILED  \].*ms|\[       OK' /tmp/out | sed 's/ (.*//' | sort | uniq -c
echo "machine: $(grep -c MACHINE /tmp/stall) late sleeps, $(grep -c DISK /tmp/stall) slow syncs; server: $(grep -c SLOW /tmp/out) slow reads"
sort -t: -k2 -n -r /tmp/stall | head -8; grep SLOW /tmp/out | head -12
grep -E -A7 ': Failure' /tmp/out | grep -vE '^WROTE|^DELETE' | head -60
exit $r
