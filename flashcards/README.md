# Recallo — flashcards with spaced repetition (native SwiftUI)

A flashcards app that schedules every card with SM-2 spaced repetition, entirely on the phone. People
write their own cards (or import a CSV), add ready-made decks from a bundled library we wrote, and study
with "Not quite / Got it" grading. No account, no server, no AI, no sync. Native iOS only (SwiftUI,
iOS 26, Swift 6, SwiftData), built screen by screen on the flow of a top flashcards app, in our own look
and art.

## Features

- **Onboarding, 19 steps** (16 when the goal isn't languages): splash, welcome, goal, languages, level,
  focus, "here to help", make your first card from a word, pick starter decks (really added), a pace
  calculator, three memory-habit questions, a repetition curve taken from the scheduler itself, the
  forgetting curve (Ebbinghaus, 1885), privacy, a notification warm-up before the real prompt, and a
  personalizing loader
- **Soft paywall** after onboarding: close, Restore, Monthly, Annual with a 3-day trial (preselected) and
  Lifetime; the same paywall opens as a sheet from every Pro lock
- **Home**: streak flame, folders and decks with reorder, swipe to add cards, export, archive or delete,
  move between folders, an archive, a folder tour, a create menu (new deck, new folder, import CSV)
- **Deck**: cards for today with Not studied / Learning / Mastered, four algorithm presets (Fast review,
  General, Language, Medical), search, sort, filter, per-card edit, move, freeze and delete, add cards with
  an optional reverse card and a flipping preview
- **Study**: tap to reveal, type-the-answer mode, undo, on-device speech, edit/move/freeze from the
  session, the next gap shown under each answer, a completion screen and a daily streak celebration with a
  shareable image
- **Library**: nine starter decks (Spanish, French, German, Italian, Portuguese, Japanese hiragana, World
  capitals, Periodic table, Human body; 180 cards), search across cards, categories, tap-through preview
  with speech
- **Activity**: day streak, longest streak, month calendar, daily goal ring
- **Deck settings**: algorithm, shuffle, speech languages and autoplay, card styles, fonts, text size and
  alignment with a live preview, import/export CSV, rename, move, duplicate (with or without progress),
  reset progress, archive, delete
- **Settings**: Premium card, appearance, haptics, daily reminder and time, daily goal, offline help center,
  privacy, terms, feedback mail, rate, restore, manage subscription, version, delete all data; Load sample
  data and Reset in debug builds

### Free and Pro

Free: up to 5 decks and 2 folders, the four free starter decks, the Fast and General presets, the Classic
card style. Pro: unlimited decks and folders, every starter deck, Language and Medical presets, all card
styles and fonts, speech autoplay. Limits live in `Sources/Config/ProLimits.swift`.

## Set up in five minutes

1. **Open it.** Double-click `Recallo.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   No key is needed: the paywall uses a built-in mock purchase.
2. **Make it yours.** Edit `Config/App.xcconfig` (name, bundle id, team, email, links, accent), or run
   `scripts/rebrand.sh --name "Your App" --bundle com.you.app --accent "#6C4CF1" --email you@app.com`.
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with `$rc_monthly`,
   `$rc_annual` and `$rc_lifetime`. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`
   and paste your public iOS key.
4. **Change the words.** Onboarding choices, paywall copy and plans are in `Sources/Config/`; starter decks
   are in `Sources/Library/StarterDecks.swift`.

## Folder map

```
Sources/
  RecalloApp.swift, RootView.swift, MainView.swift   entry, onboarding → paywall → tabs
  Config/        AppConfig, OnboardingConfig, PaywallConfig, ProLimits
  State/         AppModel (preferences, routing), Router (tab, Home path, Pro sheet)
  Scheduling/    SM-2: Algorithm presets, SchedulerParams, Scheduler (pure, date injected)
  Data/          SwiftData models: Deck, Folder, Card, ReviewLog; Streak; SampleData
  Library/       bundled starter decks
  Services/      Speaker (AVSpeechSynthesizer), Reminders, CSV import/export
  Components/    flashcard faces, flip card, toasts, deck icons, status bar
  Features/      Onboarding, Paywall, Home, Deck, Study, Activity, Library, Settings
  Purchases/     PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/         colors, spacing, type, motion tokens, haptics
scripts/check.sh            type-check every Swift file, no simulator
scripts/test-scheduler.sh   build and run the SM-2 checks on the Mac
```

## Checks and notes

- `scripts/check.sh` type-checks the app with 0 warnings; `scripts/test-scheduler.sh` runs 17 scheduler
  checks against fixed dates (intervals, lapses, ease floor, caps, labels).
- Art is original Sume clay illustration (Nano Banana Pro plus background removal): icon, mark, welcome,
  help, rainbow, suitcase, nine UI objects and nine deck covers.
- Motion uses one curve family with no bounce (`Theme/Motion.swift`); flips and slides crossfade under
  Reduce Motion. Haptics follow the in-app Haptic feedback switch.
