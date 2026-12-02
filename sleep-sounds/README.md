# Nightmix

A native iPhone sleep-sounds app: mix rain, noise and low tones at your own levels, set a timer that
fades the room to silence, save the mixes that work, and keep a simple log of your nights. For anyone
who falls asleep to sound: light sleepers, people in loud flats, parents, shift workers. Everything
runs on the device, with eight bundled loops and no account. SwiftUI, iOS 26, Swift 6.

## Why this niche

Sleep sounds are the richest wellness category after calorie counting: Calm takes about $940K a
week [2] and BetterSleep about $500K a month [3], with the white-noise category averaging $301K a
month per app [4]. Two apps take most of it, so a new entrant wins on a lane (baby sleep, focus
noise, tinnitus, a particular culture or language) with a tight mixer at $39.99 a year, the low end
of the category's yearly range.

| App | Price (US App Store, Nov 27 2026) | Paywall |
|---|---|---|
| Calm | $14.99–16.99/mo, $69.99–79.99/yr; $69.99 sleep-only tier | Soft, 7-day trial after the quiz |
| BetterSleep | $11.99–99.99 IAPs, Individual/Duo/Family | "Start your free trial tonight", library behind a 7-day trial, 6–8 sounds free |
| Hatch Sleep | #25 Top Free Health & Fitness | Hardware companion |
| Category pattern | $9.99–14.99/mo, $39.99–69.99/yr | Soft, 7-day trial after a quiz |

Sources: [1] research/NICHES.md §7 in the templates repo, [2] Sensor Tower Q4 2025 Health &
Fitness revenue, [3] Adapty paywall library (BetterSleep, Oct 2026), [4] ScreensDesign white-noise
category. Nightmix keeps the hard paywall from the starter contract; the trial copy on it matches
the category's 7-day pattern.

## Features

- One-screen onboarding: what you want help with, which sounds relax you, how long you take to fall
  asleep, then "Your night", the first mix and timer computed from the answers
- Hard paywall (no close) with tonight's mix as the hero, weekly and yearly plans, the per-week price
  and saving computed from the store prices, a trial timeline, and a mock purchase when no key is set
- A real mixer: each sound is a looping `AVAudioPlayer` with its own level, set by holding and
  dragging its disc or by a plain slider; the mix keeps playing with the screen locked and in silent mode
- Interruptions handled: a call, an alarm or another app pauses the mix and it carries on by itself
  when iOS allows it; headphones unplugged pause it; the screen says which and what to do
- A sleep timer on wall-clock time with a fade-out over its last stretch (30 s to 3 min, a setting);
  when it ends the mix falls silent and the night is logged
- Saved mixes: name one (empty and repeated names are explained under the field), start the same
  night again with one tap
