# Notes for AI coding agents

Sipwell, a water reminder. Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, Swift Charts, UserNotifications, StoreKit via RevenueCat. Read `README.md`, then
`../DESIGN-SWIFT.md` if this app lives in the templates repo (its "Sipwell" entry is this app's design
direction).

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms
  and Privacy links, light and dark accent. `Sources/Config/AppConfig.swift` reads it through
  Info.plist; never hard-code those values in Swift (copy says the app name through `AppConfig.name`).
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, cup
  sizes, reminder wording and choices, the amount sheet's limits and messages (`AmountLimits`).
- `Sources/Theme/` is the only place for colors, spacing, sizes, the glass's proportions, the wave,
  type and motion.
- `Sources/Features/Glass/` is the signature: the glass drawn with `Canvas` in a `TimelineView`.
- `Sources/Features/Hydration/` is the logic: the goal maths (`GoalMath`, `GoalBreakdown`), units
  (`Volume`), days (`DayKey`), preferences (`HydrationSettings`), the drink log with undo
  (`DrinkLog`), stats, reminders, and the debug sample data.
- `Sources/Features/Shelf/` is the cup shelf in the tab bar's accessory and the amount sheet.
- `Sources/Features/Reminders/` is the reminder pre-prompt (`ReminderPromptSheet`) and its example
  reminder. `Reminders.requestPermission()` is called only from that sheet's "Allow notifications".
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Drinks and per-day goals live
  in SwiftData (`Data/`); hydration preferences in UserDefaults.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `Tab`, `@Observable`, no `AnyView`, no `DispatchQueue`,
  no `Binding(get:set:)` in bodies. One type per file, folders by feature.
- Motion has no bounce: use the curves in `Theme/Motion.swift` (`smooth`), respect Reduce Motion.
  The glass's `TimelineView` is the app's one ambient loop; do not add another.
- Keep the onboarding question ids (`weight`, `activity`, `climate`) and their option ids; `GoalMath`
  reads them.
- Never show the system notification prompt cold. Turn reminders on through `ReminderToggle`
  (or present `ReminderPromptSheet` for the mode `Reminders.access()` implies), so the app's own
  explanation, or the denied state with Open Settings, always comes first.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
