#!/bin/bash
set -euo pipefail

# Run as the checkout owner so file permission tests work inside Docker.
useradd -o -u "$(stat -c %u .)" -ms /bin/bash tester
swift --version
su tester -c "swift test --parallel ${1:-}"
if [[ ${1:-} == --enable-code-coverage ]]; then
    bin=$(swift build --show-bin-path)
    # Swift Build can emit Linux test executables without the .xctest suffix.
    mapfile -t tests < <(find "$bin" -type f -executable \
        \( -name '*Tests*' -o -name '*.xctest' \))
    if (( ${#tests[@]} != 1 )); then
        ls -lR "$bin"
        exit 1
    fi
    llvm-cov export -format lcov \
        -instr-profile="$bin/codecov/default.profdata" \
        -ignore-filename-regex='\.build|Tests' \
        "${tests[0]}" > info.lcov
    test -s info.lcov
fi
