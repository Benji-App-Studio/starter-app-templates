# Notes for AI coding agents

Tallyo is a native SwiftUI budget planner: iOS 26, Swift 6 with MainActor default isolation, SwiftData, purchases behind one protocol.
Before you change anything, read `README.md`. In the templates repo also read `../DESIGN-SWIFT.md`, section 1 and the Tallyo entry.
To connect Superwall, Supabase or Mixpanel, follow `SETUP.md` and nothing else: its code was built and tested with this app.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with 0 warnings
xcodegen generate                # after editing project.yml or adding, removing or renaming files
```

## Where things live

- `Config/App.xcconfig` is the one setup file. `AppConfig.swift` reads it through Info.plist. Never hard-code those values.
- `Sources/Config/` has the words and numbers that a person without code changes.
- `Sources/Model/` is pure: `Period` (the days of a period), `Money` (reading and writing amounts), `Board` (what is in every envelope).
  All sums on all screens come from `Board`. Do not work out a budget in a view.
- `Sources/Data/LedgerStore.swift` has the writes that touch many rows: repeating entries, moving money, deleting.
- `Sources/State/AppModel.swift` has where the person is, and every setting. Screens change `AppModel`; `RootView` decides what shows.
- `Sources/Envelope/` draws the envelope in code. `LiveEnvelope` is the one that moves when its money changes.
- `Sources/Theme/` is the only place for colours, spacing, radii, sizes, type and curves.
- `Sources/Purchases/` is the only code that talks to a store. Screens use `PurchaseStore` and `AppModel.entitled`.

## Rules

- **Saved data.** Raw values of enums, keys in `AppModel.Keys` and the properties of the four models are in people's phones. Add, do not
  rename. A new property needs a default value.
- **Periods.** Use `Period` and `Calendar`, never 86,400 seconds or 30 days. A month can start on the 31st, and in some time zones midnight
  is skipped once a year.
- **The look.** Every group of rows is a rounded card with the 20 pt gutter; nothing touches the edge of the screen. The italic serif is for
  titles, names and big amounts, the script only for what the app writes itself. One accent. Art is drawn in code or made for this app.
- **Motion** uses the curves in `Motion.swift`, and each movement has a quiet form for Reduce Motion. Insert a view first and animate it
  one frame later, or it fades in instead of moving.
- **Words fit first.** At large text sizes rows stack (`MoneyRow`, `Row`) and pictures get smaller. Check 375 points wide and the largest text.
- **Free and Premium.** Gate through `FreeTier`, `AppModel.canAddAccount(count:)` and `.pricePage($locked)` with the `PremiumFeature` that was
  tapped. The price page can always be closed.
- **Words** are short and plain. No blame for spending, no advice about money, no invented ratings or numbers.
- No `AnyView`, `DispatchQueue`, `UIScreen.main`, `print`, TODO comments or unused code.
