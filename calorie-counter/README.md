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
- A Nutrition Facts panel under the ring with the share of the plan for calories and each macro.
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
  columns (Today, last free day, billed) when the plan has one, then the pinned button. While prices
  load the plan lines show redacted in place; if the App Store cannot be reached, "Plans did not load"
  with Try again. No close button.
- **Today**: "Today" in a compressed black masthead with the date over a heavy rule, the week strip,
  the 272 pt ring (calories left or over in compressed black, "eaten of target"), then a boxed
  **Nutrition Facts** panel: calories, protein, carbs and fat, each with its share of the plan and a
  bar that fills in the ring's color ("over by …" in the over color past the goal), and a footnote
  that prints the plan in full. Then all four meals, always: a logged meal shows its total, an add
  button and its foods as ruled lines (servings, grams, calories, and a short bar showing where the
  calories come from); an empty meal is one dashed "Add breakfast" row with its suggested share of
  the day ("about 380 kcal"). So an empty day still shows the whole plan and the day's shape. Swipe a
  food to delete it; "Deleted Banana" with Undo prints above the pinned button for five seconds (ten
  with VoiceOver). "+ Log food" is pinned at the bottom.
- **Log food** (sheet): meal picker, search with up to eight results, "Enter by hand"; a picked food
  shows the servings stepper and live kcal / protein / carbs / fat; the by-hand form takes name,
  calories and grams. A search with no match says so and offers "Add “…” by hand" with the typed name
  carried over. Return and the keyboard bar's Next move through the form, Done puts the keyboard away,
  and a value that cannot be used is explained under its field. "Add to lunch" saves and closes;
  closing with typed numbers asks first.
- **Day**: any past day with its own 220 pt ring, Nutrition Facts panel and meals, editable like Today, with "Log
  food for this day".
- **History**: the two-week chart (today in the accent, past days in ink, only the part above the
  target printed in the over color), average, days logged and on target in a ruled box with
  compressed black figures, then every logged day with items, grams, calories and a bar filled toward
  the target. Empty: the same shape, the chart with only its target line, dashes in the box and one
  "Log your first meal" row.
- **Settings**: printed like the label (masthead, heavy section titles, ruled rows). The daily target
  is a boxed plan card: the calories in compressed black with − and + squares (1,200–5,000 in steps
  of 50, adjustable with VoiceOver), protein, carbs and fat in grams, and "Back to the suggested …"
  when you have changed it. Then theme, subscription status, restore, manage, terms, privacy, rate, contact, version,
  delete all food logs. Debug builds add "Load sample data" (twelve days ending today) and "Reset app".

## Design decisions

- **World**: the Nutrition Facts label. **Character**: blunt, confident, clean.
- **Palette** (`Theme/Theme.swift`): paper `#FAFAF8`, ink `#0E0E0E`, secondary `#6B6B66`, accent
  `#E0532F` (set in `Config/App.xcconfig`) for the calorie ring and today only; as small text it is
  stepped darker in code until it keeps 4.5:1 (`ReadableColor`),
  protein `#2F6FD6`, carbs `#C98E14`, fat `#2E9A63`, over target `#B3261E`. Dark: `#0A0A0A` with
  sheets at `#161616`, ink `#F2F2EE`, macro colors lifted so they keep contrast. Macro colors are
  never text: they key ink text with a small printed square.
