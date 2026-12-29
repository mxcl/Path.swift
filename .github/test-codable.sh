#!/bin/bash
set -euo pipefail

# Compile the README snippets together as a client of the public module.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swiftc -emit-module -emit-object -whole-module-optimization -module-name Path \
    -emit-module-path "$tmp/Path.swiftmodule" Sources/*.swift -o "$tmp/Path.o"
{
    echo 'import Foundation'
    echo 'import Path'
    awk '
        /^## Codable$/ { section = 1; next }
        /^#/ && section { exit }
        section && /^```swift$/ { code = 1; next }
        /^```$/ { code = 0 }
        code { print }
    ' README.md
    cat <<'SWIFT'
let strings = try JSONDecoder().decode([String].self, from: data)
precondition(strings == ["", "foo", "../baz"])
precondition(paths == [Path(Path.home), Path.home/"foo", Path.home/"../baz"])
SWIFT
} > "$tmp/main.swift"
swiftc -I "$tmp" "$tmp/main.swift" "$tmp/Path.o" -o "$tmp/example"
"$tmp/example"
