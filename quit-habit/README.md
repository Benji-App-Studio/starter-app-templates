# Clearstreak

A native SwiftUI quit tracker for people leaving a habit behind: smoking, vaping, drinking, or anything
else they name. It keeps a live counter of the time since they stopped, with digits that roll every
second, turns that time into money kept and units not had, marks ten milestones from 12 hours to a year
on a trail that fills with time, and gives them a craving button that walks them through a minute of
slow breathing. A slip resets the counter after a deliberate hold and keeps the run in history instead
of wiping it. The tone is supportive and plain; there are no health or medical claims anywhere in the
copy. iOS 26, Swift 6, SwiftData, RevenueCat.

## Why this niche

People paying to stop something convert on emotion and pay yearly or lifetime up front; the
$9.99 a month and $30–40 a year, with hard paywalls behind a short trial, and a one-person app can
match them because the whole product is a counter, a craving screen and a milestone list. The
template stays substance-agnostic (the same code counts cigarettes, puffs, drinks or "times") and
avoids medical content, which keeps App Store review simple.

| App | Prices (US App Store, Nov 27 2026) | Revenue signal |
|---|---|---|
| I Am Sober | $9.99/mo, $27.49/6 mo, $29.99–39.99/yr; 192K ratings [64] | ~$100K/mo (Adapty) [69]; $200–250K (ScreensDesign) [70] |
| Reframe (alcohol) | $13.99/mo, $79.99/yr, 7-day trial [65] | ~$250K/mo (ScreensDesign) [71] |
| Quitzilla | $5.99/wk, $5.99–7.99/mo, $29.99/yr, $89.99 lifetime, no trial [66] | $100K+/mo (AppGoblin) vs under $5K (ScreensDesign) [72] |
| QUITTR | $9.99–14.99/mo, $19.99–29.99/yr, $49.99 lifetime [67] | $16K–350K/mo (ScreensDesign, conflicting) [73] |
| Smoke Free Plan | $69.99/yr, 7-day trial [68] | smoking-cessation category average ~$116K/mo [74] |

Paywall patterns seen: QUITTR runs a hard paywall with a timed discount and then a 3-day trial;
I Am Sober asks 20 identity questions, then a soft paywall with a 7-day trial and the yearly plan
tagged as the saving [70][73]. Clearstreak keeps the hard paywall from the base and prices the mock
plans at $5.99 a week and $39.99 a year (the yearly card computes and shows the per-week price and
the saving).

Sources: [64] apps.apple.com/us/app/i-am-sober/id672904239 · [65] apps.apple.com/us/app/reframe-drink-less-thrive/id1485756576 ·
[66] apps.apple.com/us/app/quitzilla-quit-tracker/id1533076568 · [67] adapty.io/paywall-library/quittr/ ·
[68] apps.apple.com/app/id6771210594 · [69] adapty.io/paywall-library/i-am-sober/ · [70] screensdesign.com/showcase/i-am-sober ·
[71] screensdesign.com/apps/quitzilla-quit-tracker/ · [72] appgoblin.info/apps/com.despdev.quitzilla ·
[73] screensdesign.com/showcase/quittr-quit-porn-now · [74] screensdesign.com/categories/smoking-cessation-apps/

## Features

- **One-screen onboarding**: what the habit is, how much on a typical day, what it cost per day, then
  "Your counter is set". A counter preview sits at the top waiting at 0; each answer fills in a line of
  what the first 30 days keep, and the plan step runs the counter to 30 days while its ring closes.
- **Hard paywall** with the first four milestones dated from today on the trail, four benefits, weekly
  ($5.99) and yearly ($39.99) plans with the per-week price and "Save NN%" computed, trial wording when
  the store product has a trial, RevenueCat behind it and a mock purchase when no key is set.
- **Counter**: a raised panel with the ring filling toward the next milestone and the time free inside
  it (days, or hours on day one, over a rolling hh:mm:ss); money kept, units not had and cravings
  beaten; the next milestone and the time to it; a raised craving card with "I slipped" under it.
- **Start sheet**: when did you stop? Just now, yesterday, 3 days ago, a week ago, or any day up to ten
  years back with the stepper.
