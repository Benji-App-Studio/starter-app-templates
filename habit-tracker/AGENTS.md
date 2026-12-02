# Notes for AI coding agents

Daily Dots is a native SwiftUI habit tracker: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` (section 1 and the
Daily Dots entry in section 3) if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # only after editing project.yml or adding/renaming files
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms
  and Privacy links, light and dark accent. `Sources/Config/AppConfig.swift` reads it through
  Info.plist; never hard-code those values in Swift.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, starter habits and check-in
  times (`HabitStarters`), paywall text and plans.
- `Sources/Features/Habits/` is the calendar and streak maths (`DayMath`, `Weekdays`, `ClockTime`,
  `StreakMath` and its value types). It is Foundation-only and `nonisolated` on purpose, so it can be
  compiled and checked on its own. Keep SwiftUI and SwiftData out of it.
- `Sources/Data/` holds the SwiftData models (`Habit`, `Completion`), `HabitActions` (every write,
  so reminders follow the data) and the development sample data.
- `Sources/Features/Reminders/` is the only code that talks to UserNotifications. Never call
  `ReminderScheduler.requestPermission()` directly: turn reminders on with
  `ReminderSetup.begin(model:context:)` and present `ReminderPromptSheet` for the mode it returns,
  so the app's own pre-prompt (or the denied state with Open Settings) always comes first.
- `Sources/Features/Shared/HoldToComplete.swift` is the signature interaction. Keep all of its
  gesture, haptic and accessibility code in that one wrapper. Its default accessibility action
  toggles the habit (the non-gesture path); "Open habit" is a named action.
- `Sources/Theme/` is the only place for colors, spacing, radii, sizes, type and motion, plus the
  key surface (`KeyStyle`), `ActionDock`, `PrimaryButton` and `ScreenHeader`.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on, the onboarding answers and the
  reminders switch. Habits and check-ins go in SwiftData.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Change streak rules only in `StreakMath`; Today, Progress and the habit screen all read it.
- Onboarding and the paywall both pin `ActionDock` with `safeAreaInset(edge: .bottom)`, so their
  buttons sit at the same height. Put anything of variable height above the button, never below.
- Bulk deletes (Settings) bump `AppModel.dataGeneration` first so the tabs pop an open habit before
  it disappears; never read a deleted `Habit`.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce and nothing pops or scales. Use the curves in `Theme/Motion.swift` and respect
  Reduce Motion. The paywall's month of dots and the plan build are the only sequenced moments.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
