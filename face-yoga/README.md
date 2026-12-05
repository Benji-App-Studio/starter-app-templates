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

## Set up in five minutes

1. **Open it.** Double-click `Starter.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and accent colours. Or run:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#1F6F5F" --email you@yourapp.com
   ```
3. **Connect RevenueCat.** In RevenueCat create the `pro` entitlement and a default offering with
   `$rc_weekly` and `$rc_annual` packages attached to your App Store products. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key.
   Set `PaywallConfig.style` to `.revenueCat` if you want the paywall designed in the RevenueCat dashboard.
4. **Change the words.** Onboarding questions, paywall copy and plans are in `Sources/Config/`.
5. **Hand the rest to your AI tool.** "Read AGENTS.md and ../DESIGN-SWIFT.md. Replace Features/Home with
   <your core feature>, keep the onboarding, paywall and Settings contracts."

## Ship it

Set your team in Signing & Capabilities, archive (Product › Archive) and upload to App Store Connect.

## Folder map

```
project.yml               XcodeGen spec the .xcodeproj was generated from
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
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
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app (RevenueCat files are compiled by Xcode, not by this script).
- A full `xcodebuild` for a generic simulator destination succeeded with RevenueCat 5.106.0.
- Motion uses one curve family with no bounce (`Theme/Motion.swift`) and falls back to fades under Reduce Motion.
