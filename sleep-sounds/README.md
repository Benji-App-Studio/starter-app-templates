# Nightmix

A native iPhone sleep-sounds app: mix rain, noise and low tones at your own levels, set a timer that
fades the room to silence, save the mixes that work, and keep a simple log of your nights. For anyone
who falls asleep to sound: light sleepers, people in loud flats, parents, shift workers. Everything
runs on the device, with 27 bundled loops and no account. Its flow, screens and paywall follow
BetterSleep, the category's second-largest earner, with its own art, copy and colours. SwiftUI, iOS 26, Swift 6.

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
category. Nightmix uses the category's soft paywall: a 7-day trial on the yearly plan, an X to close,
10 sounds free, and the paywall again whenever a locked sound or mix is tapped.

## Features

- BetterSleep's onboarding, step for step, on a night sky with Dozy the dormouse: welcome, social
  proof, "you today / you in a week", sleep satisfaction (tap to answer), a reinforcement curve, what
  to help with (multi-select with art), hours, sex, age, schedule, a sleep-goal ruler, a fact card,
  three feature pages (a live sound with a working slider, mixes, timer and week) and a loader
- A soft two-page paywall: plans as radio cards (yearly with a 7-day trial and "Best value",
  monthly, weekly, prices per month from the store), then what is included, the trial timeline and
  the price in words; an X on both pages; mock purchase without a key
- Dozy's scripted tour after the paywall (a chat with choices that open a tab), then "How did you
  hear about us?", stored on the device only
- Five tabs: Home, Sounds, Sleep (centre), Insights, Library, with a mini player above the tab bar
- A real mixer: 27 looping sounds, up to 10 at once, each with its own level; the mix keeps playing
  with the screen locked; calls, other apps and unplugged headphones pause it and say so
- A sleep timer on hour and minute wheels with a fade-out (30 s to 3 min, a setting); the night is
  logged when the mix stops
- Favourites (hold a sound), saved mixes, recently played, ratings and a quality score
- Profile (from the avatar): sleep goal, default timer, fade-out, clear data, theme, status, restore,
  manage subscription, terms, privacy, rate, contact, version; Load sample data and Reset in debug

## Screens

- **Onboarding**: the sky, with back and an underlined Skip on top (no progress bar); info pages move on with
  a round white arrow, single answers move on when tapped, multi answers and the ruler with Continue.
  Welcome has Restore and Privacy / Terms under the arrow.
- **Paywall**: page one, a moon badge, "Try 7 days free", three radio plan cards, "Cancel anytime
  during the trial", Continue; page two, moon over the hills, four gold-check benefits, the trial
  timeline, the price line and "Start my 7-day free trial". Restore, Terms and Privacy on both.
- **Tour**: Dozy's bubbles arrive one at a time; "Yes, please" shows the overview, then Sounds,
  Mixes for tonight or Sleep timer opens that tab after the source question.
- **Home**: greeting by time of day, avatar, chips (sleep timer, sleep goal, favourites), "Made for
  tonight" cover carousel, round shelf illustrations that open Sounds filtered.
- **Sounds**: Sounds | Mixes as big text tabs; chips All, My (favourites) and the five shelves; a
  four-column grid of painted tiles, ringed while in the mix, heart and lock badges. Mixes lists the
  ready-made ones and yours.
- **Mixer sheet** (tap the mini player): close chevron, the mix's name and count, "Sounds (n/10)",
  Clear all with Undo, a row per sound (tile with x, name, slider), Add sounds, then Set timer |
  play / pause | Save mix. Save asks for a name; the timer is a wheel sheet.
- **Sleep**: always on the sky. Big clock, "Sleep 8h and wake around …", the timer pill, mixes for
  tonight, a status line and a white Start / Stop pill.
- **Insights**: the date, a seven-night strip, the sleep-quality gauge from your ratings, last night
  waiting for a rating, the week's minutes against your goal.
- **Library**: Favorites / Recently played / Mixes chips, then "Find something you love" cards.

## Design decisions

- **Reference**: BetterSleep (ScreensDesign recording, Dec 2026). Flow, question types, the paywall's
  two pages, the tab bar with Sleep in the centre and the mini player follow it. Nothing of its
  brand, art, mascot or copy is used; references stay outside the repo.
- **Palette** (`Theme/Theme.swift`): the night pages are a fixed sky, `#0D0B2B` into `#3B2675`, white
  text, cards at 7 % white with a 16 % edge, and the moon `#F2C46B` for kickers, checks and badges.
  The tabs follow the person's theme (dark by default): night `#0B0A1A`, surface `#16142B`, ink
  `#ECEAF7`, accent lavender `#8A7CFF` (light: `#F4F2FB`, white, `#14122A`, `#5B4BD6`), sound tiles on
  sand `#EFE6DA` / `#2A2547` so the painted icons read in both.
