# Notes for AI coding agents

Native SwiftUI app (Lean Hours, a fasting timer): iOS 26, Swift 6 with MainActor default isolation,
SwiftData, UserNotifications, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` if
this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with no warnings before you finish
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys, fonts)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, links,
  accent. `Sources/Config/AppConfig.swift` reads it through Info.plist; never hard-code those values.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, the
  notification pre-prompt.
  Keep the question ids `experience` and `lastMeal` and their option ids; the timer reads them.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Fasts go in SwiftData; plan and
  reminder settings in `FastingPreferences` (UserDefaults overrides on top of the onboarding answers).
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.
- Writes that affect notifications go through `FastActions`, so the goal alert stays in step.
- Never ask iOS for notification permission directly. `FastActions.set…` returns false when permission
  is missing; open `NotificationPrompt` for that reminder. Only its Allow button calls
  `Reminders.requestPermission()`.
- The plans are `FastingProtocol.all`; everything else reads from that list.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce and no loops. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- Gold means a reached goal; do not use it as decoration. No claims about health or the body.
- The paywall stays hard: no close button, no skip.
- A file that uses `@Environment(\.modelContext)` imports SwiftData.
- No TODO comments, placeholder text or unused code in finished work.
