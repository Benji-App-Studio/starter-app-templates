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
  its clock running, then the week as a set table: every session done this week (amber number and
  check, day, length, volume, PRs, a block per checked set) and every session still to do up to the
  goal (counted by days trained, like the ring), each with the routine the rotation puts there (the
  one that has waited longest first, then the next longest) and its planned set blocks; the first is "Up next" and a tap starts it. Under it
  the week board: sets done of the sets planned, volume and time against last week, each a figure set
  large with a meter and the comparison in words ("1,200 over last week"). Then one-tap start for the
  routines not already in the week, and Empty workout. An empty week still prints the whole plan.
  Starting while a workout is open asks: Resume, Discard and start new, or Cancel.
- **Routines**: the program card for the routine up next (every exercise with its muscle, target
  sets and last time's top set, and Start), the table of routines with their set blocks, and an editor (name,
  exercises in order, target sets 1–10 per exercise, delete). Save stays off with a line saying what is
  missing; once something changed, Back becomes Cancel and asks before discarding.
- **Exercise library and picker**: 40 built-in exercises grouped by muscle under pinned headers,
  search, multi-select, and "Create" for your own exercise with its muscle group. A search with no
  match shows the empty state with one action, Create "<what you typed>".
- **Active workout** (full-screen cover, the signature): a live header (clock, sets done of planned,
  volume, progress bar) over one set table per exercise under a pinned header with last session's sets
  and the best weight in red. Weight and reps are steppers you tap (− / +), type into, or drag sideways
  to scrub, with a tick per step. Checking a set fills blanks from last time, tints the row amber, lands
  with a firm haptic (the success pattern for a record), fades a red PR badge in over the set number
  when the weight beats the exercise's best, and brings up the rest panel whose bar drains in real time
  (−15 s / +15 s / Skip, swipe down to dismiss; it never blocks the table). The number pad's toolbar
  has Next (weight, reps, then the next set's weight, scrolling the row into view) and Done; while the
  keyboard is up the rest panel shrinks to one row so it never covers the field. Checking a set without
  reps puts the cursor in its reps field with a line saying what is missing. Add or remove sets and
  exercises (removing checked sets asks first). Finish asks first and says what it saves (sets,
  exercises, volume, records) and how many unchecked rows are left out. The close button offers Keep
  for later (the workout stays open on Home and the rest timer keeps running) or Discard, with the
  number of checked sets that would go.
- **Workout summary**: total volume, time, sets, exercises and records, the records it set, every set,
  delete. A finished session lands here with "Workout saved".
- **History**: Workouts (this week's volume, an 8-week bar chart with this week in amber, every
  session under its week's pinned header with the week's sessions and volume, each with a block per
  checked set and its PR count) and Records (every exercise's heaviest set and estimated 1RM, Epley,
  with a trend of its top set over the last eight sessions). Empty, both keep their shape: the zero,
  the chart frame and an add row; Records lists the exercises in your routines with a dash.
- **Exercise detail**: heaviest set, est. 1RM, sessions, sets, a line chart of the top set per session
  (last 12) and the session log.
- **Settings** (steel tables like the rest of the app, not a stock form): units (kg / lb, stored in
  kg; 2.5 kg or 5 lb steps), rest timer length and weekly goal set large with − / + cells,
  theme, subscription status, restore, manage subscription, terms, privacy, rate, contact, version,
  delete all workouts; in debug builds, load five weeks of sample data and reset app.
- **Paywall**: hard (no close). A scoreboard read off your plan ("156 workouts a year on your Push /
  Pull / Legs plan"), the headline, three benefits, and both plans as two rows of the set table with the
  per-week price and the saving computed from the store prices. While prices load the two rows show
  redacted in place; if the App Store cannot be reached, a row says so with Try again.

No reminders: the RN template had none either (a set logger does not need notifications), so the app
never asks for notification permission. The rest timer runs on a wall-clock end time and is shown when
you come back to the app; it does not send a notification.

### Onboarding answers and where they are used

| Answer id | Values | Used by |
|---|---|---|
| `experience` | `new`, `some`, `solid`, `advanced` | `StarterPlans.plan(forExperience:)`: the starter routines and split name (onboarding, paywall) |
| `daysPerWeek` | `2`…`5` | `AppModel.weeklyGoal` (week ring, paywall scoreboard) unless Settings overrides it |

## Screens

| Screen | What is on it |
|---|---|
| Onboarding | Back and four set numbers; the plan table (split, week, routines, rest); the question with chips (two columns for experience, four numerals for days) or the plan summary; Continue / Get started pinned |
| Paywall | Scoreboard (workouts a year, sessions a week, routines, rest); headline; benefit table; plan rows (redacted while loading, or "Plans did not load" with Try again); footnote, button, Restore, Terms, Privacy row |
| Home | "This week" masthead and the date range; week ring; status line; resume row; Sessions table (done and still-to-do sessions up to the goal, numbered like sets, with set blocks and a start on each pending one); "Against last week" board (sets, volume, time with meters); other routines or "Bonus session"; Empty workout; no routines: a "Build a routine" add row |
| Routines | Masthead with a + button; program card (Up next, set blocks, every exercise with sets and last top set, Start); "All routines" table with set blocks; no routines: a "New routine" add row in the table's place |
| Routine editor | Name field and what is missing to save; exercises table with order number, muscle, remove and a sets stepper (keyboard Next / Done); delete; Cancel (once edited) and Save in the bar; Add exercises pinned |
| Exercise picker (sheet) | Search; Create row; muscle sections with check rows; no-match empty state with Create "<name>"; "Add n exercises" pinned |
| Active workout (cover) | Leave (Keep for later or Discard), name, Finish (confirms with what it saves); stats strip and progress bar; per exercise a pinned header (name, last time, best, menu) and the set table (Set, weight, Reps, Done, Add set); Add exercise; the rest panel, or a one-row rest strip while the keyboard is up |
| Workout summary | "Workout saved", name and time; total volume; Time / Sets / Exercises / Records; records table; every exercise's sets; delete |
| History | Masthead; segment bar with counts; volume hero, chart, sessions by week under pinned headers; or records hero and Heaviest sets with trends. Empty: zero hero, chart frame, add row; Records adds "In your routines" with a dash per exercise |
| Exercise detail | Name and muscle; heaviest set in red; Est. 1RM / Sessions / Sets; top set chart; Sessions log |
| Settings | Masthead; Training panel (units cells, rest timer and weekly goal figures with − / +); Appearance (theme cells); Subscription, About, Data, Development (debug) as steel tables |

## Design decisions

- **World**: the gym floor: chalk, steel plates and a scoreboard. Character: dense, serious, fast.
- **Palette** (`Theme/Theme.swift`): dark is the default (`AppModel.appearance` starts at `.dark`),
  `#0F1012` background, `#1A1C20` tables, `#25282E` fields, `#2C2F36` hairlines, ink `#F2F2F0`, muted
  `#8E9096`, chalk amber `#F2A93B` for the one thing that matters on a screen, record red `#E5484D`
  for PRs only. Light is concrete `#F1F1EF` with white tables and the amber darkened to `#B9740F` so
  it reads as text; text on amber is near-black in both modes (white on amber is under 4.5:1).
- **Type**: Barlow Condensed (SemiBold, Bold) for numbers, headings and buttons, with the four tab
  screens titled in a 48 pt condensed masthead (pushed screens keep 36 pt so long names wrap); Barlow
  (Regular, Medium, SemiBold) for body. Every number is `monospacedDigit()`, one line, and shrinks instead of
  wrapping. All faces scale with Dynamic Type (`Font.custom(_:size:relativeTo:)`).
- **Surfaces**: tables, not cards. Rows sit on 8 pt-corner tables with a hairline edge and hairlines
  between rows; section headers are pinned (`LazyVStack(pinnedViews: .sectionHeaders)`), including each
  exercise's header in the live workout. No shadows anywhere; depth is surface steps. Rows carry one
  small mark that is data: set blocks (one per set, grouped by exercise: steel planned, amber done
  this week, grey earlier, red for a record), a meter toward a target, or a top-set trend. Empty slots
  are dashed add rows, like an unfilled set, so the empty slot is the action. Settings, segments and
  choices use the same steel track with the chosen cell raised onto the table surface.
- **Navigation**: `TabView` with Home, Routines, History and Settings. The active workout is a
  `fullScreenCover` driven by `Navigator.showsWorkout`, so the tab bar never shows during a session;
  exercise history and past workouts push inside it.
- **Signature interaction** (`Features/Workout`): `SetRowView` is the set number (or `RecordBadge`),
  two `Scrubber`s and a `CheckCell`. The sideways scrub is `ScrubGesture`, a
  `UIGestureRecognizerRepresentable` pan that only begins when the finger moves more sideways than
  vertically and that the scroll view waits on, so vertical swipes still scroll; every 14 pt is one step
  with a selection haptic. Typing goes into a text field that commits on every keystroke, so tapping
  the check right after typing uses the number. `ActiveWorkoutView` owns one `@FocusState` of
  `SetField` (set + weight or reps); the number pad's toolbar moves Next along the table, scrolling the
  next row to the middle first because the lazy table may not have built it yet. For VoiceOver each
  field is one adjustable element (swipe up or down to step, double-tap to type) whose value says
  "Empty, last time 60" when blank. The record rule lives once in `RecordMath.personalRecords` and
  serves the live badge, the commit haptic and the saved flag. The rest timer (`RestTimer`, held by
  `Navigator` so leaving the workout for later keeps it) keys on a wall-clock end time, so it stays
  right in the background; a rest that ran out while the app was away closes quietly when you come
  back. `RestPanel` redraws the clock and the linearly draining bar in a `TimelineView`, sits in a
  bottom `safeAreaInset` so the table scrolls above it, holds "Go" for 0.9 s at zero, and gives way to
  the one-row `RestStrip` while a field has the keyboard.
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
  record, at rest over, at the end of the plan build, on finish and when a purchase goes through.

## Set up in five minutes

1. **Open it.** Double-click `Setlog.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase,
   so you can walk onboarding → paywall → app right away. In Settings › Development (debug builds)
   there is "Load sample data" (five weeks of workouts) and "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   version, Apple team id, support email, Terms and Privacy links, and the light and dark accent. Or run:
   ```bash
   scripts/rebrand.sh --name "Repbook" --bundle com.yourname.repbook --accent "#B9740F" --accent-dark "#F2A93B" --email you@yourapp.com
   ```
   Everything amber (buttons, checked rows, the hero) reads the accent; text on it is near-black, so
   keep the accent light enough for 4.5:1. Replace
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024, no text).
3. **Connect RevenueCat.** In App Store Connect create two auto-renewable subscriptions (weekly and
   yearly) in one group. In RevenueCat create the `pro` entitlement and a default offering with
   `$rc_weekly` and `$rc_annual` packages attached to them. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key (`appl_…`). Keep the built-in
   paywall (it shows the user's plan and computes the saving from the store prices), or set
   `PaywallConfig.style` to `.revenueCat` for the paywall designed in the RevenueCat dashboard. Test
   purchases on a device with a Sandbox account or with a StoreKit configuration.
4. **Change the words.** Onboarding questions, paywall copy and plans, the starter routines, the 40
   built-in exercises and the rest and goal options are in `Sources/Config/`.
5. **Hand the rest to your AI tool.** Use the prompt below. The core feature lives in
   `Sources/Features/Workout/` (the live set table) and `Sources/Features/Training/` (the maths).

### Prompt for your AI coding tool

> Rebrand this workout log as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` (name, bundle id, team, support email, links, light and dark accent), or run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>" --accent-dark "<#hex>" --email <address>`. Text on the accent must stay 4.5:1.
> 2. Rewrite the onboarding copy in `Sources/Config/OnboardingConfig.swift` for <who the app is for>. Keep the four steps and the question ids `experience` and `daysPerWeek`.
> 3. If the brand wants different starter routines or exercises, edit `Sources/Config/StarterPlans.swift` and `Sources/Config/ExerciseLibrary.swift` (ids are stable slugs; logged sets refer to them).
> 4. Rewrite the headline, subheadline and benefits in `Sources/Config/PaywallConfig.swift`. Keep the plan ids and package ids.
> 5. For another typeface, add its .ttf files to `Sources/Resources/Fonts`, list them under `UIAppFonts` in `project.yml`, use their PostScript names in `Theme.Typeface`, and run `xcodegen generate`.
> 6. Keep the set table, the pinned button position and the no-bounce motion. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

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
  RootView.swift                onboarding → paywall → app, crossfaded
  MainView.swift, AppTab.swift  the four tabs and the workout cover
  Config/                       copy and options: onboarding, paywall, plans, starter plans,
                                exercise library, training options; AppConfig reads App.xcconfig
  State/                        AppModel (routing, answers, units, rest, goal), Appearance,
                                WeightUnit, Navigator (tab, workout cover, rest timer, starting a workout)
  Purchases/                    PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                        Theme (palette, spacing, radii, sizes, icon weights, type), Motion,
                                buttons, ActionDock, ScreenHeader, TablePanel, TableDivider,
                                TableSectionHeader, AdaptiveRow, RecordBadge, Notice, Meter,
                                SetBlocks (+ SetBlock), AddRow
  Data/                         SwiftData models (Routine, RoutineEntry, Workout, WorkoutSet,
                                CustomExercise), ExerciseIndex, actions, starter seeding, sample data
  Features/
    Training/                   dates, formats, the record rule, records, sessions, weekly volume,
                                WeekPlan (+ WeekSlot: the week's sessions and board numbers),
                                BlockGroups, ProgramLine, SessionWeek, top-set trends
    Onboarding/                 OnboardingView, header, plan table, chips, plan summary
    Paywall/                    PaywallView, CustomPaywall, scoreboard, benefit table, plan rows,
                                plans-unavailable row
    Home/                       HomeView, WeekRing, week table rows (WeekSlotRow, DoneSlot,
                                PendingSlot), WeekBoard (+ row), resume and start rows
    Routines/                   RoutinesView, Up next program card (+ ProgramLineRow), RoutineEditorView
    Exercises/                  ExercisePickerView, ExerciseDetailView, TopSetChart
    Workout/                    WorkoutCover, ActiveWorkoutView, SetRowView, Scrubber, SetField,
                                ScrubGesture, CheckCell, RestTimer, RestPanel, RestStrip,
                                PendingRemoval, WorkoutDetailView
    History/                    HistoryView, segment bar, workouts and records panes,
                                WeeklyVolumeChart, TopSetSpark, PlannedRecordRow
    Settings/                   SettingsView, TrainingPanel, SettingsStepperRow, StepCell,
                                ChoiceCells, SettingsRow, SettingsLabel
    Shared/                     empty states, stat cells, hero number, start-workout alert
  Resources/                    Assets (icon, accent, launch color), Info.plist, Fonts
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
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
  device: that the sideways scrub and vertical scrolling share the table well (`ScrubGesture`); the
  number pad's Next and Done, including Next onto a row that was off screen (the lazy table scrolls it
  in, then focuses it after `Motion.focusHandoff`), above all Next from one exercise's last reps to the
  next exercise; the one-row rest strip above the keyboard on a
  small phone; VoiceOver's adjustable fields (swipe to step, double-tap to type); the pinned headers in
  the live workout and in History (its sections come from the pane views); a rightward scrub in the
  routine editor next to the back swipe; the editor's Cancel replacing Back once edited; and that the
  Barlow fonts load (PostScript names were read from the files).
- The − and + of each number field are 28 × 44 pt, under the 44 × 44 pt minimum, on purpose: two
  44 pt buttons would leave about 17 pt for a weight like 102.5 on a 375 pt phone. The whole field is
  a sideways scrub target, a tap types, and VoiceOver adjusts it, so no value depends on hitting them.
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
- Interest pass (Dec 2 2026): the four tab screens got the 48 pt masthead and one content-carrying
  object each: Home the week as a set table plus the week board against last week, Routines the
  program card, History sessions by week with set blocks and record trends, Settings the training
  panel in steel tables instead of a stock `Form`. Empty states keep each screen's shape with dashed
  add rows. The stopwatch empty drawing went with History's old empty state.
- Polish pass (Dec 2026):
  - One setup file: `Config/App.xcconfig` holds name, bundle id, version, team, support email, links
    and accent; `AppConfig` reads them through Info.plist and `Theme.accent` (and its tint) derive from
    it; `scripts/rebrand.sh` fills it in.
  - Paywall: redacted plan rows while prices load, "Plans did not load" with Try again, purchase
    errors say how to fix them, a success haptic when the subscription goes through.
  - Active workout: keyboard Next / Done across weight, reps and sets; a one-row rest strip while
    typing; adjustable fields for VoiceOver; missing reps focus the field with a line under the row;
    Finish and Leave confirm with what is saved or lost; Keep for later; removing checked sets asks;
    a failed save says so and keeps the workout open; the rest timer survives leaving and closes
    quietly if it ran out while away.
  - Picker: no-match empty state that creates the typed name (capped at 40 characters). Editor: why
    Save is off, Cancel with a discard question, an inline message if the save fails, sets fields
    with Next / Done.
  - Empty states: Home, Records and the empty workout gained their next action, the empty routine
    editor got the drawn mark, eight weeks without volume keep the chart frame with no numbers on its axis (the interest pass replaced the line that said so). The plan step
    shows its routine rows redacted while writing them instead of a spinner.
  - Craft: rows wrap to two lines, stat strips stack and row figures drop under their label at
    accessibility sizes, buttons grow instead of clipping; the stats bar and the volume count-up
    respect Reduce Motion; icon weights, shrink limits, badge padding and the step rise are Theme /
    Motion tokens;
    the "start while open" alert says how many checked sets discarding would delete.
- Changed from the RN template on purpose (DESIGN-SWIFT.md): onboarding's welcome step shows the plan
  table instead of a live set-table slice, the plan step lists the routines it wrote instead of five
  computed rows (split, week and rest are rows of the table above it), nothing pops or springs (the PR
  badge and the check fade, the rest panel slides without overshoot), and cards became tables.
