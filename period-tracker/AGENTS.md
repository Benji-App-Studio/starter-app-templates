# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file (name, bundle id, team, links, accent). `scripts/rebrand.sh` fills it.
- `Sources/Config/` is the copy a non-coder edits: paywall text, plans and reviews, symptoms and
  options (`CycleConfig`), routines, articles, links.
- `Sources/Features/Onboarding/Steps/` holds the onboarding questions; `OnboardingStep` sets their order.
- `Sources/Features/Cycle/CycleMath.swift` is the only place predictions are made. Keep it pure.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds answers, settings and what the root view routes on. Day logs
  are SwiftData (`Data/DayLog.swift`), one record per day; `Data/DayLogs.swift` fetches and deletes.
- `RootView` decides onboarding → app. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: a close X in onboarding, and a sheet from locked features via
  `model.presentPaywall(_:)` with the reason it opened. Keep tracking and predictions free.
- Predictions are estimates. Never word anything as medical advice or birth control.
- No account, no server, no HealthKit: everything stays on the device.
- No TODO comments, placeholder text or unused code in finished work.
