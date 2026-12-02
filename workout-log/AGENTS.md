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
  starter plans per experience, the 40 built-in exercises, rest and goal options.
- `Sources/Features/Training/` is the maths: Monday-first weeks (`DateMath`), every printed number
  and date (`Formats`), and `RecordMath` (the personal-record rule, "last time", records, sessions).
  Keep SwiftUI out of it.
- `Sources/Data/` holds the SwiftData models, `ExerciseIndex` (built-in plus custom exercises),
  `WorkoutActions` and `RoutineActions` (every write), `StarterSeeder` and the development sample data.
- `Sources/Features/Workout/` is the signature: the live set table (`SetRowView`, `Scrubber`,
  `ScrubGesture`, `CheckCell`) and the rest timer (`RestTimer`, `RestPanel`, `DrainBar`).
- `Sources/Theme/` is the only place for colors, spacing, radii, sizes, type and motion, plus the
  table surface (`TablePanel`, `TableDivider`, `TableSectionHeader`), `ActionDock` and the buttons.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on, the onboarding answers and the
  training preferences (units, rest seconds, weekly goal, seeded flag). Routines and workouts go in
  SwiftData. `Navigator` holds the tab, whether the workout cover is up, and the rest timer (so it
  survives leaving the workout for later).
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Change the record rule only in `RecordMath.personalRecords`; the live badge, the commit haptic and
  the saved flag all read it.
- Weights are stored in kilograms; convert with `WeightUnit` at the edges only.
- SwiftData relationships are unordered: read sets through `Workout.orderedSets` and entries through
  `Routine.orderedEntries`; routines sort by `order`.
- The live table's keyboard focus is one `@FocusState` of `SetField` in `ActiveWorkoutView`; a
  `Scrubber` only says which field it is. Add new number fields to `SetField.order` so Next reaches
  them. While a field is focused the rest timer shows as the one-row `RestStrip`, never the full panel.
- Anything that deletes checked sets or a whole workout asks first and says how many sets go.
- Leave a screen before deleting the model it shows (see `WorkoutDetailView.delete`), and bump
  `AppModel.dataGeneration` before bulk deletes so open stacks pop.
- Onboarding and the paywall both pin `ActionDock` with `safeAreaInset(edge: .bottom)`, so their
  buttons sit at the same height. Put anything of variable height above the button, never below.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce and nothing pops or scales. Use the curves in `Theme/Motion.swift` and respect
  Reduce Motion. No looping animation.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
