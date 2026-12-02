# Lean Hours

An intermittent fasting timer for iPhone, built natively in SwiftUI. Pick a plan (12:12, 14:10, 16:8,
18:6, 20:4 or one meal a day), hold to start a fast, watch the hours fill the ring, and end it when the
marker turns gold. Every fast is saved on the phone with streaks, a week chart and an alert the moment
the goal is reached. For people who want the timer and the ring without meal logging, courses or a
community.

Stack: SwiftUI (iOS 26, Swift 6, MainActor by default), SwiftData, UserNotifications, Liquid Glass,
RevenueCat. Typeface: Sora (Light and SemiBold) with SF for body text.

## Why this niche

A mature niche whose incumbents still bill $70–90 a year for a timer and a ring, with no API cost, so
margins are the best among consumer health apps. The risk is AI calorie apps absorbing the search
volume; this app positions on simplicity and a quiet, dark-first screen. (Research in
`../research/NICHES.md`, section 4.)

| App | Price | Signal | Source |
|---|---|---|---|
| Zero | $9.99/mo, $69.99–89.99/yr, $149.99 lifetime; 445K ratings | about $100K/mo, under 1K downloads/mo (Adapty, Oct 2026); $150K (ScreensDesign) vs $10K+ (AppGoblin) | [32] [20] [36] |
| Fastic | $14.99/mo, $27.99/3 mo, $79.99 (likely yearly); 246K ratings | about $50K/mo, about 5K downloads/mo (Adapty, Oct 2026) | [33] [34] |
| Fasting App: Tracker & Timer | 60-step quiz, no trial, yearly highlighted, 60%-off second modal | about $45K/mo | [35] |
| Category | $420K/mo average, skewed by MyFitnessPal and Lose It | | [37] |

Sources: [20] adapty.io/paywall-library/zero-fasting-health-tracker · [32] apps.apple.com/us/app/zero-longevity-fasting/id1168348542 ·
[33] apps.apple.com/us/app/fastic-weight-loss-fasting/id1459260306, apppricinglab.com/iap/apple/1459260306 ·
[34] adapty.io/paywall-library/fastic · [35] screensdesign.com/showcase/fasting-app-tracker-timer ·
[36] screensdesign.com/apps/zero-fasting-health-tracker, appgoblin.info/apps/1168348542 · [37] screensdesign.com/categories/fasting-apps

The mock plans follow that pattern at the simple end: $4.99 a week, $39.99 a year (yearly pre-selected,
"Save NN%" computed from the two prices). Real prices come from RevenueCat.

## Features

- Onboarding on one screen: welcome, fasting experience, usual last meal, then "Your plan" built from
  the two answers. The experience answer sets the starting plan; the last-meal answer sets the hour the
  fast starts, the eating window and the daily reminder time.
- Hard paywall with weekly and yearly plans (RevenueCat, with a built-in mock so it runs without keys).
  The custom paywall shows the ring in its gold, finished state with the plan from onboarding.
- Timer: the ring with hour ticks, an elapsed arc and a goal marker that turns gold. Hold the button for
  0.8 s to start (a short tap does nothing). Plan chips switch the plan, even mid-fast (the goal and its
  alert move with it). Ending early asks first. "Edit start time" opens the fast sheet.
- History (sheet): current and longest streak, fasts that reached their goal, hours per day for the last
  seven days (drawn by hand, goal line included), every fast as a row. Tap a row to edit or delete it;
  "Log a past fast" adds fasts done before the app.
- Notifications: an alert when the running fast reaches its goal, and a daily reminder at the usual start
  time. Both are off until switched on, from the timer ("Alert me when it ends") or Settings; that is the
  moment iOS asks for permission, never at first launch. Alerts show as banners while the app is open.
- Settings (sheet): plan, reminders and usual start time, theme, subscription (status, restore, manage),
  terms, privacy, rate, contact, version, reset data. Debug builds only: load sample data, reset app.
- Dark by default, with a light theme designed alongside it. The theme can be System, Light or Dark.
- SwiftData (one model, `Fast`), plan and reminder settings in `UserDefaults`.
- A one-command rebrand script.

## Screens

