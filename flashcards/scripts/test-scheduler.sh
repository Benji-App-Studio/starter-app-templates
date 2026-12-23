#!/bin/bash
# Builds the pure SM-2 scheduler with a small test runner and runs it on the Mac. No simulator.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)/scheduler-tests"
xcrun swiftc -swift-version 6 -o "$out" Sources/Scheduling/*.swift scripts/scheduler-tests/main.swift
"$out"
