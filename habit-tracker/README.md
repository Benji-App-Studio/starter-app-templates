# Daily Dots

A native SwiftUI habit tracker with a soft pastel look: a card per habit on Home, a big ring to log
each one, stats, weekly to yearly reports, a mood smiley that floats over every tab, and a "race your
past self" Group tab. Everything stays on the phone in SwiftData; there is no account. iOS 26,
Swift 6, SwiftUI only.

The flow follows the patterns that work in the top habit trackers on the App Store: a 15-step
onboarding with a short quiz, a soft paywall after it, five icon tabs and a floating mood button. All
art, copy, colours and type are this template's own.

## Features

- **Home**: an "All ⌄" filter pill (All, Unmet, Now, Morning, Afternoon, Evening), "Today" in the
  middle and a mood face that opens the mood history. Under it, the last seven days as dashed circles
  (a pink ring when every habit was met, a sparkle on today; tap a day to log it). Then a pastel card
  per habit due that day: icon, name, a "3/8 glasses" pill and a flame with the streak; the trailing
  button adds one (counted habits) or checks it off, and the card deepens once met. Long-press for
  Skip today, Hide and Archive. Hidden habits fold away at the bottom. Empty: a rocket in a pink
  circle and, on first run, a bubble pointing at the + tab.
- **Habit page**: a page tinted in the habit's colour, the big ring with the icon, today's value and
  "/8 glasses", − and + either side; reset, Add (type an amount) and the check; Memo (a note per
  day and every earlier note) and Stat (month calendar, current and best streak, 30-day rate, total,
  a year of dots). The ⋯ menu edits, skips, hides, archives or deletes.
- **New habit**: a "Custom Habit" pill, category chips (Popular, Health, Sports, Life, Time, Quit)
  and the presets as pastel rows; any choice opens the editor filled in.
- **Editor**: icon (40 pastel icons), name and description, eight colours, Build or Quit, goal or
  daily allowance and unit, repeat days, time of day, reminder, memo prompt, and whether it races in
  Group.
- **Stats**: Overall or one habit, picked from a strip of habit icons. Overall shows today's ring,
  best streak, perfect days, a month of all habits and the last eight weeks as bars.
- **Group** (local): every habit you add races its own past: rows for this week, last week and the
  best week, each with a character, a bar and the days met.
- **Report**: Weekly (a habits × days grid, the best day with a medal, then Met %, Best day, Total
  done, Best streak), Monthly (a card per habit with a mini calendar) and Yearly (a row per habit
  with a year of dots).
- **Me**: a pink header with the crowned avatar, editable name, plan badge and the Settings gear;
  cards for the week's moods, a mood-based stress meter, a daily quote, and links to Settings and
  the Habit Manager.
- **Moods**: the floating smiley opens six faces, then the chosen face large with feeling and impact
  chips and a note. The Moods page has a Week/Month line, a donut of mood share and every record.
- **Habit Manager**: drag to reorder, swipe to hide or archive, restore or delete archived habits.
- **Settings**: Pro banner, Habit Manager, reminders, theme, restore, manage subscription, contact,
  terms, privacy, version, delete all data; in debug builds "Load sample data", "Reset purchases
  (mock)" and "Reset app".
- **Reminders** with UserNotifications, per habit, on its days, at its time, always behind the app's
  own pre-prompt.
- Light and dark, Dynamic Type, VoiceOver labels, Reduce Motion fallbacks everywhere.

### Free and Pro

The paywall is soft: closing it opens the app. Free keeps up to 3 active habits
(`PaywallConfig.freeHabitLimit`) and the weekly report. Pro unlocks unlimited habits, quit habits,
Monthly and Yearly reports, Group and the mood chart and donut. Any Pro tap sets
`AppModel.paywallRequest`, and `RootView` shows the paywall as a sheet. Inside a sheet or cover, such as the
habit editor, use `.localPaywall(isPresented:)`, since RootView's sheet cannot show over it.

## Screens and onboarding

Onboarding (`Sources/Config/OnboardingConfig.swift`), fifteen steps on a pink wash, back chevron on
every step, a five-part bar and Skip during the quiz, one pinned pill button:

1. Welcome: illustration, laurels, confetti dots, "Start Now".
2–5. Features, each with a live mockup that changes every 2.2 s: record progress, review weekly to
   yearly, keep pace with a rival, enjoy the journey.
6–10. Quiz (answers saved in `AppModel.answers` by question id): `struggles` (multi),
   `procrastinate`, `act`, `why` (multi), `drive` (multi).
11. The habit curve, drawn once over 7, 21, 66 and 67+ days.
12–14. Three yes-steps with a character each.
15. "I promise I will": five lines that check in turn, then the paywall.

