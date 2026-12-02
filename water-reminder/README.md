# Sipwell

A glass of water on a sunny windowsill, built natively in SwiftUI. Three questions (weight, activity,
weather) become a daily goal; the Today screen is a glass that fills as you log what you drink; a
shelf of cups sits above the tab bar so pouring is one tap from any screen; reminders nudge you
through the day between times you choose; History shows the week and the streak building. For anyone
who knows they should drink more and wants the lightest possible app to make it a habit. Everything
stays on the phone: no account, no backend.

## Why this niche

The cheapest app in the set to build, and it still pays. Waterllama sits at #118 Top Free in
Health & Fitness with 165K ratings on a $9.99 one-time unlock and makes about $100K/month
(Adapty); WaterMinder makes about $35K/month (ScreensDesign). A water app will not reach
habit-tracker money, but it converts on charm and ships in days. The core loop is simple: tap a
cup, fill the day's glass, get nudged until the goal is met.

| App | Price | Source |
|---|---|---|
| WaterMinder | $2.99/mo, $14.99–29.99/yr, 7-day trial | [App Store](https://apps.apple.com/us/app/water-tracker-by-waterminder/id653031147), [ScreensDesign](https://screensdesign.com/showcase/water-tracker-by-waterminder) |
| Waterllama | $0.99–3.99/mo, $8.99–19.99 one-time; ~$100K/mo | [App Store](https://apps.apple.com/us/app/water-tracker-waterllama/id1454778585), [Adapty](https://adapty.io/paywall-library/water-tracker-waterllama/) |
| Plant Nanny | $7.99/mo, $69.99/yr (Sparkful bundle); under $10K/mo | [App Store](https://apps.apple.com/us/app/plant-nanny-cute-water-tracker/id1424178757), [AppGoblin](https://appgoblin.info/apps/1424178757) |

Price pattern used here: $1.99/week, $19.99/year with a 7-day trial on the yearly plan (the
mock paywall shows these; real prices come from App Store Connect through RevenueCat).

## Features

- **The glass.** Drawn with `Canvas` inside a `TimelineView`: two slow sine layers of water in a
  tapered tumbler with quarter marks, a band of light on the wall and a soft shadow on the sill. Pour a
  cup and the level rises over 0.8 s while the surface swells and calms again, with a soft haptic.
- **One tap from anywhere.** Five cups (150, 250, 350, 500, 750 ml; or 6, 8, 12, 16, 24 oz) and a
  custom amount live in the tab bar's accessory. After a pour the shelf says "Added 250 ml" with Undo
  for two and a half seconds; tap the message to bring the cups straight back.
- **A goal that comes from you.** About 33 ml per kilogram plus allowances for activity (up to
  750 ml) and weather (up to 500 ml), rounded to 50 ml, kept between 1 and 6 litres. Set your own goal
  in Settings or go back to the recommended one at any time. The goal that applied each day is stored
  with that day, so History stays right after you change it.
- **Today's log.** Every drink with its cup and time; remove one with its button or a swipe, and undo
  that from the shelf too.
- **History.** This week's bars against a dashed goal line, your streak (today counts once it is
  reached), goal days and the daily average, and the last 30 days with how full each glass got.
- **Reminders.** Repeating local notifications from a first to a last reminder at an interval you
  pick. Permission is asked only when you switch them on, in Settings or on the plan step.
- **Units.** Millilitres or US fluid ounces, everywhere.
- One-screen onboarding that builds your plan from three answers, a hard paywall with weekly and
  yearly plans (RevenueCat, with a built-in mock so it runs without any keys), Settings, light and dark
  designed together, SwiftData storage, a rebrand script.

Stack: SwiftUI, iOS 26, Swift 6 (MainActor by default), SwiftData, Swift Charts, UserNotifications,
RevenueCat (Swift Package). No other dependencies.

## Screens

1. **Onboarding** (one screen, five steps). Under the back button sits a small glass, which is the
   progress: it pours a quarter fuller with each step and is full on the plan. Beside it, the goal it
   is working towards ("Your goal so far, 2,550 ml, a day") updates the moment you pick an answer.
   Welcome (three plain lines on what the app does); weight (kg, with pounds under each); activity;
   weather; then "Your plan": for 1.2 s the glass pours full while the sum is laid out (base for your
   weight, extra for activity, extra for weather, the rounding to 50 ml), then the daily goal and the
   choice to turn reminders on appear. The button and the header never move.
2. **Paywall**: the glass full, "2.3 L a day" and "8 reminders from 8:00" centered as the hero, then
   "Your plan is ready", four plain lines of what is included, and the two plans as plain rows split by
   hairlines (yearly first, with its weekly price and saving). Pinned at the bottom: the trial wording,
   the button, and one 44 pt row of Restore, Terms, Privacy. Onboarding keeps the same 44 pt row empty
   under its button, so the button sits at exactly the same height when onboarding crossfades into
   the paywall.
3. **Today** tab: "Today" with the date and a quiet "8 reminders" capsule (a tap opens Settings), the
   glass, today's total large with its unit and one line ("52% of 2,300 ml, 1,100 ml to go", or "Goal
   of 2,300 ml reached"), then "Logged today". Empty: a small empty glass, one sentence, "Log a glass
   (250 ml)".
4. **History** tab: "This week" with "4 of 7 days on goal" over the chart, then Streak, Goal days and
   Average as three figures on the page, then day by day. Empty: a glass, one sentence, "Go to today".
5. **Settings** tab: daily goal (opens the amount sheet; "Use recommended" when you set your own),
   units, Remind me to drink, first reminder (5:00 to 12:00), last reminder (16:00 to 23:00), how
   often (every 1, 1.5, 2 or 3 hours), theme, status, restore, manage subscription, terms, privacy,
   rate, contact, version, Delete all drinks, and in debug builds Load sample data and Reset app.
6. **Cup shelf** (the tab bar's accessory, on every tab) and the **amount sheet** (type an amount or
   step it by 50 ml or 2 oz).

## Design decisions

- **World.** A glass of water on a sunny windowsill. Character: fresh, gentle, light. The glass is the
  one bright thing on every screen it appears on; everything around it stays quiet.
- **Palette** (`Sources/Theme/Theme.swift`). Page `#EEF6FB`, ink `#0F2A3D`, secondary `#587487`,
  deep water (accent) `#1E8FCB`, light water `#7FD3F5`. Dark: page `#0A1A26`, lifted surface
  `#11283A`, ink `#E6F1F8`, accent `#4DB0E3`, light water `#5CC2E8`. The secondary is a touch darker
  than the direction's `#5E7A8C` so small grey text keeps 4.5:1 on the page. The accent is only 3.3:1
  on the page, so small accent text (Undo, a saving, "Goal reached") uses `accentInk`
  (`#146E9F` / `#6EC1EC`). The primary button is ink, not blue, so the blue stays with the water.
- **Type.** SF Rounded throughout (`.fontDesign(.rounded)` at the root and in every `Theme.Typeface`),
  semibold rounded numerals with monospaced digits; the hero number is large title scaled by 1.8 so it
  still follows Dynamic Type. Screen titles are drawn in the content, because the system's large
  navigation titles are not rounded; the tab bar's labels are drawn by the system in SF Pro.
- **Surfaces.** Airy, almost no containers. Today and History are plain lists straight on the page,
  rows split by hairlines; History's figures sit on the page with no tiles. The raised things are the
  Settings rows, the amount sheet and the system's accessory capsule.
- **Navigation.** `TabView` with Today, History, Settings and the cup shelf in `tabViewBottomAccessory`.
  No navigation stacks: every screen is one page, pickers are menus, the goal is a sheet. `RootView`
  crossfades onboarding, paywall and app; nothing is pushed.
- **Signature interaction: the pour** (`Features/Glass/`). `GlassDrawing` is an `@Animatable` view
  whose only animated value is `level`; its body is a `Canvas` that fills the glass, clips two sine
  paths to the outline (light water behind, deep water in front, drifting in opposite directions at
  3.4 s and 4.8 s a lap), then strokes the marks, the light on the wall and the rim. `WaterGlass` wraps
  it in `TimelineView(.animation)` and animates `level` with `.smooth(duration: 0.8)`. The swell is
  computed from the time since the last pour: it rises over 0.25 s along a quarter sine, then fades
  exponentially (0.7 s time constant), so the wave grows and calms but never rings. A tap on a cup
  goes through `DrinkLog`, which saves the drink and today's goal, stamps `lastPour` (the glass reads
  it) and keeps the change for Undo; `.sensoryFeedback(.impact(flexibility: .soft))` fires on the
  same stamp. Under Reduce Motion the timeline pauses, the surface holds still and each new level
  crossfades in. Empty states use `StillGlass`, the same drawing without a timeline, so only one glass
  per screen keeps the ambient loop.
- **Onboarding form.** One `OnboardingView`: back button, the glass with the goal so far, the
  question, the button. Each answer is a plain row with a drop that fills when chosen. Steps fade out
  and the next fades in rising 8 pt. The plan step's build moment is real: the glass pours full while
  the sum (which adds up exactly, rounding included) is shown, then the total and the reminder choice
  appear. There are three questions plus the plan, one more question than the base flow, because the
  goal needs all three answers.
- **Paywall form.** The glass full as the hero with the plan it stands for, plain benefit lines with
  symbols in a fixed column, two plain plan rows with a drop for selection. No cards, no tinted icon
  tiles, no close button.
- **Motion tempo** (`Theme/Motion.swift`). Gentle: one family, `smooth` (no bounce), at 0.4 to 0.8 s;
  presses answer in 0.2 s. The glass's surface is the only loop. Numbers change with
  `.contentTransition(.numericText)`.

## Run it

Open `Sipwell.xcodeproj` in Xcode 26 or later, pick an iPhone simulator or your phone, press Run.
Xcode fetches the RevenueCat package the first time. No key is needed: the paywall uses the mock
purchase, so you can click through onboarding, paywall and the tabs right away. In debug builds
Settings has "Load sample data" (three weeks of drinks) and "Reset app".

## Connect RevenueCat

1. Create a project at [app.revenuecat.com](https://app.revenuecat.com) and add your iOS app (the
   bundle id must match `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml`, `com.example.waterreminder` until
   you rebrand).
2. In App Store Connect create two auto-renewable subscriptions (weekly and yearly) in one
   subscription group. Give the yearly one a 7-day free trial as an introductory offer. Add both
   products to RevenueCat.
3. In RevenueCat create an entitlement with the identifier `pro` and attach both products.
4. Create an offering and make it the **default**. Add two packages, **Weekly** (`$rc_weekly`) and
   **Annual** (`$rc_annual`), and attach the matching products.
5. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key (starts with `appl_`).
6. Keep the built-in paywall (it reads the trial length from the store product, computes the weekly
   price and the saving, and says "Start my 7-day free trial" only when the plan has a trial), or
   design one in RevenueCat and set `PaywallConfig.style` to `.revenueCat`.
7. Run again. Purchases are now real (sandbox while testing).

## Rebrand

```bash
scripts/rebrand.sh --name "Gulp" --bundle com.yourname.gulp --accent "#1E9BD7"
```

This sets the home-screen name, the bundle id and the light accent (tune the dark accent and
`accentInk` in `Sources/Theme/Theme.swift`). Replace
`Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024) and set the support
email and links in `Sources/Config/AppConfig.swift`.

### Prompt for Claude Code or Cursor

Paste this into your AI coding agent, in the app folder, and fill in the angle brackets:

> Rebrand this water reminder app. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"`, then set a
>    matching dark accent, `accentInk` (the accent darkened to 4.5:1 on the page) and `water` in
>    `Sources/Theme/Theme.swift`, and the dark value in the AccentColor asset.
> 2. Make a new 1024 × 1024 `icon.png` in the AppIcon set: a flat glass of water in the new color, no text.
> 3. Rewrite the copy in `Sources/Config/OnboardingConfig.swift` in the voice of `<brand>` for
>    `<who it is for, e.g. runners>`. Keep the step ids, the question ids (`weight`, `activity`,
>    `climate`) and the option ids, because `Sources/Features/Hydration/GoalMath.swift` reads them.
> 4. Rewrite the headline, subheadline and benefits in `Sources/Config/PaywallConfig.swift`. Keep the
>    plan ids, the package ids and the `window` argument.
> 5. Optional: change the cups in `Sources/Config/CupConfig.swift` and the reminder wording in
>    `Sources/Config/ReminderConfig.swift`.
> 6. Set the support email and legal URLs in `Sources/Config/AppConfig.swift`.
> 7. Keep the glass, the motion (no bounce) and the one-screen onboarding. Finish with `scripts/check.sh`
>    passing with no warnings. No TODOs, placeholder text or unused code.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Sipwell target, Signing & Capabilities, and pick your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   fill in the listing (screenshots, description, privacy policy URL, the two subscriptions).
4. Product › Archive, then Distribute App › App Store Connect.
5. Test the paywall with a Sandbox tester, then submit for review. Apple asks for a terms-of-use link
   in the description of subscription apps; `AppConfig.termsURL` is the same link used in the app.

## Folder map

```
project.yml                     XcodeGen spec the .xcodeproj was generated from
Sipwell.xcodeproj               open this
Config/                         App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  SipwellApp.swift              app entry: model container (Drink, DayGoal), environment
  RootView.swift                onboarding → paywall → app, crossfaded; keeps reminders scheduled
  MainView.swift, MainTab.swift Today, History, Settings tabs and the cup shelf accessory
  Config/                       copy a non-coder edits: AppConfig, OnboardingConfig, PaywallConfig,
                                CupConfig, ReminderConfig and their small types
  State/                        AppModel (onboarding, answers, entitlement, appearance), Appearance
  Purchases/                    PurchaseService protocol, mock, RevenueCat, PurchaseStore, Plan
  Theme/                        Theme (colors, spacing, sizes, glass and wave, type), Motion,
                                PrimaryButton, PressStyle, Notice
  Data/                         SwiftData models: Drink, DayGoal
  Features/
    Glass/                      WaterGlass (timeline), GlassDrawing (Canvas), GlassGeometry,
                                StillGlass, CupGlyph
    Hydration/                  GoalMath, GoalBreakdown, Volume, VolumeUnit, DayKey,
                                HydrationSettings, DrinkLog, DrinkChange, HydrationStats,
                                DaySummary, Reminders, ReminderSchedule, SampleData (debug)
    Shelf/                      CupShelf, CupRow, CupButton, ShelfConfirmation, AmountSheet
    Today/                      TodayView, TodayContent, TodayHeader, TodayHero, DrinkRow,
                                ReminderChip, EmptyLogView
    History/                    HistoryView, HistoryContent, WeekSection, WeekChart, figures,
                                DayRow, LevelTrack, EmptyHistoryView
    Onboarding/                 OnboardingView, header, GoalPreview, step view, options,
                                WelcomeLines, PlanSummary, BreakdownLine
    Paywall/                    PaywallView, CustomPaywall, hero, plan rows, footer
    Settings/                   SettingsView, SettingsValueRow
    Shared/                     ReminderToggle, ScreenTitle, PlainLine, PlainRow
  Resources/                    Assets (icon, accent, launch color), Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              display name, bundle id, accent color
```

The React Native files (`app/`, `src/`, `assets/`, `package.json` and friends, `DESIGN-NOTES.md`) are
still in this folder from the original template and are not used by the Swift app.

## Checks and notes

```bash
scripts/check.sh      # swiftc type-check of every file, iOS 26, Swift 6, MainActor default
xcodegen generate     # only after editing project.yml
```

- `scripts/check.sh` passes with no warnings, and so does the same type-check with `-D DEBUG` (the
  sample data and Reset app). RevenueCat files sit behind `#if canImport(RevenueCat)`, so the script
  skips them; Xcode compiles them once the package is resolved.
- **Nothing was run in a simulator or built with `xcodebuild`.** Untested: the glass's look and frame
  rate on a device (it redraws every frame while on screen); `@Animatable` interpolating `level` on a
  `View` whose body is a `Canvas` inside a `TimelineView`; the accessory's height, how the cup shelf
  scrolls inside it, whether list content clears it, and what it looks like if the system shows it
  inline; the SwiftData predicates that compare day keys as strings in History; whether the plain
  `List` rows sit exactly on the 20 pt gutter; notifications firing; Swift Charts' bar styling;
  `Font.scaled(by:)` at the largest Dynamic Type sizes.
- `PaywallConfig.style` is `.custom`, so the built-in paywall shows even with a RevenueCat key; the
  original template defaulted to the dashboard paywall when a key was set.
- Reminders are repeating daily notifications, re-scheduled at launch and whenever a reminder setting
  changes (never asking for permission then). iOS allows 64 pending notifications; the window and
  interval options keep the count under 20.
- The trial wording sits above the button ("Free for 7 days, then $19.99 a year.") instead of the
  original's three-stop trial timeline, which promised a reminder the app does not send.
- Changes from the original template: Undo was added (for a pour and for a removed drink) in the cup
  shelf; the cups moved from a shelf on Today into the tab bar's accessory; the plan step's sum shows
  the rounding line so it adds up; Today's goal-reached color is the accent instead of a separate
  green; the theme row is a System / Light / Dark picker instead of a read-only swatch.
- `supportsTablet` was false in the original; `TARGETED_DEVICE_FAMILY` is iPhone only here too.

## Ideas for version two

From the research's "leave out of version one": Apple Watch complications, caffeine and alcohol
adjustments to the goal, and social features (friends, challenges). Also natural next steps: editable
cup presets, a widget, and Health app export.
