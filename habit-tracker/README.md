# Daily Dots

A native SwiftUI habit tracker where your days print a picture. Each habit is a print on a small press, made of hundreds of ink dots.
Every day you do the habit, one day of ink goes on the paper. Twenty days make one finished print, and it goes on your wall. A day you
miss takes nothing away: the sheet waits. Dot, a round drop of ink, rolls over the paper and leaves the dots behind. Everything stays on
the phone in SwiftData; there is no account. iOS 26, Swift 6, SwiftUI only, light and dark.

The flow: ten short pages in which one sheet stays on the press and every answer changes it, a soft paywall, then four tabs.
All art, copy and colours were made for this template.

## Features

- **Today**: the week as dots that fill with the day (tap a day to log it), a filter for the part of the day, and a tile per habit that is
  due: the print so far, "14/20", the amount, and a round button that adds one or finishes the day. Dot rolls the new ink on; taking a
  day back lifts it off. Hold a tile for Skip, Edit and Hide. Under the tiles: how today feels, habits that are not due, hidden ones.
- **A finished print** comes forward, gets its number and goes to the Wall, and a new sheet with other inks starts. Share it as a picture.
- **Habit page**: the sheet grows out of its tile. Log the amount with − and +, on a keypad or at once; skip; write a memo; see the month,
  twelve months, the numbers and the earlier prints. The menu edits, hides, archives or deletes.
- **New habit**: habits for the person's goals first, then six groups and an own one. **Editor**: 40 pictures, eight inks, Build or Quit, the
  goal or the most a day, a unit, weekdays, part of the day, a reminder, a memo prompt. The sheet on top shows every choice.
- **Wall**: every finished print, newest first, each with its day.
- **Progress**: one habit or all, as week, month or year, where the size of a dot says how much was done; the last eight weeks; and a
  habit's week against its last and its best one.
- **You**: name, plan, the goals from the first run, a strip of moods, and Settings. **Moods**: six faces with reasons and a note, a list
  of all of them, and a line over the week or month.
- **Reminders** per habit, on its days, at its time, never for a day that is already done. The app explains them before iOS asks.
- **Settings**: reminders, theme, subscription, restore, rate, contact, terms, privacy, version, delete all data, and in debug builds
  sample data and a full reset. The habit manager reorders, archives and restores.
- Dynamic Type up to the largest size, VoiceOver, Reduce Motion.

### Free and Pro

The paywall is soft: the X opens the app. Free holds three habits (`PaywallConfig.freeHabitLimit`), all prints, one habit's month and
twelve months, and the week on Progress. Pro adds more habits, habits to stop, the month and year of all habits, the week against the best week, and the line of the moods.
Each lock opens the price page with its own title (`ProFeature`), so a person always sees what they asked for.

The template has two mock plans (`Sources/Config/PaywallConfig.swift`): $29.99 a year with 7 free days, and $2.99 a week. Set the real
prices in App Store Connect.

## Screens

First run → price page → app, in `RootView` by `AppModel.stage`. Tabs: Today · Wall · Progress · You. Habit pages, prints, moods and settings are
pushed; New habit covers the screen; a new mood, the editor of a habit and the price page come as sheets.

The first run (`Sources/Config/OnboardingStep.swift`), ten pages:

1. Welcome: Dot prints a heart. 2. Try it: print three days yourself.
3. What do you want more of? It picks the habits of the next page, and the first group in New habit.
4. Which habit goes first? 5. On which days? 6. When does it fit best?
7. What usually stops you? "I start too big" halves the first goal; the others say what the app does about it.
8. Pick your ink. 9. The finished print and the day it can be done. 10. The reminder, before iOS asks.

The sheet of the first run hangs on the price page between two other prints, and is the first tile when the app opens.

## Design

- **World**: a small print shop. Warm newsprint, sheets of lighter paper with almost square corners, one dark outline ink and eight bright
  inks. In the dark the paper turns deep blue and the outline turns to paper.
- **One rule**: the size of a dot says how much. It holds for the week, the month, the year and the button on a tile.
- **Type**: Bricolage Grotesque for titles, names and numbers, SF for the rest; both scale with Dynamic Type.
- **Prints** are made in code: an icon is read as two inks and drawn as dots in a SwiftUI canvas. Each new sheet takes another
  second ink and another layout (`PrintLayout`), so no two prints of a habit look the same.
