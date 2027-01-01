# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
scripts/test-scheduler.sh        # run the SM-2 and CSV checks on the Mac (no simulator)
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding choices, habit cards, paywall text by
  reason, plans, limits, links.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData.
- `Sources/Library/StarterDecks.swift` holds the bundled decks; every card was written for this app.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Everything moves like cards on a table: dealt, lifted, turned, stamped, squared up. No bounce, no loops,
  no plain fades between pages. Use the curves in `Theme/Motion.swift`; with Reduce Motion, fade.
- The three tabs are `Features/Main/TabStrip`, which slides the pages side by side in the order of the bar.
- One sheet can only present from the top page. A sheet with Pro features carries its own `.proSheet`.
- Fixed objects (boxes, card pictures, the tab bar) cap their text size; pages with text scroll.
- The paywall is soft: a close button after onboarding and on every Pro lock. Free limits live in
  `Config/ProLimits.swift`; Pro checks read `AppModel.entitled`.
- Spaced repetition lives in `Sources/Scheduling/` as pure functions with an injected date. Keep it
  free of SwiftUI and SwiftData so `scripts/test-scheduler.sh` can build it alone.
- Fully offline: no network calls, accounts, sync or AI. Speech uses AVSpeechSynthesizer.
- No TODO comments, placeholder text or unused code in finished work.
