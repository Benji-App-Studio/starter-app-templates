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
- **History.** This week's focused time over a week chart, today against your goal, a streak of days,
  and every session grouped by day. Delete any session.
- **Daily goal.** A number of sessions that makes a full day; the Focus screen shows the dots filling.
- **Alerts.** A notification when a session or break ends, turned on from Settings (never asked on
  first launch), shown even while the app is open.
- One-screen onboarding that builds your plan from three answers, a hard paywall with weekly and
  yearly plans (RevenueCat, with a built-in mock so it runs without any keys), Settings, light and dark
  designed together, SwiftData storage, a rebrand script.

Stack: SwiftUI, iOS 26, Swift 6 (MainActor by default), SwiftData, Swift Charts, UserNotifications,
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
3. **Focus** tab: today's goal dots and streak, the dial, the label field with suggestions, Start.
   Running: the tab bar steps away, the screen deepens, the countdown sits on the dial's cap, one
   line says when it ends, and only Pause stands out (End is quiet text and asks first). Done: the
   dial full and green with a check, what went into History, and the break offer.
4. **History** tab: "Focused this week" in large Unbounded over a week chart (today in the accent),
   Today and Streak as two figures, then sessions by day, each led by a small dial turned to its
   length. Swipe or long-press a session to delete it. Empty: a dial at zero, one sentence, "Set the dial".
5. **Settings** tab: focus length, break length, daily goal, end-of-session alerts, theme, status,
   restore, manage subscription, terms, privacy, rate, contact, version, Delete all sessions, and in
   debug builds Load sample data and Reset app.

## Design decisions

- **World.** A kitchen timer under a warm desk lamp: an enamel face, a printed rim of ticks, a
  burnt-orange wedge, a raised knob in the middle. Character: tactile, unhurried, warm.
- **Palette** (`Sources/Theme/Theme.swift`). Paper `#FAF6F1`, ink `#1D1712`, secondary `#7A6E64`,
  accent burnt orange `#C2410C`, break green `#2E7D6B`, raised face `#FFFDF9`; during a session the
  paper deepens to `#F1E6D8`. Dark: `#17120E` with raised `#211A15`, a session at `#0E0A07`, accent
  lifted to `#E2692F` so it keeps contrast on near-black. The orange is spent on one thing per
  screen: the wedge, Start, today's bar.
- **Type.** Unbounded (Medium, SemiBold) for numbers that mean something: the dial's minutes and
  countdown, the week total, the figures in History. SF Pro for everything else. Large Unbounded is
  set big and scaled down to fit the dial's cap, so it fills any dial size without touching the wedge.
- **Surfaces.** Nearly none. The dial is the screen; History is cardless (figures and rows on paper);
  the only raised objects are the dial face and cap, the label field and the Settings rows. One tight
  neutral contact shadow sits under the cap so it reads as a knob.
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
  degree, so it reads as unwinding. VoiceOver gets an adjustable element ("Session length, 25 minutes").
- **Onboarding form.** One `OnboardingView`: header (back and five ticks for progress), the dial, the
  question, the button. The header, dial and button never move. Each question fades out and the next
  fades in rising 10 pt. The plan step's build moment winds a fresh dial from zero over 1.2 s.
- **Paywall form.** The dial with a full day of goal dots (what a good day looks like), plain benefit
  lines, two plain plan rows with a hairline between them, a three-tick trial line. No cards, no
  tinted icon tiles, no close button.
- **Motion tempo** (`Theme/Motion.swift`). Damped and physical: one family, `spring(bounce: 0)`, at
  0.3–0.45 s; the plan wind-up is the only longer move (1.2 s). No loops anywhere. Under Reduce Motion
  the dial jumps instead of turning and step changes are plain crossfades.

## Run it

Open `Deepflow.xcodeproj` in Xcode 26 or later, pick an iPhone simulator or your phone, press Run.
Xcode fetches the RevenueCat package the first time. No key is needed: the paywall uses the mock
purchase, so you can click through onboarding, paywall and the tabs right away. In debug builds
Settings has "Load sample data" and "Reset app".

## Connect RevenueCat

1. Create a project at [app.revenuecat.com](https://app.revenuecat.com) and add your iOS app (the
   bundle id must match `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml`, `com.example.focustimer` until you rebrand).
2. In App Store Connect create two auto-renewable subscriptions (weekly and yearly) in one
   subscription group. Give the yearly one a 7-day free trial as an introductory offer. Add both
   products to RevenueCat.
3. In RevenueCat create an entitlement with the identifier `pro` and attach both products.
4. Create an offering and make it the **default**. Add two packages, **Weekly** (`$rc_weekly`) and
   **Annual** (`$rc_annual`), and attach the matching products.
5. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key (starts with `appl_`).
6. Keep the built-in paywall (it reads the trial length from the store product, computes the weekly
   price and the saving, and says "Start my 7-day free trial" only when the plan has a trial), or
   design one in RevenueCat and set `PaywallConfig.style` to `.revenueCat`.
7. Run again. Purchases are now real (sandbox while testing).

## Rebrand

```bash
scripts/rebrand.sh --name "Tendtime" --bundle com.yourname.tendtime --accent "#1F6F5F"
```