- Nights: the last seven nights on the clock (when each night played, lit in its sounds' hues),
  three numbers, every night with a one-tap "how was the night" rating
- Settings: default sleep timer, fade-out length, clear data, Theme, Status, Restore purchases, Manage
  subscription, Terms, Privacy, Rate, Contact, Version; in debug builds Load sample data and Reset app

## Screens

- **Onboarding** (one screen, five steps). The mesh fills the screen. Back on the left and the moon
  phase on the right are the header; the button is pinned at the bottom. Steps: a welcome with three
  lines on what the app does; three questions with a line under each answer and one quiet line
  with the mix and timer your answers so far would give tonight; "Your night" with the
  timer as a big figure, one line per answer on how it shaped the mix, each sound with its level, and
  the timer.
- **Paywall**. While prices load the plan capsules show as redacted placeholders of the same shape;
  if the App Store cannot be reached, "Plans did not load" with Try again takes their place. The mesh in the colours of your mix with "Tonight", the mix's name and how it ends over
  it; the headline and the trial line; four things that are included; the two plans as glass
  capsules (yearly first, "Best value", the saving); the trial dates (today, the reminder, the first
  charge). Pinned: the button, the terms in one line, Restore purchases, Terms, Privacy.
- **Mix**. "Tonight" and the mix's name with a save button; the timer figure in the middle of the
  mesh (the countdown while playing, "All night" without a timer, otherwise the minutes it will play)
  and under it **tonight's band**: the mix's hues as a band of light across the night, its end
  tapering over the fade-out, the start and "Silent by 11:49 PM" printed under it, and while the
  timer runs a dot at how far the night has got with the played part dimmed (no timer: the band runs
  to the edge, "Until you stop it"). Figure and band together open the timer. Then timer, play and
  clear, with one line under them when there is something to say (Undo after a clear, why the mix
  paused, or why it could not start); the eight sounds as discs in two rows; a slider per sound in
  the mix; one line on how to use them. An empty mix keeps the band's track and times, and where the
  sliders go is a dashed slot, "Start from your night", with the onboarding plan's tile, sounds and
  timer, one tap from loading it.
- **Timer sheet**. The dial (5 to 120 minutes, a click every five), quick picks (Off, 15, 30, 45,
  60, 90 min) and one button that says what will happen ("Fade out after 45 minutes"). The same sheet
  sets the default timer from Settings.
- **Save sheet**. Cancel, what is in the mix and its timer, a labelled name field filled with the
  mix's name (numbered if that name is taken) and selected so typing replaces it, the reason under
  it when the name is empty or already used, and Save riding above the keyboard.
- **Saved**. An expanded light title. While tonight's mix is not saved, the first row is a dashed
  slot, "Save tonight's mix", with its tile, sounds and timer; it opens the save sheet. Each saved
  mix has a **tile of its own light** (a still mesh of its hues with its levels as ink bars), its
  name, sounds and timer, and a play button; tap to play it on the mixer (tap the playing one to
  pause); hold to delete. Empty with nothing on the mixer: a "Build a mix to keep" slot and one line
  on what a saved mix does.
- **Nights**. Nights this week, average night, share of rated nights you woke up rested; then
  "When you listened": **the week on the clock**, a column per night with the hours down the left
  (at least 10 PM to 1 AM, growing to fit, 6 PM to 6 AM at most), each stretch of listening drawn
  from its start to its end and lit top to bottom in its sounds' hues, a dashed accent line at your
  usual start (the middle start of the week, from two nights), and tonight, until it plays, a dashed
  outline of the planned night (from now in the evening, otherwise from the usual start, for the
  mixer's timer); one caption says what the dashed marks are. Then every night with its sounds, how
  long it played with a bar in its hues against the longest night listed, and Rough / Okay / Rested
  until it is rated; hold to remove. Empty, the screen keeps its shape: dashes in the figures, the
  chart's frame with tonight outlined, and an "Open tonight's mix" slot under it.
- **Settings**. The expanded title, then "A mix you start now": the band again, from now with your
  plan's hues, the default timer and the fade-out, so changing either row redraws it. Sections with
  expanded light titles and rows on the page between hairlines, each with a symbol column: Nights
  (default timer, fade-out, clear, in the danger colour with a confirm), Appearance (theme menu),
  Subscription (status, restore, manage), About (terms, privacy, rate, contact, version; rows that
  leave the app carry a small arrow), and Development in debug builds. No grouped system form.

## Design decisions

- **World**: a dark bedroom where sound is coloured light. Character: soft, slow, enveloping. Dark is
  the default appearance (`AppModel.appearance` starts at `.dark`); light is the daytime version of the
  same room, designed with its own values, not an inversion.
- **Palette** (`Theme/Theme.swift`): night `#0B0A1A`, surface `#16142B`, raised `#201D3A`, ink
  `#ECEAF7`, muted `#8C88A8`, accent lavender `#8A7CFF` (light: `#F4F2FB`, white, `#ECE9F8`,
  `#14122A`, `#6F6B8A`, `#5B4BD6`). Each sound owns a hue (rain `#6D8CFF`, ocean `#4FC3C7`, brown
  noise `#C98A5A` and so on in `Data/SoundLibrary.swift`); the hues only appear in the mesh, the discs,
  the level bars and the plan rows. The accent is kept for play, selection and the timer arc.
- **Type**: system SF Pro. Screen and section titles in SF Pro **expanded** light (`Typeface.masthead`
  at 34 pt through `@ScaledMetric`, `Typeface.section`): wide, airy letters, the room's slow voice.
  Ultralight for the big figures (countdown, timer, dial), light for onboarding questions and the
  paywall title, regular for body, medium for labels. Figures use monospaced digits and scale with
  Dynamic Type through `@ScaledMetric`, shrinking rather than wrapping.
- **Surfaces**: almost no containers. Sounds are soft discs filled at low opacity with their hue;
  lists and Settings are rows on the page with hairlines; the Nights numbers sit on the page, not in
  cards. Colour lives in content drawn from the mix: the band, the mix tiles, the night columns and
  the length bars all use the sounds' own hues. Empty places are dashed slots that are the action
  (`SlotRow`), never a centred placeholder.
  Onboarding answers sit on a half see-through scrim so they read over the mesh. The only glass is the
  paywall's plan capsules.
- **Navigation**: `TabView` with the `Tab` API: Mix, Saved, Nights, Settings. Playing a saved mix
  switches to Mix through an enum selection in `AppModel`. The timer and save are sheets. Root moves
  between onboarding, paywall and app by crossfade only.
- **Signature**: the mesh. `Features/Shared/NightMesh.swift` draws a 3×3 `MeshGradient` from the first
  three hues in the mix: the top row shaded deep for the header, the middle row carrying the hues,
  the bottom row the page colour so the mesh melts into the screen. A `TimelineView` drifts the edge
  and centre points on slow sines (28 s cycle, 24 fps); when the mix changes, the colours blend from
  where they are to the new palette over 1.4 s on the same clock (`MeshPalette` resolves and mixes
  them). Under Reduce Motion the timeline is paused, the points stand still and a change is a plain
  crossfade. It is the app's only ambient loop.
- **Tonight's band** (`Shared/NightBand.swift`, laid out by `NightSpan`): the night as coloured light
  on the clock. The same band appears under the timer, in Settings, and its idea runs through Nights
  (stretches lit in their hues). It redraws once a minute from a `TimelineView(.everyMinute)` (a
  clock, not an animation) and once a second from the mixer's countdown while playing.
- **Sound discs**: tap toggles; hold for 0.18 s, then drag up or down to set the level on the
  three-quarter arc, with a selection tick every 5% and the percentage replacing the name while you
  drag (`SoundDisc.swift`: a `LongPressGesture` sequenced before a `DragGesture`, exclusive before a
  `TapGesture`, with the live level in `@GestureState`). The gesture is never the only way: every sound
  in the mix has a slider under the grid (`SoundLevels`), kept in step with the disc, and VoiceOver
  swipes up and down on the disc.
- **Timer dial**: a 300° ring with the gap at the bottom, ticks every five minutes, longer every 15;
  the drag converts the finger's angle to minutes (`DialGeometry`), with a haptic per step.
- **Onboarding form**: the whole screen is the mesh, and each answer recolours it before you press
  Continue, and a quiet line names the mix and timer, so every answer shows what it does. The moon in the header waxes from new to full as
  the progress. Questions fade out in place and the next fades in rising 12 pt; the header and button
  never move. "Your night" holds the button for 1.2 s while the levels rise from zero to the plan's
  real values.
- **Paywall form**: the mesh as the hero with tonight's mix named, then plans as glass capsules.
- **Motion tempo**: slow. One ease-in-out family in `Theme/Motion.swift`: 0.8 s between root screens,
  0.65 s for steps and readouts, 1.4 s for the mesh's colours, 0.22 s for press feedback. No bounce,
  no staggered entrances. Numbers that change roll with `numericText`. Haptics on commits: a sound
  added, play, a level step, a timer set, a mix saved.

## Set up in five minutes

1. **Open it.** Double-click `Nightmix.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase. In Settings (debug builds) "Load sample data" fills Saved and Nights, and "Reset app" goes
   back to the first launch. Sound on the simulator plays through the Mac; to hear the mix keep going
   with the screen locked, run on a phone.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and accent colours (the mesh's resting
   violet follows the accent). Or run:
   ```bash
   scripts/rebrand.sh --name "Lullr" --bundle com.yourname.lullr --accent "#5B4BD6" --accent-dark "#8A7CFF" --email you@lullr.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024).
3. **Connect RevenueCat.** In App Store Connect create two auto-renewable subscriptions (weekly and
   yearly) in one group, and give the yearly one a 7-day free introductory offer, which is what the
   paywall shows. In RevenueCat create the `pro` entitlement and a default offering with `$rc_weekly`
   and `$rc_annual` packages attached to those products. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key. Set `PaywallConfig.style` to
   `.revenueCat` if you want the paywall designed in the RevenueCat dashboard. Test purchases on a
   device with a sandbox account or with a StoreKit configuration.
4. **Change the words.** Onboarding questions, paywall copy and plans are in `Sources/Config/`; the
   sounds (names, symbols, hues) are in `Sources/Data/SoundLibrary.swift`.
5. **Hand the rest to your AI tool.** Paste this, in the app folder, and fill in the angle brackets:

   > Rebrand this sleep-sounds app for `<your lane, e.g. baby sleep / focus noise / tinnitus>`.
   > Read AGENTS.md and README.md first (and ../DESIGN-SWIFT.md if it exists).
   > 1. Rewrite the copy in `Sources/Config/OnboardingConfig.swift` for `<lane>` listeners. Keep the five
   >    steps and the question ids `goal`, `sounds` and `fallAsleepTime`; if you change option ids, change
   >    them in `Sources/Features/Mixer/NightPlanner.swift` too, which turns the answers into the first mix.
   > 2. Rewrite `Sources/Config/PaywallConfig.swift` (headline, subheadline, four benefits). Keep the plan
   >    ids, package ids and the trial that matches the store product.
   > 3. Adjust the library in `Sources/Data/SoundLibrary.swift` (names, SF Symbols, hues) and the loops in
   >    `Sources/Resources/Sounds/` for `<lane>`. Every file must be a seamless mono AAC loop named after
   >    its `SoundID` raw value; `scripts/make-sounds.sh Sources/Resources/Sounds` regenerates the bundled
   >    ones with ffmpeg.
   > 4. Keep the palette, the system type, the mesh, the mixer in `Sources/Features/Mixer/` and the slow
   >    motion unless I say otherwise.
   > 5. Finish with `scripts/check.sh` passing and no TODOs, placeholder text or unused code.

## Ship it

1. Put your Apple team id in `APP_TEAM_ID` in `Config/App.xcconfig` (or pick it under Signing &
   Capabilities). Background audio is already declared
   (`UIBackgroundModes` `audio` in `project.yml`), so the mix keeps playing with the screen off.
2. In App Store Connect create the app with the same bundle id, the two subscriptions and the
   listing (screenshots, description, privacy policy URL). Apple asks for a terms-of-use link in the
   description for subscription apps; use the same link as `TERMS_URL` in `Config/App.xcconfig`.
3. Product › Archive, then upload from the Organizer. Test the paywall with a sandbox tester, then
   submit for review.

## Folder map

```
project.yml                  XcodeGen spec the .xcodeproj was generated from (background audio, launch colour)
Nightmix.xcodeproj           open this
Config/                      App.xcconfig (the one setup file: name, bundle id, team, links, accent),
                             Secrets.example.xcconfig (RevenueCat key)
Sources/
  NightmixApp.swift          app entry: SwiftData container, AppModel, PurchaseStore, Mixer
  RootView.swift             onboarding → paywall → app, crossfaded
  MainView.swift             the four tabs
  Config/                    AppConfig (reads Config/App.xcconfig), OnboardingConfig, PaywallConfig and
                             their types: copy a non-coder edits
  State/                     AppModel (routing, answers, default timer, fade-out, appearance, tab)
  Purchases/                 PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                     Theme (colours, spacing, radii, sizes, type), Motion, PressStyle, alerts
  Data/                      SoundID, Sound, SoundLibrary, MixSound, Rating, SavedMix and NightSession
                             (SwiftData), SampleData (debug)
  Features/
    Shared/                  NightMesh, MeshDrift, MeshPalette, NightBand, NightSpan, MixTile, LevelBars,
                             SlotRow, PrimaryButton, ScreenTitle
    Onboarding/              OnboardingView, header with the moon, step, answers, "Your night"
    Paywall/                 PaywallView, CustomPaywall, TonightHero, PlanCapsule, PlansUnavailable,
                             TrialTimeline, footer
    Mixer/                   Mixer (AVFoundation engine), Mixer+Span, NightPlanner, NightFormat, MixView,
                             TimerReadout, TonightBand, SoundDisc, SoundLevels, MixNotice, TimerDial,
                             TimerSheet, SaveMixSheet
    Saved/                   SavedView, SavedMixRow
    Nights/                  NightsView, NightCalendar, NightWindow, WeekStats, NightsChart (SkyRange,
                             HourAxis, SkyGrid, NightColumn), NightRow, NightLengthBar, RatingPicker
    Settings/                SettingsView, DefaultNightPreview, SettingsSection, SettingsLine,
                             SettingsValue, OutboundMark
  Resources/                 Assets (icon, accent, launch colour), Sounds (eight .m4a loops), Info.plist
scripts/check.sh             type-check every Swift file for iOS, no simulator
scripts/rebrand.sh           fills in Config/App.xcconfig from the command line
scripts/make-sounds.sh       regenerate the eight loops with ffmpeg
```

## Checks and notes

- `scripts/check.sh` passes: every Swift file type-checks for iOS 26 with Swift 6 strict concurrency and
  MainActor default isolation. RevenueCat files are compiled by Xcode, not by this script.
- The plan, the time formats, the dial geometry and the mix names were checked against the original
  template's cases in a small macOS script (wind-down levels, white noise for blocking noise, no timer
  for staying asleep, countdowns, "Rain, Ocean + 2 more").