- **Type**: system SF Pro only. Compressed black (`.width(.compressed)`) for the mastheads, the ring
  numeral, "Nutrition Facts" and the big figures, like the type on a printed label; black for other
  titles and figures, heavy for meal names, SF Mono for
  grams and small numbers (the label's gram column). Numbers are monospaced digits and roll with
  `numericText`.
- **Surfaces**: flat print. No cards and no shadows: an 8 pt heavy rule under titles and at the foot
  of a label, 3 pt rules between groups, 1 pt hairlines between rows. Three things are boxed in a
  2 pt ink frame, as a real label is: the Nutrition Facts panel, the History stat row and the plan
  card. Empty slots are dashed squares with a plus (`AddRow`), so the empty slot is the action. Buttons and fields have a 6 pt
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

## Set up in five minutes

1. **Open it.** Double-click `BiteCount.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase, so you can walk onboarding → paywall → app at once. In Settings (debug builds), "Load
   sample data" fills twelve days of meals and "Reset app" returns to the first launch.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and the accent (the calorie ring and today,
   light and dark). The small-text version of the accent is worked out from it, so it always keeps
   4.5:1 on the paper. Or run:
   ```bash
   scripts/rebrand.sh --name "Plate Count" --bundle com.you.platecount --accent "#E0532F" --email you@platecount.com
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024) with your icon.
3. **Connect RevenueCat.** In App Store Connect create a weekly and a yearly auto-renewable
   subscription in one group (give the yearly one a 3-day free trial if you want the trial columns).
   In RevenueCat add your app with the bundle id from `Config/App.xcconfig`, create the `pro`
   entitlement and a **default** offering with `$rc_weekly` and `$rc_annual` packages attached to those
   products. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and
   paste your public iOS key (`appl_…`). The label paywall sells through RevenueCat once the key is
   set; set `PaywallConfig.style` to `.revenueCat` if you want the paywall designed in the dashboard.
4. **Change the words.** Onboarding questions, paywall copy, benefits and plans are in
   `Sources/Config/`. Keep the question ids `goal` and `activity` and their option ids, because
   `Sources/State/TargetMath.swift` reads them (or change both together). The food list is
   `Sources/Data/FoodCatalog.swift`; keep its shape, and update `Sources/Data/SampleData.swift` if you
   remove foods it uses.
5. **Hand the rest to your AI tool.** "Read AGENTS.md and ../DESIGN-SWIFT.md. Rewrite the copy in
   Sources/Config and the food list for <audience or cuisine>, keep the label look (ink on paper, heavy
   rules, no shadows, no colors outside Theme) and the onboarding, paywall and Settings contracts. Finish
   with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. Put your team id in `APP_TEAM_ID` in `Config/App.xcconfig` (or pick the team in Xcode under the
   BiteCount target → Signing & Capabilities) and let Xcode manage signing.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id
   and the two subscriptions, and fill in the listing (screenshots, description, privacy policy URL).
   Apple asks for a terms-of-use link in the description of subscription apps; use `TERMS_URL` from
   `Config/App.xcconfig`. Raise `APP_BUILD` there for every upload.
4. Set `Config/Secrets.xcconfig` with your RevenueCat key, then Product → Archive and upload from the
   Organizer.
5. Test the paywall with a Sandbox account in TestFlight, then submit for review.

## Folder map

```
project.yml, BiteCount.xcodeproj   XcodeGen spec and the generated project (open this)
Config/                            App.xcconfig (the one setup file: name, bundle id, team, links,
                                   accent), Secrets.example.xcconfig (RevenueCat key)
Sources/
  BiteCountApp.swift               entry, SwiftData container, environment
  RootView.swift                   onboarding → paywall → app, crossfaded
  MainView.swift, AppTab.swift     Today, History, Settings tabs
  Config/                          AppConfig (reads App.xcconfig), OnboardingConfig (+ step, question, option types),
                                   PaywallConfig (+ plan, benefit, style types)
  State/                           AppModel (routing, answers, calorie target override), Appearance,
                                   TargetMath (answers → target, macro split), Macros
  Data/                            FoodLog (@Model), Meal, Food, FoodCatalog (55 foods + search),
                                   DayKey (local yyyymmdd days), Totals, DayTotal, SampleData
  Features/
    Onboarding/                    OnboardingView, header, step content, StepHeading, Welcome,
                                   Question (OptionLine, TargetLine) and Plan (PlanLine) steps
    Paywall/                       PaywallView, LabelPaywall, BenefitLine, PlanOptionLine, PlanSkeleton,
                                   PlansUnavailable, TrialColumns, DashboardPaywall
    Diary/                         TodayView, DayDetailView, DayLabel (the shared day screen),
                                   CalorieRings, RingArc, RingGeometry, readouts, NutritionPanel
                                   (+ row, PanelBar), WeekStrip, MealHeader, LogRow, MacroSplitBar,
                                   GramsLine, EmptyMealRow,
                                   UndoDeleteBar and DeletedFood (undo a delete)
    LogFood/                       LogFoodSheet, MealPicker, search and NoFoodMatch, SelectedFoodPanel,
                                   ServingStepper, ManualEntry (parsing and checks), ManualEntryForm,
                                   LabeledField, FieldError, FoodScanner (version-two hook)
    History/                       HistoryView, TwoWeekPanel, DailyBarChart (Swift Charts), DayTotalRow,
                                   HistoryStat, StatDivider
    Settings/                      SettingsView, PlanCard (+ PlanMacroLine, StepSquare), SettingsHeading,
                                   SettingsLine, SettingsRow
  Purchases/                       PurchaseService, PurchaseStore, mock and RevenueCat services
  Theme/                           Theme (palette, spacing, rules, sizes, type), Motion, PrimaryButton,
                                   BottomBar, LabelRule, ColorKey, AdaptiveStack, ReadableColor, press
                                   styles, list row style, Notice, AddRow
  Resources/                       Assets (AppIcon, AccentColor, LaunchBackground), Info.plist
scripts/check.sh                   swiftc type-check for iOS, no simulator
scripts/rebrand.sh                 fills in Config/App.xcconfig from the command line
```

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
  formatted value). `ManualEntry` range-checks before converting (up to 9,999 kcal and 999 g for one
  food), so pasted digits never overflow; "Add" stays enabled and a failed Add flags every field that
  needs work, moves to the first one and reads the reason with VoiceOver.
