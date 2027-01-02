# Notes for AI coding agents

Lean Hours is a native SwiftUI fasting timer in which every fast is a candle on one kitchen table: iOS 26, Swift 6 with MainActor default
isolation, SwiftData, StoreKit via RevenueCat. Read `README.md` first.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # after editing project.yml or adding/renaming files
```

## Where things live

- `Config/App.xcconfig` is the one setup file; `Sources/Config/AppConfig.swift` reads it through Info.plist. Never hard-code those values.
- `Sources/Config/` is the content a non-coder edits: care, plans and codes, recipes, reminder words. The words of the first start are in `Features/FirstStart/`.
- Answers are stored by id in `AppModel.answers`. Read `Profile`, not the raw answers. Never change these keys or the ids of their options; the list is in
  `Profile.swift`. The ids of the lengths (`FastingProtocol`, "16:8") are stored with every fast.
- `Sources/Candle/` is the signature. `Candle` is the only state: pages tell it what happens (`show`, `light`, `blowOut`, `relight`, `dip`, `cut`), and `TableScene`
  draws it. Its values are `Glide`s, read at the time of each frame: never animate them with `withAnimation`. `CandlePainter` draws things, `LightPainter` the light.
- `RootView` owns the candle, the `Navigator`, the `DayClock` and the `FastLog`, and keeps the reminders in step.
- `Features/Fasting/FastLog.swift` is the only place that starts, ends, changes or deletes a fast. `FastBook` is the only place for days in a row, the longest
  and the average; a fast counts on the day it ended.
- `Features/Fasting/Reminders.swift` is the only code that talks to UserNotifications; its plan is made again with every change. `ReminderAnswer` does what the
  buttons in a reminder say.
- `App/WindowLook.swift` sets light and dark for the window. Do not use `preferredColorScheme`: an open sheet would keep the old look.
- `Sources/Theme/` is the only place for colours, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`. Ask for Pro with `Navigator.askPrice`.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- **Care.** Keep the question about health, `CareConfig` and everything that reads `Profile.needsCare`: 12 hours at most, no weight goal, no aim for energy, the doctor's
  line on the table, no plans after the first start. Never offer a longer candle to these people. Make no claim about health, weight or the body.
- One table and one candle. Never a second scene, and never a hard cut to another one.
- The height of the candle is real time. Do not give it a height that only looks nice.
- `DayClock` is what time it is for words on a page; days are `FastCalendar.dayNumber`, never a `Date`. New attributes on a model need a default value.
- Weights are stored in kilograms, water in millilitres, heights in centimetres. Only `Units` turns them into others.
- No text blames the person for a short fast or an empty day.
- Modern SwiftUI only: `foregroundStyle`, `@Observable`; no `AnyView`, no `DispatchQueue`, no `Binding(get:set:)`, no `.cornerRadius(`.
- Words move with `Theme/Motion.swift`. Everything has a still form for Reduce Motion.
- Every group of rows is a rounded card with the 20 pt gutter. A page that scrolls under a cross uses `scrollHead`.
- The paywall is soft (the X). Keep its copy honest: no countdowns, wheels, invented numbers or struck prices.
- Never show the system's notification question without a tap: only the last page of the first start and the switches in Reminders ask.
- Never use another app's name, logo, mascot or artwork. All art in the asset catalog is original.
- No TODO comments, placeholder text or unused code in finished work.
