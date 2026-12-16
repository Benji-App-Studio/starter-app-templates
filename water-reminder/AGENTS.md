# Notes for AI coding agents

Sipwell, a water tracker with characters. Native SwiftUI app: iOS 26, Swift 6 with MainActor
default isolation, SwiftData, UserNotifications, StoreKit via RevenueCat. Read `README.md`, then
`../DESIGN-SWIFT.md` if this app lives in the templates repo (its "Sipwell" entry is this app's design
direction).

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms
  and Privacy links, light and dark accent. `Sources/Config/AppConfig.swift` reads it through
  Info.plist; never hard-code those values in Swift (copy says the app name through `AppConfig.name`).
- `Sources/Config/` is the content a non-coder edits: the 20 drinks (`BeverageCatalog`), the 20
  characters (`CritterCatalog`), the four challenges (`ChallengeCatalog`), the 20 tips (`TipCatalog`),
  paywall copy and plans (`PaywallConfig`), reminder wording (`ReminderConfig`), quiz answers.
- `Sources/Theme/` is the only place for colors, spacing, sizes, type and motion (`Motion`).
  Haptics go through `View.haptic(_:trigger:enabled:)` so Settings › Haptics can silence them.
- `Sources/Data/` holds the SwiftData models: `Drink` (copies the beverage's name, colour and
  hydration when logged), `Beverage` (seeded from the catalog, editable), `DayGoal`.
- `Sources/State/` holds `AppModel` (what the root routes on, quiz answers, entitlement) and
  `Rewards` (characters collected, the active one, the running challenge, tips read).
- `Sources/Features/Critters/` is the signature: `CritterFill` masks the character's artwork and
  stacks the day's drinks inside it as colour bands, with one gentle ripple (`BandStack`).
- `Sources/Features/Hydration/` is the logic: goal maths, units, days, preferences, the drink log,
  streaks, reminders (smart skipping after a recent drink), and the debug sample data.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` decides onboarding → paywall (once) → Home. Home is one `NavigationStack` that pushes
  Settings and History; everything else is a sheet routed through `HomeSheet`.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `@Observable`, no `AnyView`, no `DispatchQueue`,
  no `Binding(get:set:)`. One type per file, folders by feature.
- Motion has no bounce: use the tokens in `Theme/Motion.swift`, respect Reduce Motion and the
  Animations switch. One ambient loop per screen at most.
- The paywall is soft: closable with X. Pro gates drinks beyond the four free ones, characters past
  the fourth, challenges, tips beyond today's three, and creating drinks.
- Never show the system notification prompt cold: only the reminders onboarding step, the
  Reminders switch in Settings and the paywall's "Remind me before the trial ends" check in the
  yearly card (asks after a trial starts) ask.
- Characters and art are our own (Sume generations). Never add another app's mascot, logo or art.
- No TODO comments, placeholder text or unused code in finished work.
