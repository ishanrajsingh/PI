#!/bin/bash
# Usage: variant.sh <old|naive>. The new test must fail, the other sample tests must pass.
set -eo pipefail
cd /PI
cp "ci/$1.cpp.txt" proto/server/gnmi_sysrepo.cpp
uv run make -C proto/server > /tmp/build.log 2>&1 || { tail -40 /tmp/build.log; exit 1; }
rm -f proto/tests/test_server_gnmi proto/tests/.libs/test_server_gnmi
uv run make -C proto/tests test_server_gnmi >> /tmp/build.log 2>&1 || { tail -40 /tmp/build.log; exit 1; }
cd proto/tests
set +e
./test_server_gnmi --gtest_filter='*StreamSample.SuppressRedundantNoHeartbeat' > /tmp/new.log 2>&1
rc=$?
./test_server_gnmi --gtest_filter='*Subscribe*-*SuppressRedundantNoHeartbeat' > /tmp/rest.log 2>&1
rest=$?
grep -E 'Failure|Expected|actual|Which|Value of|f\.wait|change_sample|\[  (FAILED|     OK)|\[  PASSED' /tmp/new.log
echo "--- other subscription tests"
grep -E 'Failure|\[  FAILED|\[       OK|\[  PASSED' /tmp/rest.log
echo "variant $1: new test exit $rc, other tests exit $rest"
grep -q 'SuppressRedundant (' /tmp/rest.log || { echo 'other tests did not run'; exit 1; }
grep -q '  FAILED  \] .*SuppressRedundantNoHeartbeat' /tmp/new.log && grep -q 'test_gnmi.cpp:.*Failure' /tmp/new.log
