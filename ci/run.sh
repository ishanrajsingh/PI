#!/bin/bash
# run.sh LIMIT ARGS...: runs the gNMI tests, prints the stacks if they hang
limit=$1; shift
./test_server_gnmi "$@" > /tmp/out 2>&1 &
p=$!
for ((i = 0; i < limit; i++)); do kill -0 $p 2>/dev/null || break; sleep 1; done
if kill -0 $p 2>/dev/null; then
  echo "HANG after $limit s, last test: $(grep '\[ RUN' /tmp/out | tail -1)"
  gdb -p $p -batch -ex 'thread apply all bt 25' 2>/dev/null \
    | grep -E '^Thread|Finish|Read|TearDown|Subscri|sr_|pluck|Pluck|wait' | cut -c1-190
  kill -9 $p
  r=1
else
  wait $p; r=$?; echo "FINISHED status $r"
fi
grep -E 'Failure|MEASURE|\[  FAILED  \].*ms|\[       OK' /tmp/out | sed 's/ (.*//' | sort | uniq -c
exit $r
