FROM pi-tests
COPY gnmi_sysrepo.cpp /PI/proto/server/gnmi_sysrepo.cpp
COPY test_gnmi.cpp /PI/proto/tests/server/test_gnmi.cpp
RUN touch /PI/proto/server/gnmi_sysrepo.cpp /PI/proto/tests/server/test_gnmi.cpp && uv run make check -j4 TESTS= > /tmp/check.log 2>&1 || { tail -40 /tmp/check.log; exit 1; }
RUN ! grep -q StreamSchedule /PI/proto/server/gnmi_sysrepo.cpp
