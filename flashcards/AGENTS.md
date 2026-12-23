# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
scripts/test-scheduler.sh        # run the SM-2 scheduler checks on the Mac (no simulator)
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, links.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData.
- `Sources/Library/StarterDecks.swift` holds the bundled decks; every card was written for this app.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: a close button after onboarding and on every Pro lock. Free limits live in
  `Config/ProLimits.swift`; Pro checks read `AppModel.entitled`.
- Spaced repetition lives in `Sources/Scheduling/` as pure functions with an injected date. Keep it
  free of SwiftUI and SwiftData so `scripts/test-scheduler.sh` can build it alone.
- Fully offline: no network calls, accounts, sync or AI. Speech uses AVSpeechSynthesizer.
- No TODO comments, placeholder text or unused code in finished work.
