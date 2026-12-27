#!/bin/bash
# Compares the variants of the server under CPU load, in alternating rounds.
cd /PI
libs=proto/server/.libs
so=$(readlink -f $libs/libpigrpcserver.so)
for v in old grid reset; do
  cp "ci/$v.cpp.txt" proto/server/gnmi_sysrepo.cpp
  uv run make -C proto/server > /tmp/build.log 2>&1 || { tail -30 /tmp/build.log; exit 1; }
  so=$(readlink -f $libs/libpigrpcserver.so); cp "$so" "/tmp/$v.so"
done
cd proto/tests
run() { cp "/tmp/$1.so" "$so"; ./test_server_gnmi --gtest_filter="$2" --gtest_repeat="$3" >> "/tmp/$1.$4.log" 2>&1; }
so=/PI/proto/server/.libs/$(basename "$so")
count() { for v in old grid reset; do echo "== $v, $1"; grep -oE '\[ +(OK|FAILED) +\] [A-Za-z]+\.[A-Za-z]+ \(' "/tmp/$v.$1.log" | sort | uniq -c; done; }
for v in old grid reset; do run $v '*StreamSample*' 3 idle; done
count idle
for _ in $(seq "$(nproc)"); do (while :; do :; done) & done
for _ in 1 2 3 4; do for v in old grid reset; do run $v '*StreamSample*' 10 busy; done; done
kill $(jobs -p)
count busy
