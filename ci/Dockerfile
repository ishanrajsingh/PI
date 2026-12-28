FROM pi
# builds the test programs without running them
RUN uv run make check -j4 TESTS= > /tmp/check.log 2>&1 || { tail -40 /tmp/check.log; exit 1; }
RUN test -x /PI/proto/tests/test_server_gnmi
RUN apt-get update && apt-get install -y --no-install-recommends gdb
COPY run.sh stall.py /
