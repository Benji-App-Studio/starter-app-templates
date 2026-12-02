# Starter base (native SwiftUI)

The shared starting point the ten templates are built from: onboarding that personalizes the app, a
hard paywall wired for RevenueCat with a built-in mock purchase, a placeholder core feature stored with
SwiftData, and Settings. Native iOS only (SwiftUI, iOS 26, Swift 6). Use it to build a niche that is not
in the repo; copy the plumbing, then design the screens for your niche (see `../DESIGN-SWIFT.md`).

## Features

- One-screen onboarding: the header and button stay put while each question changes in place
- Hard paywall (no close) with plan selection, computed weekly price and savings, trial wording
- RevenueCat behind one protocol; a mock purchase when no key is set, so everything runs out of the box
- SwiftData example model, list, add sheet and empty state
- Settings: Theme, Status, Restore purchases, Manage subscription (native sheet), Terms, Privacy, Rate,
  Contact, Version, and Reset app in debug builds

## Run it

Open `Starter.xcodeproj` in Xcode 26 or later, pick an iPhone simulator or your phone, press Run.
Xcode fetches the RevenueCat package the first time. No key is needed: the paywall uses the mock purchase.

## Connect RevenueCat

1. In RevenueCat create the `pro` entitlement, a default offering with `$rc_weekly` and `$rc_annual`
   packages, and attach your App Store products.
2. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key. Set `PaywallConfig.style` to `.revenueCat` to show the dashboard paywall instead of the custom one.
3. Test purchases on a device or with a StoreKit configuration.

## Rebrand

```bash
scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#1F6F5F"
```

Then ask your AI coding tool: "Read AGENTS.md and ../DESIGN-SWIFT.md. Rename the copy in
Sources/Config to fit <your niche>, replace Features/Home with <your core feature>, and keep the
onboarding, paywall and Settings contracts."

## Ship it

Set your team in Signing & Capabilities, archive (Product › Archive) and upload to App Store Connect.

## Folder map

```
project.yml               XcodeGen spec the .xcodeproj was generated from
Config/                   App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  StarterApp.swift        app entry, model container, environment
  RootView.swift          onboarding → paywall → app, crossfaded; MainView tabs
  Config/                 AppConfig, OnboardingConfig, PaywallConfig: the copy a non-coder edits
  State/AppModel.swift    persisted onboarding, answers, entitlement, appearance
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colors, spacing, type, motion, primary button, alerts
  Data/                   SwiftData models
  Features/               Onboarding, Paywall, Home, Settings
  Resources/              Assets, Info.plist
scripts/check.sh          type-check every Swift file for iOS, no simulator
scripts/rebrand.sh        display name, bundle id, accent color
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app (RevenueCat files are compiled by Xcode, not by this script).
- A full `xcodebuild` for a generic simulator destination succeeded with RevenueCat 5.106.0.
- Motion uses one curve family with no bounce (`Theme/Motion.swift`) and falls back to fades under Reduce Motion.
