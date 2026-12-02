# Daily Dots

A native SwiftUI habit tracker for people who want a handful of daily habits to stick. You pick the
habits, press and hold a key on the board to check one off (a ring fills under your thumb, the phone
ticks, a check drops in), and every habit grows a year of dots. Streaks, perfect days, a weekly chart
and per-habit reminders are built in. Everything stays on the phone in SwiftData; there is no
account. iOS 26, Swift 6, SwiftUI only.

Why this niche: it is the clearest indie success story on the App Store. One developer passed
$600K a year with a heatmap and widgets ([HabitKit][17]), a side project reached $1K MRR in eight
months at $29.99 a year ([Habit Pixel][19]), demand spikes every January and Black Friday, lifetime
still sells, and the build is small.

| App | Price (US App Store, Nov 27 2026) | Source |
|---|---|---|
| Streaks | $5.99 one-time, #1 Top Paid Health & Fitness | [13] |
| Habitify | $8.99/mo, $49.99/yr, $119.99 lifetime; Plus tier $29.99/yr, 7-day trial | [14] |
| Productive | $10.99/mo, $39.99–79.99/yr, $5.99 weekly with trial | [15] |
| HabitKit (solo dev) | $602K revenue in 2025, $28K MRR, 25,100 subscribers | [17], [18] |
| Habit Pixel (solo dev) | $4.99/mo, $29.99/yr; $840 MRR Dec 2025, past $1K Jan 2026 | [19] |
| LittleProgress | $3.2K MRR (RevenueCat-verified) | [21] |

