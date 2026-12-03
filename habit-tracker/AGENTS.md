# Notes for AI coding agents

Daily Dots is a native SwiftUI habit tracker: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat. Read `README.md` first.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # after editing project.yml or adding/renaming files
```

## Where things live

- `Config/App.xcconfig` is the one setup file; `Sources/Config/AppConfig.swift` reads it through
  Info.plist. Never hard-code those values in Swift.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, habit presets, mood reasons,
  quotes, paywall text, plans and the free habit limit.
- `Sources/Features/Habits/` is the calendar and streak maths. Foundation-only and `nonisolated`.
- `Sources/Data/` holds the SwiftData models and `HabitActions`, the only place screens write data,
  so reminders follow it.
- `Sources/Features/Reminders/` is the only code that talks to UserNotifications. Turn reminders on
  with `ReminderSetup.begin(model:context:)` and present `ReminderPromptSheet` for the mode it
  returns; never ask for permission directly.
- `Sources/Theme/` is the only place for colours, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` decides onboarding → paywall → app and shows the paywall sheet. Screens change
  `AppModel` (`paywallRequest`, `requirePro()`); they never present the paywall themselves. The one
  exception is a screen that is already a sheet or full-screen cover (the habit editor): RootView's
  sheet cannot show over it, so it uses `.localPaywall(isPresented:)` instead.

## Rules

- Change streak rules only in `StreakMath`.
- Pro gates go through `AppModel.requirePro()` or `canAddHabit(activeCount:)`.
- Bulk deletes bump `AppModel.dataGeneration` first so open habit pages close; never read a deleted
  `Habit`.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`; no `AnyView`, no
  `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce and nothing scales in. Use `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft (close X). Keep its copy honest: no countdowns, invented ratings or claims.
- Never use another app's name, logo, mascot or artwork. All art in the asset catalog is original.
- No TODO comments, placeholder text or unused code in finished work.