- **Type**: SF Pro Rounded bold for the night pages and big titles (`Typeface.hero`, `greeting`),
  rounded semibold for card titles, regular body, monospaced digits for times and prices. All text
  styles scale with Dynamic Type; grids drop to two columns at accessibility sizes.
- **Art** (`Resources/Assets.xcassets`): made on Sume with `google/nano-banana-pro`, cut out with
  Sume's background remover, shipped @2x and @3x: Dozy (a lilac dormouse in a teal nightcap) in five
  poses from one character sheet plus Dozy reading by lamplight, 27 sound icons in one painted style,
  three night skies, three scene covers (meadow, rainy window, campfire) and four sleep-quality faces
  cut from one sheet. 40 images and 33 cut-outs, about $5.86. The prompt log is kept with the
  references.
- **Sounds**: all 27 loops are synthesized by `scripts/make-sounds.sh` with ffmpeg (24 s, mono AAC,
  3 s crossfade), so there is nothing to license. Ten are free: rain, rain on the roof, stream, ocean, wind,
  white, pink and brown noise, fan and the low drone.
- **Navigation**: `TabView` with the `Tab` API and `tabViewBottomAccessory` for the mini player. The
  mixer, Profile and timer are sheets; the paywall from a locked sound is a full-screen cover. Root
  crossfades between onboarding, paywall, tour and app; screens change `AppModel` and never navigate.
- **Motion**: `.smooth` and `.spring(bounce: 0)` only (`Theme/Motion.swift`). New pages rise 12 pt as
  they fade in; the reinforcement curve and loader ring draw over 2.4 s; chat bubbles arrive 0.7 s
  apart. Reduce Motion turns movement into fades and skips the drawing. Haptics on answers, plan
  choice, play, a sound added, a timer set, a rating.
- **Honesty**: the social-proof quotes and loader figures are labelled placeholders you edit in
  `OnboardingConfig`; the loader shows facts about the app (27 sounds, 10 per mix), not outcome claims.

## Set up in five minutes

1. **Open it.** Double-click `Nightmix.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase. In Profile (the avatar on Home; debug builds) "Load sample data" fills saved mixes, nights and favourites, and "Reset app" goes
   back to the first launch. Sound on the simulator plays through the Mac; to hear the mix keep going
   with the screen locked, run on a phone.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and accent colours (the night pages keep their own sky). Or run:
   ```bash
   scripts/rebrand.sh --name "Lullr" --bundle com.yourname.lullr --accent "#5B4BD6" --accent-dark "#8A7CFF" --email you@lullr.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024).
3. **Connect RevenueCat.** In App Store Connect create three auto-renewable subscriptions (weekly,
   monthly and yearly) in one group, and give the yearly one a 7-day free introductory offer, which is what the
   paywall shows. In RevenueCat create the `pro` entitlement and a default offering with `$rc_annual`,
   `$rc_monthly` and `$rc_weekly` packages attached to those products. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key. Set `PaywallConfig.style` to
   `.revenueCat` if you want the paywall designed in the RevenueCat dashboard. Test purchases on a
   device with a sandbox account or with a StoreKit configuration.
4. **Change the words.** Onboarding questions, paywall copy and plans are in `Sources/Config/`; the
   sounds (names, shelves, which are free) are in `Sources/Data/SoundLibrary.swift`, the ready-made
   mixes in `Sources/Data/MixLibrary.swift`.
5. **Hand the rest to your AI tool.** Paste this, in the app folder, and fill in the angle brackets:

   > Rebrand this sleep-sounds app for `<your lane, e.g. baby sleep / focus noise / tinnitus>`.
   > Read AGENTS.md and README.md first (and ../DESIGN-SWIFT.md if it exists).
   > 1. Rewrite the copy in `Sources/Config/OnboardingConfig.swift` for `<lane>` listeners. Keep the step
   >    order and kinds and the question ids `goals`, `hours` and `schedule`; if you change option ids,
   >    change them in `Sources/Features/Mixer/NightPlanner.swift` too, which builds the first mix.
   > 2. Rewrite `Sources/Config/PaywallConfig.swift` (headlines, four benefits). Keep the plan ids,
   >    package ids and the trial that matches the store product.
   > 3. Adjust `Sources/Data/SoundLibrary.swift` and `MixLibrary.swift` and the loops in
   >    `Sources/Resources/Sounds/` for `<lane>`. Each loop is a seamless mono AAC named after its
   >    `SoundID` raw value with an `icon-<raw value>` image; `scripts/make-sounds.sh` regenerates them.
   > 4. Keep the night sky, Dozy, the tab layout, the mixer in `Sources/Features/Mixer/` and the motion
   >    unless I say otherwise.
   > 5. Finish with `scripts/check.sh` passing and no TODOs, placeholder text or unused code.

