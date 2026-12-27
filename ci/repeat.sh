#!/bin/bash
# Repeats the subscription tests, first alone and then with busy CPUs.
cd /PI/proto/tests
run() {
  ./test_server_gnmi --gtest_filter='*Subscribe*' --gtest_repeat="$1" > "/tmp/$2.log" 2>&1
  echo "== $2: $1 repetitions"
  grep -oE '\[ +(OK|FAILED) +\] [A-Za-z]+\.[A-Za-z]+ \(' "/tmp/$2.log" | sort | uniq -c
}
run 15 alone
for _ in $(seq "$(nproc)"); do (while :; do :; done) & done
run 15 busy
kill $(jobs -p)
for log in /tmp/alone.log /tmp/busy.log; do
  n=$(grep -cE '\[ +(OK|FAILED) +\] .*NoHeartbeat \(' "$log")
  [ "$n" -eq 15 ] || { echo "new test ran $n times in $log"; exit 1; }
done
grep -hE -A8 'test_gnmi.cpp:[0-9]+: Failure' /tmp/alone.log /tmp/busy.log | head -60
! grep -hE '\[  FAILED  \] .*StreamSample\.[A-Za-z]+ \(' /tmp/alone.log /tmp/busy.log