- Untested: nothing was run in a simulator or on a device, and no full `xcodebuild` was done. Not seen
  yet: the mesh's look and drift, the colour blend, the sound-disc gesture inside the scroll view (hold
  then drag versus scroll), the dial drag (and whether it ever competes with the sheet's swipe to
  dismiss), audio playback, background audio and the fade-out, the
  interruption handling, the glass capsules, and both themes at large Dynamic Type sizes.
- Data: `SavedMix` (name, sounds with levels as JSON, timer) and `NightSession` (start, end, timer,
  sounds, rating). A stretch under one minute is not logged. The newest 60 nights are listed.
- The sleep timer runs on wall-clock time, so it still ends correctly if the app was suspended. A
  night is saved before the players stop, so a timer that ends with the screen off still logs it.
- A call, an alarm or another app *holds* the mix: the players pause, the night so far is saved, the
  timer keeps its wall-clock end, and the readout and the line under play say so. When the
  interruption ends with iOS's "should resume" the same night carries on (the saved night is
  extended, not duplicated); otherwise play carries it on. If the timer ran out meanwhile, or the hold
  lasted over 30 minutes (`Mixer.holdLimit`), the night ended there: play starts a new one and a late
  "resume" from iOS is ignored. Unplugging headphones pauses the same way.
