# Notes for AI coding agents

Petalday is a native SwiftUI period tracker in which every cycle is one flower and every day is a petal, on one windowsill: iOS 26, Swift 6 with MainActor
default isolation, SwiftData, StoreKit via RevenueCat. Read `README.md` first.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # after editing project.yml or adding/renaming files
```

## Where things live

- `Config/App.xcconfig` is the one setup file; `Sources/Config/AppConfig.swift` reads it through Info.plist. Never hard-code those values.
- `Sources/Config/` is the content a non-coder edits: symptoms, feelings, routines, reads, reminder words, plans. The words of the first start are in `Features/FirstStart/`.
- `Cycle/Day.swift` is a day on the wall. Use it for everything about days, never a `Date`. `Cycle/CycleBook.swift` is the only place where anything is predicted: pure, days in, answers out.
- `Cycle/Diary.swift` joins the days and the book for the pages; `RootView` makes it one time for each change. `CycleWords` has the sentences.
- `Data/DayLogs.swift` and `Data/PeriodKeeper.swift` are the only code that changes days. A day with nothing on it is not kept.
- `Sources/Flower/` is the signature. `FlowerStage` is the only state: pages tell it what happens (`show`, `unfold`, `renew`, `choose`, `grow`, `sow`), and `SillScene` draws it.
- `State/AppModel.swift` holds the answers and settings. Never change its keys, the ids in `AnswerKey` and `CycleConfig`, or the raw values of `Goal` and `HomeTheme`: they are saved.
- `State/DayClock.swift` is what day it is. `State/Reminders.swift` is the only code that talks to UserNotifications; the plan is made again with every change.
- `App/WindowLook.swift` sets light and dark for the window. Do not use `preferredColorScheme`: an open sheet would keep the old look.
- `Sources/Theme/` is the only place for colours, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`. Ask for Pro with `Navigator.askPrice`.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.
- The copy in the database stays off until the person turns it on. An event never says what somebody wrote, and a page that is left out never shows in one.

## Rules

- **Care.** Every prediction is *likely*, never certain and never birth control. No fertile days with hormones, under 16 or in a pregnancy. Under 16 no word about sex. Keep the words that
  send people to a doctor. Make no claim about health.
- Save only what happened. Never mark days in advance.
- One windowsill and one flower. One petal is one day, or one week of a pregnancy. Do not add petals that only look nice.
- Everything about the cycle stays free.
- Reminders keep their quiet words on by default.
- Weight is stored in kilograms and temperature in Celsius. Only `Units` turns them into others. New attributes on a model need a default value.
- Modern SwiftUI only: `foregroundStyle`, `@Observable`; no `AnyView`, no `DispatchQueue`, no `.cornerRadius(`.
- Words and pages move with `Theme/Motion.swift`. Everything has a still form for Reduce Motion.
- Every group of rows is a rounded card with the 20 pt gutter. A page that scrolls under a cross uses `scrollHead`.
- The paywall is soft (the X). Keep its copy honest: no countdowns, invented numbers, reviews or struck prices.
- Never show the system's notification question without a tap: only the switches ask.
- Never use another app's name, logo, mascot or artwork. All art in the asset catalog is original.
- No TODO comments, placeholder text or unused code in finished work.
