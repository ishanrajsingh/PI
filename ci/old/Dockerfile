FROM pi-tests
COPY gnmi_sysrepo.cpp stream_schedule.h /PI/proto/server/
RUN touch /PI/proto/server/gnmi_sysrepo.cpp /PI/proto/server/stream_schedule.h && uv run make check -j4 TESTS= > /tmp/check.log 2>&1 || { tail -40 /tmp/check.log; exit 1; }
