# Petalday

A native SwiftUI period tracker in which every cycle is one flower and every day is a petal. Period days are rose, the likely fertile days hold
gold, and the day of ovulation is the day of full bloom. When a new period starts, the old flower lets its petals go, and it is pressed into your
herbarium. Posy, a small petal figure, sits beside the pot. Everything stays on the phone in SwiftData; there is no account. iOS 26, Swift 6,
SwiftUI, light and dark.

The flow: a first start of up to ten short pages on one windowsill, a soft paywall, then four pages.
All art, copy and colours were made for this template.

## Features

- **Flower**: as many petals as your cycle has days, open up to today. One sentence says where you are, and the one button that fits the day stands under it: "Period
  started", "Yes, still on", "It ended", or "Write today". Slide a finger round the flower and each petal says its day. Hold the heart and a new period starts.
- **Under the flower**: how you are today in one tap, what is usual for *you* on these days from your own last cycles, and a routine and a short read that fit.
- **A day**: bleeding, feelings, 25 symptoms with a strength, sex life, water, weight, temperature, a note. What you write lies on that day's petal as a drop of dew.
- **Calendar**: months in one scroll, and the year. Marked, likely, fertile and ovulation days. "Mark" adds or corrects whole periods.
- **Herbarium**: a pressed flower for each cycle with its true number of petals, averages, your rhythm, weight and temperature, and the page for your doctor.
- **Care**: four routines with ten poses, and Posy shows each one; one pose is breathing with a flower that opens and closes. Twelve short reads.
- **Reminders**: before the period, when the fertile days start, and a question in the evening, which is silent on a day you wrote already. With "Quiet words" nobody who sees the phone knows
  what it is about.
- **Me**: what the app is for, the cycle, period days, reminders, look (three skies, light or dark), units, Pro, restore, contact, terms, privacy, delete everything, and in
  debug builds sample days and the first start again.
- Three goals: a period, a baby (the fertile days come first), or a pregnancy (40 petals, one for each week).
- Dynamic Type up to the largest sizes, VoiceOver, Reduce Motion.

### Care comes first

- Every date is called *likely* and has room on both sides. The app says that it is never birth control.
- With the pill or other hormones there are no fertile days and no ovulation. In a pregnancy no period is announced anywhere.
- Under 16 there is nothing about sex or fertile days in the app.
- Calm words tell people to talk to a doctor: cycles under 21 days or longer than usual, a period over 8 days, 90 days without one, bleeding in a pregnancy.
- Only what happened is saved. A period that runs is marked day by day, and when its usual length is over the app asks.

Keep these rules (`CycleBook.swift`, `CycleWords.swift`, `AppModel.isChild`).

### Free and Pro

The paywall is soft: the X opens the app. Free is everything about the cycle: the flower, the calendar, the herbarium, the reminders, writing, the reads, and the routine against
cramps. Pro adds the other routines and the page for your doctor, as a text to send. Each lock opens the plans with its own title (`PaywallReason`).

The template has two practice plans (`Sources/Config/PaywallConfig.swift`): $39.99 a year with 7 free days, and $2.99 a week. Set the real prices in App Store Connect.

## Screens

First start → plans → app, in `RootView` by `AppModel.stage`. Pages: Flower · Calendar · Herbarium · Me. Everything else is a sheet (`AppSheet`), except the plans, which
slide over the page, and a routine, which fills the screen.

The first start (`FirstStep.swift`). A seed lies in the pot, and every answer lets it grow.

1. Welcome. 2. What shall your flower show? 3. When was your last period? The bud gets these petals. 4. How long is your usual cycle? Only when the dates do not say it.
5. Is it about the same each time? 6. Do you take the pill or other hormones? 7. What often comes before your period? 8. In which year were you born? It can stay open.
9. Shall the app remind you? 10. Your flower opens up to today.

In a pregnancy pages 4 to 7 are left out.

## Design

- **One windowsill** (`Sources/Flower`) from the first page to the last: pot, stem, flower and sky are drawn in code. Posy is a see-through clip for each pose.
- **The number of petals is real.** One petal for each day, or for each week of a pregnancy. Likely things are never drawn as if they had happened.
- **Not by colour alone**: fertile petals carry grains of pollen, and the words say the day.
- **Colour**: plum ink on pale pink, rose for the period (the accent of `App.xcconfig`), gold only for the fertile days, leaf green as the second colour. The herbarium is warm paper.
- **Type**: New York for titles and numbers, like a botany book; the iPhone's font for the rest. Both scale with Dynamic Type.
- **Motion**: petals unfold, let go and fall, pages slide. Nothing bounces. With Reduce Motion the plant and Posy stand still and things change with a short fade.

