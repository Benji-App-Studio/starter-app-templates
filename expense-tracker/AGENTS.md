# Notes for AI coding agents

Tallyo is a native SwiftUI budget planner built on iOS 26, Swift 6 with MainActor default
isolation, SwiftData, and StoreKit through RevenueCat. Before you change anything:

1. Read `README.md`.
2. If this app lives in the templates repo, also read `../DESIGN-SWIFT.md`: section 1 and the
   Tallyo entry in section 3.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with 0 warnings
xcodegen generate                # after editing project.yml or adding/removing/renaming files
```

## Where things live

- **`Config/App.xcconfig`** is the one setup file: name, bundle id, version, team, support email,
  links and accents. `Sources/Config/AppConfig.swift` reads it through Info.plist. Never hard-code
  those values.
- **`Sources/Config/`** is the copy a non-coder edits:
  - onboarding questions and steps;
  - paywall copy and the lifetime plan;
  - `FreeTier`;
  - `SampleReviews`. These are placeholders that must be replaced before shipping.
- **`Sources/Model/`** holds the pure value types and maths (Foundation only): budget periods
  (`Period`, `BudgetFrequency`, month start day, first weekday), `PeriodTotals`, `BudgetMath`
  (auto or manual budget, carry-over) and `Money`. Keep SwiftUI and SwiftData out of it. Model
  enums are `nonisolated`.
- **`Sources/Data/`** holds:
  - the SwiftData models `Entry`, `Category` and `Account`;
  - `LedgerStore`, which seeds the default categories, catches up repeating entries, stops
    repeats and deletes everything;
  - `SampleData`.
- **`Sources/State/AppModel.swift`** holds routing, onboarding answers and every setting, persisted
  in UserDefaults. `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they
  never navigate between stages.
- **`Sources/Theme/`** is the only place for colours, spacing, radii, strokes, sizes, type and
  motion. It also holds the shared pieces: `ScriptTitle`, `NavTitle`, `CaptionText`, dashed rules
  and cards, buttons, `TickBar`, `HatchedDonut`, `DayBadge` and `PeriodNavigator`.
- **`Sources/Purchases/`** is the only code that talks to RevenueCat. Screens use `PurchaseStore`
  and `AppModel.unlocks(...)`.

## Rules

- **Keep the look.**
  - Paper texture on every screen and script headings.
  - The italic serif for the big display figures: net worth, the Insights total and day numbers.
    Typed amounts in the transaction editor are large plain sans.
  - Dashed rules and cards for lists of money: Home lines, transactions and accounts. Forms and
    Settings use the solid `HairlineRule`.
  - One raspberry accent. Settings symbols each take their own palette colour.
  - Art is template-rendered watercolour assets tinted in code, plus images made for this template.
    Never use another app's art or branding.
- **Modern SwiftUI only:**
  - Use `foregroundStyle`, `NavigationStack`, `Tab` and `@Observable`.
  - Do not use `AnyView`, `DispatchQueue`, `Binding(get:set:)`, `.cornerRadius(` or `UIScreen.main`.
  - One type per file. The exception is `Purchases/PurchaseService.swift`, which comes from `base`.
- **Motion** is `.smooth` with no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce
  Motion.
- **Script and decorative images** need room. The script's swashes reach past the glyph box, so
  give it padding and a minimum scale factor. Mark decorative images with `Image(decorative:)`.
- **Dynamic Type**:
  - Rows that put an amount beside a title stack at accessibility sizes (see `EntryRow` and
    `SummaryColumns`).
  - Top bars cap at `.xLarge`.
- **Free tier and paywall**:
  - The free tier is 2 accounts. Repeating transactions and CSV export are premium.
  - Gate them through `FreeTier` and `model.presentsPaywall`.
  - The paywall is soft and closable.
- No TODO comments, `print`, placeholder text (except the marked `SampleReviews`) or unused code.
