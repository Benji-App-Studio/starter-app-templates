# BiteCount

A native SwiftUI calorie counter built on the funnel of today's top food-logging apps: a long,
friendly quiz that builds a plan, a soft paywall, a spin-the-wheel discount with a 10-minute
countdown, then a Journal with meals, water, fasting, activities and a seed that grows with your
streak. The mascot is **Berry**, a strawberry. Every illustration was generated for BiteCount.
Everything is stored on the device.

## Why this niche

Food logging is the biggest money in consumer health. Cal AI reached about $40M in annual revenue
on photo logging and was bought by MyFitnessPal, the category leader. The apps that convert best
sell the plan before the app: a long personalised quiz, a sales page and a discount when the person
says no. This template is a working copy of that funnel, with our own design and art.

| App | Price (US App Store, Nov 27 2026) | Note | Source |
|---|---|---|---|
| Cal AI | $9.99–29.99 IAPs, 3-day trial to yearly | #10 Top Free Health & Fitness | [apps.apple.com](https://apps.apple.com/us/app/cal-ai-calorie-tracker/id6480417616) |
| MyFitnessPal | $19.99/mo, $79.99/yr | #20 Top Free | [apps.apple.com](https://apps.apple.com/us/app/myfitnesspal-calorie-counter/id341232718) |
| Lose It! | $39.99/yr, $59.99 lifetime | #91 Top Free | [apps.apple.com](https://apps.apple.com/us/app/id297368629) |
| Yazio | $11.90/mo, $23.90–47.90 per 12 months | No trial | [apps.apple.com](https://apps.apple.com/us/app/yazio-ai-calorie-tracker/id946099227) |

Benchmarks: Health & Fitness median $9.99/mo and about $39.94/yr ([RevenueCat 2026](https://www.revenuecat.com/state-of-subscription-apps-2026/)).
The mock plans: yearly $83.99, family $119.99 a year, monthly $14.99, and the wheel's yearly offer at
$20.99 (75% off the yearly price).

## The flow

1. **Quiz** (`Features/Onboarding`): 61 data-driven steps, 63 screens with the welcome carousel, in
   four coloured sections (Profile coral, Environment green, Habits blue, Your needs violet), each
   with its own progress bar. Question types: single choice that moves on by itself, multi-select
   with a "none" option, yes/no, pills, name, age → height → weight on one page (cm or ft/in, kg or
   lb), target weight and pace slider, event date, a yo-yo diet chart, loaders, Berry quotes, four
   "plan updated" prediction charts, a habit-loop diagram, a science slideshow and the personal
   program page. Follow-ups are skipped after a "No" (event date, past methods, snack triggers,
   workout days, invite). Some answers slide up a "Your plan has been updated" sheet.
2. **Paywall** (`Features/Paywall`): "Begin your BiteCount journey!", a landscape scene drawn in
   code, yearly (Best value) and family plans, "View all plans" for monthly, Restore | Terms |
   Privacy. "Not now" goes to the wheel, Back returns to the plan.
3. **Wheel** (`Features/Offer`): "Get a better deal", spin once (10%), "It's not over yet!", spin
   again (the gift), confetti. The discount shown is computed from the real offer and yearly
   prices once they load.
4. **Offer**: "Congratulations!", a −75% card, a days / hours / min / sec countdown and the monthly
   and yearly offer price. The 10-minute deadline is stored once, so the offer screen and the
   Journal's offer card always agree. Closing moves on.
5. **Welcome**: a notification primer (Later / OK asks iOS), the daily goal reveal with macro rings
   and a camping scene, two logging tips, then "Let's log your first meal" (Breakfast / Lunch /
   Dinner, or "I haven't eaten yet today"). A purchase anywhere in steps 1–4 jumps here.
6. **App**: Coach / Journal / Profile tabs.

## Screens in the app

- **Journal**: blush header with the streak and "< Today >" switcher; Eaten · ring (Cal left or
  over) · Burned; carbs, protein and fat bars; the offer card while its timer runs (dismissible);
  Breakfast, Lunch, Dinner and Snacks cards with their foods and a "+" (tap a food to change its
  servings or delete it); Berry's seed with today's
  three quests (log a meal, drink water, add an activity), growing through five stages with the
  streak; the fasting card when fasting is on; activities with "Add an activity"; the water
  challenge (tap glasses, shown in litres, "Bravo!" at the goal); "Customize my diary".
- **Add food** (sheet): mint header and Search / Quick Add / My foods chips.
  Search covers the built-in list; My foods is what you logged before; Quick Add takes a name and
  calories. Food detail has a servings stepper, live calories, macro rings and micronutrients behind
  "Unlock". A search with no match offers Quick Add with the typed name.
- **Fasting**: plans 12:12 to 20:4 (17:7 and longer need Premium), a timer sheet with the stage
  (blood sugar, fat burn, ketosis), a pink progress bar, Started / Goal and an end-early confirm.
- **Activities**: ten activities with a MET-based estimate from your weight and a duration stepper.
- **Coach**: without Premium, "Unlock your personalized program" with three paged cards and "Unlock
  my offer" (the offer while it runs, otherwise the paywall); with Premium, the program itself.
- **Profile**: mint header with Berry, name, goal and "Cal / d", gear to Settings. Weight: start /
  current / goal, "Add a weight entry", a chart with a dashed goal line, saved weigh-ins with delete.
  Nutrition: calories per day against the goal over 7 / 30 / 90 days and a two-ring macro breakdown
  (inner the goal, outer what you ate).
- **Settings**: My goals (calorie goal with Recalculate, macro goals), Diary settings, Appearance,
  subscription status, Unlock Premium, Restore, Manage subscription, Contact, Rate, Invite friends,
  Terms, Privacy, Delete all my data, version. Debug builds add Load sample data and Reset to first
  launch.

## Design decisions

- **Character**: a friendly coach. Plum ink on white, soft lavender cards, a coral strawberry accent.
- **Palette** (`Theme/Theme.swift`): accent `#F2665A` / dark `#F47A6E` (set in
  `Config/App.xcconfig`), ink `#2B2340`, cards `#F6F4FA`; tints blush, sky, peach, mint, lemon and
  lilac for headers and cards; carbs blue, protein pink, fat amber, fibre green; over target red,
  always with words. Dark mode is designed alongside.
- **Type**: serif display (`.serif`) for titles and the numbers people feel; SF Rounded for
  everything else. All Dynamic Type.
- **Art**: transparent cutouts only (Berry in 12 poses, 16 spot illustrations, plant stages, meal
  icons, glasses, gift and ribbon) plus three recipe photos. Backgrounds, charts, the wheel, the
  landscape, the camp scene and confetti are drawn in SwiftUI.
- **Motion** (`Theme/Motion.swift`): `.smooth` everywhere, no overshoot. The wheel decelerates over
  about 4 s; under Reduce Motion it turns in 0.6 s, confetti is off and steps only fade.
- **Honesty**: no invented ratings, user counts or testimonials. "Cancel any time" replaces a
  money-back promise (`PaywallConfig.showsGuarantee`). The account step stores an optional email on
  the device only, with no password and no third-party sign-in.

## Set up in five minutes

1. **Open it.** Double-click `BiteCount.xcodeproj` (Xcode 26 or later), pick an iPhone simulator,
   press Run. No key is needed: purchases use a built-in mock.
2. **Make it yours.** Fill in `Config/App.xcconfig` (name, bundle id, team, support email, Terms,
   Privacy, accent), or run:
   ```bash
   scripts/rebrand.sh --name "Plate Pal" --bundle com.you.platepal --accent "#F2665A" --email you@platepal.com
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024).
3. **Connect RevenueCat.** Create yearly, family-yearly, monthly and an offer-yearly subscription in
   one group. In RevenueCat create the `pro` entitlement and a default offering with packages
   `$rc_annual`, `family_annual`, `$rc_monthly` and `offer_annual` (ids in
   `Sources/Config/PaywallConfig.swift`). Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` and paste your public iOS key.
4. **Change the words.** Every quiz step is one entry in
   `Sources/Features/Onboarding/Model/QuizSteps.swift`; paywall copy, plans, the wheel discount and
   the guarantee switch are in `Sources/Config/PaywallConfig.swift`. `TargetMath` reads the answer
   ids `gender`, `age`, `height`, `weight`, `target`, `goal`, `pace`, `active` and `workouts`.
5. **Jump around while designing.** Debug builds accept a launch argument that opens any funnel
   stage with sample answers: `-stage quiz|paywall|wheel|offer|notifications|dailyGoal|firstMeal|app`
   (Edit Scheme → Arguments).

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. Put your team id in `APP_TEAM_ID` in `Config/App.xcconfig` and let Xcode manage signing.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app and the subscriptions,
   and add your Terms link to the description. Raise `APP_BUILD` for every upload.
4. Set `Config/Secrets.xcconfig`, then Product → Archive and upload.
5. Test the paywall and the offer with a Sandbox account in TestFlight, then submit.

## Folder map

```
Config/                    App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  BiteCountApp.swift       entry, SwiftData container (FoodLog, WaterLog, WeightEntry, ActivityLog)
  RootView.swift           routes on AppModel.funnel and crossfades
  Config/                  AppConfig, PaywallConfig, PlanConfig, PlanID
  State/                   AppModel (funnel, answers, offer deadline, flags), Funnel, QuizAnswers,
                           Goal, Units, TargetMath, Prediction, Macros, Appearance
  Data/                    SwiftData models, Food, FoodCatalog, Activity, FastingPlan, Recipe,
                           DayKey, Totals, SampleData
  Features/
    Onboarding/            OnboardingView, QuizStepView, QuizContext; Model/ (steps, sections,
                           questions, navigator); Steps/ (one view per step kind); Components/
    Program/               ProgramPage (the sales page, reused on Coach), cards, seal
    Paywall/               PaywallView, PlanCard, AllPlansSheet, PaywallLinks, LandscapeScene
    Offer/                 WheelView, DiscountWheel, Wedge, OfferView, countdown, Confetti, OfferMath
    Welcome/               NotificationPrimer, DailyGoalView, FirstMealView, MacroRing, CampScene
    Main/                  MainView, AppTab
    Journal/               JournalView, JournalDay, cards, AddFoodSheet, FoodDetailSheet,
                           ActivitySheet, FastingSheet, DiarySettingsSheet, Streak
    Coach/                 CoachView, CoachCard
    Profile/               ProfileView, header, WeightSection, NutritionSection, WeightEntrySheet
    Settings/              SettingsView, GoalsView
    Upsell/                UpsellSheet (offer or paywall), LockBadge
  Purchases/               PurchaseService, PurchaseStore, mock and RevenueCat services
  Theme/                   Theme, Motion, buttons, Art, Checkbox, TickLine, Notice
  Resources/               Assets (46 image sets), Info.plist
scripts/check.sh           swiftc type-check, zero warnings
scripts/rebrand.sh         fills in Config/App.xcconfig
```

## Checks and notes

```bash
scripts/check.sh           # type-checks every Swift file for iOS; passes with zero warnings
xcodegen generate          # after adding or removing files
```

- The daily target is Mifflin-St Jeor from sex, age, height and weight, times an activity factor
  from the "active" and "workouts" answers, plus a goal adjustment by pace; rounded to 10 and kept
  between 1,200 and 4,000. Macros are 25 / 45 / 30 protein / carbs / fat, fibre 14 g per 1,000 kcal.
- The prediction screens estimate a date from the chosen pace and say results vary; no promise is made.
- Not included on purpose: App Tracking Transparency, third-party sign-in, barcode scanning, photo
  recognition and Apple Health sync. The reference app's Barcode and Photo chips are left out
  rather than shown as stubs.