- `Features/LogFood/FoodScanner.swift` is the photo-logging hook from the original template, off in
  this version: set `FoodScanning.scanner` and add `NSCameraUsageDescription`, and the sheet grows a
  scan button that fills the by-hand form. No camera code or permission ships today.
- No reminders: calorie logging did not have them in the original template either.
- **Untested**: nothing was run in a simulator or built with `xcodebuild`. The code passes the swiftc
  type-check only. Worth checking on first run: the 0.6 s ring trim after the sheet closes, SwiftData
  `#Predicate` day-range queries, the Swift Charts axis labels, the log sheet growing to full height
  when a field is focused (Add stays above the keyboard), the redacted plan lines swapping to real
  prices, and the Undo line after a swipe-delete.

### Polish pass

- **Setup**: `Config/App.xcconfig` is the one setup file (name, bundle id, version, build, team,
  support email, Terms, Privacy, accent light and dark); `AppConfig` reads it through Info.plist and
  `Theme.accent` / `Theme.accentInk` follow it. `scripts/rebrand.sh` fills it in.
- **Paywall**: redacted plan lines (and trial columns) while prices load; "Plans did not load" with
  Try again when the store cannot be reached; a purchase error says how to recover.
- **Log sheet**: no-match state with "Add “…” by hand" carrying the name over (so does "Enter by
  hand"); a hint over the list when the search is empty; Return on search picks a single match or
  goes to the by-hand form; Next (and a Previous arrow) and Done above the keyboard; errors under the field instead of
  alerts; the sheet grows to full height on focus and scrolls the field into view; closing with
  typed numbers asks first.
- **Undo**: a swipe-delete prints "Deleted …" with Undo above the pinned button; Undo puts the food
  back at its original time.
- **VoiceOver**: the rings read "820 of 1,900 calories left, 1,080 eaten" and each macro's grams
  left; preview rings read the target; week days read calories against the target and only past days
  say they open; the servings stepper is one adjustable element; the chart summary includes the average.
- **Dynamic Type**: the macro legend, totals, grams fields, two-week stats, trial columns and row
  meta lines stack at accessibility sizes (`AdaptiveStack`); the meal picker goes two by two; food
  names wrap to two lines; the primary button, the Restore / Terms / Privacy row and meal headings
  scale their text down instead of breaking their fixed heights.
- **Tokens**: the namespaces match base (`Theme.Spacing`, `Theme.Radius`, `Motion`) with BiteCount's
  own values. There is no `Spacing.section`, `Radius.card` or elevation token on purpose: the label
  has no cards and no shadows, and `Spacing.xl` (32) is the section gap.
- **Feel**: haptics only on commits (log saved or undone, delete, purchase unlocking the app,
  selection ticks, a failed Add); week days run edge to edge for bigger hit areas; dark hairlines a
  step lighter; stray literals moved into `Theme`.
