# Notes for AI coding agents

Sipwell is a native SwiftUI water tracker in which the whole screen is one glass: iOS 26, Swift 6 with MainActor default
isolation, SwiftData, StoreKit via RevenueCat. Read `README.md` first.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # after editing project.yml or adding/renaming files
```

## Where things live

- `Config/App.xcconfig` is the one setup file; `Sources/Config/AppConfig.swift` reads it through Info.plist. Never hard-code those values.
- `Sources/Config/` is the content a non-coder edits: drinks, friends, challenges, letters, answers, plans, reminder words. Ids and raw values are stored
  with a person's data: never change them. The words of the first start are in `OnboardingStep.swift`; its order is stored too.
- `Sources/Water/` is the signature. `WaterBody` is the only state: the level, the friend, the bottle, and the things that can happen (`stand`, `pour`, `change`,
  `welcome`, `flood`, `stir`). `WaterSurface` is the row of springs, `WaterPainter` draws. Pages tell the water where to stand; they never draw water.
- `Submerged` shows words twice, dark and white, and the surface is the border between them. Put words in it when water can cover them.
- `RootView` owns the water, the `Navigator`, the `DayClock` and the `PourDesk`, and keeps the reminders in step with the drinks.
- `Sources/Features/Drinks/DayBook.swift` is the only place for full days, days in a row and averages. `ChallengeJudge` reads it.
- `Sources/Features/Hydration/DrinkLog.swift` is the only place that saves, changes or deletes a drink. `PourDesk` pours on Today and can undo.
- `Sources/Features/Hydration/Reminders.swift` is the only code that talks to UserNotifications; `slots` is pure and holds the rules. `ReminderAnswer`
  saves the drink of "Log a glass".
- `Sources/Theme/` is the only place for colours, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`. Ask for Pro with `Navigator.askPrice(_:water:)`.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- One body of water. Never a second one, and never a page that hides it with a hard cut.
- `DayClock.today` is the day the app believes it is. Use it in screens; it is renewed at midnight and on every return.
- A day is a key such as `2027-01-31` (`DayKey`), never a `Date`. New attributes on a model need a default value, or an update loses the data.
- Amounts are stored in millilitres and weights in kilograms. Only `Volume` and `GoalMath` turn them into ounces and pounds.
- The goal is general advice. Keep the doctor's question, the sum and "not medical advice". No claim about an illness.
- No text blames the person for an empty day or a missed challenge.
- Modern SwiftUI only: `foregroundStyle`, `@Observable`; no `AnyView`, no `DispatchQueue`, no `Binding(get:set:)`.
- Words move with `Theme/Motion.swift`; water moves by its springs, never by an animation. Everything has a still form for Reduce Motion and for "Moving water" off.
- Every group of rows is a rounded card with the 20 pt gutter.
- The paywall is soft (the X). Keep its copy honest: no countdowns, invented ratings, struck prices or claims.
- Never show the system's notification question without a tap: only the reminder page, the switch in Reminders and "Remind me two days before" ask.
- Never use another app's name, logo, mascot or artwork. All art in the asset catalog is original.
- No TODO comments, placeholder text or unused code in finished work.
