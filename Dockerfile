FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS build

RUN apk add --no-cache curl

WORKDIR /opt/test-runner
COPY bust_cache .

WORKDIR /opt/test-runner/testlib
RUN curl -R -O https://raw.githubusercontent.com/exercism/fortran/main/testlib/TesterMain.f90

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

RUN apk add --no-cache coreutils jq gfortran libc-dev

WORKDIR /opt/test-runner
COPY --from=build /opt/test-runner/ .

COPY . .

# Compile the testlib once, with the options set by the track's CMakeLists.txt,
# so each run only compiles the solution and its tests.
WORKDIR /opt/test-runner/testlib
RUN gfortran -g -std=f2008 -W -Wall -Wextra -pedantic -fbacktrace -c TesterMain.f90
WORKDIR /opt/test-runner

ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