- **Craving** (full screen): name what set it off (optional), breathe for a minute with a circle that
  grows and shrinks (4 s in, 4 s hold, 6 s out, four rounds), then log that it passed, or just log it.
- **Slip**: this run's time, money, units and the milestones it reached, an optional note (200
  characters, counted under the field), and a hold-to-restart button (1.2 s; VoiceOver asks in a
  dialog instead). The run goes to History with the note and a new counter starts; the Counter screen
  then offers Undo for 8 seconds (20 with VoiceOver or Switch Control). "Keep counting" changes nothing.
- **Milestones**: ten markers on a vertical trail that fills with the current run, with reached dates,
  the time to the next marker and a lock on the rest.
- **History**: time free across every attempt, longest run, money kept and units not had in all;
  cravings per day for the last week (Swift Charts), or a short empty state with a way into the
  craving screen when none were logged; every attempt with its dates, totals, the furthest milestone
  it reached and its note; the latest cravings with their trigger and breathing time.
- **Settings**: habit (sheet), units per day and daily spend (a sheet each: type the number or step it
  with − and +, with the allowed range or the problem written under the field; saving also updates the
  live counter), currency (sheet), delete counter data, the base rows (theme, subscription status, restore,
  manage subscription, terms, privacy, rate, contact, version) and, in debug builds, "Load sample data"
  and "Reset app".
- Light and dark designed together, Manrope for figures and headings, SF for body text, SF Symbols,
  everything stored on the device (SwiftData for attempts and cravings, UserDefaults for settings).
- No reminders: the original template shipped without them, and so does this one.

## Screens

| Screen | What is on it |
|---|---|
| Onboarding (5 steps) | Back and a five-marker trail as progress; the counter preview (label, days, small ring, three reserved lines that fill in); the question with large option rows; the pinned button over an empty 44 pt row |
| Paywall | "Your counter is ready", the daily saving from the answers, the first four milestones dated from today, four benefits, two plan rows; the trial or footnote line, the pinned button, Restore, Terms, Privacy |
| Counter | Raised counter panel ("Since …", ring, time free), three figures, next milestone with a gold bar, raised craving card with "I have a craving" and "I slipped" |
| Counter, nothing started | The drawn trail, "Ready when you are", one sentence, "Start my counter" |
| Start sheet | "When did you stop?", four quick picks, a day stepper, "Start my counter" |
| Craving | Trigger list; the breathing circle with the phase, a countdown and "Round 2 of 4" (under Reduce Motion three still rows, in 4, hold 4, out 6, the current one marked and counting down); "Still here. Still free." with "It passed" and "Breathe again" |
| Slip | "A slip, not the end", what restarting keeps, this run on a sunken well (time, money, units, milestones reached), the optional note with its count, hold to restart, keep counting |
| Counter, just restarted | The new counter with "Counter restarted, the last run is in History" and Undo above the tab bar |
| Amount sheet | "On a typical day" or "Daily spend": − / field / +, one line under the field, Save pinned above the keyboard |
| Milestones | "3 of 10 reached", one line, the trail |
| History | Time free in all as the big number, three totals, the week's cravings chart, attempts, recent cravings |
| Settings | Your habit, appearance, subscription, about, data, development (debug) |

Run the app, open Settings and tap "Load sample data" (debug builds) to see every screen populated:
two past attempts, a current one 12 days in and a week of cravings. That is also the quickest way to
take App Store screenshots.

## Design decisions

- **World**: clean air and a trail with milestone markers. Character: steady, encouraging, clear.
- **Palette** (`Sources/Theme/Theme.swift`): background `#F4F7F5`, ink `#12251D`, secondary `#5D6F67`,
  trail green `#0F8A5F` (`ACCENT_LIGHT` in `Config/App.xcconfig`), milestone gold `#C9922E` (and a
  darker `#8F6413` when gold is text). Dark is
  designed, not inverted: `#0E1714` with panels lifted to `#16221E`, a lighter green `#3DAE87` with dark
  ink on it, a warmer gold `#D9A94F`. Green is the run (the ring's arc, the trail's fill, the primary
  button, selection); gold is only ever the next milestone.
