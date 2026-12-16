# Daymood

A native iPhone self-discovery journal: track how each day feels, write through gratitude, anxiety and
worry with guided prompts, keep a small daily routine, and take reflective tests and quizzes about
personality, love, attachment, focus and more. For people who want to understand themselves a little
better, a few minutes at a time. Everything stays on the device, with a local profile and no account.
Its flow, screens and paywall follow Breeze: Self-Discovery Journey, with its own art (Pip, a peach
seed with a sprout), copy and colours. SwiftUI, iOS 26, Swift 6.

## Why this niche

Mood journals alone earn little: Daylio makes under $10K a month on nine million installs
[[62]](https://appgoblin.info/apps/1194023242). Apps that pair a journal with self-discovery tests and a
routine earn far more: Breeze sells a weekly plan with a free trial and is one of the category's
steady earners, and Finch, the gamified self-care journal, makes about $1M a month
[[58]](https://adapty.io/paywall-library/finch/). Daymood takes Breeze's mix (mood cards, guided
journaling, a routine with a streak, and tests) and sells it the same way: one weekly plan with a
7-day trial behind a soft paywall.

| App | Weekly | Monthly | Yearly | Source |
|---|---|---|---|---|
| Breeze | $8.49 after a 7-day trial | — | — | ScreensDesign recording, Dec 2026 |
| Finch (Finch Plus) | — | $5.99–9.99 | $39.99–69.99 | [16](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748) |
| Daylio | — | $4.99 | $35.99 | [59](https://apps.apple.com/us/app/daylio-journal-mood-tracker/id1194023242) |

## Features

- Breeze's onboarding, step for step, with the account screens folded into a local profile: Create
  your space, Create profile (photo and name), Select your age (one tap moves on), four test cards to
  swipe or thumb up and down, a sample test card ("What is your personality type?"), a notification
  warm-up with Pip pointing at Allow, the free trial guide, and "We'll send a reminder 2 days before
  your free trial ends" with the real date
- A soft trial paywall: Skip and Restore, two Pips, "Try 7 days, then $6.99/week", "No commitment.
  Cancel anytime.", "Secured with the App Store", and "{Name}, Accept Free Trial". Price, period and
  trial come from the store product. Skip opens the app; locked tests bring the paywall back as a sheet
- After a purchase: "Want Us to Remind You When Your Trial Ends?" schedules a real local notification
  two days before the trial ends, then "Great! Notifications Enabled"
- Five tabs: Home, Journal, Tests, Growth, Profile
- Home: notifications, the streak, Your Routine (tasks left, a week of progress rings where tapping a
  day changes the list in place, three tasks, Add Task or See All), a one-time routine tip, Test
  Results tiles and Uplifting Quizzes with "n/m completed", Breathe and Unwind, a check-in card and
  the daily affirmation with a shareable card
- Routine: any day of the week, swipe a task to Skip, Edit or Delete, Add New Task with your own task
  or nine popular picks, and a task sheet with start date, times per day and active days. Journaling,
  mood and test tasks tick themselves when you make that entry; Mindful Breathing opens a guided
  breathing circle; simple tasks are a tap
- Streak: the first activity of a day shows a warm glow with a clay flame and a giant count, then a
  white page with Pip peeking over the week and "{Name}, you've started a streak!"
- Journal: Track Your Mood, Foster Gratitude, Ease Anxiety and Release Worry cards, and a feed by day
  with Edit and Delete. A mood card has the date and time, a note, a five-stop slider with Pip's face,
  feelings (positive and negative, add your own, remove and reorder), sixteen activities and a photo.
  Several cards a day are fine. Guided journals are four prompts with "1 of 4" and arrows
- Stats: average mood by week, month or year, Joy/Down activities, mood distribution, year in pixels
- Tests: a search pill over today's featured hero, Most Popular, Uplifting Quizzes, your picks from
  onboarding and Explore Yourself, and a Continue bar. Eight tests and four quizzes, each with real questions,
  scoring and reflective results: Likert or written answers, resume where you left off, report a
  question by email, share the result as an image or the test as a link, and a one-time rating ask
- Growth: the overwhelm check-in and how far you've come
- Profile and Settings: photo, name and age, your results, tests you liked; colour theme, a
  four-digit passcode (Keychain) that locks the app on launch and return, the daily reminder and its
  hour, restore and manage subscription, feature request and support by email, rate, share, terms,
  privacy, version, delete all data; Load sample data and Reset in debug builds
- SwiftUI, SwiftData, Swift Charts, Swift 6, iOS 26, RevenueCat. No other packages

## Screens

- **Onboarding**: eight equal progress dots in the prompt colours just above one main button, which
  is inset from the edges on a soft halo, over drawn clouds. The trial guide shows three day cards
  over a progress rail; the reminder page a clay bell and the date. Age picks on tap. The test cards tilt as you
  drag, show a thumb as you pass the threshold and fly off; the thumbs do the same. The notification
  page asks iOS for permission and turns on the daily reminder if allowed.
- **Paywall**: as above. Plans that fail to load show a retry instead of a price.
- **Home**: bell (with a badge when there is something new), "Home", the flame and streak count.
  Then the routine on a full-width warm band with a clay sun, the shelves (each title in its own
  colour with an icon), Breathe and Unwind, the check-in card ("Alex, what's been weighing on
  you?" opens the overwhelm check-in) and the affirmation.
- **Routine day**: "Today, December 4, 2026", the week of rings, "n tasks left today", tasks with
  pending first, then skipped, then done (grey, struck through, a check box), swipe Skip, Edit or
  Delete, and an Add Task row. Delete asks in a centred dialog and keeps past progress.
- **Journal**: the Stats pill, the four prompt cards, then day headings with mood cards (face, word,
  time, activities, feelings, note, photo) and guided entries (prompt and answer pairs).
- **Mood card**: close, the date pill (a wheel), then "Your note", Mood (face, Unhappy and Happy
  around a five-stop slider), Feelings, Activities and Photo, with Save card pinned. Feelings and
  activities open as floating cards over a dim; the feelings editor has minus buttons and reordering.
- **Tests**: a card per test with art, title, three lines, minutes and question count, a check when
  done and a lock when not free. The detail page has the art over a white card, the description with
  "Show full description", What you get with badges, the last result, an outlined "Continue to
  question n/N" over Get started, Retake or Unlock with free trial. Questions sit at the top in bold
  with five one-colour rings (large at the ends) or white radio cards, a thick progress track, square
  flag and close, and a round back button from the second question; past two thirds, "You're one
  step closer — don't stop". Confirmations everywhere are centred cards, not action sheets.
- **Result**: the outcome as a first-person line, what it means, a note that it is a reflection and
  not a diagnosis, Share Test Result, Share Link to Test, and the rating card after the first result.

## Design decisions

- **Reference**: Breeze: Self-Discovery Journey (ScreensDesign recording, Dec 2026). The onboarding
  order and copy, the paywall, the five tabs, the routine, streak, journal, stats and test screens
  follow it. Nothing of its brand, mascot, art or test content is used; references stay outside the repo.
- **Palette** (`Theme/Theme.swift`): warm paper `#FBF6F1` with white cards, ink `#2B2230`, coral accent
  `#D9604A` for main actions, plum `#6B4E9B` for selection (chips, answers, the tab bar), and four
  category tints: sun (mood), rose (gratitude), sky (anxiety), sage (worry). Dark: `#17131A` paper,
  `#241E28` cards, coral `#F08A72`, plum `#BBA5E6`. Five mood colours from clay red to green.
- **Type**: Newsreader (bundled, OFL) for titles, statements and quotes; SF for everything else. All
  styles scale with Dynamic Type; the keypad and week strip cap at the largest non-accessibility size.
- **Art** (`Resources/Assets.xcassets`): made on Sume with `google/nano-banana-pro`, cut out with
  `sume/rmbg-1.0`, shipped @2x and @3x: Pip in eight poses and five mood faces from one character
  sheet, twelve test covers, the welcome scene and the app icon. 28 images and 9 cut-outs, $3.82.
  A curation pass added six clay spot pieces (calendar, bell, lightbulb, breathing orb, sun and
  clouds, flame) as single-scale 600 px cut-outs, $0.90.
  The prompt log is kept with the references.
- **Tests** (`Config/Tests/`): one engine for all twelve. A test is data: questions (Likert or
  written options), a scoring rule (bands of the total, the most-chosen category, or four letter
  pairs for the personality type) and outcomes. Results are worded as reflections.
- **Navigation**: `TabView` with the `Tab` API; each tab has its own `NavigationStack`. Mood cards,
  guided journals, breathing and test runs are full-screen covers; the paywall from a locked test is
  a sheet. Root crossfades between onboarding, paywall and app; the passcode lock sits above the app.
- **Motion**: `.smooth` only (`Theme/Motion.swift`). Pages and questions rise 12 pt as they fade in,
  cards fly off on a swipe, toasts drop from the top, chart bars grow once. Reduce Motion turns
  movement into fades. Haptics on answers, swipes, saves, the streak, and passcode errors.
- **Honesty**: mail-based features open Mail with the text filled in and say so when Mail isn't set
  up; nothing claims to be sent from inside the app. The trial reminder is a real notification.

## Set up in five minutes

1. **Open it.** Double-click `Daymood.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase. In Profile › Settings (debug builds), "Load sample data" fills two months of mood cards,
   journals, a routine and results, and "Reset to first launch" starts over.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and the accent (light and dark). Or run:
   ```bash
   scripts/rebrand.sh --name "Innerly" --bundle com.you.innerly --accent "#D9604A" --accent-dark "#F08A72" --email you@innerly.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024).
3. **Connect RevenueCat.** In App Store Connect create one weekly auto-renewable subscription with a
   7-day free introductory offer. In RevenueCat create the `pro` entitlement and a default offering
   with a `$rc_weekly` package. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`
   (git-ignored) and paste your public iOS key. Set `PaywallConfig.style` to `.revenueCat` if you want
   the paywall designed in the dashboard.
4. **Change the words.** Onboarding copy, paywall copy and the plan are in `Sources/Config/`. Mood
   words, feelings and activities are in `MoodConfig`, journal prompts in `JournalConfig`, routine picks
   in `RoutineConfig`, affirmations in `AffirmationConfig`, notification text in `ReminderConfig`. Tests
   are one file each in `Sources/Config/Tests/`; list a new one in `TestCatalog`. Which tests are free
   is `PaywallConfig.freeTests`.
5. **Hand the rest to your AI tool.** Paste this, in the app folder, and fill in the angle brackets:

   > Rebrand this self-discovery journal for `<your lane, e.g. couples / students / new parents>`.
   > Read AGENTS.md and README.md first (and ../DESIGN-SWIFT.md if it exists).
   > 1. Rewrite the copy in `Sources/Config/OnboardingConfig.swift` and `PaywallConfig.swift` for `<lane>`.
   >    Keep the step order and the swipe-test ids, which must exist in `TestCatalog`.
   > 2. Replace or add tests in `Sources/Config/Tests/` for `<lane>`: questions, scoring and reflective
   >    outcomes. Keep results worded as reflections, never diagnoses.
   > 3. Adjust prompts, feelings, activities and routine picks in `Sources/Config/`.
   > 4. Keep Pip, the palette, the tab layout and the motion unless I say otherwise.
   > 5. Finish with `scripts/check.sh` passing and no TODOs, placeholder text or unused code.

## Ship it

1. Put your Apple team id in `APP_TEAM_ID` in `Config/App.xcconfig` (or pick it under Signing &
   Capabilities).
2. In App Store Connect create the app with the same bundle id, the weekly subscription and the
   listing (screenshots, description, privacy policy URL). Apple asks for a terms-of-use link in the
   description for subscription apps; use the same link as `TERMS_URL`.
3. Product › Archive, then upload from the Organizer. Test the paywall with a sandbox tester, then
   submit for review.

## Folder map

```
project.yml                  XcodeGen spec the .xcodeproj was generated from (fonts, launch colour)
Daymood.xcodeproj            open this
Config/                      App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  DaymoodApp.swift           app entry: SwiftData container and the stores
  RootView.swift             onboarding → paywall → app, crossfaded; passcode lock and toasts on top
  Config/                    AppConfig, OnboardingConfig, PaywallConfig, MoodConfig, JournalConfig,
                             RoutineConfig, AffirmationConfig, ReminderConfig and their types
    Tests/                   the test engine (definition, questions, scoring) and twelve tests
  State/                     AppModel (routing, profile, flags, tab), ReminderStore, ProfileStore,
                             FeelingStore, PasscodeStore, ToastCenter, Appearance
  Purchases/                 PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                     Theme (colours, spacing, radii, sizes, type), Motion, buttons, chips, toasts
  Data/                      CheckIn, JournalEntry, RoutineTask, RoutineLog, TestRecord, InboxItem
                             (SwiftData), Mood, JournalKind, RoutineDay, Streak, SampleData, DataReset
  Features/
    Shared/                  WeekStrip, TaskRow, TestCard, TestShelf, ActivitySheet, toasts, mail links
    Onboarding/ Paywall/ Main/
    Home/ Routine/ Journal/ Stats/ Tests/ Growth/ Profile/
  Resources/                 Assets (Pip, faces, covers, app icon), Fonts (Newsreader), Info.plist
scripts/check.sh             type-check every Swift file for iOS, no simulator
scripts/rebrand.sh           fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` passes with no warnings: Swift 6, MainActor default isolation, iOS 26.
- Data: mood cards, guided entries, routine tasks and their day logs, test records (answers saved as
  you go) and notifications live in SwiftData. Profile name, age, liked tests and flags are in
  UserDefaults, the photo is a file in Documents, the passcode is in the Keychain. Delete all data
  clears every one of them and returns to onboarding; the subscription is not touched.
- Free without a subscription: everything except tests and quizzes, of which Personality Type and
  Which Season Are You? stay free.
- Not taken from Breeze: account sign-in (Apple, Google, Facebook, email), the tracking prompt,
  sponsored therapy and specialist cards (replaced by the overwhelm check-in), the relaxing games
  (Flower Chain, Calming Water ASMR; the popular picks offer breathing and simple check-offs
  instead), the one-time "Personal guide" offer, and social follow links. Breeze has 43 tests;
  Daymood ships twelve.
- Simulator QA (iPhone, iOS 26, fresh install): the whole onboarding (profile toast, age
  auto-advance, swiping the test cards and tapping the thumbs, the system notification prompt, the
  trial guide and the reminder date) went through to the paywall. Then Skip, then Home and its routine:
  mood card (slider, feelings chips on and off, save), the first-streak screen, and six breaths that
  tick the task. A locked test brought the paywall back; the mock purchase unlocked it and asked about
  the trial reminder, which was then scheduled. A full test ran to its result, the theme switched to
  Dark, sample data filled Journal, Stats and Growth, and Home and Tests were checked at the largest
  accessibility text size.