| Screen | What is on it |
|---|---|
| Onboarding | Back and a waxing moon with "2 of 4" at the top; the ring as a 24-hour dial under it; the question, its answers as glass rows (the last-meal times two to a row); Continue pinned at the bottom with an empty 44 pt row under it. |
| Your plan (last onboarding step) | Three lines computed from the answers arrive over about 1.2 s (plan, fasting window, reminder time) while the dial turns gold; then "Get started" wakes. |
| Paywall | The gold ring with "16:8, 16 hours, done", "Your 16:8 plan is ready", one line under it, four one-line benefits, the two plans as glass capsules (yearly preselected with its weekly price and saving), the footnote, the button, then Restore, Terms, Privacy. |
| Timer | Glass toolbar buttons for History and Settings with today's date between them; the streak in gold; the ring filling the free height; Started and Goal (or Usual start and If you start now); plan chips; the hold button and the alert switch, or End fast and Edit start time. |
| Fast sheet | Plan chips, Started and Ended pickers (Started only for the running fast), the length against the goal, Delete or Discard. Save is disabled with a plain reason when the times do not make sense. |
| History | Add (log a past fast) and Done in the toolbar; three numbers, the week chart, every finished fast. Empty state: a quiet ring with a crescent, one sentence, "Log a past fast". |
| Settings | Plan chips; reminders with a 30-minute start-time stepper; theme; subscription; about; reset data; development rows in debug builds. |

## Design decisions

- **World**: the night sky over an observatory and a slow dawn. The app is checked at 11 PM and at
  7 AM, so nothing on it shouts.
- **Palette** (`Sources/Theme/Theme.swift`): night `#0B0F1E`, ink `#EEF1FA`, muted `#8D93AD`, dawn
  blue `#5B86F2` for the arc and the one primary action, goal gold `#F2B84B` only for a reached goal
  (marker, arc, streak, "Goal" in History). Light is a pale dawn (`#F3F4F8`, accent `#2F5FD0`, gold
  deepened to `#946508` for contrast), not an inverted night.
- **Surface**: one background (`NightSky`), a single hue darker at the top than at the horizon. The
  horizon lifts toward dawn as a fast runs and as onboarding advances, so a long fast ends on a lighter
  sky. Controls are Liquid Glass (`glassEffect`) floating over it; nothing else is raised. No cards.
- **Type**: Sora Light for the clock, the plan ratio, titles and numbers; Sora SemiBold for labels;
  SF for body text. Every number that changes uses tabular figures (Sora has them).
- **Navigation**: no tab bar. One timer screen; History and Settings are sheets from glass toolbar
  buttons; the fast sheet opens from the timer or a History row.
- **Signature interaction**: hold to start. `HoldButton` uses `onLongPressGesture(minimumDuration:
  0.8, onPressingChanged:)`: on press a small ring in the button fills clockwise in 0.8 s (ease-out);
  at 0.8 s the fast starts with a success haptic. Released early, the ring drains back over 0.5 s and
  nothing happens. VoiceOver gets a plain default action; Reduce Motion fades the ring in instead.
- **The ring** (`Features/Ring`): animatable shapes sharing one geometry (track, arc, four tick
  layers, marker) and a `Layout` that puts the centre labels in the square inside the hole. Ticks light
  up with the arc because they read the same animated values. The timer digits and the arc tick from
  the stored start date inside a `TimelineView`; the digits roll with `numericText`.
- **Onboarding form**: one screen. The header, the ring and the button stay put; answers move the ring
  (the experience answer sweeps the arc to the plan's window on a 24-hour dial, the last-meal answer
  turns the window to start at that hour). The question below fades out while the next fades in rising
  8 pt. Four steps as in the original app; the fourth is the closing step and hosts the plan build.
- **Paywall form**: the ring in its gold state, personalised with the plan; plans as glass capsules.
  The button sits at exactly the onboarding button's height: both use `ActionFooter` (caption slot,
  button, 44 pt links row, same bottom inset). The plans and footer are a `safeAreaBar`, so content
  that scrolls under it on a small phone gets the system's scroll-edge treatment.
- **Motion tempo** (`Sources/Theme/Motion.swift`): slow, ease-out only. 0.5 to 0.6 s for anything that
  changes, 0.2 s for press feedback, 0.8 s for the hold. No bounce, no loops, no staggered entrances.
- **Copy**: phase labels by time only ("Hour 12"); no claims about the body.

## Run it

Open `LeanHours.xcodeproj` in Xcode 26, let it resolve the RevenueCat package, pick an iPhone
simulator and run. Without a RevenueCat key the app uses the built-in paywall and a mock purchase, so
you can walk onboarding, paywall and timer right away. In Settings, debug builds show "Load sample
data" (two weeks of fasts, streak 6) and "Reset app" (back to the first launch).

## Connect RevenueCat

1. In RevenueCat create the `pro` entitlement, a default offering with `$rc_weekly` and `$rc_annual`
   packages, and attach your App Store products (two auto-renewable subscriptions in one group).
2. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key. Set `PaywallConfig.style` to `.revenueCat` to show the dashboard paywall instead of
   the custom one.