- The eight loops are synthesized by `scripts/make-sounds.sh` (24 s, mono AAC, about 200 KB each),
  so there is no licence to clear.

### "Make it interesting" pass (Dec 2)

- Direction: each screen got one object from the room's light. Mix: tonight's band under the
  figure. Saved: a tile of each mix's own light. Nights: the week on the clock, nights lit in their
  sounds. Settings: the default night drawn as the band. Titles in SF Pro expanded light.
- Empty states keep the screen's shape and make the empty place the action (dashed `SlotRow`s);
  `EmptyNightView`, `QuietWeek` and `CrescentShape` are gone.
- Settings left the grouped `Form` for rows on the page; every row and confirm is kept.
- Not seen yet: everything above in the simulator, in both themes and at large text. In particular
  the band's look over the mesh, the pale hues (wind, white noise) on the light background, the chart
  labels at accessibility sizes, the menu picker inside the custom row, and how the hard top scroll
  edge looks on Saved, Nights and Settings.

### Polish pass (Dec 2)

- Setup: `Config/App.xcconfig` is the one setup file (name, bundle id, version, team, support email,
  Terms, Privacy, both accents); `Theme.accent` and the mesh's resting violet derive from it;
  `scripts/rebrand.sh` is base's.
- Paywall: redacted plan capsules while prices load, "Plans did not load" with Try again, Restore shows
  its own progress instead of spinning the purchase button, and the trial timeline no longer promises a
  reminder the app does not send. At the largest text sizes the capsules become panels, the terms move
  into the page and the links stack.