- **Type**: Manrope Bold for the counter, figures, prices and headings; Manrope Medium for labels;
  system SF for body and captions. Every Manrope size goes through `Font.custom(_:size:relativeTo:)`, so
  it scales with Dynamic Type. Changing numbers use monospaced digits.
- **Surfaces**: elevation is this app's identity, and it is spent on two things only: the counter panel
  and the craving card. Both are 28 pt panels on a two-layer neutral
  shadow, a tight contact shadow (1 pt) and a soft ambient one (24 pt, 12 pt down), defined once in
  `Theme/Elevation.swift`, the only file that draws a shadow. Everything else is flat on the background:
  the onboarding preview on a plain panel with a hairline, figures without tiles, lists separated by
  hairlines, the slip's run summary on a sunken well.
- **Navigation**: `TabView` with the `Tab` API: Counter, Milestones, History, Settings. Craving is a
  full-screen cover (it needs the whole screen and the person's attention); Slip, Start and the Settings
  pickers are sheets.
- **Signature interaction**: the live counter. One `TimelineView(.periodic(from: startedAt, by: 1))`
  drives the whole Counter screen, aligned to the run's start so it ticks on whole elapsed seconds. The
  days (or hours) and the hh:mm:ss clock are single `Text`s with
  `.contentTransition(.numericText(value:))` and `.animation(Motion.tick, value: wholeSeconds)`, so only
  the digits that change roll; money and units ride the same clock. The ring is a trimmed `Circle`
  whose arc eases to the progress toward the next milestone, with the gold marker at 12 o'clock.
- **The trail**: each milestone row draws its own half-segments above and below its node (a track with
  a fill scaled from the top), so rows grow with Dynamic Type and the line stays continuous. The segment
  toward the next marker fills with the run's progress: the lower half of the last reached row, then the
  upper half of the next row. The same component dates the first four markers on the paywall.
- **Breathing circle**: the app's one ambient motion, alive only while the craving screen is open. A
  one-second task drives the phase; on each phase change the disc eases to its size over that phase's
  length (4 s in, held, 6 s out). Under Reduce Motion nothing moves: three rows (breathe in 4, hold 4,
  breathe out 6) with the current one raised, marked and counting down. A light tap marks each phase
  change so the minute can be followed with eyes closed, and VoiceOver hears the phase once as it changes.
- **Hold to restart**: `onLongPressGesture(minimumDuration: 1.2)` with a fill that tracks the finger at a
  constant pace and drains if the finger lifts early, when the title says "Keep holding to restart" for
  two seconds. VoiceOver and Switch Control cannot hold, so their activation opens a confirmation that
  says what is kept. The restart commits with a warning haptic, and Undo on the Counter screen reopens
  the run (`CounterStore.undoSlip`), moving back any craving logged in the meantime.
- **Onboarding form**: one screen. The header (back and a trail of five markers) and the button never
  move. The counter preview stays at the top with all three of its lines reserved from the first step,
  so answering never shifts the options under the finger. Each question fades in where the last one
  was, rising 12 pt; the old one only fades. The plan step runs the preview from 0 to 30 days with the
  real numbers from the answers while the ring closes (1.2 s), then the button wakes up; under Reduce
  Motion the result shows at once.
- **Paywall form**: the first four milestones on the trail, dated from today, under "Your counter is
  ready". The button sits at exactly the height of the onboarding button: both screens put the same
  `ActionDock` (note above, button, one 44 pt links row) in a bottom safe-area inset; on onboarding the
  links row is reserved and empty.
- **Motion tempo**: steady, one smooth curve family around 0.35 s (`Theme/Motion.swift`): 0.2 s for
  presses and selection, 0.35 s for steps and digit rolls, 0.6 s for the ring and the trail, 1.2 s for
  the plan build. No bounce anywhere; under Reduce Motion movement becomes a crossfade or a jump.
- **Haptics**: selection on choices, a light tap per onboarding step, success when the counter starts,
  a craving is logged, the breathing minute finishes, a restart is undone or the app opens after a purchase,
  warning on a restart.

## Set up in five minutes

1. **Open it.** Double-click `Clearstreak.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase, so onboarding → paywall → app works straight away, and "Reset app" in Settings (debug
   builds) brings it back to the first launch.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   version, Apple team id, support email, Terms and Privacy links, and the light and dark accent. Or run:
   ```bash
   scripts/rebrand.sh --name "Dayzero" --bundle com.you.dayzero --accent "#0F8A5F" --accent-dark "#3DAE87" --email you@dayzero.app
   ```
   Then replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024).
3. **Connect RevenueCat.** In RevenueCat create the `pro` entitlement and a default offering with
   `$rc_weekly` and `$rc_annual` packages attached to your weekly and yearly App Store subscriptions.
   Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key (starts with `appl_`). Set `PaywallConfig.style` to `.revenueCat` if you want the
   paywall designed in the RevenueCat dashboard. A free trial on the yearly product shows up on its own:
   the button reads "Start my 7-day free trial" and the trial line appears above it.
4. **Change the words.** Onboarding questions, paywall copy and plans are in `Sources/Config/`; the
   habit presets (labels, units, starting amounts) in `Sources/Features/Quit/Habit.swift`; the
   milestones in `Sources/Features/Quit/Milestone.swift`. Keep them about time, money and effort.
5. **Hand the rest to your AI tool.** "Read AGENTS.md and ../DESIGN-SWIFT.md. Rebrand this quit tracker
   for <your audience>: adjust the habit presets in Features/Quit, rewrite the copy in Sources/Config
   (keep the question ids habit, amount, spend and the plan ids), keep the onboarding, paywall and
   Settings contracts, and finish with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99 a year).
2. In Xcode select the Clearstreak target → Signing & Capabilities, choose your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id and
   fill in the listing (screenshots, description, privacy policy URL, the two subscriptions).
4. Product → Archive, then Distribute App → App Store Connect.
5. Test the paywall with a Sandbox tester, then submit for review. Apple asks for a terms-of-use link in
   the description of subscription apps; `TERMS_URL` in `Config/App.xcconfig` is the one the app uses. Keep the
   description free of health claims, as the app is.

## Folder map

```
project.yml                     XcodeGen spec the .xcodeproj was generated from
Clearstreak.xcodeproj           open this
Config/                         App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  ClearstreakApp.swift          entry, SwiftData container (Attempt, Craving), environment
  RootView.swift                onboarding → paywall → app, crossfaded
  MainView.swift, AppTab.swift  the four tabs
  Config/                       AppConfig (reads Config/App.xcconfig), OnboardingConfig, PaywallConfig
  State/                        AppModel (routing, answers, entitlement, appearance, profile), Appearance
  Purchases/                    PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                        palette, spacing, type, motion, elevation, the action dock, buttons,
                                option rows, the drawn trail mark
  Data/                         Attempt and Craving (SwiftData)
  Features/
    Quit/                       the logic: habits, profile, currency, durations, savings, milestones,
                                breathing clock, triggers, CounterStore (every write, sample data)
    Counter/                    counter screen, panel, ring, time-free counter, figures, craving card,
                                start sheet, empty state
    Craving/                    trigger list, breathing circle, done message
    Slip/                       slip sheet, run summary, hold to confirm (Undo lives in Counter/)
    Milestones/                 the tab and the trail (rows, rail, segments, nodes)
    History/                    the tab, totals, cravings chart, attempt and craving rows
    Onboarding/                 the one-screen flow, header trail, counter preview, plan details
    Paywall/                    custom paywall, plan rows, links, the RevenueCat dashboard paywall
    Settings/                   settings, habit section, value rows, picker sheets, amount sheet
  Resources/                    Assets (icon, accent), Fonts (Manrope Medium and Bold), Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
```

Data: `Attempt` (started, ended, the units-per-day and cost-per-day snapshot, the slip note) owns its
`Craving`s (time, trigger, breathing seconds) with a cascade delete. The habit, the current rates and the
currency are settings in `UserDefaults` (through `AppModel.profile`), computed from the onboarding answers
until changed and copied onto each attempt when it starts, so past runs keep their own numbers.

## Checks and notes

```bash
scripts/check.sh                 # swiftc type-check for iOS 26, Swift 6, MainActor isolation
scripts/check.sh 2>&1 | grep -c warning:   # prints 0
```

- Nothing in this port was run in a simulator or on a device; it was type-checked with `swiftc` only.
  Untested: the look on real screens, the font registration (`UIAppFonts` lists `Manrope_500Medium.ttf`
  and `Manrope_700Bold.ttf`; the code uses the PostScript names `Manrope-Medium` and `Manrope-Bold`),
  the RevenueCat files (skipped by `check.sh`, compiled by Xcode once the package resolves), haptics,
  and the live tick and breathing timings.
- The pure logic (durations, milestone progress and trail fills, savings, the breathing clock, stepper
  rules) was ported rule for rule from the original template and checked with a small script. One
  deliberate change: "2 hours 0 minutes" now reads "2 hours".
- Onboarding has five steps: welcome, three questions and the plan. The counter needs all three answers
  (habit, amount, spend), so the plan step doubles as the closing step.
- Reduce Motion: digits crossfade instead of rolling, the ring, the trail and the milestone bar jump to
  their value, the breathing circle becomes three still rows that count down, steps and the Undo bar
  crossfade, presses only dim, and the plan step shows its result at once.
- **Polish pass** (Dec 2026):
  - One setup file: `Config/App.xcconfig` holds the name, bundle id, version, build, team, support
    email, links and both accents; `AppConfig` reads them through Info.plist, `Theme.accent` and the
    small-text `accentInk` are worked out from them (`HexColor.mix`), and `scripts/rebrand.sh` (base's,
    unchanged) fills the file in.
  - Paywall: redacted plan rows while prices load (no spinner), "Plans did not load" with Try again, a
    purchase error that says what to check and to tap Restore if charged, a success haptic when the app
    opens after buying, plan rows that put the price under the title at accessibility sizes.
  - Slip and restart: the sheet says what restarting keeps (History, the run's time, money and
    milestones, the totals); an early release says "Keep holding"; VoiceOver confirms in a dialog; Undo
    on the Counter screen for 8 s (20 s with VoiceOver or Switch Control), with focus moved to it.
    History rows show the furthest milestone each run reached.
  - Saves: starting the counter, logging a craving, a restart, Undo and deleting data save at once;
    a failed save rolls back and says so where it happened instead of closing as if it worked.
  - Amounts: typed in a sheet (number pad, decimal pad that accepts "7,5"), − and + keys, the range or
    the problem under the field, Save pinned above the keyboard, keyboard Done, Return on a hardware keyboard saves.
  - VoiceOver: the counter is one element whose value changes at most once a minute (duration, start,
    percent to the next milestone); money kept is read in whole units; the breathing circle reads the
    phase and announces each change once; the week chart has a one-sentence summary; trail dates say
    "Reached …" or "Next, in …".
  - Empty week chart: the breath symbol, one sentence, "I have a craving now".
  - Accessibility text sizes: the next-milestone row, section titles, trail rows, craving rows, preview
    lines, quick picks (one column), primary and hold buttons (two lines) rearrange instead of
    clipping; on onboarding the counter preview scrolls with the question.
  - Contrast: small accent text uses `accentInk` (6:1 on the page); small muted text moved to
    `secondary`; the dark hairline is stronger. Buttons stacked under each other are 8 pt apart.
  - Tokens match base's names (`Theme.Spacing.lg`, `Theme.Radius.card`); shrink factors, press values
    and the breathing circle's rest values moved into `Theme`.
- **Untested after the polish pass**: nothing was built with `xcodebuild` or run. Check on a device: the
  keyboard Done on the slip sheet (a sheet with no navigation stack), the amount sheet with the number
  and decimal pads, the Undo bar above the tab bar and VoiceOver focus landing on it after the slip
  sheet closes, the hold's "Keep holding" title on an early release, the Reduce Motion breathing rows,
  the accessibility-size layouts, the redacted plan rows, the amount field taking focus when its sheet
  opens, and Undo's data path (the run reopens without a flash of the empty Counter state, and a
  craving logged between the restart and Undo survives the delete of the fresh run).
