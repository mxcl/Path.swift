#!/bin/bash
set -euo pipefail

# Run as the checkout owner so file permission tests work inside Docker.
useradd -o -u "$(stat -c %u .)" -ms /bin/bash tester
swift --version
su tester -c "swift test --parallel ${1:-}"
if [[ ${1:-} == --enable-code-coverage ]]; then
    bin=$(swift build --show-bin-path)
    # Swift 6.4 links the library into the test bundle, separate from the runner.
    llvm-cov export -format lcov \
        -instr-profile="$bin/codecov/default.profdata" \
        -ignore-filename-regex='\.build|Tests' \
        "$bin/PathTests.so" > info.lcov
    grep -q '^SF:.*/Sources/Path.swift$' info.lcov
fi
