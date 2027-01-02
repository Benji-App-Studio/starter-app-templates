# Ebbly

A native SwiftUI breathing app where you breathe with a small concertina. Its bellows opens while you breathe in, stands still while you
hold, and closes while you breathe out. It sounds for as long as it moves, so you can close your eyes. Each session punches a hole in a
folded card book, and the book plays your week back to you as a small tune. Everything stays on the phone in SwiftData; there is no account.
iOS 26, Swift 6, SwiftUI only, light and dark.

The flow: seven short pages in which you already breathe, a hard paywall with a free trial, then three tabs. All art, sound, copy and
colours were made for this template.

## Features

- **Breathe**: the instrument with one breath on it. Press Start, or pull the bellows open with a finger and let go. Under it: how long
  each part takes, 1, 3, 5 or 10 minutes, six papers for six needs, and three other breaths.
- **Patterns**: 12 breathing patterns and 4 sets, each drawn as a folded strip: up is in, flat is hold, down is out, and a wide fold takes
  longer. Hearts keep favorites on top.
- **Session**: the instrument, one word, a brass stud for each second, and a ticket that gets its holes. Pause, end, and a sheet with sound
  and light. It pauses by itself when you leave the app, when a call comes in and when headphones come out. At the end a punched ticket slides out. Sessions of 30 seconds or more are kept.
- **Sound**: the reeds of the concertina (each kind of breath has its own chord), or a chime, a bell or nothing. Behind it the sea, a soft
  chord or nothing. The words can be spoken, and the phone can tick once a second in your hand.
- **Book**: one page a week. Seven days, six kinds of breath, a hole for each session; the longer the session, the longer the hole. Play
  lets a brass bar run over the page and each hole sounds its note. A tap on a page lists its sessions.
- **One long breath out**: hold a pad as long as you breathe out. The time stands on a brass rule, next to your first one. It is a number of
  seconds, not a score.
- **Reminders**: local notifications, each with its time, its days and its breath.
- **Apple Health**: optional and off at first. It writes mindful minutes and reads nothing.
- Dynamic Type up to a very large size, VoiceOver, Reduce Motion (the bellows stands still and its folds light up instead).

The app makes no health claims. Keep it that way: App Review asks for proof, and so do people.

### The paywall

It is hard: no X, no way past it. Yearly is $49.99 with 7 free days, monthly is $9.99. Both are example prices of the practice purchase.
Set the real ones in App Store Connect.

## Screens

First run → paywall → app, in `RootView` by `AppModel.screen`, and the player on top of the app. Between two of them a bellows of paper
closes over the page and opens on the next one, and the instrument flies to its new place. Tabs: Breathe · Patterns · Book. Settings, the
sound sheet, a week and the long breath are sheets.

The first run (`Sources/Features/FirstRun`), seven pages:

1. Welcome: the instrument breathes by itself.
2. How do you feel right now? It picks the breath for the next page.
3. Try it: one or two breaths with the instrument.
4. What do you want it for? It picks your daily breath and its paper.
5. One long breath out, in seconds. You can skip it.
6. When should we remind you? iOS asks for its permission here.
7. Your breath is ready: how long do you want it?

## Design

- **World**: an instrument maker's room. Walnut, brass, leather, printed paper, thick card with holes.
- **One rule**: the bellows is your breath. Nothing else on the page moves while you breathe.
- **Papers**: waves (calm), stars (sleep), rays (energy), diamonds (focus), leaves (relief), halves (balance). The paper tells the kind of
  breath on the instrument, in the lists and in the book.
- **Type**: SF, and its wide cut for titles and for the one word in a session. All of it scales with Dynamic Type.
- **Surfaces**: rounded cards with a 20 pt margin. No row touches the edge of the screen. The instrument, the strips, the book and the rule
  are drawn in code (`Sources/Theme/Instrument`, `Sources/Features/Shared`); the only picture is the app icon.
- **Motion**: paper folds. Pages fold up and unfold, new paper runs over the bellows, the hole is punched in front of your eyes.

## Set up in five minutes

1. **Open it.** Double-click `Ebbly.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat the
   first time. No key is needed: the paywall uses a built-in practice purchase. Only test builds have it. A release build without a key
   sells nothing, so the app is never given away.
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file (name, bundle id, version, team, support email, Terms and Privacy
   links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#A63A2B" --email you@yourapp.com
   ```
   Text on the accent is white in light and near-black in dark, so keep 4.5:1. Replace the icons in
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024×1024, no text).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create a `pro` entitlement and a default offering with `$rc_annual` and `$rc_monthly` packages. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste your public `appl_` key.
   `PaywallConfig.style = .revenueCat` shows the paywall from its dashboard.
4. **Change the words.**
   - Patterns and sets: `Sources/Catalog/Catalog.swift`. A new pattern is one entry; strip, timing and sound follow from it.
   - First run: one page for each step in `Sources/Features/FirstRun`.
   - Plans: `Sources/Config/PaywallConfig.swift`.
   - Sounds: edit and run `scripts/make-audio.py` (Python and the `afconvert` of macOS, nothing to install).

HealthKit is on under Signing & Capabilities. If you do not want it, remove the capability and the Apple Health card in Settings.

## Folder map

```
project.yml               XcodeGen spec the .xcodeproj was generated from
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
setup/                    for SETUP.md: the tables, the paywall prompt and its pictures
Sources/
  EbblyApp, RootView, MainView   entry, the way between the pages, the three tabs
  Catalog/                patterns, sets, the six kinds, goals
  Session/                the clock of a session: what happens at each second, the player, the sound
  Config/                 AppConfig and the words and plans of the paywall
  State/                  AppModel (which page, what lies on the instrument), Profile (answers and settings)
  Data/                   SwiftData models, the weeks of the book, totals, sample data
  Services/               reminders, Apple Health
  Purchases/              PurchaseService protocol, practice purchase, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, buttons; Instrument/ draws the concertina and its flight
  Features/               FirstRun, Paywall, Breathe, Patterns, Player, Book, Settings, Shared
  Resources/              app icon, colours, sounds, Info.plist
scripts/check.sh          type-check every Swift file for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
scripts/make-audio.py     makes every sound in the app
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app (RevenueCat files are compiled by Xcode, not by this script).
- A session has one clock, `PlayerModel`. The bellows, the word, the studs, the ticket, the sound and the ticks in your hand all read it.
- Settings has **Add sample data** and **Reset app** in test builds.
- Recorded words: put `voice-breathe-in.m4a`, `voice-hold.m4a`, `voice-breathe-out.m4a` and so on in `Sources/Resources/Voice`, and the
  app plays them. Without them the voice of the iPhone reads the words, slowly.
- Left out: sound in the background, a watch app, widgets, sharing.