Paywall (`Features/Paywall/CustomPaywall.swift`): close X, hero art, three neutral proof lines, two
plan cards (Yearly with Popular tag, trial, struck-through year of weekly and per-week price; Weekly),
Premium Features with a check per line, Restore / Terms / Privacy, and a pinned "Start Free Trial"
with "No payment now. Cancel anytime." No countdowns, no invented ratings.

## Design

- **Palette** (`Theme/Theme.swift`): warm cream `#FFF8F5`, ink `#2B2024`, rose-coral accent
  `#D9475A` (`#FF8A92` in dark, with ink text on it), pink wash `#FFE4E4`. Dark is plum `#16121A`
  with surfaces `#221C26`. Habits take one of eight pastels (`Theme/HabitColor.swift`): a tint before
  they are met, a deeper fill once met, a solid for rings, calendars and grids.
- **Type**: Bricolage Grotesque for titles and numbers, SF Rounded for everything else, scaled with
  Dynamic Type.
- **Surfaces**: rounded 20 pt cards, a faint warm shadow, full-width pastel habit rows, capsule
  buttons. The wash gradient sits behind onboarding, the paywall, the Me header and habit pages.
- **Art**: the round "dot" character (nine poses), six mood faces, 40 pastel habit icons, a flame,
  a sparkle and five illustrations, all generated for this template (`Assets.xcassets`: `HabitIcons`,
  `Moods`, `Mascot`).
- **Motion** (`Theme/Motion.swift`): one smooth family, no bounce; the onboarding curve and feature
  mockups are the only sequenced moments. Reduce Motion turns movement into fades or nothing.

## Set up in five minutes

1. **Open it.** Double-click `DailyDots.xcodeproj` (Xcode 26 or later), pick an iPhone simulator,
   press Run. No RevenueCat key is needed: the paywall uses a built-in mock purchase. In Settings ›
   Development there is "Load sample data" and "Reset app".
2. **Make it yours.** Fill in `Config/App.xcconfig` (name, bundle id, team, support email, Terms and
   Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Tiny Wins" --bundle com.you.tinywins --accent "#0EA5E9" --accent-dark "#7DD3FC" --email you@tinywins.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` with your icon.
3. **Connect RevenueCat.** Create a weekly and a yearly subscription in App Store Connect (the yearly
   one with a 7-day trial), a `pro` entitlement and a default offering with `$rc_weekly` and
   `$rc_annual`. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste your
   public iOS key. Set `PaywallConfig.style` to `.revenueCat` for the dashboard paywall.
4. **Change the words.** Onboarding, presets, moods, quotes and paywall copy are in `Sources/Config/`.
5. **Hand the rest to your AI tool.** "Read README.md and AGENTS.md. Rewrite the copy in
   Sources/Config for <who the app is for>, keeping the question ids and plan ids. Finish with
   scripts/check.sh passing with zero warnings."

## Ship it

1. Join the Apple Developer Program and set your team in Signing & Capabilities.
2. Create the app and the two subscriptions in App Store Connect with the same bundle id.
3. Product › Archive, then Distribute App.
4. Fill in the listing (include the Terms URL from `Config/App.xcconfig`), test the paywall with a
   Sandbox tester and submit.

## Folder map

```
project.yml                XcodeGen spec
Config/                    App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  DailyDotsApp.swift       entry, model container (Habit, Completion, MoodEntry)
  RootView.swift           onboarding → paywall → app, paywall sheet for Pro taps
  Shell/                   MainView, TabBar, AppTab, MoodButton
  Config/                  AppConfig, OnboardingConfig and its step types, PaywallConfig, HabitPresets,
                           MoodConfig, Quotes
  State/                   AppModel, Appearance
  Purchases/               PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                   Theme, HabitColor, Motion, PrimaryButton, card style, press style, Notice
  Shared/                  Chip, FlowLayout, ProgressBar, ScreenHeader, CircleIconButton, HabitIconTile
  Data/                    Habit, Completion, MoodEntry (SwiftData), HabitActions, SampleData
  Features/
    Habits/                DayMath, StreakMath and value types (Foundation only)
    Home/  HabitPage/  NewHabit/  Editor/  Stats/  Group/  Report/  Me/  Mood/  Settings/
    Onboarding/  Paywall/  Reminders/
  Resources/               Assets, Fonts, Info.plist
scripts/check.sh           type-check every Swift file for iOS
scripts/rebrand.sh         fills in Config/App.xcconfig
```

Data: `Habit` (name, icon, colour, Build or Quit, goal, unit, days, time of day, reminder, flags for
memo, hidden, archived and Group, order), `Completion` (day key, value, skipped, memo) and
`MoodEntry` (date, mood, feelings, impacts, note). Streaks, tallies and best weeks are computed in
`Features/Habits/StreakMath.swift`; a skipped day neither counts nor breaks a streak.

## Checks

```bash
scripts/check.sh
```

`scripts/check.sh` passes with zero warnings; it skips the RevenueCat files, which Xcode compiles once
the package resolves.