- **Motion**: ink, paper and Dot. Words come on behind a roller's edge, sheets move from place to place, Dot rolls along the tab bar.
  Each has a quiet form with Reduce Motion.

## Set up in five minutes

1. **Open it.** Double-click `DailyDots.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat
   the first time. No key is needed: the paywall uses a built-in mock purchase. In Settings › Development (debug builds) there is "Load
   sample data" and "Reset app".
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file (name, bundle id, version, team, support email, Terms and
   Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Tiny Wins" --bundle com.you.tinywins --accent "#C2410C" --accent-dark "#FDBA74" --email you@tinywins.app
   ```
   Text on the accent is white in light and near-black in dark, so keep 4.5:1. Replace `icon.png` and `icon-dark.png` in
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024×1024, no text).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create a weekly and a yearly subscription in App Store Connect (the yearly one with a 7-day trial), a
   `pro` entitlement and a default offering with `$rc_weekly` and `$rc_annual`. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` and paste your public iOS key. `PaywallConfig.style = .revenueCat` shows the dashboard paywall.
4. **Change the words.** The first run, goals, habits, moods and paywall copy are in `Sources/Config/`.
5. **Hand the rest to your AI tool.** Use the prompt below.

### Prompt for your AI coding tool

> Rebrand this habit tracker as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` or run `scripts/rebrand.sh`. Text on the accent must stay 4.5:1.
> 2. Rewrite the copy in `Sources/Config` for <who the app is for>. Keep the raw values of `OnboardingStep`, `Goal` and `Obstacle`, the plan ids and the package ids.
> 3. Change the habits in `HabitPresets.swift`. Each needs an icon of `HabitIcons`; a new icon is a flat picture with a clear outline, because it is turned into dots.
> 4. Replace Dot only with a character that can roll: it is drawn in `Sources/Features/Dot`.
> 5. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Ship it

1. Join the Apple Developer Program, then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`.
2. Create the app and the two subscriptions in App Store Connect with the same bundle id.
3. Product › Archive, then Distribute App.
4. Fill in the listing (screenshots: load the sample data in a debug build; the Terms link, same as `TERMS_URL`), test the paywall with
   a Sandbox tester and submit. The app asks only for notifications.

## Folder map

```
project.yml, DailyDots.xcodeproj  XcodeGen spec and the generated project
SETUP.md, setup/           the guide for your accounts, the tables, the Superwall prompt, pictures of the paywall
Config/                    App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  DailyDotsApp.swift       entry, model container (Habit, Completion, MoodEntry)
  RootView.swift           first run → price page → app, and the price page for locked things
  Shell/                   MainView, TabBar with Dot, the routes
  Config/                  first run, goals, habits, moods, paywall, plans and Pro features
  State/                   AppModel, Appearance
  Purchases/               PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                   Theme, HabitColor (the inks), Motion, buttons, cards, the roller's edge
  Shared/                  chips, headers, the dots of a month and a year
  Data/                    Habit, Completion, MoodEntry (SwiftData), HabitActions, SampleData
  Features/
    Print/                 the print: dots, layouts, the press, sharing, and how a sheet moves between pages
    Dot/                   the mascot, drawn in code
    Habits/                days, weekdays, streaks and rates (Foundation only)
    Today/  HabitPage/  Editor/  NewHabit/  Wall/  Progress/  You/  Mood/
    Onboarding/  Paywall/  Reminders/  Settings/
  Resources/               Assets, Fonts, Info.plist
scripts/check.sh           type-check every Swift file for iOS
scripts/rebrand.sh         fills in Config/App.xcconfig
```

Data: `Habit` (name, icon, ink, Build or Quit, goal, unit, weekdays and the weekdays before each change, part of the day, reminder, flags,
order), `Completion` (day, value, skipped, goal of that day, memo) and `MoodEntry` (date, mood, feelings, impacts, note). Prints are never
stored: `InkMath` counts them from the days. Part of a goal prints part of a day.

## Checks and notes

```bash
scripts/check.sh
```

It passes with zero warnings and skips the RevenueCat files, which Xcode compiles once the package resolves.