## Ship it

1. Put your Apple team id in `APP_TEAM_ID` in `Config/App.xcconfig` (or pick it under Signing &
   Capabilities). Background audio is already declared
   (`UIBackgroundModes` `audio` in `project.yml`), so the mix keeps playing with the screen off.
2. In App Store Connect create the app with the same bundle id, the three subscriptions and the
   listing (screenshots, description, privacy policy URL). Apple asks for a terms-of-use link in the
   description for subscription apps; use the same link as `TERMS_URL` in `Config/App.xcconfig`.
3. Product › Archive, then upload from the Organizer. Test the paywall with a sandbox tester, then
   submit for review.

## Folder map

```
project.yml                  XcodeGen spec the .xcodeproj was generated from (background audio, launch colour)
Nightmix.xcodeproj           open this
Config/                      App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  NightmixApp.swift          app entry: SwiftData container, AppModel, PurchaseStore, Mixer
  RootView.swift             onboarding → paywall → tour → app, crossfaded
  MainView.swift             five tabs, the mini player, the mixer / profile / paywall sheets
  Config/                    AppConfig, OnboardingConfig (steps, quotes, stats, tour, source question),
                             PaywallConfig (copy, benefits, three plans) and their types
  State/                     AppModel (routing, answers, goal, favourites, timer, fade, theme, tab, sheets)
  Purchases/                 PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                     Theme (colours, sky, spacing, radii, sizes, type), Motion, button styles, alerts
  Data/                      SoundID, Sound, SoundCategory, SoundLibrary, CuratedMix, MixLibrary, MixSound,
                             Rating, SavedMix and NightSession (SwiftData), NightCalendar, SampleData
  Features/
    Shared/                  NightBackdrop, RoundArrowButton, SoundIcon, MixCover, MixRow, Chip,
                             SectionHeader, AvatarButton, PrimaryButton, ScreenTitle
    Onboarding/              OnboardingView and one view per page kind (questions, ruler, loader…)
    Paywall/                 PaywallView, CustomPaywall, PlanRow, BenefitRow, TrialTimeline, footer
    Tour/                    TourView, ChatBubble, TourButton
    Player/                  Playback (what a tap does), MiniPlayer, MixerSheet, MixerRow, DurationSheet
    Mixer/                   Mixer (AVFoundation engine), NightPlanner, NightFormat, SaveMixSheet, notices
    Home/ Sounds/ Sleep/ Insights/ Library/   the five tabs
    Settings/                SettingsView (shown as Profile) and its rows
  Resources/                 Assets (Dozy, icons, skies, app icon), Sounds (27 .m4a loops), Info.plist
scripts/check.sh             type-check every Swift file for iOS, no simulator
scripts/rebrand.sh           fills in Config/App.xcconfig from the command line
scripts/make-sounds.sh       regenerate the 27 loops with ffmpeg
```

## Checks and notes

- `scripts/check.sh` passes with no warnings: Swift 6, MainActor default isolation, iOS 26.
- Data: `SavedMix` (name, sounds with levels as JSON, timer) and `NightSession` (start, end, timer,
  sounds, rating). A stretch under one minute is not logged. Favourites and answers are in UserDefaults.
- The sleep timer runs on wall-clock time; a night is saved before the players stop, so a timer that
  ends with the screen off still logs it. Calls and other apps hold the mix and carry the same night on.
- The current mix (sounds, levels, title, timer) is kept in UserDefaults, so the app reopens on it
  after a relaunch. Profile → Reset app forgets it and the next run seeds the plan from the answers.
- Not taken from BetterSleep: notification and tracking prompts, email capture, meditations, stories,
  music, the sleep recorder and alarms (Nightmix has none of these features). Home has no search bar,
  there are no Music or Meditations tabs, and the centre tab is the system tab bar's, not a raised
  circle. A mix holds up to 10 sounds (BetterSleep allows more). Load sample data replaces saved
  mixes and nights.
- Art gaps: "Cabin by the fire" uses the aurora sky as its cover and "Deep rest" shares the hills
  image with paywall page two; both want their own scene. At the largest text size the Library's
  Favorites / Recently played chips run past the right edge (they scroll sideways), and the system
  Reset confirmation wraps narrowly.
- QA on an iPhone 17 Pro simulator (iOS 27 runtime, iOS 26 target), light and dark, default and the
  largest accessibility text size: onboarding (Back, Skip, single and multi answers, the ruler, the
  loader), both paywall pages, purchase and the X, the tour and its start choices, every tab empty
  and with sample data, the mixer sheet, saving and deleting mixes, the sleep timer and fade, rating a
  night, Profile and Reset, and a relaunch keeping the theme, favourites and the last mix. Taps were
  taken from the accessibility tree.
