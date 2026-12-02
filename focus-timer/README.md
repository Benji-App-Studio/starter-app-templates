# Deepflow

A kitchen timer for your attention, built natively in SwiftUI. You turn a dial to set the minutes,
put the phone down, and every session you finish is saved under a label, so the focused hours add up
where you can see them: today, this week, and a streak of days. For students, writers, developers
and anyone who works in blocks and wants proof that the blocks happened.

## Why this niche

Focus timers are small but steady earners: Forest makes $50–93K a month, and 2026 entrants such as a
cat companion app and a town builder reach $20–50K a month by adding a character to a plain
timer. Prices cluster at $3.99–6.99 a month and $19.99–49.99 a year with a one-week trial and the
annual plan pre-selected. Deepflow is the timer-plus-stats core of that pattern, with room to add a
companion in version two.

| App | Price | Revenue |
|---|---|---|
| Forest | $5.99/mo, $35.99/yr early-bird, 1-week trial | $50–93K/mo |
| Focustown (Feb 2026) | $6.99–9.99/mo, $19.99–39.99/yr + coin packs | $50K/mo, 100K+ downloads |
| Cat on Chair | $2.99/mo, $14.99/yr, $24.99 lifetime | $16–20K/mo (unverified) |
| Focus (Meaningful Things) | $6.99/mo, $39.99/yr, 7-day trial | — |
| Focus Keeper | $3.99/mo, $34.99–49.99/yr, annual pre-selected, 1-week trial | under $5K/mo |