- Mixer: a slider per sound in the mix as the plain alternative to hold-and-drag; Clear has Undo; held
  and failed playback are shown under play and in the readout; the bookmark fills once the mix is saved.
- Save sheet: scrolls, keyboard dismisses interactively, Save rides above the keyboard, a visible label
  and Cancel, the prefilled name is selected and numbered if taken, empty and repeated names are
  explained under the field, a failed save is rolled back and said in place.
- Nights: "—" instead of a fake "1 min" average when the week is empty, a quiet-week state in place of
  an empty chart, a VoiceOver summary of the chart, stats stack at the largest text sizes, the rating
  choices go one per line when they no longer fit.
- Errors: deleting a mix, removing a night and rating a night say so when the save fails, and roll back.
- VoiceOver: Delete and Remove night are named actions (not only the long-press menu); the sound discs
  say how to add, remove and change the level; placeholders like "—" are spoken as words.
- Dynamic Type: the sound grid goes to two columns, the timer picks to two, the primary button can take
  two lines; icon glyphs in fixed discs stop growing at the first accessibility size.
- Reduce Motion: the disc no longer lifts while a level is dragged, and the plan's level bars fade in
  instead of growing.
- Tokens: stroke widths, tint shares, press scale and opacity, tick lengths and readout proportions
  live in `Theme`; no stray literals in views.
- Haptics: added on the purchase or restore that opens the app; removed from each onboarding Continue
  (answers already tick). Deliberately none when the sleep timer ends, so it cannot wake anyone.
- Needs a device: the interruption and resume flow (a real call, another app's audio, unplugging
  headphones), the slider versus scroll feel, the keyboard and text selection in the save sheet, the
  redacted capsules over glass, whether VoiceOver still reaches each bar of the chart under its
  summary, and the layouts at accessibility text sizes. The mesh's resting violet is now derived from
  the accent, so at the default accents it is a shade less saturated in dark mode than before.