The price pattern for the niche is $4.99/mo, $29.99/yr, lifetime $49.99–59.99, a 7-day trial,
yearly pre-selected. This template's mock plans show $2.99/week and $29.99/year with a 7-day
trial on the yearly plan (the template's contract fixes the two packages to weekly and annual).
Real prices come from your App Store Connect products through RevenueCat.

## Features

- **Today**: a segmented ring with one arc per habit due today, the done count in its middle and a
  perfect-days chip under it; a board of habit keys in two columns; press and hold a key for 0.6 s
  to check it off (hold a done key to undo); tap a key to open the habit; a count of habits due on
  other days. With no habits yet: the four starters for your onboarding focus, one tap each, or
  "Write my own".
- **Progress**: perfect days in a row, completion per week for eight weeks as bars on a quiet grid,
  the 30-day rate, total check-ins and best streak, and every habit with its streak and last seven
  days as dots.
- **Habit screen**: current streak with a line on what keeps it going, a wide hold key for today,
  best streak, 30-day rate and check-ins, a year of dots (53 weeks, today outlined), the repeat
  days and reminder, edit and delete.
- **Habit editor** (sheet): name (up to 40 characters), an SF Symbol from 24, repeat days with
  Every day / Weekdays / Weekends presets and seven day keys, a reminder switch and time.
- **Reminders** with UserNotifications: per habit, on its days, at its time. Permission is asked
  from the Settings switch, never at first launch. A habit due every day uses one daily
  notification, others one per weekday, so the app stays under iOS's 64 pending notifications.
- **Onboarding**: one screen, four dots for progress; answers are keys in a two-column grid; the
  last step builds your plan as a small board of four starter habits you can leave out.
- **Paywall** (custom, hard): a month of dots that fills once, the headline and line personalised
  with your habit count and check-in time, four benefits, two plan keys side by side with the yearly
  plan preselected, its weekly price and "Save NN%", the trial as three dots on a line.
  RevenueCat's dashboard paywall is one setting away.
- **Settings**: reminders, check-in time, theme, subscription status, restore, manage subscription,
  terms, privacy, rate, contact, version, delete all habits; in debug builds "Load sample data"
  (five habits with months of check-ins) and "Reset app".
- Light and dark designed separately; Bricolage Grotesque for titles and numbers, SF Rounded for the
  rest; tabular figures; Dynamic Type, VoiceOver and Reduce Motion supported.

### Onboarding answers and where they are used

| Question | Stored as | Used by |
|---|---|---|
| What do you want to work on first? | `answers["focus"]` | The four starter habits (`Config/HabitStarters.swift`) on the plan step and on the empty Today screen |
| When will you check in? | `answers["checkin"]` | The reminder time of the starters and of new habits, the plan line and the paywall line; editable in Settings › Check-in time |

## Screens

- **Onboarding** (one screen). Header: back and four dots that fill as you go. Steps: *Welcome*
  (five weeks of one habit as dots with today still open, "13 days in a row"), *Focus* (four keys:
  Health and energy, Focus and deep work, Calm and headspace, Learning a skill), *Check-in* (four
  keys with their times: Morning 7:30, Midday 12:30, Evening 6:30, Night 9:00), *Your plan* (the
  check-in line, four starter keys that appear one by one over 1.2 s, then a count of habits and
  check-ins a week). The pinned button reads Continue, then Get started.
- **Paywall**: month of dots, headline ("Your 4 habits are ready"), check-in line, benefits, two plan
  keys, trial timeline, footnote; pinned trial line, button, and Restore / Terms / Privacy.
- **Today**: title and date with the add key; ring hero; habit board; other-days count.
- **Progress**: title with the habit count; perfect-days number; week bars; three stat tiles; habit
  rows that open the habit screen.
- **Habit screen** (pushed from Today or Progress): streak hero, hold key, stat tiles, year of dots,
  repeat and reminder rows, delete; Edit in the toolbar.
- **Habit editor** (sheet from Today, Progress empty state or the habit screen).
- **Settings** (grouped form).

## Design decisions

- **World**: a pegboard of dots and a wall calendar you fill in. A habit done is a dot, a day is a
  row of dots, a year is a grid of dots. **Character**: playful, precise, tactile.
- **Palette** (`Theme/Theme.swift`): paper `#F7F6FB`, ink `#17152B`, secondary `#6E6A86`,
  violet accent `#5B4BDB`, streak amber `#E59A2F` (flames and today's outline only). Dark:
  `#121120` with lifted surfaces `#1C1A2E` and a lighter violet `#9C90FF`; text on the accent
  flips to ink in dark because white on the lighter violet is under 4.5:1. The accent appears only
  where you act or have succeeded: done keys, the ring, the selected answer or plan.
- **Type**: Bricolage Grotesque SemiBold and Bold for screen titles, headings and every number;
  SF Rounded for body, labels and captions. Custom sizes use `Font.custom(_:size:relativeTo:)`
  so they scale with Dynamic Type.
- **Surfaces**: chunky keys set into a board: continuous 22 pt corners, a hairline edge and a short,
  tight neutral shadow (y 2, radius 1). A pressed key sits a point lower and loses its shadow.
  Fields and empty sockets are a step below the surface. No glass, no gradients.
- **Navigation**: `TabView` with Today, Progress and Settings; the habit screen is pushed; the
  editor is a sheet.
- **Signature interaction** (`Features/Shared/HoldToComplete.swift`): press and hold a key; the ring
  around its symbol fills linearly over 0.6 s while a cancellable task fires light, medium and heavy
  haptics at 35, 65 and 90 percent; at 0.6 s the habit commits with a success haptic and the corner
  circle becomes a check by symbol replace. Nothing pops or scales. Letting go early retargets the
  fill to zero, so the ring drains smoothly from wherever it was. Holding a done key drains the full
  ring and undoes it. A `committed` flag keeps the release after a commit from draining the ring or
  counting as a tap. Reduce Motion: the ring does not animate, the key dims while held, the commit
  is instant. VoiceOver: the key is one button; activate opens the habit, the "Mark done" / "Undo
  today" action toggles it.
- **Onboarding form**: one view. The header and the button are fixed; the question area fades out in
  place and the next one fades in rising 10 pt. Answers are keys that fill with the accent. The plan
  step's build moment shows the real habits from your answers.
- **Paywall form**: the month of dots filling once, one dot every 28 ms, is the only entrance; plans
  are two keys side by side.
- **Button position**: onboarding and the paywall share `Theme/ActionDock.swift` inside
  `safeAreaInset(edge: .bottom)`: an optional note above the button (it grows upward), the 56 pt
  button, then a fixed 44 pt links row (Restore, Terms, Privacy on the paywall; empty on onboarding).
  The button sits at exactly the same height on both screens.
- **Motion tempo** (`Theme/Motion.swift`): crisp, one smooth (critically damped) family from 0.20
  to 0.28 s with no bounce; the hold fill is linear because it shows time. Numbers change with
  `numericText`. Reduce Motion turns movement into fades.
- **Deliberate changes from the React Native version**: the tile and ring "pops", staggered row
  entrances, the spring clock on the check-in step and the live starter preview on the focus step
  are gone (the plan step shows the starters); the welcome grid is static instead of filling in; the
  custom hour/minute stepper is the system time picker; the paywall's closed ring is a month of dots;
  the editor's success haptic on save is not ported (the sheet closes at once).

## Run it

Open `DailyDots.xcodeproj` in Xcode 26 or later, pick an iPhone simulator or your phone, press Run.
Xcode fetches the RevenueCat package the first time. No key is needed: the paywall uses the mock
purchase, so you can walk onboarding → paywall → app right away. In Settings › Development (debug
builds) there is "Load sample data" and "Reset app".

## Connect RevenueCat

1. In App Store Connect create two auto-renewable subscriptions (weekly and yearly) in one group.
   Give the yearly one a 7-day free trial if you want the trial timeline.
2. In RevenueCat create the `pro` entitlement, a default offering with `$rc_weekly` and
   `$rc_annual` packages, and attach the products.
3. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste
   your public iOS key (`appl_…`).
4. Keep the built-in paywall, or set `PaywallConfig.style` to `.revenueCat` to show the paywall
   designed in the RevenueCat dashboard.
5. Test purchases on a device with a Sandbox account or with a StoreKit configuration.

## Rebrand

```bash
scripts/rebrand.sh --name "Tiny Wins" --bundle com.yourname.tinywins --accent "#0EA5E9"
```

This sets the home-screen name, the bundle id and the light accent (in `Theme/Theme.swift` and the
AccentColor asset). Tune the dark accent in `Theme.swift` by hand (lighter, less saturated), replace
`Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024), and set the support
email and legal links in `Sources/Config/AppConfig.swift`.

Prompt for your AI coding tool, run in this folder:

> Rebrand this habit tracker. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"` and set a matching dark accent in `Sources/Theme/Theme.swift`.
> 2. Rewrite the onboarding copy in `Sources/Config/OnboardingConfig.swift` for <who the app is for>. Keep the four steps and the question ids `focus` and `checkin`; change option labels and symbols, and the starter habits per focus in `Sources/Config/HabitStarters.swift`.
> 3. Rewrite the headline, subheadline and four benefits in `Sources/Config/PaywallConfig.swift`. Keep the plan ids and package ids.
> 4. Set the support email and legal URLs in `Sources/Config/AppConfig.swift`.
> 5. For another typeface, add its .ttf files to `Sources/Resources/Fonts`, list them under `UIAppFonts` in `project.yml`, use their PostScript names in `Theme.Typeface`, and run `xcodegen generate`.
> 6. Keep the hold-to-complete interaction, the pinned button position and the no-bounce motion. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Ship it

1. Join the Apple Developer Program, then set your team in Signing & Capabilities.
2. Create the app in App Store Connect with the same bundle id, and the two subscriptions.
3. Product › Archive, then Distribute App to upload the build.
4. Fill in the listing (screenshots, description, privacy policy URL; Apple asks for a terms-of-use
   link for subscription apps, the same URL as `AppConfig.termsURL`), test the paywall with a
   Sandbox tester and submit for review.

## Folder map

```
project.yml                XcodeGen spec the .xcodeproj was generated from
DailyDots.xcodeproj        open this
Config/                    App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  DailyDotsApp.swift       app entry, model container (Habit, Completion), notification presenter
  RootView.swift           onboarding → paywall → app, crossfaded
  MainView.swift, AppTab   the three tabs
  Config/                  AppConfig, OnboardingConfig, PaywallConfig, HabitStarters: the copy a non-coder edits
  State/                   AppModel (routing, answers, entitlement, appearance, reminders switch), Appearance
  Purchases/               PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                   Theme (palette, spacing, radii, sizes, type), Motion, KeyStyle, ActionDock,
                           PrimaryButton, ScreenHeader, press styles, Notice
  Data/                    Habit and Completion (SwiftData), HabitActions (every write), SampleData
  Features/
    Habits/                calendar and streak maths: DayMath, Weekdays, ClockTime, StreakMath and its
                           value types. Foundation only.
    Shared/                HoldToComplete (the signature interaction), HoldRing, StatTile, HeroNumber,
                           DotsMark, StreakChip and other small pieces
    Today/                 TodayView, TodayRing, HabitTile, the empty state
    Progress/              ProgressScreen, WeeklyBars, WeekDots, habit rows
    Detail/                HabitDetailView, HoldCard, YearGrid, schedule rows
    Editor/                HabitEditorView, SymbolGrid, RepeatPicker
    Reminders/             ReminderScheduler (UserNotifications), NotificationPresenter
    Onboarding/            OnboardingView, header dots, ChoiceGrid, WelcomeBoard, PlanBoard
    Paywall/               PaywallView, CustomPaywall, MonthOfDots, PlanKeys, TrialTimeline, DashboardPaywall
    Settings/              SettingsView
  Resources/               Assets (icon, accent, launch color), Fonts (Bricolage Grotesque), Info.plist
scripts/check.sh           type-check every Swift file for iOS, no simulator
scripts/rebrand.sh         display name, bundle id, accent color
```

Data: `Habit` (id, name, symbol, days as weekdays with 0 = Sunday, reminder hour and minute or
none, created date) and `Completion` (day as "YYYY-MM-DD", created date, its habit; deleted with
the habit). Streaks are computed from these on the fly in `Features/Habits/StreakMath.swift`, the
same rules as the React Native version: a streak counts scheduled days only, ending today or
yesterday; today counts once it is done.

The React Native version (`app/`, `src/`, `assets/`, `package.json` and friends) is still in this
folder for reference; the Swift project does not use it.

## Checks and notes

```bash
scripts/check.sh                  # swiftc type-check for iOS 26, Swift 6, MainActor default isolation
```

- `scripts/check.sh` passes with zero warnings. It does not compile the RevenueCat files (they are
  behind `#if canImport`); Xcode does once the package resolves.
- The streak and calendar maths were run against hand-computed fixtures on macOS (current and best
  streak, 30-day rate, weekday-only habits skipping weekends, perfect days, week rates).
- **Untested**: nothing was built with `xcodebuild` or run in a simulator or on a device. Check
  first on a device: that a tap never fires after a completed hold, that a scroll can start on a
  key, the haptic ticks, the reminder permission flow and the notifications themselves, and the
  Bricolage fonts loading (PostScript names `BricolageGrotesque-SemiBold` and
  `BricolageGrotesque-Bold`).

[13]: https://apps.apple.com/us/app/streaks/id963034692
[14]: https://apps.apple.com/us/app/habitify-habit-tracker/id1111447047
[15]: https://apps.apple.com/us/app/id983826477
[17]: https://sebastianroehl.substack.com/p/2025-the-year-that-changed-everything
[18]: https://www.indiehackers.com/post/how-building-in-public-got-my-habit-tracking-mobile-app-to-15k-mo-DCOYyF9O14dBnuGkkaQR
[19]: https://www.indiehackers.com/post/from-0-to-1k-mrr-in-8-months-bootstrapping-habit-pixel-as-a-solo-dev-53d8687d15
[21]: https://trustmrr.com/startup/littleprogress
