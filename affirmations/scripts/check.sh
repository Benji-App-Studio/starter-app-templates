#!/bin/bash
# Type-checks every Swift file for iOS without building or booting a simulator. The flags match
# project.yml (Swift 6, approachable concurrency; the app is MainActor by default, the widget is
# not). RevenueCat files are skipped by `#if canImport` here; Xcode compiles them once the package
# is resolved. The widget is checked as its own module, with the library code it shares.
set -euo pipefail
cd "$(dirname "$0")/.."
flags=(-typecheck -parse-as-library -target arm64-apple-ios26.0-simulator -swift-version 6
  -enable-upcoming-feature NonisolatedNonsendingByDefault
  -enable-upcoming-feature InferIsolatedConformances)
find Sources -name '*.swift' -print0 | xargs -0 xcrun -sdk iphonesimulator swiftc "${flags[@]}" \
  -default-isolation MainActor
find Widget Sources/Library -name '*.swift' -print0 | xargs -0 xcrun -sdk iphonesimulator swiftc "${flags[@]}" \
  -application-extension
echo "Type-check passed"
