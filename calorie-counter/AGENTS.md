# Notes for AI coding agents

BiteCount is a native SwiftUI calorie counter: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat. It works
fully offline. Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # only after editing project.yml or adding/renaming files
```

Do not boot simulators from scripts. The owner runs the app. Debug builds take `-stage <funnel>` and `-quizStep <id>` to open one page.

## Where things live

- `Config/App.xcconfig` is the one setup file. `AppConfig` reads it through Info.plist; never hard-code the name, links or accent in Swift.
- `State/AppModel.swift` holds the stage (`Funnel`), the answers (`QuizAnswers`), the goal and the switches of the day page. Everything a person logs
  goes in SwiftData (`Data/`); a new model must also be added to the container in `BiteCountApp.swift` and to `SampleData.deleteAll`.
- `AppModel.today` is the clock of the app. Views take the day from it and never ask `Date.now` for it, so midnight and a new time zone work.
  Days are saved as `yyyymmdd` numbers (`DayKey`), always in the Gregorian calendar.
- The day's donut is `Features/Table/PlateStage.swift`. Give it how much is eaten; it takes the bite, throws the crumbs and walks Berry on. Nothing
  else animates the donut. `Features/Kitchen/KitchenScene.swift` says where the table stands on each page of the first run.
- The quiz is data: `Features/Quiz/QuizSteps.swift`. A new question is one entry there, with an `include` rule when it does not apply to all. Its
  answer must change something in the app. `TargetMath`, `Care` and `QuizAnswers` read the ids, so change them together.
- `Data/FoodList.swift` is the food list, one line for each food. The log is matched by name: never rename a food that has shipped.
- `State/Care.swift` decides what health and age mean. Ask it, never the raw answers.
- `Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`. A locked thing sets a `PremiumLock`, and `.paywall($lock)` does the rest.
- `MainView` builds a `ReminderPlan` from the settings and today's log, and `RemindersKeeper` replaces what iOS has waiting. Never schedule a
  notification anywhere else.
- `Theme/` is the only place for colours, spacing, radii, sizes, type and motion.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Keep the care: no deficit, target, date or fasting where `Care` says so, no goal below `TargetMath.minimum`, no red and no blame for a day over the goal.
- The price page is soft and honest: full prices, no clock, no wheel, no invented ratings or user counts. Logging stays free.
- Barcode, photo recognition and Health are left out until they really work; never ship an empty screen.
- Never reuse another app's brand, mascot or artwork. Berry and every picture here are ours.
- Modern SwiftUI only: `foregroundStyle`, `@Observable`, no `AnyView`, no `DispatchQueue`, no `Binding(get:set:)` in bodies. One screen per
  file. A file that reads `\.modelContext` imports SwiftData. Custom `Shape.path(in:)` is `nonisolated`.
- Motion uses `Theme/Motion.swift` (smooth, no overshoot, no plain fades) and respects Reduce Motion. Side-by-side rows use `TextFitStack`, so they
  stack at the largest text sizes.
- Anything that deletes everything asks first.
- No TODO comments, placeholder text or unused code in finished work.
