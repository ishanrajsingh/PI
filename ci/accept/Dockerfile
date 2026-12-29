FROM pi-tests
ARG OLD_TEST=no
# a server that accepts every interval
RUN sed -i 's/return interval == 0 || StreamSchedule::is_supported(interval);/return true;/' /PI/proto/server/gnmi_sysrepo.cpp && ! grep -q 'interval == 0 || StreamSchedule' /PI/proto/server/gnmi_sysrepo.cpp
RUN if [ $OLD_TEST = yes ]; then sed -i '/rejected_context.set_deadline/d' /PI/proto/tests/server/test_gnmi.cpp && ! grep -q rejected_context.set_deadline /PI/proto/tests/server/test_gnmi.cpp; fi
RUN uv run make check -j4 TESTS= > /tmp/check.log 2>&1 || { tail -40 /tmp/check.log; exit 1; }
