#!/bin/bash
# Builds the pure logic (the SM-2 scheduler and the CSV reader) with a small test runner and runs it
# on the Mac. No simulator.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)/scheduler-tests"
xcrun swiftc -swift-version 6 -o "$out" Sources/Scheduling/*.swift Sources/Services/CSV.swift \
  Sources/Services/CSVRow.swift scripts/scheduler-tests/main.swift
"$out"
