# Setlog

A native SwiftUI gym log that plays like a friendly game. You log sets in a live table, every lift
earns a rank from Stone to Legend, the Recovery Zone shows which muscles are fresh, and daily and
weekly quests pay out coins and XP. Kip, a red panda in a sweatband, guides you through a long,
personal onboarding. Calories and macros sit in their own tab. Everything is stored on the phone
with SwiftData; there is no account and no backend. iOS 26, Swift 6, dark by default with a light theme.

The app opens with onboarding, then a soft paywall, a welcome tour and five tabs. All art was made for
this template (Kip in nine poses, eight rank crests, six avatars, a coin and a flame), except the body
figures, which are MIT-licensed drawings (see `THIRD-PARTY.md`).

## Why this niche

Lifters log every session for years, so retention and lifetime purchases are strong. A set logger with
a rest timer, ranks and a game layer is the whole product; no backend is needed beyond sync, which this
template leaves out of version one.

Apps in this category usually charge $2.99–4.99 a month or $23.99–29.99 a year. The template has weekly
and yearly plans (mock prices $2.49 / $29.99) and a soft paywall with a 7-day trial on the yearly plan;
set the real prices in App Store Connect.

## Features

- **Onboarding** (about 60 pages in chapters, each with its own progress bar): welcome, a four-page
  rank tour, Kip's hello, name, experience, top goal, "You're in the right place", a press-and-hold
  commitment that loads Kip's barbell, attribution, other apps, "You're in good hands" chart, sex (two body figures), age wheel, height
  and weight rulers (live BMI card), avatar showcase and pick, target weight ruler (starts +3 kg to
  build muscle, −5 kg to lose weight, level otherwise), pace slider, blockers (multi-select), diet,
  potential chart, training location and equipment, last trained muscles on close-ups of the body map, session
  length, days a week, notification permission, benefits, a three-bar loader, and the plan page (rings
  for calories and macros, the weight curve, the routines it wrote), then three nutrition intro
  pages. Answers are saved as you go and reused everywhere.
- **A plan from the answers**: `PlanBuilder` picks the split from experience and days a week, only takes
  exercises the person has the equipment for, fills the minutes they have, and does not open with the
  muscles they trained last.
- **Paywall** (soft): offer page, trial reminder page (2 or 3 days before), then plans with a
  timeline, the trial on the yearly plan and a "SAVE x%" badge computed from the real prices. The X
  closes it on any page and the app opens on the free plan; locked features open the same paywall as a sheet.
- **Welcome**: a Pro splash on rays, a four-page Pro tour (with a gold avatar ring toggle), "Your
  trial has started", and a first-30-days plan. Free users get a short name-and-goal welcome.
