# Notes for AI coding agents

Deepflow, a focus timer. Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, UserNotifications, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md`
if this app lives in the templates repo (its "Deepflow" entry is this app's design direction).

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys, fonts)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, label suggestions, paywall text
  and plans, links.
- `Sources/Theme/` is the only place for colors, spacing, sizes, the dial's proportions, type and motion.
- `Sources/Features/Focus/Dial/` is the signature: the turnable dial. `Features/Focus/Engine/` is the
  timer (`FocusTimer` stores the end time, never ticks), preferences and notifications.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Sessions live in SwiftData
  (`Data/FocusSession.swift`); timer state and focus preferences in UserDefaults.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.
- The React Native folders (`app/`, `src/`, `assets/`, `package.json`) are the original template and
  are not part of the Swift app.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file, folders by feature.
- Motion has no bounce: use the curves in `Theme/Motion.swift` (`spring(bounce: 0)`), respect
  Reduce Motion, no looping animation.
- Keep the onboarding question ids (`purpose`, `sessionLength`, `dailyGoal`) and the numeric option
  ids; the timer reads them.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
