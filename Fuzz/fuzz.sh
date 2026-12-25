#!/bin/sh
# Builds the fuzzer with libFuzzer and AddressSanitizer, and runs it. Options are passed to libFuzzer, for example
# -max_total_time=600, or -jobs=8 -workers=8 to run eight fuzzers at once. See README.md.
set -eu
cd "$(dirname "$0")"

swift build -c release --build-path .build-fuzz --product MAPIFuzz \
    -Xswiftc -sanitize=fuzzer,address -Xswiftc -parse-as-library -Xswiftc -DFUZZING \
    -Xcc -fsanitize=fuzzer-no-link,address

# The inputs that reach new code are kept in the corpus folder, so each run carries on from the last one. Crashes, hangs
# and leaks are written to artifacts.
corpus=${CORPUS:-corpus}
rm -rf .build-fuzz/seeds
mkdir -p "$corpus" artifacts
# This exits partway through the program, when some memory is still in use.
ASAN_OPTIONS=detect_leaks=0 WRITE_SEEDS=.build-fuzz/seeds .build-fuzz/release/MAPIFuzz

status=0
.build-fuzz/release/MAPIFuzz "$corpus" .build-fuzz/seeds -artifact_prefix=artifacts/ -max_len=4096 -timeout=10 \
    -rss_limit_mb=4096 "$@" || status=$?
if [ -n "$(ls artifacts)" ]; then
    echo "The fuzzer found inputs that fail:"
    ls -l artifacts
    exit 1
fi
exit $status