- **Workout tab**: Tracker (resume card, New routine, Empty workout, routines in folders) and My Plan
  (the plan's sessions as a path of nodes). The live logger is a full-screen cover: header clock,
  sets done and volume, notes, one table per exercise with steppers and scrub, a set check that runs green over
  the row, a low rest dock (−15 / +15 / Skip) that keeps the next set in sight, and Finish with a summary
  of what is saved.
  Finishing opens a short chain: Good hustle (confetti, duration / XP / volume tiles, the muscles you trained, records, share),
  a rank reveal when an exercise ranked up, the streak, then Your progression (level bar, XP
  breakdown, today's quests). After the third workout the app asks for an App Store rating. In a saved
  workout, tap a set to change or delete it; the records follow.
- **Home**: header (avatar, level and XP bar, streak, coins, reminders bell), Getting started (the
  welcome quest with a claim and a reminders card), the custom workout the plan puts next, and the
  Recovery Zone body map (fresh, recovering, sore) with a "ready to train" line.
- **Ranks**: Your rank (placements over ten exercises, exercise ranks, rank over time), the ranked
  bodygraph with muscle rankings, and a rank calculator (exercise, weight, reps → the rank that lift
  earns and what the next tier needs).
- **Nutrition**: day switcher, calories ring with goal and food, protein / carbs / fat rings, Add meal
  (slot picked by time of day, name, calories, macros) and the day's meals by slot.
- **Profile**: avatar (gold ring for Pro), name, level, and tiles for Pro, Quests (claim coins and
  XP), Medals, Weight (weigh-ins and a chart), Routines, Exercises, History and Settings; then last
  seven days on a body map, streak and level cards.
- **Settings**: body (height, weight, target, goal), units, rest timer, weekly goal, reminders
  (days and time, real local notifications), theme (System / Light / Dark), subscription, about, delete
  all data, and in debug builds Load sample data and Reset app.

## Screens

Onboarding → paywall → welcome → app, in `RootView` by `AppModel.stage`. Tabs: Workout · Home ·
Ranks · Nutrition · Profile. The logger is a full-screen cover over any tab; the paywall sheet and
reminders sheet open from anywhere.

## Design

- **World**: an evening gym that feels like a cosy game: deep aubergine-black surfaces in dark, warm
  paper in light, chunky raised buttons that sink when pressed.
- **Type**: SF Pro Rounded, heavy for titles and numbers, so figures read like a scoreboard.
- **Palette**: one orange accent for actions, mint for selected answers and progress, gold for Pro
  and rewards, tier colours only on rank crests.
- **Motion**: things in the gym move like gym things. The parts of a page slide on one after the other
  like plates onto a bar, and Kip, the progress bar and the button stay where they are; whole screens
  change behind a roller shutter; a rank crest falls in edge over edge; the streak flame burns up from its
  foot; muscles fill with colour. No bounce and no breathing. The only loop is the light rays that turn slowly behind
  celebrations; Reduce Motion stops them and turns the rest into short fades. Haptics:
  selection on every pick, light taps on add and hold start, success on commits, records, claims and
  saves, warning before deletes.

## Set up in five minutes

1. **Open it.** Double-click `Setlog.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase,
   so you can walk onboarding → paywall → app right away. In Settings › Development (debug builds)
   there is "Load sample data" (five weeks of workouts, two weeks of meals, weigh-ins) and "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   version, Apple team id, support email, Terms and Privacy links, and the light and dark accent. Or run:
   ```bash
   scripts/rebrand.sh --name "Repbook" --bundle com.yourname.repbook --accent "#E0571F" --accent-dark "#FF7A3D" --email you@yourapp.com
   ```
   Every orange button and highlight reads the accent; text on it is near-black, so keep the
   accent light enough for 4.5:1. Replace
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024, no text).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: in App Store Connect create two auto-renewable subscriptions (weekly and
   yearly) in one group. In RevenueCat create the `pro` entitlement and a default offering with
   `$rc_weekly` and `$rc_annual` packages attached to them. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key (`appl_…`). Keep the built-in
   paywall (it shows the user's plan and computes the saving from the store prices), or set
   `PaywallConfig.style` to `.revenueCat` for the paywall designed in the RevenueCat dashboard. Test
   purchases on a device with a Sandbox account or with a StoreKit configuration.
4. **Change the words.** Onboarding questions, paywall copy and plans, the training splits, the 56
   built-in exercises, rank standards and the rest and goal options are in `Sources/Config/`
   and `Sources/Features/Training/`.
5. **Hand the rest to your AI tool.** Use the prompt below. The core feature lives in
   `Sources/Features/Workout/` (the live set table) and `Sources/Features/Training/` (the maths).

### Prompt for your AI coding tool

> Rebrand this workout log as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` (name, bundle id, team, support email, links, light and dark accent), or run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>" --accent-dark "<#hex>" --email <address>`. Text on the accent must stay 4.5:1.
> 2. Rewrite the onboarding copy in `Sources/Config/OnboardingConfig.swift` for <who the app is for>. Keep the step order and the answer keys in `ProfileKey`.
> 3. If the brand wants different training splits or exercises, edit `Sources/Config/StarterPlans.swift` and `Sources/Config/ExerciseLibrary.swift` (ids are stable slugs; logged sets refer to them; `needs` is the equipment a move takes).
> 4. Rewrite the headline, subheadline and benefits in `Sources/Config/PaywallConfig.swift`. Keep the plan ids and package ids.
> 5. For another typeface, add its .ttf files to `Sources/Resources/Fonts`, list them under `UIAppFonts` in `project.yml`, use their PostScript names in `Theme.Typeface`, and run `xcodegen generate`.
> 6. Keep the logger, the rank system and the no-overshoot motion; replace Kip and the crests only with original art. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Ship it

1. Join the Apple Developer Program, then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`
   (or pick the team in Signing & Capabilities).
2. Create the app in App Store Connect with the same bundle id, and the two subscriptions.
3. Product › Archive, then Distribute App to upload the build.
4. Fill in the listing (screenshots: load the sample data in a debug build; description; privacy
   policy URL; Apple asks for a terms-of-use link for subscription apps, the same URL as
   `TERMS_URL` in `Config/App.xcconfig`), test the paywall with a Sandbox tester and submit for review.

## Folder map

```
project.yml, Setlog.xcodeproj   XcodeGen spec and the generated project
Config/                         App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  SetlogApp.swift               entry, model container, environment
  RootView.swift                onboarding → paywall → welcome → app
  MainView.swift, AppTab.swift  the five tabs, the workout cover and the paywall sheet
  Config/                       copy and options: onboarding (steps, questions, tips, FAQ), paywall
                                and plans, training splits, exercise library with its equipment, licences
  State/                        AppModel (stage, answers, coins, XP, quests, reminders, theme),
                                Profile (answers read back), Navigator, Reminders, goal, sex, units
  Purchases/                    PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                        Theme (palette, spacing, radii, sizes, type), Motion, button styles;
                                Iron/ has the page turn, the panes and the roller shutter
  Data/                         SwiftData models (Routine, RoutineEntry, Workout, WorkoutSet,
                                CustomExercise, Meal, BodyWeightEntry), actions, seeding, sample data
  Features/
    Training/                   the maths: ranks and standards, records, recovery, progress and
                                levels, quests, nutrition targets, the plan builder, formats
    Onboarding/                 OnboardingView, OnboardingFlow and one view per step
    Paywall/                    offer, reminder, plan checkout, timeline, paywall sheet
    Welcome/                    Pro splash, Pro tour, trial started, first days, free welcome
    Routines/                   Workout tab: Tracker, My Plan path, routine folders and editor
    Workout/                    live logger, set rows, rest timer and dock, finish pages, saved workout
    Home/                       header sections, welcome quest, custom workout, Recovery Zone
    Ranks/                      Your rank, bodygraph, calculator, rank history
    Nutrition/                  calories and macro rings, day switcher, meal form and rows
    Profile/                    header, tiles, quests, medals, body weight, history, avatars
    Exercises/                  library, picker, exercise detail (stats, history, rank, about)
    History/                    workouts and records panes, weekly volume chart
    Settings/                   settings, reminders sheet, steppers and choice cells
    Shared/                     AppHeader, Mascot and bubbles, Body/ (the figures), RankCrest,
                                rings, segments, page layout, empty states
  Resources/                    Assets (icon, Kip, crests, avatars, coin, flame), Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
```

## Checks and notes

```bash
scripts/check.sh                 # swiftc type-check for iOS, zero warnings
xcodegen generate                # after editing project.yml or adding files
```

- `scripts/check.sh` passes with zero warnings. RevenueCat files are compiled by Xcode, not by the
  script.
- Run in the simulator (iPhone, iOS 26): full onboarding, paywall with a mock purchase, the Pro tour,
  every tab empty and with sample data, logging and finishing a workout, adding a meal, claiming
  quests, changing a saved set, light and dark, the largest Dynamic Type size, a small phone and Reduce
  Motion.
- Weights are stored in kilograms; units convert on display and input.
- Ranks use bodyweight-relative standards per exercise from the estimated one-rep max (Epley);
  a muscle's rank is the average of its ranked exercises, and the overall rank needs ten placements.
- Haptics were checked in code only; the simulator has no haptic engine.
