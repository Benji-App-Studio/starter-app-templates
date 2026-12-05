# Petalday

A native iPhone period tracker: log periods with one button, see the next period, the fertile
window and ovulation on a calendar, write down symptoms, mood, water, weight and workouts for any
day, follow guided routines and short reads in Self Care, and read your own cycle history in Mine.
It tracks periods, trying to conceive, or pregnancy. Everything stays on the device. There is no
account, nothing is uploaded and there is no HealthKit. Its flow, screens and soft paywall follow
"Period Tracker Period Calendar", with its own art (Posy, a petal-pink buddy), copy and colours.
SwiftUI, iOS 26, Swift 6.

## Features

- The reference's 22-step onboarding, in its order: splash, welcome, goal (track my period, try to
  conceive, track my pregnancy), birth year, "Are your periods regular?", unexpected bleeding, a
  notification warm-up with a mock reminder, cramps (yes opens pain relief picks), PMS symptoms
  (multi-select), birth control, "We can help", a "building your plan" loader, ready, home theme
  (Blossom, Meadow, Dusk), a buddy (four Posys or none), what Today shows, the paywall, then period
  length, cycle length, the last period on a month grid (one tap fills the usual length) and earlier
  periods. Sign-in and the partner questions are left out.
- A soft paywall with a close X: three reviews, two proof points, "7-DAY FREE TRIAL", "First week
  free, then $39.99/year", "Let's start" with "No payment now", Restore and Terms. Price, period and
  trial come from the store product. Closing it continues into the app; locked features bring it
  back as a sheet with a line saying what it unlocks.
- Tabs: Today, Calendar, a centre + that opens the day editor, Self Care, Mine. Settings opens from
  the gear on Today and Mine.
- Today: the fertility chance, the big countdown ("Next period · 10 Days Left", "Period · Day 2",
  "3 Days Late", "Fertile window in 4 Days" when trying to conceive, "Week 9 · Due Jul 3" when
  pregnant), the Period starts / Period ends button with Posy beside it, then a carousel (cycle day
  ring, "My symptoms" for today, the phase card) and the phase bar. The cycle day card opens a sheet
  that explains the phase and links to a routine.
- Calendar: month view with logged, predicted, fertile and ovulation days, a legend, the selected
  day's summary with Edit; Year view with twelve small months; Edit period opens a month-by-month
  picker to add or remove period days.
- Day editor (the + tab, or Edit on any day): a week strip to change day, the period toggle and flow,
  25 symptoms in five groups with a 1–5 strength each, mood, sex life, water glasses, weight and
  temperature, workouts (filled in by Self Care) and a note. An empty day is not stored.
- Self Care: Discover and three topics (Period, Symptoms, Better Sleep), four guided routines with a timed player (the first is
  free), twelve articles with a "Was it helpful?" answer, and the body diary card.
- Mine: average cycle and period with the last cycles as bars, the next three dates, symptoms of the
  last 30 days, body stats, and the cycle report (chart, history, insight) with export for Pro.
- Reminders: period is coming (on the day or a few days before, at the hour you pick), fertile
  window starts, daily log.
  Turning one on asks iOS for permission; if it was denied the toggle reverts and a row opens Settings.
- Settings: my cycle (goal, lengths, regular, birth control), reminders, what Today shows, theme,
  buddy and appearance, subscription (status, restore, manage), about (contact, rate, terms, privacy,
  version), delete all data; Load sample data and Reset app in debug builds.
- SwiftUI, SwiftData, Swift Charts, UserNotifications, Swift 6, iOS 26, RevenueCat. No other packages.

## Screens

- **Onboarding**: a fixed header with back, progress and Skip (Later on the home steps), one main
  button pinned at the bottom. Yes/no questions use two large round answers; one tap moves on.
  Birth year and lengths are wheels. The loader counts up through four stages.