This sets the home-screen name, the bundle id and the light accent (tune the dark accent in
`Sources/Theme/Theme.swift`). Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png`
(1024 × 1024) and set the support email and links in `Sources/Config/AppConfig.swift`.

### Prompt for Claude Code or Cursor

Paste this into your AI coding agent, in the app folder, and fill in the angle brackets:

> Rebrand this focus-timer app. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"`, then set a
>    matching dark accent in `Sources/Theme/Theme.swift` and in the AccentColor asset.
> 2. Make a new 1024 × 1024 `icon.png` in the AppIcon set: a flat dial glyph in the new color, no text.
> 3. Rewrite the copy in `Sources/Config/OnboardingConfig.swift` for `<who the app is for, e.g. law students>`.
>    Keep the step ids, the question ids (`purpose`, `sessionLength`, `dailyGoal`) and the option ids of
>    `sessionLength` and `dailyGoal` as numbers of minutes and sessions, because the timer reads them.
>    Change the `purpose` options and the matching labels in `Sources/Config/LabelSuggestions.swift`.
> 4. Rewrite the subheadline and benefits in `Sources/Config/PaywallConfig.swift`. Keep the plan ids and
>    package ids.
> 5. Set the support email and legal URLs in `Sources/Config/AppConfig.swift`.
> 6. Keep the dial, the motion (no bounce) and the one-screen onboarding. Finish with `scripts/check.sh`
>    passing. No TODOs, placeholder text or unused code.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Deepflow target, Signing & Capabilities, and pick your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   fill in the listing (screenshots, description, privacy policy URL, the two subscriptions).
4. Product › Archive, then Distribute App › App Store Connect.
5. Test the paywall with a Sandbox tester, then submit for review. Apple asks for a terms-of-use link
   in the description of subscription apps; `AppConfig.termsURL` is the same link used in the app.

## Folder map

```
project.yml                     XcodeGen spec the .xcodeproj was generated from
Deepflow.xcodeproj              open this
Config/                         App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  DeepflowApp.swift             app entry: model container, timer, environment
  RootView.swift                onboarding → paywall → app, crossfaded; settles the timer on return
  MainView.swift, MainTab.swift Focus, History, Settings tabs
  Config/                       copy a non-coder edits: AppConfig, OnboardingConfig, LabelSuggestions,
                                PaywallConfig and their small types
  State/                        AppModel (onboarding, answers, entitlement, appearance), Appearance
  Purchases/                    PurchaseService protocol, mock, RevenueCat, PurchaseStore, Plan
  Theme/                        Theme (colors, spacing, sizes, dial proportions, type), Motion,
                                PrimaryButton, QuietButton, PressStyle, Notice
  Data/FocusSession.swift       the SwiftData model: one finished session
  Features/
    Focus/                      FocusView and its header, dial, controls, label field and chips
      Dial/                     DialView (gesture, haptics), DialWedge, DialTicks, DialKnob, DialReading
      Engine/                   FocusTimer (end-time engine), TimerState, FocusPreferences,
                                FocusSettings, SessionAlerts, AlertPresenter
    Stats/                      FocusStats (day, week, streak, axis), DailyTotal, TimeFormat
    History/                    HistoryView, WeekSummary, WeekChart, session rows, empty state
    Onboarding/                 OnboardingView, header, dial, step, option rows, plan summary
    Paywall/                    PaywallView, CustomPaywall, hero, plan rows, trial line, footer
    Settings/                   SettingsView, SampleData
    Shared/                     GoalDots, MiniDial
  Resources/                    Assets (icon, accent, launch color), Fonts (Unbounded), Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              display name, bundle id, accent color
```

The React Native files (`app/`, `src/`, `assets/`, `package.json` and friends) are still in this
folder from the original template and are not used by the Swift app.

## Checks and notes

```bash
scripts/check.sh      # swiftc type-check of every file, iOS 26, Swift 6, MainActor default
xcodegen generate     # only after editing project.yml
```

- `scripts/check.sh` passes. RevenueCat files sit behind `#if canImport(RevenueCat)`, so the script
  skips them; Xcode compiles them once the package is resolved.
- **Nothing was run in a simulator or built with `xcodebuild`.** Untested: the dial gesture and its
  haptics on a device, the Unbounded fonts loading (PostScript names `Unbounded-Medium` and
  `Unbounded-SemiBold`, read from the files; a wrong name would quietly fall back to SF), whether
  Unbounded's tabular figures stop the countdown from shifting, the tab bar hiding during a session,
  notifications firing and showing in the foreground, Swift Charts' bar styling, a new dial
  appearing at full size on its first frame (it measures itself with `onGeometryChange`), and the
  largest Dynamic Type sizes on the Focus screen, which does not scroll.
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
- The week chart leaves days without sessions empty; the original drew dashed outlines for them.

## Ideas for version two

- A companion that grows while you focus (a plant, a cat, a town), which is what lifted the 2026
  entrants to $20–50K a month.
- App blocking during a session (Screen Time API).
- Group focus rooms.
- A Live Activity or widget with the countdown, and a lifetime purchase next to the subscriptions.
