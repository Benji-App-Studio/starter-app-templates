# BiteCount

A native SwiftUI calorie counter with one idea: your day is a donut. It is as big as your daily calories, every food you log
takes a bite, and what is left is yours. Berry, a small strawberry, stands on the rim and walks on with each bite. Around it: a food
list that works offline, water, movement, fasting, weight, short lessons, recipes and a weekly look back. Everything is stored on
the phone with SwiftData; there is no account and no backend. iOS 26, Swift 6, light and dark.

It opens with a short quiz that builds the plan (and the donut) and a soft price page. Logging is free; Premium adds the coach.
Every picture was made for this template, and the donut, the plate, the cloth and the water are drawn in code.

## Why this niche

Food logging is a large category in consumer health, and most apps in it feel like a spreadsheet. This one gives the same numbers a
picture that a person understands in one second, and it asks for money only for the parts that teach.

The mock plans (`Sources/Config/PaywallConfig.swift`): $83.99 a year, $14.99 a month, $119.99 a year for a family, and a welcome
price of $20.99 a year. For comparison, Health & Fitness has a median of $9.99 a month and about $39.94 a year
([RevenueCat 2026](https://www.revenuecat.com/state-of-subscription-apps-2026/)). Set the real prices in App Store Connect.

## Features

- **Quiz** (17 pages, two of them only when they apply): name, goal, sex, age with height and weight, health, target weight and pace,
  movement, workouts, way of eating, foods to avoid, the hardest meal, snacks, what belongs on the day page, and what you want to learn. The donut is made
  on the way: dough, icing, sprinkles. Every answer changes something in the app. The last page shows the calories of a day, the three
  macros and, when there is a target, the likely month.
- **Price page** (soft): three plans with the full price and the price a month, what Premium opens, Restore, Terms, Privacy and "Not now".
  Someone who goes on sees a welcome price once. It has no clock: it stays in the plan list from then on.
- **Mealtimes**: one short message at the meals you choose. A meal that is in the log already gets none.
- **First bite**: log one food and see what the app does, on the same plate that the day page has.
- **Today**: the week as seven small donuts, the big one with Berry, calories left, eaten and burned. Below it the meal that comes next, with "the
  same as last time" in one tap; the other meals; carbs, protein and fat; fibre, sugars, saturated fat and salt (Premium); fasting; water;
  movement; and a plant that grows with the days in a row. Swipe or tap a day to go back. "Change this page" takes tiles away.
- **Adding food**: 194 foods with typical values, search that ignores accents and word order, your last foods, foods you make yourself, and a
  page for the amount where the donut shows the bite before you take it.
- **Fasting**: 12 to 20 hours. A glass cover goes over the plate while you fast, and a message comes when the time is over.
- **Coach**: 24 lessons of two minutes in the order of your answers, your last seven days in words and numbers, and 8 recipes that fit what you eat.
  4 lessons and 3 recipes are free.
- **Me**: the goal, weight with a curve and a likely month, and calories over 7 or 28 days.
- **Settings**: change the answers (and go back without a change), kg or lb, mealtimes, light or dark, Premium, help, delete everything.

### Careful by design

Someone who is under 18, pregnant or breastfeeding, or had an eating disorder gets a plan that keeps the weight: no deficit, no target, no date, no
fasting. Diabetes turns fasting off; high blood pressure puts salt first. A target below a healthy weight is refused. The goal never goes below 1,200
calories (1,500 for men). Going over the goal is shown without red and without blame.

### Not included

Barcode and photo recognition, Apple Health, accounts, sync, friends and a restaurant database. They are left out, not shown as empty screens.

## Screens

First run (`KitchenView`, one table for all pages): quiz → price → welcome price → mealtimes → first bite → app, by `AppModel.funnel`.
Tabs: Today · Coach · Me, with a + beside them. Adding food, an entry, a lesson, a recipe, settings and the price page are sheets.

## Design

- **World**: Berry's kitchen table. A checked cloth with a wavy edge, a white plate, one donut, dark berry lines around everything drawn. Quiet white cards below.
- **Type**: SF Rounded, heavy for titles and numbers.
- **Palette** (`Theme/Theme.swift`): strawberry `#F2665A` / dark `#F47A6E` for what is picked and for progress (set in `Config/App.xcconfig`), dark berry `#3A1832` for words
  and buttons, page `#FBF5F3` / `#181019`. Carbs yellow, protein raspberry, fat mint: the colours of the sprinkles.
- **Motion** (`Theme/Motion.swift`): a log is a bite out of the donut, with crumbs; a day slides in on its own plate; the cloth and the donut move from page to
  page and are never swapped. No bounce. Reduce Motion puts everything in its place at once.

## Set up in five minutes

1. **Open it.** Double-click `BiteCount.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat the first time. No
   key is needed: purchases use a built-in mock. In Settings (debug builds) there are "Load sample data" and "End the test plan".
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file, or run:
   ```bash
   scripts/rebrand.sh --name "Plate Pal" --bundle com.yourname.platepal --accent "#F2665A" --accent-dark "#F47A6E" --email you@yourapp.com
   ```
   No words stand on the accent, so any strong colour works. Small words in that colour use `Theme.accentInk`: change it too, and keep 4.5:1.
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024, no alpha, no text).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create a yearly, a monthly, a family and a welcome subscription in one group. In RevenueCat create the `pro`
   entitlement and a default offering with the packages `$rc_annual`, `$rc_monthly`, `family_annual` and `offer_annual`. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key.
4. **Change the words.** The quiz is `Sources/Features/Quiz/QuizSteps.swift`, the price page `Sources/Config/PaywallConfig.swift`, the foods
   `Sources/Data/FoodList.swift` (one line each), lessons and recipes `Sources/Data/Lessons.swift` and `Recipe.swift`.
5. **Look at one page.** Debug builds take a launch argument (Edit Scheme › Arguments) that opens it with sample answers:
   `-stage quiz`, `paywall`, `offer`, `notifications`, `firstMeal` or `app`, and `-stage quiz -quizStep target` for one question.

### Prompt for your AI coding tool

> Rebrand this calorie counter as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig`, or run `scripts/rebrand.sh`.
> 2. Rewrite the words of `QuizSteps.swift` for <who the app is for>. Keep the step ids and the option ids: `TargetMath`, `Care` and `QuizAnswers` read them.
> 3. Add foods to `FoodList.swift` in the same format. Keep the ids and names that are there: the log is matched by name.
> 4. Rewrite `PaywallConfig.title`, `detail` and `benefits`. Each line must be a real part of the app. Keep the plan ids and package ids.
> 5. Another character takes Berry's place only with original art: change `Features/Berry/BerryArt.swift`, all poses together.
> 6. Keep every rule in `Care.swift` and the lowest goals in `TargetMath.swift`. Finish with `scripts/check.sh` passing with zero warnings. No TODOs or unused code.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the quiz and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/), then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`.
2. Create the app in App Store Connect with the same bundle id, and the four subscriptions. Turn on Family Sharing for the family plan.
3. Product › Archive, then Distribute App to upload the build. Raise `APP_BUILD` for every upload.
4. Fill in the listing (screenshots: load the sample data in a debug build; privacy policy URL; the terms link). The app asks only for notifications.
5. Test the price page and the welcome price with a Sandbox tester in TestFlight, then submit.

## Folder map

```
project.yml, BiteCount.xcodeproj  XcodeGen spec and the generated project
Config/                  App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  BiteCountApp.swift     entry, model container, environment
  RootView.swift         the first run, then the app; keeps the day right
  Config/                AppConfig, PaywallConfig, PlanConfig, PlanID
  State/                 AppModel, Funnel, QuizAnswers, Goal, Care, TargetMath, Prediction, Macros, Units,
                         MealReminders, Appearance
  Data/                  SwiftData: FoodLog, SavedFood, WaterLog, ActivityLog, WeightEntry. FoodList and
                         FoodCatalog, Recipe, Lessons, WeekReview, DayKey, Meal, Streak, SampleData
  Purchases/             PurchaseService, mock, RevenueCat, PurchaseStore, Plan
  Theme/                 colours, type, motion, buttons, cards, sheets, small layouts
  Features/
    Table/               cloth, plate, glass cover, and PlateStage: the donut with Berry on its rim
    Donut/               the donut and its bites, the small one, crumbs
    Berry/               Berry, drawn in code: poses and moods
    Kitchen/             the first run on one table, mealtimes, the first bite
    Quiz/                steps, questions, the pages with fields, the plan
    Paywall/             price page, welcome price, the sheet behind every lock
    Main/                tabs and the + button
    Today/               the day page and its tiles, entry sheet, plant
    AddFood/             search, amount, own food
    Fasting/  Coach/  Me/  Settings/  Reminders/
  Resources/             Assets (icon, meals, plant, three spots), Info.plist
scripts/check.sh         type-check every Swift file for iOS, no simulator
scripts/rebrand.sh       fills in Config/App.xcconfig
```

## Checks and notes

```bash
scripts/check.sh                 # swiftc type-check for iOS, zero warnings
xcodegen generate                # after editing project.yml or adding files
```

- A full `xcodebuild` for a generic iOS Simulator destination succeeds. RevenueCat files are compiled by Xcode, not by the script.
- The daily goal is Mifflin-St Jeor times an activity factor, plus or minus what goal and pace ask for, rounded to 10 and kept between the lowest goal and 4,000.
  Macros are 45 / 25 / 30 percent carbs / protein / fat; fibre is 14 g for each 1,000 calories.
- The likely month comes from the calories the plan really gives, at 7,700 kcal a kilogram. The app says "around", and never a day.
- Food values are typical ones, written by hand. Brands and recipes differ, and the app says so.
- An install of the first version keeps its log, weights, goal and place in the quiz.
- The app counts; it does not give medical advice.
