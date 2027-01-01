# Recallo — flashcards with spaced repetition (native SwiftUI)

A flashcards app that schedules every card with SM-2 spaced repetition, entirely on the phone. People
write their own cards (or import a CSV), add ready-made decks from a bundled library we wrote, and study
with "Not quite / Got it" grading. No account, no server, no AI, no sync. Native iOS only (SwiftUI,
iOS 26, Swift 6, SwiftData), with its own look and art.

## Features

- **Onboarding, 13 pages** (11 when the goal isn't a language), built as a stack of cards: goal, language,
  level, cards a day, a first card written right on the paper (own picture if they like), starter boxes that
  are really added, three habit cards that change real settings, the gaps between reviews taken from the
  scheduler itself, the forgetting curve (Ebbinghaus, 1885), privacy, the reminder with the real prompt, and
  a packing page
- **Soft paywall** after onboarding: close, Restore, Monthly, Yearly with a 3-day trial (preselected) and
  Lifetime, always in sight. The same paywall opens as a sheet from every lock, with a headline and an order
  of benefits that fit the reason
- **Home**: today's cards in a fan with the daily goal, decks as printed boxes on shelves with the ready
  cards standing out of them, folders, change the order, an archive, a create menu (deck, folder, CSV)
- **Deck**: four learning algorithms (Fast review, General, Language, Medical), search, sort, filter, a
  picture on either side of a card, an optional reverse card, move, freeze, start again and delete
- **Study**: turn the card, then tap or swipe Not quite / Got it with the real next gap on each button;
  type short answers, undo, on-device speech, edit, move and freeze on the way; a finish page with the day
  the cards come back and a tear-off calendar for the streak, with a picture to share
- **Library**: fifteen starter decks of 20 cards (six languages, World capitals, US state capitals, Flags,
  Periodic table, Human body, Inside the cell, Space, Math formulas, Exam words), search across cards, and a
  look through every deck before it is added
- **Activity**: day streak, daily goal, what comes back in the next seven days, month calendar
- **Deck settings**: algorithm, shuffle, speech languages and autoplay, card styles, fonts, text size and
  alignment with a live preview, import/export CSV, rename, cover, move, duplicate (with or without
  progress), reset progress, archive, delete
- **Settings**: Premium card, appearance, haptics, reminders that name the number of cards and stay quiet on
  days with none, daily goal, offline help center, privacy, terms, feedback mail, rate, restore, manage
  subscription, version, delete all data; Load sample data and Reset in debug builds

### Free and Pro

Free: up to 5 decks and 2 folders, six starter decks and the language
chosen in the onboarding, the Fast and General presets, the Classic
card style. Pro: unlimited decks and folders, every starter deck, Language and Medical presets, all card
styles and fonts, speech autoplay. Limits live in `Sources/Config/ProLimits.swift`.

## Set up in five minutes

1. **Open it.** Double-click `Recallo.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   No key is needed: the paywall uses a built-in mock purchase.
2. **Make it yours.** Edit `Config/App.xcconfig` (name, bundle id, team, email, links, accent), or run
   `scripts/rebrand.sh --name "Your App" --bundle com.you.app --accent "#6C4CF1" --email you@app.com`.
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create the `pro` entitlement and a default offering with `$rc_monthly`,
   `$rc_annual` and `$rc_lifetime`. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`
   and paste your public iOS key.
4. **Change the words.** Onboarding choices, paywall copy and plans are in `Sources/Config/`; starter decks
   are in `Sources/Library/StarterDecks.swift`.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Folder map

```
Sources/
  RecalloApp.swift, RootView.swift   entry; onboarding → paywall → app behind dealt cards
  Config/        AppConfig, OnboardingConfig, PaywallConfig, ProLimits
  State/         AppModel (preferences, routing), Router (tab, Home path, study, paywall requests)
  Scheduling/    SM-2: Algorithm presets, SchedulerParams, Scheduler (pure, date injected)
  Data/          SwiftData models: Deck, Folder, Card, ReviewLog; CardContent, DeckCover, TodayPlan,
                 Forecast, Streak, SampleData
  Library/       bundled starter decks
  Services/      Speaker (AVSpeechSynthesizer), Reminders, CardPicture, CSV import/export
  Components/    DeckBox and Shelf, card faces, flip card, the dealt-cards cover, toasts, status bar
  Features/      Main (tabs), Onboarding, Paywall, Home, Deck, Study, Activity, Library, Settings
  Purchases/     PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/         colors, spacing, type, motion tokens, haptics
scripts/check.sh            type-check every Swift file, no simulator
scripts/test-scheduler.sh   build and run the SM-2 and CSV checks on the Mac
```

## Checks and notes

- `scripts/check.sh` type-checks the app with 0 warnings; `scripts/test-scheduler.sh` runs 35 checks:
  intervals, lapses, ease floor, caps and labels against fixed dates, and the CSV reader against awkward
  files.
- Clay-style art made for this template: icon, box, archive, bell, flame, help, lock, stack, rainbow and the
  printed deck covers.
- Motion is a deck of cards (`Theme/Motion.swift`): dealt, lifted, turned and squared up, with no bounce.
  Under Reduce Motion every movement is a short fade. Haptics follow the in-app Haptic feedback switch.
- All pages scroll when they must: they hold at the largest text size and on a 4.7-inch phone.
