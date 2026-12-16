# Lean Hours

A native SwiftUI intermittent-fasting and weight app: a 67-step onboarding that builds a personal
plan, a soft paywall with an invite code, a discount wheel and a one-time offer, then five tabs
(Today, Fast, Meals, Score and a profile tab named after the user). Pip, an otter in a blue scarf,
guides every step. Everything stays on the phone in SwiftData; there is no account. iOS 26, Swift 6,
SwiftUI only.

The flow, the order of every step and the screen structure follow the top fasting app on the App
Store (Fastic, studied from its ScreensDesign replay). The colours, type, copy, mascot and all art
are this template's own. No brand, logo, mascot or artwork from the reference is used.

## Features

- **Onboarding** (`Sources/Config/OnboardingConfig.swift`, 67 steps): goals, gender, birthday,
  height and weight wheels (cm/kg or ft-in/lb) with a live BMI band, goal weight (defaults to 90%),
  "achievable" page, name, activity, work schedule, experience with weight loss and with fasting,
  health notes ("Nothing to add" clears the rest), meals per day, water, eating window (first and
  last meal), info pages with drawn visuals, section heroes, a notification warm-up with the app's
  own pre-prompt, the goal date, and a loader that fills four lines. Back on every step and a
  progress bar.
- **Paywall flow** (soft; closing it opens the app):
  1. "Sam, your plan is ready": fast plan, start time, calorie target, water and steps from the
     answers, plus a projected weight curve to the goal date.
  2. "Got an invite code?": enter a code (`PaywallConfig.inviteCodes`, default `LEANHOURS` and
     `FRIEND`) or skip. A wrong code says so under the field.
  3. "You're in!" for a valid code, then the plans: 12 months, 3 months and 1 month with a per-week
     price and a "% off" computed against the monthly plan. A code puts the one-time offer first.
  4. Closing the plans opens the discount wheel. It always lands on the offer, and its prize slice
     shows the offer's real saving.
  5. The one-time offer with a two-hour countdown. While it runs, a "YOUR REWARD" card on Today
     opens it again.
- **Today**: stars, streak and hours fasted; "Hi, {name}"; the next-fast card (ring, start time,
  Start fasting) or the running fast; tiles for water, steps, weight and meals; the reward card;
  "This is your plan for today" (fast, water, meals, ticking themselves off) and daily habits.
- **Fast**: the stage ring with the time left, the plan pill, Start or End fast (ending early asks),
  Started and Goal (tap Started to edit), the week as bars and the history. Ending opens a summary
  with a mood pick. **Fast plan** groups the plans Beginner, Regular and Expert and sets the usual
  start time.
- **Meals**: calories left against the daily target, carbs, protein and fat, a card per meal slot
  with its suggested share, add a meal (manual entry, favourites, re-log a recent meal), meal
  details (favourite, delete), and recipes with ingredients, steps and "Log this meal".
- **Score**: a 0–100 gauge for today from fasting, water, steps, meals logged and a weekly weigh-in,
  with each part's points. Statistics opens from the profile tab.
- **Profile tab**: Pip avatar, name and plan; level and stars; weight card (lost, to goal, goal,
  Week / Month / All chart with the goal line, Log weight with wheels); weigh-ins with delete;
  links to Fast plan, Statistics and Settings.
- **Settings**: account details (name, gender, birthday, units, height, goal, activity), reminders
  (fast-end alert, daily start reminder, both behind the pre-prompt), theme, subscription (status,
  upgrade, restore, redeem an invite code, manage), terms, privacy, rate, contact, version, delete
  all data; in debug builds "Load sample data" and "Reset app".
- Light and dark, Dynamic Type (rows and cards stack at accessibility sizes), VoiceOver labels and
  Reduce Motion fallbacks.

### Free and PRO

Free keeps the timer, the Beginner and Regular plans, meal logging, the first two recipes, the score
and the Week weight chart. PRO unlocks the Expert plans, every recipe (`RecipesConfig`, `isFree`)
and the Month and All weight ranges. Any locked tap plays a warning haptic and calls
`AppModel.presentPaywall()`; `RootView` shows the plans as a sheet.

## Design

- **Palette** (`Sources/Theme/Theme.swift`): background `#F5F6FA` (dark `#0E1220`), white surfaces
  (dark `#181D2E`), ink `#141A2E`, blue accent `#2F5FD0` (`#5B86F2` in dark, set in
  `Config/App.xcconfig`), apricot `#F59A52` for rewards, offers and the wheel, green for goals,
  a water blue for water.
- **Type**: Sora SemiBold for titles and numbers, SF Rounded for headlines and SF for body text, all
  scaled with Dynamic Type.