- **Paywall**: as above. Plans that fail to load show a retry instead of a price.
- **Today**: the home theme colours the top half. The fertility line is hidden on hormonal birth
  control or when switched off; ovulation lines follow the Today settings.
- **Calendar**: Month and Year in a segmented control, swipe or arrows to change month, Today to
  jump back. Predicted period days are outlined, logged ones filled, fertile days orange, ovulation
  deepest orange, the selected day violet.
- **Day editor**: a sheet with sections in the reference's order; Symptoms opens a picker with the
  groups and a star rating per symptom.
- **Routine**: the detail page lists the poses; the player shows Posy, the pose name, a countdown,
  pause and Next, then "Well done" and the day's workout is logged.
- **Mine**: cards in one scroll; the Pro card shows when not subscribed.

## Design decisions

- **Reference**: "Period Tracker Period Calendar" (ScreensDesign recording, Dec 2026). The onboarding
  order and copy, the soft paywall, the tabs, the Today hero, the calendar, the day editor and the
  Self Care layout follow it. Nothing of its brand, mascot, art or articles is used; the references
  stay outside the repo.
- **Palette** (`Theme/Theme.swift`): blush page `#FFF7F8` with white cards, ink `#22161C`, rose accent
  `#E0567A` for actions, periods and selection, violet `#6F5CC4` for secondary actions and the
  selected calendar day, indigo `#2E2366` for the countdown. Phases: period rose, follicular grey,
  fertile orange `#F2A65A`, ovulation `#E0762A`, luteal teal `#3FA79C`. Dark keeps the roles on a
  plum-black page `#140F16` with rose `#F07C9A`.
- **Type**: New York (the system serif) for the countdown, the paywall headline and article titles;
  SF Rounded for everything else. Everything scales with Dynamic Type.
  Calendar cells, rings and the tab bar plus cap at the first accessibility size; the cycle chart,
  the Self Care tiles and the illustrations stop at the largest standard size, and Posy steps aside
  at the accessibility sizes.
- **Art** (`Resources/Assets.xcassets`): made on Sume with `google/nano-banana-pro` and cut out with
  `sume/rmbg-1.0`: Posy in twelve poses from one character sheet, and the app icon. 15 generations
  and 12 cut-outs, $2.19. The prompt log is kept with the references.
- **Predictions** (`Features/Cycle/CycleMath.swift`): pure and local. Average of the last six
  plausible cycles (15–60 days), falling back to the onboarding lengths; ovulation 14 days before
  the next period; fertile window five days before to one day after. Pregnancy is dated from the
  last period (due 280 days on). The app says predictions are estimates, not medical advice or
  birth control.
- **Navigation**: `TabView` with the `Tab` API; the + tab opens the day editor and returns to the tab
  you were on. Each tab has its own `NavigationStack`. Root crossfades between onboarding and the app;
  the paywall from a locked feature is a sheet.
- **Motion**: `.smooth` only (`Theme/Motion.swift`), no bounce. Onboarding steps slide and fade,
  numbers roll, rings and bars fill, calendar months slide. Reduce Motion turns movement into fades.
  Haptics on selections, period start, saves, the routine and delete.
- **Free and Pro**: tracking, predictions, the calendar, the day editor, reminders, articles, the
  first routine and Mine are free. Pro unlocks the other routines and the report export.

## Set up in five minutes

