# Notes for AI coding agents

BiteCount is a native SwiftUI calorie counter: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` (section 1 and the
BiteCount entry in section 3) if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # only after editing project.yml or adding/renaming files
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text, benefits and plans, links.
- `Sources/State/TargetMath.swift` turns the onboarding answers into the daily target and macro
  split. It reads the question ids `goal` and `activity` and their option ids; change it and
  `OnboardingConfig` together. `AppModel` exposes `dailyTarget`, `suggestedTarget` and `macroTargets`.
- `Sources/Data/` holds the SwiftData model (`FoodLog`), the food list, day keys (`yyyymmdd` ints),
  totals and the development sample data.
- `Sources/Features/Diary/DayLabel.swift` is the shared day screen (Today and past days). The rings
  read its `shown` totals, which catch up after the log sheet closes; keep that, or the ring trim
  plays under the sheet.
- `Sources/Theme/` is the only place for colors, spacing, rules, sizes, type and motion, plus the
  label building blocks (`LabelRule`, `ColorKey`, `PrimaryButton`, `BottomBar`, `labelRow()`).
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Keep the label look: ink on paper, 8 / 3 / 1 pt rules, no cards, no shadows. The accent is for the
  calorie ring and today only; macro colors key ink text, they are never text themselves.
- Onboarding and the paywall share `BottomBar`, so the primary button sits at the same height. Do
  not give either screen its own footer.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file. A file that reads
  `\.modelContext` imports SwiftData.
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