- **Surfaces**: rounded white cards on a soft grey page, capsule buttons, a floating tab bar.
- **Art**: Pip the otter in seventeen poses (ten general, seven statement scenes), four food
  plates and 93 small answer pictograms, generated with Sume (`google/nano-banana-pro`, cut out with
  `sume/rmbg-1.0` or, for the icon sheets, ImageMagick). The prompts and costs are logged in
  `../../template-references/fastic/gen/prompts.md`. Assets: `pip-*`, `plate-*`, `icon-*` and the
  app icon in `Sources/Resources/Assets.xcassets`. Each answer names its picture in
  `OnboardingConfig` (`icon:`, `bars:` or `tally:`).
- **Motion** (`Sources/Theme/Motion.swift`): one smooth family with no overshoot. Screens slide on
  the step transition, values count up, the gauge and rings fill once, and the wheel spins for 3.2 s.
  Reduce Motion turns every movement into a fade or a jump. Haptics: selection on choices, success on
  saves and goals, warning on locked taps, error on a wrong code.

## Set up in five minutes

1. **Open it.** Double-click `LeanHours.xcodeproj` (Xcode 26 or later), pick an iPhone simulator,
   press Run. No RevenueCat key is needed: purchases use a built-in mock. Settings › Development has
   "Load sample data" and "Reset app".
2. **Make it yours.** Fill in `Config/App.xcconfig` (name, bundle id, team, support email, Terms and
   Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Fast Friend" --bundle com.you.fastfriend --accent "#2F6FE0" --accent-dark "#6B93F5" --email you@fastfriend.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 x 1024, no alpha).
3. **Connect RevenueCat.** Create the subscriptions in App Store Connect, a `pro` entitlement and a
   default offering with `$rc_annual`, `$rc_three_month`, `$rc_monthly` and `offer_annual` (the
   one-time offer). Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste
   your public iOS key.
4. **Change the words.** Onboarding, paywall copy, invite codes, recipes, habits and the
   notification pre-prompt live in `Sources/Config/`. The fasting plans are `FastingProtocol.all`.
5. **Hand the rest to your AI tool.** "Read README.md and AGENTS.md. Rewrite the copy in
   Sources/Config for <who the app is for>, keeping the step ids, answer keys and plan ids. Finish
   with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the Apple Developer Program and set your team in Signing & Capabilities.
2. Create the app and the subscriptions in App Store Connect with the same bundle id.
3. Product › Archive, then Distribute App.
4. Fill in the listing (Terms URL from `Config/App.xcconfig`), test the paywall with a Sandbox
   tester and submit. Keep the listing free of health claims, as the app is.

## Folder map

```
project.yml, LeanHours.xcodeproj   XcodeGen spec and the generated project
Config/                            App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  LeanHoursApp.swift               entry: model container, AppModel, preferences, purchases
  RootView.swift                   onboarding → paywall flow → app, paywall sheet for PRO taps
  MainView.swift                   the five tabs
  Config/                          AppConfig, OnboardingConfig and its step types, PaywallConfig,
                                   PlanConfig, RecipesConfig, HabitsConfig, NotificationsConfig
  State/                           AppModel, Profile (computed from the answers), BodyMath (BMI,
                                   calorie target, goal date), Units, AppTab, Appearance
  Purchases/                       the only code that talks to RevenueCat; mock without a key
  Theme/                           Theme, Motion, Mascot, PrimaryButton, CheckMark, card and press styles
  Data/                            Fast, DayLog, MealEntry, WeightEntry (SwiftData), SampleData
  Features/
    Onboarding/  Paywall/  Today/  Fast/  Fasting/  Editor/  Meals/  Score/  Profile/
    Settings/  Notifications/  Shared/
  Resources/                       Assets (Pip, plates, icon), Fonts (Sora), Info.plist
scripts/check.sh                   type-check every Swift file for iOS
scripts/rebrand.sh                 fills in Config/App.xcconfig
```

Data: `Fast` (plan, goal hours, start, end; no end means running), `DayLog` (one per day: water,
steps, habits), `MealEntry` (slot, name, calories, macros, favourite) and `WeightEntry`. Onboarding
answers are stored by step id in `AppModel.answers`; `Profile` reads them. Keys read outside
onboarding: `name`, `gender`, `birthday`, `heightCm`, `weightKg`, `targetKg`, `units`, `activity`,
`level`, `experience`, `water`, `meals`, `eatStart` and `eatEnd` (the end of the eating window is
when fasts start).

## Checks

```bash
scripts/check.sh                 # type-check of every file for iOS 26; passes with zero warnings
xcodegen generate                # after adding or removing files
```

Not matched from the reference: the workout tab, AI meal scanning, HealthKit step sync, sign-in,
the tracking prompt (replaced by the notification warm-up) and the courses tab.