## Set up in five minutes

1. **Open it.** Double-click `Petalday.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat
   the first time. No key is needed: the paywall uses a built-in practice purchase. At the end of Me (debug builds) there is "Load sample days" and "Start over".
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file (name, bundle id, version, team, support email, Terms and
   Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Morning Rose" --bundle com.you.morningrose --accent "#C2527F" --accent-dark "#F2A0BE" --email you@morningrose.app
   ```
   Replace the picture in `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024×1024, no transparency).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create the two subscriptions in App Store Connect, a `pro` entitlement and a default offering with
   `$rc_annual` and `$rc_weekly`. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste your public iOS key.
   `PaywallConfig.style = .revenueCat` shows the dashboard paywall. A build for the App Store without a key sells nothing.
4. **Change the words.** Symptoms, feelings, routines, reads, reminders and plans are in `Sources/Config/`, the questions in `OnboardingView.swift`, the
   sentences about the cycle in `CycleWords.swift`.
5. **Hand the rest to your AI tool.** Use the prompt below.

### Prompt for your AI coding tool

> Rebrand this period tracker as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` or run `scripts/rebrand.sh`.
> 2. Rewrite the copy in `Sources/Config` and `Sources/Features/FirstStart` for <who the app is for>. Keep every id: they are saved with the days.
> 3. Keep the rules of "Care comes first". Make no claim about health, and never call a date certain.
> 4. Keep one windowsill and one flower, and one petal for each day.
> 5. A new pose needs its own clip of Posy (`Resources/Motion`), so that the figure shows the real movement.
> 6. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events. In this app the copy in the database is off until the person turns it on, and
the events never say anything about a body.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Ship it

1. Join the Apple Developer Program, then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`.
2. Create the app and the subscriptions in App Store Connect with the same bundle id.
3. Product › Archive, then Distribute App.
4. Fill in the listing (screenshots: load the sample days in a debug build; the Terms link, same as `TERMS_URL`), test the paywall with
   a Sandbox tester and submit. Apple reads health apps closely: keep the words "likely" and "estimate", and make no health claims in the listing.

## Folder map

```
project.yml, Petalday.xcodeproj    XcodeGen spec and the generated project
SETUP.md, setup/           the guide for your accounts, the tables, the Superwall prompt, pictures of the paywall
Config/                    App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  App/                     entry, RootView, Navigator, tab bar, sheets, the reasons for the plans
  Cycle/                   Day (a day on the wall), CycleBook (every prediction), Diary (days and what follows from them), the words, the report
  Flower/                  the flower and its state, the plant, the sill, the sky
  Posy/                    the clips of Posy
  Config/                  symptoms and feelings, routines, reads, reminders, plans
  Data/                    DayLog (SwiftData), DayLogs and PeriodKeeper (every change), DayStamps (old data), sample days
  State/                   AppModel (answers and settings), DayClock (what day it is), reminders, units, look
  Purchases/               PurchaseService, mock, no store, RevenueCat, PurchaseStore
  Theme/                   Theme, Motion, buttons, notices
  Parts/                   cards, rows, the frame of a page and of a sheet
  Features/
    Flower/  Calendar/  Herbarium/  Me/     the four pages
    FirstStart/  Plans/  Day/  Care/
  Resources/               Assets, Motion (Posy's clips), Info.plist
scripts/check.sh           type-check every Swift file for iOS
scripts/rebrand.sh         fills in Config/App.xcconfig
```

Data: one `DayLog` for each day that has something on it. Cycles, averages and likely days are never saved; `CycleBook` works them out from the days. A day is saved as noon GMT, so
it never moves with the time zone; `DayStamps` puts the days of an older version right one time. Answers are in `AppModel.answers` by id.

## Checks and notes

```bash
scripts/check.sh
```

It passes with zero warnings and skips the RevenueCat files, which Xcode compiles once the package resolves.
Not included: a lock with Face ID, Apple Health, a partner view.
