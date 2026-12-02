# BiteCount

A native SwiftUI calorie counter for people who want one honest number a day. Two onboarding
questions (goal, how active a normal day is) become a daily calorie target. Every meal you log trims
a ring; protein, carbs and fat get rings of their own. A week strip, a two-week chart and a detail
screen for every day keep the picture honest. The whole app is printed like a Nutrition Facts label:
black type, heavy rules, grams in a column. Everything is stored on the device.

## Why this niche

Food logging is the biggest money in consumer health right now: Cal AI reached about $40M in
annual revenue on photo logging and was bought by MyFitnessPal, the category leader (Latka, Mar
is gated behind the subscription, so a hard paywall is the norm rather than the exception. This
template ships the loop those apps are built on (target → log → ring → history) with manual entry
and a built-in food list, and leaves a clean hook for photo scanning in version two.

| App | Price (US App Store, Nov 27 2026) | Note | Source |
|---|---|---|---|
| Cal AI | $9.99–29.99 IAPs, 3-day trial to yearly | #10 Top Free Health & Fitness; scanning needs a subscription | [apps.apple.com](https://apps.apple.com/us/app/cal-ai-calorie-tracker/id6480417616), [screensdesign.com](https://screensdesign.com/showcase/cal-ai-calorie-tracker) |
| MyFitnessPal | $19.99/mo, $79.99/yr | #20 Top Free | [apps.apple.com](https://apps.apple.com/us/app/myfitnesspal-calorie-counter/id341232718) |
| Lose It! | $39.99/yr, $59.99 lifetime | #91 Top Free | [apps.apple.com](https://apps.apple.com/us/app/id297368629) |
| Yazio | $11.90/mo, $23.90–47.90 per 12 months | No trial | [apps.apple.com](https://apps.apple.com/us/app/yazio-ai-calorie-tracker/id946099227) |

Benchmarks: Health & Fitness median $9.99/mo and about $39.94/yr; hard paywalls convert 10.7% of
downloads to paid by day 35 vs 2.1% freemium ([RevenueCat 2026](https://www.revenuecat.com/state-of-subscription-apps-2026/)).
The mock plans follow that pattern: $5.99 a week, $39.99 a year with a 3-day trial.

## Features

- A daily calorie target computed from the answers, with the sum it came from, and a protein /
  carbs / fat split (30 / 40 / 30). Override it in Settings and go back to the suggestion any time.
- Logging from a built-in list of 55 foods (search, servings in half steps, live totals) or by hand
  (name, calories, optional grams). Pick the meal; past days can be filled in too.
- The calories-left ring with three macro rings inside that trim to their new value on every log.
- A week strip with a tiny ring per day; past days open in full.
- History: a two-week bar chart against the target line, average, days logged, days on target, and
  every logged day of the last 90.
- A hard paywall, RevenueCat or a mock purchase, restore, manage subscription.
- Light and dark designed together; Dynamic Type, VoiceOver labels and Reduce Motion throughout.
- A clearly marked version-two hook for photo scanning (`FoodScanner`), off in this version.

## Screens

- **Onboarding** (one screen, four steps). Welcome: the ring with a part-way day around the
  suggested target. Goal and activity: each a label section (black heading, a heavy rule that draws
  across once) with the answers as ruled lines; each line shows its kcal figure (−500, 1,800…), and
  a "Daily target" line at the foot updates as you pick. Plan: "Your daily target" as a full
  nutrition label. For 1.3 s it shows the two real numbers (burned on a day like yours, the goal
  adjustment) with Calories at the maintenance figure; then Calories rolls to the target and the
  protein, carbs and fat lines print in with their share and grams. "Get started" enables then.
- **Paywall**: the finished ring with the target, "Your 1,500 kcal plan is ready", four benefits as
  label lines with values in the right column, weekly and yearly plans as label lines (yearly
  preselected, with its weekly price and "Save NN%" computed from the prices), the trial as three
  columns (Today, last free day, billed) when the plan has one, then the pinned button. No close
  button.
- **Today**: "Today" and the date over a heavy rule, the week strip, the 272 pt ring (calories left
  or over, "eaten of target"), the macro legend, then meals (Breakfast, Lunch, Dinner, Snacks) each
  with its total and an add button, foods as ruled lines with servings, grams and calories. Swipe a
  food to delete it. Empty day: a drawn plate and one sentence. "Log food" is pinned at the bottom.
- **Log food** (sheet): meal picker, search with up to eight results, "Enter by hand"; a picked food
  shows the servings stepper and live kcal / protein / carbs / fat; the by-hand form takes name,
  calories and grams. "Add to lunch" saves and closes.
- **Day**: any past day with its own 220 pt ring, legend and meals, editable like Today, with "Log
  food for this day".
- **History**: the two-week chart (today in the accent, past days in ink, only the part above the
  target printed in the over color), the three stats, then every logged day with items, grams and
  calories. Empty: a drawn plate, one sentence, "Log food".
- **Settings**: daily target stepper (1,200–5,000 in steps of 50) with "Back to the suggested …",
  macro split, theme, subscription status, restore, manage, terms, privacy, rate, contact, version,
  delete all food logs. Debug builds add "Load sample data" (twelve days ending today) and "Reset app".

## Design decisions

- **World**: the Nutrition Facts label. **Character**: blunt, confident, clean.
- **Palette** (`Theme/Theme.swift`): paper `#FAFAF8`, ink `#0E0E0E`, secondary `#6B6B66`, accent
  `#E0532F` for the calorie ring and today only (`#C4471F` when it is small text, for 4.5:1),
  protein `#2F6FD6`, carbs `#C98E14`, fat `#2E9A63`, over target `#B3261E`. Dark: `#0A0A0A` with
  sheets at `#161616`, ink `#F2F2EE`, macro colors lifted so they keep contrast. Macro colors are
  never text: they key ink text with a small printed square.
- **Type**: system SF Pro only. Black for titles and figures, heavy for meal names, SF Mono for
  grams and small numbers (the label's gram column). Numbers are monospaced digits and roll with
  `numericText`.
- **Surfaces**: flat print. No cards and no shadows: an 8 pt heavy rule under titles and at the foot
  of a label, 3 pt rules between groups, 1 pt hairlines between rows. Buttons and fields have a 6 pt
  corner; everything else is square. The primary button is an ink block, so the accent stays rare.
- **Navigation**: `TabView` with Today, History, Settings; logging in a sheet; days pushed with
  `navigationDestination`. The root crossfades onboarding → paywall → app.
- **Signature interaction**: `CalorieRings` draws four `Circle().trim` arcs with butt caps (ink on a
  label, and an empty arc draws nothing). They animate on `Totals` with `.smooth(duration: 0.6)`, so
  each ring trims to its new value with no overshoot, and the number in the middle rolls. Because
  logging happens in a sheet, `DayLabel` shows a `shown` copy of the totals that catches up when the
  sheet is dismissed, so the trim plays in view, not under the sheet; a swipe-delete updates at
  once. The success haptic fires on the screen behind, when the count goes up.
- **Onboarding form**: one `OnboardingView`. The header (back, four printed bars) and the bottom bar
  are fixed `safeAreaInset`s. A step is a new label section keyed by `.id`: the old one fades out,
  the new one fades in rising 8 pt, and its heavy rule scales across once from the leading edge
  (`StepHeading`). No push, no page slide.
- **Paywall form**: "your plan" as a label table. Its primary button sits at exactly the onboarding
  button's height: both screens use `BottomBar` (optional note above the button, the button, one
  44 pt links row with Restore, Terms, Privacy, reserved and empty on onboarding, same bottom inset).
- **Motion tempo** (`Theme/Motion.swift`): minimal. 0.16–0.2 s smooth for feedback and steps, 0.3 s
  for the root crossfade, 0.4 s for a rule drawing across, 0.6 s for the rings. No bounce, no loops.
  Under Reduce Motion steps only fade, rules appear drawn, and rings settle in 0.16 s.

## Run it

Open `BiteCount.xcodeproj` in Xcode 26 or later, pick an iPhone simulator and run. Xcode resolves
the RevenueCat package on first open. Without a RevenueCat key the app uses the built-in paywall and
a mock purchase, so you can walk onboarding → paywall → app at once. In Settings (debug builds),
"Load sample data" fills twelve days of meals and "Reset app" returns to the first launch.

## Connect RevenueCat

1. Create a project at [app.revenuecat.com](https://app.revenuecat.com) and add your iOS app with
   the bundle id from `project.yml` (or the one you set with `scripts/rebrand.sh`).
2. In App Store Connect create two auto-renewable subscriptions (weekly and yearly) in one group.
   Give the yearly one a 3-day free trial if you want the trial columns on the paywall. Add both
   products to RevenueCat.
3. Create the entitlement `pro` and attach both products.
4. Create an offering, make it the **default**, and add the packages **Weekly** (`$rc_weekly`) and
   **Annual** (`$rc_annual`) with the matching products.
5. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key (`appl_…`). Build again; purchases are real now (sandbox while testing).
6. The label paywall in `Features/Paywall` is the default (`PaywallConfig.style = .custom`) and
   sells through RevenueCat once the key is set. To show a paywall designed in the RevenueCat
   dashboard instead, publish one for the offering and set `.revenueCat`.

## Rebrand

```bash
scripts/rebrand.sh --name "Plate Count" --bundle com.yourname.platecount --accent "#E0532F"
```

This sets the home-screen name, the bundle id and the light accent (the ring and today). Then tune
the dark accent and `accentInk` in `Sources/Theme/Theme.swift`, replace
`Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024), and set the support
email and legal links in `Sources/Config/AppConfig.swift`.

### Prompt for Claude Code or Cursor

> Rebrand this calorie counter. Read README.md, AGENTS.md and ../DESIGN-SWIFT.md (if present) first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"`, then set the dark accent and `accentInk` in `Sources/Theme/Theme.swift` (keep 4.5:1 for `accentInk` on paper).
> 2. In `Sources/Config/OnboardingConfig.swift` rewrite the copy for `<audience>`. Keep the question ids `goal` and `activity` and their option ids, because `Sources/State/TargetMath.swift` reads them; or change both together.
> 3. In `Sources/Config/PaywallConfig.swift` rewrite the headline, subheadline and four benefits (text and value) for `<audience>`. Keep the plan ids and package ids.
> 4. Set the support email and legal URLs in `Sources/Config/AppConfig.swift`.
> 5. Edit the food list in `Sources/Data/FoodCatalog.swift` for `<cuisine or diet>`, keeping the same shape, and update the ids in `Sources/Data/SampleData.swift` if you remove foods it uses.
> 6. Replace the app icon with `<your glyph>` in the accent color.
> 7. Keep the label look: ink on paper, heavy rules, no shadows, no new colors outside `Theme`.
> 8. Finish with `scripts/check.sh` passing with zero warnings, and `xcodegen generate` if you added files. No TODOs, placeholder text or unused code.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the BiteCount target → Signing & Capabilities, pick your team and let Xcode
   manage signing.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id
   and the two subscriptions, and fill in the listing (screenshots, description, privacy policy URL).
   Apple asks for a terms-of-use link in the description of subscription apps; use the URL from
   `AppConfig.termsURL`.
4. Set `Config/Secrets.xcconfig` with your RevenueCat key, then Product → Archive and upload from the
   Organizer.
5. Test the paywall with a Sandbox account in TestFlight, then submit for review.

## Folder map

```
project.yml, BiteCount.xcodeproj   XcodeGen spec and the generated project (open this)
Config/                            App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  BiteCountApp.swift               entry, SwiftData container, environment
  RootView.swift                   onboarding → paywall → app, crossfaded
  MainView.swift, AppTab.swift     Today, History, Settings tabs
  Config/                          AppConfig, OnboardingConfig (+ step, question, option types),
                                   PaywallConfig (+ plan, benefit, style types)
  State/                           AppModel (routing, answers, calorie target override), Appearance,
                                   TargetMath (answers → target, macro split), Macros
  Data/                            FoodLog (@Model), Meal, Food, FoodCatalog (55 foods + search),
                                   DayKey (local yyyymmdd days), Totals, DayTotal, SampleData
  Features/
    Onboarding/                    OnboardingView, header, step content, StepHeading, Welcome,
                                   Question (OptionLine, TargetLine) and Plan (PlanLine) steps
    Paywall/                       PaywallView, LabelPaywall, BenefitLine, PlanOptionLine,
                                   TrialColumns, DashboardPaywall
    Diary/                         TodayView, DayDetailView, DayLabel (the shared day screen),
                                   CalorieRings, RingArc, RingGeometry, readouts, MacroLegend,
                                   WeekStrip, MealHeader, LogRow, GramsLine, empty states, PlateDrawing
    LogFood/                       LogFoodSheet, MealPicker, search, SelectedFoodPanel,
                                   ServingStepper, ManualEntryForm, FoodScanner (version-two hook)
    History/                       HistoryView, TwoWeekPanel, DailyBarChart (Swift Charts), DayTotalRow
    Settings/                      SettingsView
  Purchases/                       PurchaseService, PurchaseStore, mock and RevenueCat services
  Theme/                           Theme (palette, spacing, rules, sizes, type), Motion, PrimaryButton,
                                   BottomBar, LabelRule, ColorKey, press styles, list row style, Notice
  Resources/                       Assets (AppIcon, AccentColor, LaunchBackground), Info.plist
scripts/check.sh                   swiftc type-check for iOS, no simulator
scripts/rebrand.sh                 display name, bundle id, accent
```

The React Native source (`app/`, `src/`, `assets/`, `package.json` and friends, `DESIGN-NOTES.md`)
is still in the folder for reference and is not part of the Xcode project.

## Checks and notes

```bash
scripts/check.sh                 # type-checks every Swift file for iOS; passes with zero warnings
xcodegen generate                # after editing project.yml or adding files
```

- The daily target comes from `TargetMath.suggestedTarget`: a typical maintenance figure per
  activity level (1,800 / 2,000 / 2,300 / 2,600 kcal) plus the goal adjustment (−500 / 0 / +300),
  rounded to 50 and kept between 1,200 and 5,000. A target set in Settings lives in
  `AppModel.calorieTarget`; "Reset app" clears it.
- Macro targets are a 30 / 40 / 30 split of protein, carbs and fat (4, 4 and 9 kcal per gram).
- One SwiftData model, `FoodLog`, keyed by a local `yyyymmdd` day so a late snack stays on its day.
  "Delete all food logs" and "Load sample data" delete row by row so every list updates.
- The by-hand fields are text parsed on every change (a number pad has no Return key to commit a
  formatted value), so "Add" enables as soon as the calories are above zero.
- `Features/LogFood/FoodScanner.swift` is the photo-logging hook from the original template, off in
  this version: set `FoodScanning.scanner` and add `NSCameraUsageDescription`, and the sheet grows a
  scan button that fills the by-hand form. No camera code or permission ships today.
- No reminders: calorie logging did not have them in the original template either.
- **Untested**: nothing was run in a simulator or built with `xcodebuild`. The code passes the swiftc
  type-check only. Worth checking on first run: the 0.6 s ring trim after the sheet closes, SwiftData
  `#Predicate` day-range queries, the Swift Charts axis labels, and the sheet's 70% detent with the
  pinned "Add" button.
