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
! grep -hE '\[  FAILED  \] .*StreamSample\.[A-Za-z]+ \(' /tmp/alone.log /tmp/busy.log