Sources: App Store listings for [Forest](https://apps.apple.com/us/app/forest-focus-for-productivity/id866450515),
[Focus Keeper](https://apps.apple.com/us/app/focus-keeper-pomo-study-timer/id867374917) and
[Focus](https://apps.apple.com/us/app/focus-timer-for-productivity/id975017240); ScreensDesign for
[Forest](https://screensdesign.com/showcase/forest-focus-for-productivity) and
[Focus Keeper](https://screensdesign.com/apps/focus-keeper-pomodoro-timer/); Adapty's paywall library for
[Focustown](https://adapty.io/paywall-library/focustown/); [Stork](https://www.stork.ai/blog/this-silly-cat-app-makes-20kmonth)
for Cat on Chair.

## Features

- **The dial.** Drag anywhere on a kitchen-timer dial to set 1 to 60 minutes, with one haptic detent
  per minute. It stops hard at 1 and 60 (no wrapping, no overshoot) and settles on the exact minute
  when you let go. While a session runs the wedge unwinds around the countdown.
- **Survives the background.** The timer stores the moment the session ends, not a tick count. Lock
  the phone, switch apps, even quit: the session finishes on time and is saved when you come back.
- **Labels.** Type what you are working on or tap a suggestion; your own recent labels lead the list.
- **Breaks.** When the dial runs out the session is saved and a break is offered, with its own length.
- **History.** This week's focused time as session blocks under the daily goal, sessions and streak,
  and every session grouped by day, each day measured against the goal. Delete any session (it asks first, then offers Undo for six seconds).
- **Daily goal.** A number of sessions that makes a full day; the Focus screen shows one small dial
  per planned session filling in, and History measures every day against it.
- **Alerts.** A notification when a session or break ends, shown even while the app is open. Never
  asked on launch: the first Start (or the Settings switch) shows the app's own pre-prompt, a dial
  with a bell on its cap that says exactly what is sent and when, with "Allow notifications" and
  "Not now". Only "Allow" brings up the iOS prompt. If notifications were turned off before, it says
  so and offers Open Settings instead, and the Settings switch carries the same note.
- One-screen onboarding that builds your plan from three answers, a hard paywall with weekly and
  yearly plans (RevenueCat, with a built-in mock so it runs without any keys), Settings, light and dark
  designed together, SwiftData storage, a rebrand script.

Stack: SwiftUI, iOS 26, Swift 6 (MainActor by default), SwiftData, UserNotifications,
RevenueCat (Swift Package). No other dependencies.

## Screens

1. **Onboarding** (one screen, five steps): the dial sits under the header the whole time and turns
   to your answers. Welcome; what you focus on (the dial's cap shows the first label it will
   suggest); how long you can hold focus (the wedge turns to 15, 25, 45 or 50); sessions per day
   (goal dots appear under the dial); then "Your plan": the dial winds up from zero while the real
   numbers are set ("25 minutes on, 5 off, 4 times a day"), turns green, and the plan is listed.
2. **Paywall**: your dial at your length with a full day of goal dots under it, "Your 25-minute dial
   is ready", four plain benefit lines, the two plans as plain rows (yearly selected, with its weekly
   price and the saving), a Today / Day 5 / Day 7 trial line when the plan has a trial. Pinned at
   the bottom: the trial wording, the button, and one 44 pt row of Restore, Terms, Privacy. Onboarding
   keeps the same 44 pt row empty under its button, so the button sits at exactly the same height when
   onboarding crossfades into the paywall.
3. **Focus** tab: "Today" with where the day stands against its plan ("1h 40m planned" before the
   first session, then "50 min so far, 2 to go", then "Goal met" in green) and the streak; under them one
   small dial per planned session, finished ones showing the wedge of their own length in the
   accent, open ones dashed. Then the dial, with its minutes printed on the rim (0, 5 … 55) like a
   real kitchen timer, the label field with suggestions, Start.
   Running: the tab bar steps away, the screen deepens, the countdown sits on the dial's cap, one
   line says when it ends, and only Pause stands out (End is quiet text and asks first). Done: the
   dial full and green with a check, what went into History, and the break offer.
4. **History** tab: "History" set in Unbounded with the week's dates under it, then "Focused this
   week" in large Unbounded over the week as stacked blocks: every finished session is one block on
   its day (today's in the accent), with the daily goal dashed across at its planned minutes (goal
   sessions times the focus length) and named under the days ("Daily goal, 4 × 25 min"). Sessions
   this week and the streak as two figures. Then the days, today always first: each day's header
   says what it added up to and how many of the goal's sessions it held ("50 min, 2 of 4") over a
   thin bar filling toward the goal ("Goal met" and green once it is reached), and its sessions
   follow, each led by a small dial turned to its length. Today ends with its next open session as a
   dashed row ("Session 3 of 4", "25 min"), which opens the Focus tab. Swipe or long-press a session
   to delete it. Empty: the same page, with the week's empty slots, the goal line, zeros, and "Your
   first session" as the one row to tap.
5. **Alerts pre-prompt** (a sheet, once, on the first Start or from the Settings switch): the dial at
   your length with a bell on its cap, "Hear the dial run out", the three things it will and will not
   send, "Allow notifications" pinned with "Not now" under it. The session starts when it closes.
6. **Settings** tab: "Settings" in Unbounded, then "Your dial", the one raised card: the dial at
   your focus length, the day it adds up to ("1h 40m of focus a day, in 4 sessions") and the break
   as a small green dial; under them focus length, break length and daily goal, each with minus and
   plus keys (one adjustable element each for VoiceOver). Then ruled rows on the paper, no cards:
   end-of-session alerts, theme as three chips, status, restore, manage subscription, terms,
   privacy, rate, contact, version, Delete all sessions, and in debug builds Load sample data and
   Reset app.

## Design decisions

- **World.** A kitchen timer under a warm desk lamp: an enamel face, a printed rim of ticks, a
  burnt-orange wedge, a raised knob in the middle. Character: tactile, unhurried, warm.
- **Palette** (`Sources/Theme/Theme.swift`; the accent pair is set in `Config/App.xcconfig`).
  Paper `#FAF6F1`, ink `#1D1712`, secondary `#7A6E64`,
  accent burnt orange `#C2410C`, break green `#2E7D6B`, raised face `#FFFDF9`; during a session the
  paper deepens to `#F1E6D8`. Dark: `#17120E` with raised `#211A15`, a session at `#0E0A07`, accent
  lifted to `#E2692F` so it keeps contrast on near-black. The orange is spent on one thing per
  screen: the wedge, Start, today's blocks.
- **Type.** Unbounded (Medium, SemiBold) for numbers that mean something (the dial's minutes and
  countdown, the rim numerals, the week total, the figures in History) and for the screen titles,
  History and Settings, which replace the system navigation titles. SF Pro for everything else. Large Unbounded is
  set big and scaled down to fit the dial's cap, so it fills any dial size without touching the wedge.
- **Surfaces.** Nearly none. The dial is the screen; History and Settings are cardless (figures and
  ruled rows on paper); the only raised objects are the dial face and cap, the label field and the
  Settings plan card. One tight neutral contact shadow sits under the cap so it reads as a knob.
- **Empty is designed first.** A new day prints its plan ("1h 40m planned") and its open session
  slots as dashed dials; an empty History keeps the week's frame, the goal line and today's header,
  and its one action is the open slot itself, not a centred placeholder. Dashed always means "not
  yet", the accent wedge "done", green "goal met" (always with those words).
- **Data drawings.** Session blocks stacked per day in the week (a `Canvas`), a bar toward the goal
  under each day, a small dial per session. Each drawing is one VoiceOver element with a label and a
  value; the week also gives Audio Graphs its days.
- **Navigation.** `TabView` with Focus, History, Settings; the tab bar hides while a session runs.
  `RootView` crossfades onboarding, paywall and app; nothing is pushed.
- **Signature interaction: the dial** (`Features/Focus/Dial/`). Ticks are a `Canvas`, the wedge an
  `@Animatable` `Shape`, the knob a circle rotated with `rotationEffect`. One
  `DragGesture(minimumDistance: 0)` adds the change in the finger's angle since the last move (with
  ±180° unwrapping), so the wedge follows from wherever it was grabbed and is clamped to 6°–360°: it
  cannot wrap past 60 or below 1. Each new whole minute calls back and fires
  `.sensoryFeedback(.selection)`, so the detents are haptic. On release the wedge eases the last
  fraction into the exact minute with a zero-bounce spring and a light impact. Running, a
  `TimelineView(.periodic)` aligned to the end time redraws once a second; a second is a tenth of a
  degree, so it reads as unwinding. VoiceOver gets one adjustable element ("Session length, 25
  minutes"; swipe up or down for a minute either way); read-only dials read a label and a value
  ("Time left, 12 minutes left").
- **Onboarding form.** One `OnboardingView`: header (back and five ticks for progress), the dial, the
  question, the button. The header, dial and button never move. Each question fades out and the next
  fades in rising 10 pt. The plan step's build moment winds a fresh dial from zero over 1.2 s.
- **Paywall form.** The dial with a full day of goal dots (what a good day looks like), plain benefit
  lines, two plain plan rows with a hairline between them, a three-tick trial line. No cards, no
  tinted icon tiles, no close button.
- **Motion tempo** (`Theme/Motion.swift`). Damped and physical: one family, `spring(bounce: 0)`, at
  0.3–0.45 s; the plan wind-up is the only longer move (1.2 s). No loops anywhere. Under Reduce Motion
  the dial jumps instead of turning, a running wedge holds still and only steps on each whole minute
  (the digits keep counting), rolling digits become crossfades, presses only dim, and step changes are
  plain crossfades.

## Set up in five minutes

1. **Open it.** Double-click `Deepflow.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase,
   so you can click through onboarding, paywall and the tabs right away. In debug builds Settings has
   "Load sample data" and "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and accent colours (light and dark). Or run:
   ```bash
   scripts/rebrand.sh --name "Tendtime" --bundle com.you.tendtime --accent "#1F6F5F" --accent-dark "#6FB59E" --email you@tendtime.app
   ```
   Then replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024).
3. **Connect RevenueCat.** In App Store Connect create a weekly and a yearly auto-renewable subscription
   in one group (give the yearly one a 7-day free trial). In RevenueCat create the `pro` entitlement and
   a default offering with `$rc_weekly` and `$rc_annual` packages attached to those products. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS
   key (starts with `appl_`). The built-in paywall reads the trial from the store product; set
   `PaywallConfig.style` to `.revenueCat` if you want the paywall designed in the RevenueCat dashboard.
4. **Change the words.** Onboarding questions, label suggestions, paywall copy, plans and the alerts
   pre-prompt are in `Sources/Config/`.
5. **Hand the rest to your AI tool.** Paste this in the app folder and fill in the angle brackets:
   > Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md. Rewrite the copy in
   > `Sources/Config/OnboardingConfig.swift` for `<who the app is for>`, keeping the question ids
   > (`purpose`, `sessionLength`, `dailyGoal`) and the numeric option ids of `sessionLength` and
   > `dailyGoal`, because the timer reads them. Change the `purpose` options and the matching labels in
   > `Sources/Config/LabelSuggestions.swift`, and the benefits in `Sources/Config/PaywallConfig.swift`.
   > Make a new 1024 × 1024 `icon.png`: a flat dial glyph in the new accent, no text. Keep the dial, the
   > motion (no bounce), the one-screen onboarding and the hard paywall. Finish with `scripts/check.sh`
   > passing and no TODOs or placeholder text.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Deepflow target, Signing & Capabilities, and pick your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   fill in the listing (screenshots, description, privacy policy URL, the two subscriptions).
4. Product › Archive, then Distribute App › App Store Connect.
5. Test the paywall with a Sandbox tester, then submit for review. Apple asks for a terms-of-use link
   in the description of subscription apps; use the same `TERMS_URL` you set in `Config/App.xcconfig`.

## Folder map

```
project.yml                     XcodeGen spec the .xcodeproj was generated from
Deepflow.xcodeproj              open this
Config/                         App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  DeepflowApp.swift             app entry: model container, timer, environment
  RootView.swift                onboarding → paywall → app, crossfaded; settles the timer on return
  MainView.swift, MainTab.swift Focus, History, Settings tabs
  Config/                       copy a non-coder edits: OnboardingConfig, LabelSuggestions, PaywallConfig,
                                AlertsConfig and their small types; AppConfig reads App.xcconfig
  State/                        AppModel (onboarding, answers, entitlement, appearance), Appearance
  Purchases/                    PurchaseService protocol, mock, RevenueCat, PurchaseStore, Plan
  Theme/                        Theme (colors, spacing, radii, elevation, sizes, dial proportions, type),
                                Motion, PrimaryButton, QuietButton, PressStyle, AdaptiveStack,
                                NumericTransition, Notice
  Data/FocusSession.swift       the SwiftData model: one finished session
  Features/
    Alerts/                     AlertsPrompt (the notification pre-prompt) and its dial
    Focus/                      FocusView and its header, dial, controls, label field and chips
      Dial/                     DialView (gesture, haptics), DialWedge, DialTicks, DialKnob, DialReading
      Engine/                   FocusTimer (end-time engine), TimerState, FocusPreferences,
                                FocusSettings, SessionAlerts, AlertPresenter
    Stats/                      FocusStats (day, week, streak, axis), DailyTotal, TimeFormat
    History/                    HistoryView, HistoryList, WeekSummary, WeekBlocks (+ VoiceOver descriptor,
                                goal legend), WeekFigures, DayHeader, session rows, NextSessionRow, UndoBar
    Onboarding/                 OnboardingView, header, dial, step, option rows, plan summary
    Paywall/                    PaywallView, CustomPaywall, hero, plan rows (+ loading skeleton and
                                "Plans did not load"), trial line, footer
    Settings/                   SettingsView, PlanCard (+ PlanStepperRow, StepButton), SettingsGroup,
                                SettingsRow, AppearanceChips, AlertsOffNote, SampleData
    Shared/                     GoalDots, MiniDial, EmptySlot, GoalBar, ScreenTitle, Rule
  Resources/                    Assets (icon, accent, launch color), Fonts (Unbounded), Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
```

## Checks and notes

```bash
scripts/check.sh      # swiftc type-check of every file, iOS 26, Swift 6, MainActor default
xcodegen generate     # only after editing project.yml
```

- `scripts/check.sh` passes. RevenueCat files sit behind `#if canImport(RevenueCat)`, so the script
  skips them; Xcode compiles them once the package is resolved.
- **Nothing was run in a simulator or built with `xcodebuild`.** Untested (including everything in the
  polish pass below): the dial gesture and its
  haptics on a device, the Unbounded fonts loading (PostScript names `Unbounded-Medium` and
  `Unbounded-SemiBold`, read from the files; a wrong name would quietly fall back to SF), whether
  Unbounded's tabular figures stop the countdown from shifting, the tab bar hiding during a session,
  notifications firing and showing in the foreground, a new dial
  appearing at full size on its first frame (it measures itself with `onGeometryChange`), and the
  largest Dynamic Type sizes on the Focus screen, which does not scroll. From the "make it
  interesting" pass, also unseen: the rim numerals' fit on small phones (they sit where the knob
  passes, by design), the week blocks and goal line in light and dark, the pinned day headers under
  the clock with the hidden navigation bar, and the Settings plan card at accessibility sizes.
- `PaywallConfig.style` is `.custom`, so the built-in paywall shows even with a RevenueCat key; the
  original template defaulted to the dashboard paywall when a key was set.
- The timer never counts ticks. `FocusTimer` stores `endsAt`; a task sleeping until then, the app
  becoming active and launch all call `settle()`, which saves the session with its planned end time.
  Breaks and sessions ended early are not saved.
- Focus preferences follow the onboarding answers until changed in Settings (a session of 45 minutes
  or more gets a 10-minute break). Timer state and preferences live in UserDefaults; sessions in SwiftData.
- Onboarding has three questions plus the plan step, one more question than the base flow, because
  the timer reads all three answers (labels, length, daily goal).
- The trial line says "Reminder sent" on day 5, as the original template did; the app sends no such
  reminder itself, so change the wording if you do not add one.
- The week chart leaves days without sessions empty on the baseline, under the goal line; there is
  no separate empty-week state. The goal line uses the current goal and focus length for every day.

### Polish pass

- **Setup:** `Config/App.xcconfig` is the one setup file (name, bundle id, version, team, support
  email, Terms and Privacy links, light and dark accent); `AppConfig` and `Theme.accent` read it, and
  `scripts/rebrand.sh` fills it in.
- **Paywall:** redacted plan rows of the real shape while prices load (no spinner, nothing jumps),
  with the trial line redacted the same way, and "Plans did not load" with Try again in place of the
  rows if the store cannot be reached.
- **Alerts:** the app's own pre-prompt before the iOS prompt, offered once on the first Start and from
  the Settings switch; a denied permission says so and offers Open Settings; the switch only stays on
  with permission and re-checks when you come back to the app.
- **Errors:** a session that could not be written says so on the Done screen; failed deletes and
  restores show what happened and what to do. The label field says when it reaches 40 characters.
- **Undo:** deleting a session asks first, then offers Undo for six seconds.
- **Dynamic Type:** buttons, the label field and chips grow instead of clipping; side-by-side rows
  (Pause and End, today and streak, the trial line, session rows, settings values) turn into columns
  at accessibility sizes; the Focus screen scrolls at those sizes with a fixed-size dial.
- **VoiceOver:** every dial is one element with a label and a value; the turnable one is adjustable
  with a hint; the week chart has a summary and an audio graph; decorative dials are hidden.
- **Reduce Motion:** the running wedge holds still between whole minutes, digits crossfade, presses
  only dim.
- **Haptics** only on commits: dial detents, Start, session done, purchase done, selection changes.
  The per-step onboarding tap was removed.
- **Dark mode:** hairlines and chart bars are a little heavier on dark so they stay visible.
- **Tokens:** spacing, radii, elevation, press response, fit scales and motion all live in `Theme`
  and `Motion`; no stray literals in views.

## Ideas for version two

- A companion that grows while you focus (a plant, a cat, a town), which is what lifted the 2026
  entrants to $20–50K a month.
- App blocking during a session (Screen Time API).
- Group focus rooms.
- A Live Activity or widget with the countdown, and a lifetime purchase next to the subscriptions.