3. Test purchases on a device or with a StoreKit configuration.

## Rebrand

```bash
scripts/rebrand.sh --name "Window" --bundle com.yourname.window --accent "#2F6FE0"
```

That changes the home-screen name, the bundle id and the light accent (tune the dark accent in
`Sources/Theme/Theme.swift`). Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png`
(1024 x 1024, no transparency) and set the support email and legal links in `Sources/Config/AppConfig.swift`.

### Prompt for Claude Code or Cursor

> Rebrand this fasting timer. Read README.md and AGENTS.md first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"`.
> 2. Rewrite the copy in `Sources/Config/OnboardingConfig.swift` in the voice of `<brand>`. Keep the
>    four steps, the question ids `experience` and `lastMeal`, and the option ids: the timer reads them.
> 3. Rewrite the headline, subheadline and four benefits in `Sources/Config/PaywallConfig.swift`. Keep
>    the plan ids and package ids. Make no claims about health or the body.
> 4. If the brand wants different plans, edit `FastingProtocol.all` in
>    `Sources/Features/Fasting/FastingProtocol.swift`; everything else reads from that list.
> 5. Set the support email and legal URLs in `Sources/Config/AppConfig.swift` and replace the app icon.
> 6. Colors, spacing, type and motion live only in `Sources/Theme/`. Keep motion without bounce.
> 7. Finish with `scripts/check.sh` passing with no warnings. No TODOs, placeholder text or unused code.

## Ship it

1. Set your team in Signing & Capabilities and the bundle id you registered.
2. In App Store Connect create the app, the two subscriptions and the listing (screenshots, privacy
   policy URL, terms link in the description).
3. Product > Archive in Xcode, then upload. Test the paywall with a Sandbox account before review.
   The app makes no health claims; keep it that way in the listing.

## Folder map

```
project.yml, LeanHours.xcodeproj   XcodeGen spec and the generated project (committed)
Config/                            App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  LeanHoursApp.swift               Entry: model container, AppModel, FastingPreferences, purchases, notifications
  RootView.swift                   Onboarding, paywall, app (crossfade)
  MainView.swift, MainSheet.swift  The timer in a NavigationStack, History and Settings sheets
  Config/                          AppConfig, OnboardingConfig, PaywallConfig and their types
  State/                           AppModel (routing, answers, appearance), Appearance
  Purchases/                       The only code that talks to RevenueCat; mock without a key
  Theme/                           Theme (palette, spacing, type), Motion, NightSky, PrimaryButton, ActionFooter
  Data/                            Fast (SwiftData model), SampleData
  Features/Fasting/                Plans, preferences, stats (Streaks, DayHours, Totals), formatting,
                                   FastActions, Reminders, the notification presenter, FastDraft
  Features/Ring/                   FastingRing and its shapes and layout
  Features/Timer/                  TimerView, the ring centre, facts, plan chips, footer, HoldButton
  Features/Editor/                 FastEditorView (the fast sheet)
  Features/History/                HistoryView, stats, WeekChart, rows, empty state
  Features/Onboarding/             OnboardingView, header, dial, answers, plan build
  Features/Paywall/                PaywallView, CustomPaywall, plan capsules, DashboardPaywall
  Features/Settings/               SettingsView, start-time stepper
  Resources/                       Assets (icon, accent, launch colour), Fonts (Sora), Info.plist
scripts/check.sh                   Type-check for iOS, no simulator
scripts/rebrand.sh                 Name, bundle id, accent
```

## Checks and notes

```bash
scripts/check.sh                 # swiftc type-check of every file for iOS 26; passes with no warnings
xcodegen generate                # only after editing project.yml
```

- Data: one model, `Fast` (plan id, goal hours snapshot, started at, ended at; a nil end is the running
  fast). Streaks count days on which a fast reached its goal and ended. The week chart counts a fast on
  the day it ended, plus the running fast on today.
- Settings (plan, start time, reminder switches) live in `UserDefaults` under `fasting.*`; until changed,
  each comes from the onboarding answers. "Reset data" removes them with every fast.
- Untested: nothing has been run in a simulator or on a device. The Xcode build (RevenueCat package,
  asset catalog, fonts listed under `UIAppFonts`, the `LaunchBackground` launch colour), Liquid Glass
  rendering and tint contrast, notification delivery and the hold gesture feel have not been checked
  on screen.
- The React Native source (`app/`, `src/`, `assets/`, `package.json`) is still in the folder for
  reference; the Swift app does not use it.

### Ideas for version two

Weight log with a target line, water tracking, meal notes, a widget and Live Activity for the running
fast, custom fasting hours.
