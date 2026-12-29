#!/bin/bash
# Type-checks every Swift file for iOS without building or booting a simulator. The flags match
# project.yml (Swift 6, MainActor by default, approachable concurrency). RevenueCat files are
# skipped by `#if canImport` here; Xcode compiles them once the package is resolved.
set -euo pipefail
cd "$(dirname "$0")/.."
flags=(-typecheck -parse-as-library -target arm64-apple-ios26.0-simulator -swift-version 6
  -default-isolation MainActor
  -enable-upcoming-feature NonisolatedNonsendingByDefault
  -enable-upcoming-feature InferIsolatedConformances)
find Sources -name '*.swift' -print0 | xargs -0 xcrun -sdk iphonesimulator swiftc "${flags[@]}" &
app=$!
# The widget extension: its own files and the ones project.yml shares with it.
xcrun -sdk iphonesimulator swiftc "${flags[@]}" -application-extension Widgets/*.swift \
  Sources/Features/Focus/Engine/FocusActivityAttributes.swift \
  Sources/Theme/Theme.swift Sources/Theme/Color+Theme.swift Sources/Config/AppConfig.swift
wait "$app"
echo "Type-check passed"
