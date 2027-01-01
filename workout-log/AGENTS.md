# Notes for AI coding agents

Setlog is a native SwiftUI workout log: iOS 26, Swift 6 with MainActor default isolation, SwiftData,
StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` (section 1 and the Setlog entry
in section 3) if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # only after editing project.yml or adding/renaming files
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, links,
  accent. `Sources/Config/AppConfig.swift` reads it through Info.plist and `Theme.accent` reads
  `AppConfig`; never hard-code those values.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, the
  training splits (`StarterPlans`: days of `PlanSlot`s), the 56 built-in exercises with the `Gear` each
  one needs, rest and goal options.
- `Sources/Features/Training/` is the maths: Monday-first weeks (`DateMath`), every printed number
  and date (`Formats`), and `RecordMath` (the personal-record rule, "last time", records, sessions).
  `PlanBuilder` turns the onboarding answers into routines; `SessionLength` is the one place that says how
  long a routine takes. Keep SwiftUI out of it.
- `Sources/Data/` holds the SwiftData models, `ExerciseIndex` (built-in plus custom exercises),
  `WorkoutActions` and `RoutineActions` (every write), `StarterSeeder` and the development sample data.
- `Sources/Features/Workout/` is the live logger: the set table (`SetRowView`, `Scrubber`, `ScrubGesture`,
  `CheckCell`), the rest dock (`RestTimer`, `RestDock`) and the finish pages. `WorkoutCover` saves the
  workout behind the shutter, so nobody sees the unchecked rows go.
- The game layer is pure maths in `Features/Training/`: `RankMath`/`RankTier` (eight crests from estimated
  1RM ÷ body weight), `ProgressMath` (XP, levels, streak), `QuestMath`, `RecoveryMath`, `NutritionMath`.
  Coins, bonus XP and claimed quests are persisted on `AppModel`.
- Tabs: `Features/Routines` (Workout tab: Tracker and My Plan), `Home`, `Ranks`, `Nutrition`, `Profile`
  (quests, medals, body weight, settings). `Features/Shared` holds Kip the mascot, `OptionCard`,
  `BodyMap`, `RankCrest`, `AppHeader` and `FilledPage` (the layout of every full-screen page).
- `Features/Shared/Body/BodyFigure+….swift` is path data made from an MIT-licensed SVG set. Do not edit it by
  hand; keep `THIRD-PARTY.md` and Settings › About › Licences with it.
- `Sources/Theme/` is the only place for colors, spacing, radii, sizes, type and motion, plus the
  table surface (`TablePanel`, `TableDivider`, `TableSectionHeader`), `ActionDock` and the buttons.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on, the onboarding answers and the
  training preferences (units, rest seconds, weekly goal, seeded flag). Routines and workouts go in
  SwiftData. `Navigator` holds the tab, whether the workout cover is up, and the rest timer (so it
  survives leaving the workout for later).
- `RootView` decides onboarding → paywall → welcome → app. Screens change `AppModel`; they never navigate there.
  A locked Pro feature inside the app sets `navigator.showsPaywall` to open `PaywallSheet`.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Change the record rule only in `RecordMath.personalRecords`; the live badge, the commit haptic and
  the saved flag all read it.
- Weights are stored in kilograms; convert with `WeightUnit` at the edges only.
- SwiftData relationships are unordered: read sets through `Workout.orderedSets` and entries through
  `Routine.orderedEntries`; routines sort by `order`.
- The live table's keyboard focus is one `@FocusState` of `SetField` in `ActiveWorkoutView`; a
  `Scrubber` only says which field it is. Add new number fields to `SetField.order` so Next reaches
  them.
- A saved set changes only through `WorkoutActions.update` and `removeSavedSet`: they work the records out again.
- Anything that deletes checked sets or a whole workout asks first and says how many sets go.
- Leave a screen before deleting the model it shows (see `WorkoutDetailView.delete`), and bump
  `AppModel.dataGeneration` before bulk deletes so open stacks pop.
- Onboarding, the paywall and the welcome pages all pin `ActionDock` with `safeAreaInset(edge: .bottom)`, so their
  buttons sit at the same height. Put anything of variable height above the button, never below.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion lives in `Theme/Motion.swift` and `Theme/Iron/`. Pages that follow each other go in `TurningPages`, and
  their parts take `.racked(order)` or sit in a `RackStack`; tabs inside a screen go in `SlidingPanes`; whole
  screens change in `ShutterSwitch`. No bounce, no growing bubbles, no plain fade between pages; the only
  loop is the slow light rays. Every piece checks Reduce Motion and becomes a short fade.
- Art that shares a page with text takes its height from `\.pageHeight`, so a small phone cuts nothing off.
- The paywall is soft: its plan page has an X (sets `paywallClosed`).
- No TODO comments, placeholder text or unused code in finished work.
