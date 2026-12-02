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

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, cup
  sizes, reminder wording and choices, links.
- `Sources/Theme/` is the only place for colors, spacing, sizes, the glass's proportions, the wave,
  type and motion.
- `Sources/Features/Glass/` is the signature: the glass drawn with `Canvas` in a `TimelineView`.
- `Sources/Features/Hydration/` is the logic: the goal maths (`GoalMath`, `GoalBreakdown`), units
  (`Volume`), days (`DayKey`), preferences (`HydrationSettings`), the drink log with undo
  (`DrinkLog`), stats, reminders, and the debug sample data.
- `Sources/Features/Shelf/` is the cup shelf in the tab bar's accessory and the amount sheet.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Drinks and per-day goals live
  in SwiftData (`Data/`); hydration preferences in UserDefaults.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.
- The React Native folders (`app/`, `src/`, `assets/`, `package.json`) are the original template and
  are not part of the Swift app.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `Tab`, `@Observable`, no `AnyView`, no `DispatchQueue`,
  no `Binding(get:set:)` in bodies. One type per file, folders by feature.
- Motion has no bounce: use the curves in `Theme/Motion.swift` (`smooth`), respect Reduce Motion.
  The glass's `TimelineView` is the app's one ambient loop; do not add another.
- Keep the onboarding question ids (`weight`, `activity`, `climate`) and their option ids; `GoalMath`
  reads them.
- Reminders ask for notification permission only when the person switches them on.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
