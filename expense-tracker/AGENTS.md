# Notes for AI coding agents

Tallyo is a native SwiftUI expense tracker: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` (section 1 and the
Tallyo entry in section 3) if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # only after editing project.yml or adding/renaming files
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms
  and Privacy links, accent colours. `Sources/Config/AppConfig.swift` reads it through Info.plist;
  never hard-code those values in Swift.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans.
- `Sources/Features/Ledger/` is the budget maths (periods, the plan from the answers, proration,
  the daily allowance, keypad input, money formatting). It is Foundation-only on purpose, so it can
  be compiled and checked on its own. Keep SwiftUI and SwiftData out of it.
- `Sources/Data/` holds the SwiftData models (`Expense`, `CategoryBudget`), `LedgerStore` (every
  write that seeds, sets or deletes limits) and the development sample data.
- `Sources/Theme/` is the only place for colors, spacing, radii, sizes, type and motion, plus the
  ledger building blocks (`Rule`, `LeaderRow`, `MoneyText`, `PrimaryButton`).
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on, the onboarding answers and the
  three settings the maths reads (currency, reset day, start date). Expenses and limits go in SwiftData.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Change the budget maths only in `Features/Ledger/`, and change `OnboardingConfig` option ids and
  `BudgetPlan` together. Today, Budgets and Report must keep reading the same `PeriodSummary`.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The page is cardless: rows sit on the paper between hairline rules, amounts in one right-hand
  column. The keypad sheet is the only raised surface.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
