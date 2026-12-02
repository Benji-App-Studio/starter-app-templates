# Setlog

A native SwiftUI strength log for people who lift three or four times a week and want every set
written down: routines, a live set table with weight and reps you step or scrub sideways with a thumb,
a rest timer that starts itself when you check a set, history with weekly volume, and a personal record
for every exercise. Everything is stored on the phone with SwiftData; there is no account and no
backend. iOS 26, Swift 6, dark by default.

## Why this niche

Lifters log every session for years, so retention and lifetime purchases are strong, and the top app
does about 500K downloads a month at $23.99 a year. A set logger with a rest timer and PRs is the
whole product; no backend is needed beyond sync, which this template leaves out of version one.

| App | Price (US App Store, Nov 27 2026) | Notes | Source |
|---|---|---|---|
| Hevy | $2.99–3.99/mo, $23.99/yr, $74.99 lifetime, no trial | #26 Top Free Health & Fitness; $500K–1M/mo revenue est. (Adapty), about 500K downloads/mo | [45], [48], [49] |
| Strong | $4.99/mo, $29.99/yr, $99.99 "Forever" | Free tier capped at 3 routines; $10K+/mo (AppGoblin) | [46], [50] |
| Fitbod | $95.99/yr, no free tier | Paid programs, not a plain log | [47] |

Price pattern: $2.99–4.99 a month, $23.99–29.99 a year, lifetime $74.99–99.99, soft paywall with no
trial. The template keeps the contract's weekly + yearly packages (mock prices $2.49 / $29.99) and a
hard paywall; set the real prices in App Store Connect.

Sources: [45] apps.apple.com/us/app/hevy-workout-tracker-gym-log/id1458862350 ·
[46] apps.apple.com/us/app/strong-workout-tracker-gym-log/id464254577 ·
[47] sensai.fit/blog/fitness-app-comparison · [48] adapty.io/paywall-library/hevy ·
[49] screensdesign.com/showcase/hevy-workout-tracker-gym-log ·
[50] appgoblin.info/apps/464254577

## Features

- **Onboarding** (one screen, four steps): welcome, lifting experience, days a week, and "Your plan".
  A small set table under the header previews the plan and writes a row with each answer (split,
  week, routines, rest). The plan step really writes the starter routines to SwiftData while two rows
  check off over 1.2 s. Experience picks the split (Full body A / B, Push / Pull / Legs, or Upper /
  Lower); days a week sets the goal on the week ring.
- **Home**: the week ring hero (seven arcs that fill on the days you trained, around sessions done
  against the goal), a line saying what is left and which routine is up next, the open workout with
  its clock running, one-tap start for every routine ("Up next" is the one that has waited longest)
  and Empty workout. Starting while a workout is open asks: Resume, Discard and start new, or Cancel.
- **Routines**: the routine up next with a Start button, the table of routines, and an editor (name,
  exercises in order, target sets 1–10 per exercise, delete).
- **Exercise library and picker**: 40 built-in exercises grouped by muscle under pinned headers,
  search, multi-select, and "Create" for your own exercise with its muscle group.
- **Active workout** (full-screen cover, the signature): a live header (clock, sets done of planned,
  volume, progress bar) over one set table per exercise under a pinned header with last session's sets
  and the best weight in red. Weight and reps are steppers you tap (− / +), type into, or drag sideways
  to scrub, with a tick per step. Checking a set fills blanks from last time, tints the row amber, lands
  with a firm haptic (the success pattern for a record), fades a red PR badge in over the set number
  when the weight beats the exercise's best, and brings up the rest panel whose bar drains in real time
  (−15 s / +15 s / Skip, swipe down to dismiss; it never blocks the table). Add or remove sets and
  exercises; discard or finish.
- **Workout summary**: total volume, time, sets, exercises and records, the records it set, every set,
  delete. A finished session lands here with "Workout saved".
