# Notes for AI coding agents

Daily Dots is a native SwiftUI habit tracker in which every done day prints one day of ink: iOS 26, Swift 6 with MainActor default
isolation, SwiftData, StoreKit via RevenueCat. Read `README.md` first.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # after editing project.yml or adding/renaming files
```

## Where things live

- `Config/App.xcconfig` is the one setup file; `Sources/Config/AppConfig.swift` reads it through Info.plist. Never hard-code those values.
- `Sources/Config/` is the copy a non-coder edits: first run, goals, habits, mood reasons, paywall, plans, Pro features. The raw values of
  `OnboardingStep`, `Goal` and `Obstacle` are stored with a person's answers: never change them.
- `Sources/Features/Habits/` is the calendar maths: Foundation only, `nonisolated`. A day is a `Day` (Gregorian, in the phone's time zone),
  never a `Date`. Habits are read as a `HabitRecord`; `HabitSchedule` keeps the weekdays a habit had before a change.
- `Sources/Features/Print/` is the print. `InkMath` turns days into sheets, `DotTable` an icon into dots, `PrintView` draws them, `PressView`
  adds and lifts ink, `SheetPlaces` and `Arrival` move a sheet from one page to another.
- `Sources/Features/Dot/` draws the mascot. `DotBall` rolls, `DotView` stands and has moods.
- `Sources/Data/HabitActions.swift` is the only place where screens write data, so reminders follow it. Logging goes through `HabitLog`,
  which also sees a finished print, a finished day and the memo question.
- `Sources/Features/Reminders/` is the only code that talks to UserNotifications. Turn reminders on with `ReminderSetup.begin(model:context:)`
  and present `ReminderPromptSheet` for the mode it returns.
- `Sources/Theme/` is the only place for colours, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` decides first run → price page → app. A screen asks for Pro by setting `AppModel.paywallRequest` to a `ProFeature`. Only a
  screen that is itself a sheet (the habit editor) uses `.localPaywall($feature)`, because RootView's sheet cannot show over it.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- A missed day never takes ink away, and no text blames the person for one.
- The prints are counted, never stored. A change in `InkMath` changes the wall of every user: think twice.
- Change streak rules only in `StreakMath`. New attributes on a model need a default value, or an update loses the data.
- `AppModel.today` is the day the app believes it is. Use it in screens; `RootView` renews it at midnight and on every return.
- Bulk deletes raise `AppModel.dataGeneration` first so open habit pages close; never read a deleted `Habit`.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`; no `AnyView`, no `DispatchQueue`, no `Binding(get:set:)` in
  bodies. One type per file.
- Motion uses `Theme/Motion.swift`: things roll, slide and print. No plain fades, no bubbles. Everything has a form for Reduce Motion.
- Every group of rows is a rounded card with the 20 pt gutter; nothing but pictures touches the edge of the screen.
- The paywall is soft (the X). Keep its copy honest: no countdowns, invented ratings or claims.
- Never use another app's name, logo, mascot or artwork. All art in the asset catalog is original.
- No TODO comments, placeholder text or unused code in finished work.