1. **Open it.** Double-click `Petalday.xcodeproj` (Xcode 26 or later), pick an iPhone simulator,
   press Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in
   mock purchase. In Settings (debug builds), "Load sample data" fills five months of periods and
   logs, and "Reset app" starts over.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle
   id, Apple team id, support email, Terms and Privacy links, and the accent (light and dark). Or run:
   ```bash
   scripts/rebrand.sh --name "Bloomly" --bundle com.you.bloomly --accent "#E0567A" --accent-dark "#F07C9A" --email you@bloomly.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024).
3. **Connect RevenueCat.** In App Store Connect create a yearly auto-renewable subscription with a
   7-day free introductory offer, and a weekly one if you want it. In RevenueCat create the `pro`
   entitlement and a default offering with `$rc_annual` (and `$rc_weekly`) packages. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public
   iOS key. Set `PaywallConfig.style` to `.revenueCat` if you want the paywall designed in the
   dashboard.
4. **Change the words.** Paywall copy, plans and reviews are in `Sources/Config/PaywallConfig.swift`.
   Symptoms, flow, mood and sex-life options are in `CycleConfig`, routines in `RoutineLibrary`,
   articles in `ArticleLibrary`. Onboarding questions live in `Features/Onboarding/Steps/`.
5. **Hand the rest to your AI tool.** Paste this, in the app folder, and fill in the angle brackets:

   > Rebrand this period tracker for `<your lane, e.g. perimenopause / teens / athletes>`.
   > Read AGENTS.md and README.md first (and ../DESIGN-SWIFT.md if it exists).
   > 1. Rewrite the copy in `Sources/Config/` and `Features/Onboarding/Steps/` for `<lane>`. Keep the
   >    step order in `OnboardingStep` unless I ask otherwise.
   > 2. Replace or add articles and routines for `<lane>`. Keep them general and never medical advice.
   > 3. Adjust symptoms and options in `CycleConfig`. Keep the ids that saved logs use.
   > 4. Keep Posy, the palette, the tab layout, the prediction rules and the motion unless I say otherwise.
   > 5. Finish with `scripts/check.sh` passing and no TODOs, placeholder text or unused code.

## Ship it

1. Put your Apple team id in `APP_TEAM_ID` in `Config/App.xcconfig` (or pick it under Signing &
   Capabilities).
2. In App Store Connect create the app with the same bundle id, the subscription and the listing
   (screenshots, description, privacy policy URL). Apple asks for a terms-of-use link in the
   description for subscription apps; use the same link as `TERMS_URL`. Health apps are reviewed
   closely: keep the "estimates, not medical advice" wording.
3. Product › Archive, then upload from the Organizer. Test the paywall with a sandbox tester, then
   submit for review.

## Folder map

```
project.yml                  XcodeGen spec the .xcodeproj was generated from
Petalday.xcodeproj           open this
Config/                      App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  PetaldayApp.swift          app entry: SwiftData container and the stores
  RootView.swift             onboarding → app, crossfaded; the paywall sheet
  MainView.swift             the tabs, the + tab, reminders rescheduled when inputs change
  Config/                    AppConfig, PaywallConfig, CycleConfig, RoutineLibrary, ArticleLibrary
                             and their types
  State/                     AppModel (routing, answers, settings, tab), Goal, Buddy, HomeTheme,
                             Appearance, PaywallEntry
  Purchases/                 PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                     Theme (colours, spacing, radii, sizes, type), Motion, buttons, chips, Mascot
  Data/                      DayLog (SwiftData), LoggedSymptom, DayKey, DayLogs, SampleData
  Features/
    Cycle/                   CycleMath (predictions), phases, status, day info
    Onboarding/ Paywall/
    Today/ Calendar/ Log/ SelfCare/ Mine/ Settings/ Notifications/
    Shared/                  CycleRing, ArticleTile, the period month picker
  Resources/                 Assets (Posy, app icon), Info.plist
scripts/check.sh             type-check every Swift file for iOS, no simulator
scripts/rebrand.sh           fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` passes with no warnings: Swift 6, MainActor default isolation, iOS 26.
- Data: day logs (period days, symptoms, mood, water, body, workouts, notes) live in SwiftData, one
  record per day. Answers, settings and flags are in UserDefaults. Delete all data removes every
  day log, answer and setting, cancels reminders and returns to onboarding; the subscription is
  kept and the paywall step is skipped. Reset app (debug) does the same and also clears the mock purchase.
- Not taken from the reference: sign-in, partner sharing and invites, account deletion (there is no
  account), Apple Health sync, ads, and the reference's own articles and art.