- **History**: Workouts (this week's volume, an 8-week bar chart with this week in amber, every
  session with its PR count) and Records (every exercise's heaviest set and estimated 1RM, Epley).
- **Exercise detail**: heaviest set, est. 1RM, sessions, sets, a line chart of the top set per session
  (last 12) and the session log.
- **Settings**: units (kg / lb, stored in kg; 2.5 kg or 5 lb steps), rest timer length, weekly goal,
  theme, subscription status, restore, manage subscription, terms, privacy, rate, contact, version,
  delete all workouts; in debug builds, load five weeks of sample data and reset app.
- **Paywall**: hard (no close). A scoreboard read off your plan ("156 workouts a year on your Push /
  Pull / Legs plan"), the headline, three benefits, and both plans as two rows of the set table with the
  per-week price and the saving computed from the store prices.

No reminders: the RN template had none either (a set logger does not need notifications).

### Onboarding answers and where they are used

| Answer id | Values | Used by |
|---|---|---|
| `experience` | `new`, `some`, `solid`, `advanced` | `StarterPlans.plan(forExperience:)`: the starter routines and split name (onboarding, paywall) |
| `daysPerWeek` | `2`…`5` | `AppModel.weeklyGoal` (week ring, paywall scoreboard) unless Settings overrides it |

## Screens

| Screen | What is on it |
|---|---|
| Onboarding | Back and four set numbers; the plan table (split, week, routines, rest); the question with chips (two columns for experience, four numerals for days) or the plan summary; Continue / Get started pinned |
| Paywall | Scoreboard (workouts a year, sessions a week, routines, rest); headline; benefit table; plan rows; footnote, button, Restore, Terms, Privacy row |
| Home | "This week" and the date range; week ring; status line; resume row; "Start a workout" table; Empty workout |
| Routines | Title with a + button; Up next panel with Start; "All routines" table; empty state with New routine |
| Routine editor | Name field; exercises table with order number, muscle, remove and a sets stepper; delete; Save in the bar; Add exercises pinned |
| Exercise picker (sheet) | Search; Create row; muscle sections with check rows; "Add n exercises" pinned |
| Active workout (cover) | Discard, name, Finish; stats strip and progress bar; per exercise a pinned header (name, last time, best, menu) and the set table (Set, weight, Reps, Done, Add set); Add exercise; the rest panel |
| Workout summary | "Workout saved", name and time; total volume; Time / Sets / Exercises / Records; records table; every exercise's sets; delete |
| History | Segmented Workouts / Records; volume hero and chart, Sessions table; or records hero and Heaviest sets table; designed empty states |
| Exercise detail | Name and muscle; heaviest set in red; Est. 1RM / Sessions / Sets; top set chart; Sessions log |
| Settings | Training, Appearance, Subscription, About, Data, Development (debug) |

## Design decisions

- **World**: the gym floor: chalk, steel plates and a scoreboard. Character: dense, serious, fast.
- **Palette** (`Theme/Theme.swift`): dark is the default (`AppModel.appearance` starts at `.dark`),
  `#0F1012` background, `#1A1C20` tables, `#25282E` fields, `#2C2F36` hairlines, ink `#F2F2F0`, muted
  `#8E9096`, chalk amber `#F2A93B` for the one thing that matters on a screen, record red `#E5484D`
  for PRs only. Light is concrete `#F1F1EF` with white tables and the amber darkened to `#B9740F` so
  it reads as text; text on amber is near-black in both modes (white on amber is under 4.5:1).
- **Type**: Barlow Condensed (SemiBold, Bold) for numbers, headings and buttons; Barlow (Regular,
  Medium, SemiBold) for body. Every number is `monospacedDigit()`, one line, and shrinks instead of
  wrapping. All faces scale with Dynamic Type (`Font.custom(_:size:relativeTo:)`).
- **Surfaces**: tables, not cards. Rows sit on 8 pt-corner tables with a hairline edge and hairlines
  between rows; section headers are pinned (`LazyVStack(pinnedViews: .sectionHeaders)`), including each
  exercise's header in the live workout. No shadows anywhere; depth is surface steps.
- **Navigation**: `TabView` with Home, Routines, History and Settings. The active workout is a
  `fullScreenCover` driven by `Navigator.showsWorkout`, so the tab bar never shows during a session;
  exercise history and past workouts push inside it.
- **Signature interaction** (`Features/Workout`): `SetRowView` is the set number (or `RecordBadge`),
  two `Scrubber`s and a `CheckCell`. The sideways scrub is `ScrubGesture`, a
  `UIGestureRecognizerRepresentable` pan that only begins when the finger moves more sideways than
  vertically and that the scroll view waits on, so vertical swipes still scroll; every 14 pt is one step
  with a selection haptic. Typing goes into a text field that commits on every keystroke, so tapping
  the check right after typing uses the number; a keyboard Done button closes the number pad. VoiceOver
  reaches − and + as labelled buttons. The record rule lives once in `RecordMath.personalRecords` and serves the
  live badge, the commit haptic and the saved flag. The rest timer (`RestTimer`) keys on a wall-clock
  end time; `RestPanel` redraws the clock and the linearly draining bar in a `TimelineView`, sits in a
  bottom `safeAreaInset` so the table scrolls above it, and holds "Go" for 0.9 s at zero.
- **Onboarding form**: one view. The header (back and four set numbers) and the plan table under it
  never move; each answer writes its table row in place; only the question below fades, the new one
  rising 8 pt. The button sits in `ActionDock` with an empty 44 pt links row beneath it.
- **Paywall form**: the scoreboard number in amber as the one bright element, then the plans as two
  rows of the set table whose check fills like a done set. Same `ActionDock` as onboarding (footnote,
  button, Restore / Terms / Privacy row), so the button is at exactly the same height.
- **Motion** (`Theme/Motion.swift`): the fastest of the templates, one smooth family from 0.15 to 0.22
  s, no bounce, nothing pops or scales; the PR badge fades in. The rest bar and the plan build run
  linearly because they show time. Under Reduce Motion everything falls back to fades and the ring,
  rows and chart change without movement. No looping animation.
- **Haptics**: selection on chips, steps and scrubs; heavy impact on a checked set, success on a
  record, at rest over, at the end of the plan build and on finish.

## Run it

Open `Setlog.xcodeproj` in Xcode 26 or later, pick an iPhone simulator or your phone, press Run.
Xcode fetches the RevenueCat package the first time. No key is needed: the paywall uses the mock
purchase, so you can walk onboarding → paywall → app right away. In Settings › Development (debug
builds) there is "Load sample data" (five weeks of workouts) and "Reset app".

## Connect RevenueCat

1. In App Store Connect create two auto-renewable subscriptions (weekly and yearly) in one group.
2. In RevenueCat create the `pro` entitlement, a default offering with `$rc_weekly` and
   `$rc_annual` packages, and attach the products.
3. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (keep it out of git) and paste
   your public iOS key (`appl_…`).
4. Keep the built-in paywall (recommended: it shows the user's plan and computes the saving from the
   store prices), or set `PaywallConfig.style` to `.revenueCat` to show the dashboard paywall.
5. Test purchases on a device with a Sandbox account or with a StoreKit configuration.

## Rebrand

```bash
scripts/rebrand.sh --name "Repbook" --bundle com.yourname.repbook --accent "#B9740F"
```

This sets the home-screen name, the bundle id and the light accent (in `Theme/Theme.swift` and the
AccentColor asset). Tune the dark accent and `accentTint` in `Theme.swift` by hand, replace
`Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024, no text), and set the
support email and legal links in `Sources/Config/AppConfig.swift`.

Prompt for your AI coding tool, run in this folder:

> Rebrand this workout log as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"` and set a matching dark accent and `accentTint` in `Sources/Theme/Theme.swift` (text on the accent must stay 4.5:1).
> 2. Rewrite the onboarding copy in `Sources/Config/OnboardingConfig.swift` for <who the app is for>. Keep the four steps and the question ids `experience` and `daysPerWeek`.
> 3. If the brand wants different starter routines or exercises, edit `Sources/Config/StarterPlans.swift` and `Sources/Config/ExerciseLibrary.swift` (ids are stable slugs; logged sets refer to them).
> 4. Rewrite the headline, subheadline and benefits in `Sources/Config/PaywallConfig.swift`. Keep the plan ids and package ids.
> 5. Set the support email and legal URLs in `Sources/Config/AppConfig.swift`.
> 6. For another typeface, add its .ttf files to `Sources/Resources/Fonts`, list them under `UIAppFonts` in `project.yml`, use their PostScript names in `Theme.Typeface`, and run `xcodegen generate`.
> 7. Keep the set table, the pinned button position and the no-bounce motion. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Ship it

1. Join the Apple Developer Program, then set your team in Signing & Capabilities.
2. Create the app in App Store Connect with the same bundle id, and the two subscriptions.
3. Product › Archive, then Distribute App to upload the build.
4. Fill in the listing (screenshots: load the sample data in a debug build; description; privacy
   policy URL; Apple asks for a terms-of-use link for subscription apps, the same URL as
   `AppConfig.termsURL`), test the paywall with a Sandbox tester and submit for review.

## Folder map

```
project.yml, Setlog.xcodeproj   XcodeGen spec and the generated project
Config/                         App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  SetlogApp.swift               entry, model container, environment
  RootView.swift                onboarding → paywall → app, crossfaded
  MainView.swift, AppTab.swift  the four tabs and the workout cover
  Config/                       copy and options: onboarding, paywall, plans, starter plans,
                                exercise library, training options, links
  State/                        AppModel (routing, answers, units, rest, goal), Appearance,
                                WeightUnit, Navigator (tab, workout cover, starting a workout)
  Purchases/                    PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                        Theme, Motion, buttons, ActionDock, ScreenHeader, TablePanel,
                                TableDivider, TableSectionHeader, RecordBadge, Notice
  Data/                         SwiftData models (Routine, RoutineEntry, Workout, WorkoutSet,
                                CustomExercise), ExerciseIndex, actions, starter seeding, sample data
  Features/
    Training/                   dates, formats, the record rule, records, sessions, weekly volume
    Onboarding/                 OnboardingView, header, plan table, chips, plan summary
    Paywall/                    PaywallView, CustomPaywall, scoreboard, benefit table, plan rows
    Home/                       HomeView, WeekRing, resume and start rows
    Routines/                   RoutinesView, Up next panel, RoutineEditorView
    Exercises/                  ExercisePickerView, ExerciseDetailView, TopSetChart
    Workout/                    WorkoutCover, ActiveWorkoutView, SetRowView, Scrubber,
                                ScrubGesture, CheckCell, RestTimer, RestPanel, WorkoutDetailView
    History/                    HistoryView, workouts and records panes, WeeklyVolumeChart
    Settings/                   SettingsView
    Shared/                     empty states, stat cells, hero number, start-workout alert
  Resources/                    Assets (icon, accent, launch color), Info.plist, Fonts
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              display name, bundle id, accent color
```

Models: `Routine` (name, order) with `RoutineEntry` rows (exercise id, position, target sets);
`Workout` (name, start, finish, optional routine) with `WorkoutSet` rows (exercise id, position, set
number, weight in kg, reps, completed, PR); `CustomExercise`. Built-in exercises are code, not rows.

## Checks and notes

```bash
scripts/check.sh                 # swiftc type-check for iOS, zero warnings
xcodegen generate                # after editing project.yml or adding files
```

- `scripts/check.sh` passes with zero warnings. RevenueCat files are compiled by Xcode, not by the
  script.
- Untested: nothing was run in a simulator or built with `xcodebuild`. Things to check first on a
  device: that the sideways scrub and vertical scrolling share the table well (`ScrubGesture`), the
  keyboard Done button on the number fields (one per field, shown while it has focus), the pinned
  headers in the live workout and in History (its sections come from the pane views), a rightward
  scrub in the routine editor next to the back swipe, and that the Barlow fonts load (PostScript names
  were read from the files).
- The live table recomputes best weights and "last time" from history on each change; fine for years
  of normal logging, the first place to cache if a very long history ever feels slow while scrubbing.
- Weights are stored in kilograms; units convert on display and input (2.5 kg or 5 lb steps).
- A personal record is the heaviest checked set of an exercise in a workout when it beats every
  earlier finished workout's best; the first time an exercise is logged only sets the baseline.
- Going back from the plan step and changing the experience answer rewrites the starter routines;
  after onboarding they are only written once.
- Deleting a workout or routine leaves the screen first, then deletes, so no screen reads a deleted
  model.
- There is no standalone exercise library screen (the RN app had none): the library is the picker,
  and each exercise's page opens from a workout, a record or a session.
- Changed from the RN template on purpose (DESIGN-SWIFT.md): onboarding's welcome step shows the plan
  table instead of a live set-table slice, the plan step lists the routines it wrote instead of five
  computed rows (split, week and rest are rows of the table above it), nothing pops or springs (the PR
  badge and the check fade, the rest panel slides without overshoot), and cards became tables.
