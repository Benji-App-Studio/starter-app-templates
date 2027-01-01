# Daymood

A native iPhone self-discovery journal: track how each day feels, write through gratitude, anxiety and
worry with guided prompts, keep a small daily routine, and take reflective tests and quizzes about
personality, love, attachment, focus and more. For people who want to understand themselves a little
better, a few minutes at a time. Everything stays on the device, with a local profile and no account.
The art (Pip, a peach seed with a sprout), copy and colours were made for this template. SwiftUI,
iOS 26, Swift 6.

## What it sells

Daymood pairs a mood journal with guided journaling, a routine with a streak, and self-discovery
tests. It sells them as one weekly plan with a 7-day trial behind a soft paywall.

## Features

- Onboarding with a local profile instead of an account: Create your space, Create profile (photo and
  name), "How do you feel right now?" (the answer becomes the first mood card), Select your age (one
  tap moves on), four test cards to swipe or thumb up and down, a
  sample test card ("What is your personality type?"), a notification warm-up with Pip pointing at
  Allow, the free trial guide, and "We'll send a reminder 2 days before your free trial ends" with
  the real date. The last two pages show only when the plan has a trial
- A soft trial paywall: Skip and Restore, two Pips, "Try 7 days, then $6.99/week", "No commitment.
  Cancel anytime.", three lines on what it opens and what stays free, "Secured with the App Store", and "{Name}, Accept Free Trial". Price, period and
  trial come from the store product. Skip opens the app; locked tests bring the paywall back as a sheet
- After a purchase: "Want Us to Remind You When Your Trial Ends?" schedules a real local notification
  two days before the trial ends, then "Great! Notifications Enabled"
- Five tabs: Home, Journal, Tests, Growth, Profile
- Home: notifications, the streak, "How are you feeling now?" with five faces (one tap opens the card
  with that mood), Your Routine (tasks left, a week of progress rings where tapping a
  day changes the list in place, three tasks, Add Task or See All), a one-time routine tip, Test
  Results tiles and Uplifting Quizzes with "n/m completed", Breathe and Unwind, a check-in card and
  the daily affirmation with a shareable card
- Routine: any day of the week, swipe a task to Skip, Edit or Delete, Add New Task with your own task
  or nine popular picks, and a task sheet with start date, times per day and active days. Journaling,
  mood and test tasks tick themselves when you make that entry; simple tasks are a tap
- Mindful Breathing: three patterns (Even 4-4, Unwind 4-6, Box 4-4-4-4) for one, two or three minutes,
  on a sea that rises as you breathe in and falls as you breathe out. Pip floats on it, and the sun
  comes up over the session. A count, a light tap on each phase and Pause. It pauses when you leave the app
- Streak: the first activity of a day shows a warm glow with a clay flame and a giant count, then a
  white page where Pip cheers over the week, with a line that fits the length of the streak
- Journal: Track Your Mood, Foster Gratitude, Ease Anxiety and Release Worry cards, and a feed by day
  with Edit and Delete. A mood card has the date and time, a note, a five-stop slider with Pip's face,
  feelings (positive and negative, add your own, remove and reorder), sixteen activities and a photo.
  Several cards a day are fine. Guided journals are four prompts with "1 of 4" and arrows
- Stats: average mood by week, month or year, one plain sentence about the pattern in your cards,
  Joy/Down activities, mood distribution, year in pixels
- Tests: a search pill over today's featured hero, Most Popular, Uplifting Quizzes, your picks from
  onboarding and Explore Yourself, and a Continue bar. Eight tests and four quizzes, each with real questions,
  scoring and reflective results: Likert or written answers, resume where you left off, report a
  question by email, share the result as an image or the test as a link, and a one-time rating ask
- Growth: Pip waters a clay plant that grows with your active days (0, 3, 7, 14 and 30). A missed day
  never takes a leaf away. Below it, how far you've come and the overwhelm check-in
- Profile and Settings: photo, name and age, your results, tests you liked; colour theme, a
  four-digit passcode (Keychain) that locks the app on launch and return, covers it in the app
  switcher, and can be left only by erasing the app's data, the daily reminder and its
  hour, restore and manage subscription, feature request and support by email, rate, share, terms,
  privacy, version, delete all data; Load sample data and Reset in debug builds
- SwiftUI, SwiftData, Swift Charts, Swift 6, iOS 26, RevenueCat. No other packages

## Screens

- **Onboarding**: the welcome picture runs up under the status bar. Equal progress dots in the prompt colours just above one main button, which
  is inset from the edges on a soft halo, over drawn clouds. The trial guide shows three day cards
  over a progress rail; the reminder page a clay bell and the date. Age picks on tap. The test cards tilt as you
  drag, show a thumb as you pass the threshold and fly off; the thumbs do the same. The notification
  page asks iOS for permission and turns on the daily reminder if allowed.
- **Paywall**: as above. Plans that fail to load show a retry instead of a price.
- **Home**: bell (with a badge until you have looked), "Home", the flame and streak count, the five
  faces. Then the routine on a full-width warm band with a clay sun, the shelves (each title in its own
  colour with an icon), Breathe and Unwind, the check-in card ("Alex, what's been weighing on
  you?" opens the overwhelm check-in) and the affirmation.
- **Routine day**: "Today, December 4, 2026", the week of rings, "n tasks left today", tasks with
  pending first, then skipped, then done (grey, struck through, a check box), swipe Skip, Edit or
  Delete, and an Add Task row. Delete asks in a centred dialog and keeps past progress.
- **Journal**: the Stats pill, the four prompt cards, then day headings with mood cards (face, word,
  time, activities, feelings, note, photo) and guided entries (prompt and answer pairs).
- **Mood card**: close, the date pill (a wheel), then Mood (face, Unhappy and Happy around a
  five-stop slider), Feelings, Activities, "Your note" and Photo, with Save card pinned. The note stays
  above the keyboard as it grows; closing a changed card asks first. Feelings and
  activities open as floating cards over a dim; the feelings editor has minus buttons and reordering.
- **Tests**: a card per test with art, title, three lines, minutes and question count, a check when
  done and a lock when not free. The detail page has the art over a white card, the description with
  "Show full description", What you get with badges, the last result, an outlined "Continue to
  question n/N" over Get started, Retake or Unlock with free trial. Questions sit at the top in bold
  with five one-colour rings (large at the ends) or white radio cards, a thick progress track, square
  flag and close, and a round back button from the second question; past two thirds, "Almost
  there, keep going". Closing asks "Stop here?" and keeps the answers. Confirmations everywhere are centred cards, not action sheets.
- **Result**: the outcome as a first-person line, what it means, a note that it is a reflection and
  not a diagnosis, Share Test Result, Share Link to Test, and one rating card after the first result.
  When two outcomes tie, the last answer decides.

## Design decisions

- **Palette** (`Theme/Theme.swift`): warm paper `#FBF6F1` with white cards, ink `#2B2230`, coral accent
  `#D9604A` for main actions, plum `#6B4E9B` for selection (chips, answers, the tab bar), and four
  category tints: sun (mood), rose (gratitude), sky (anxiety), sage (worry). Dark: `#17131A` paper,
  `#241E28` cards, coral `#F08A72`, plum `#BBA5E6`. Five mood colours from clay red to green.
- **Type**: Newsreader (bundled, OFL) for titles, statements and quotes; SF for everything else. All
  styles scale with Dynamic Type. Pages with a pinned button, one-line headers and symbols in a circle
  have an upper limit (`Theme.Size`), so no word is cut.
- **Art** (`Resources/Assets.xcassets`): made for this template and shipped @2x and @3x: Pip in seven
  poses and five mood faces from one character sheet, five plant stages, twelve test covers, the
  welcome scene and the app icon. Six clay spot pieces (calendar, bell, lightbulb, breathing orb, sun and clouds, flame) are
  single-scale 600 px cut-outs.
- **Tests** (`Config/Tests/`): one engine for all twelve. A test is data: questions (Likert or
  written options), a scoring rule (bands of the total, the most-chosen category, or four letter
  pairs for the personality type) and outcomes. Results are worded as reflections.
- **Navigation**: `TabView` with the `Tab` API; each tab has its own `NavigationStack`. Mood cards,
  guided journals, breathing and test runs are full-screen covers; the paywall from a locked test is
  a sheet. Onboarding, paywall and app change behind a rising tide; the passcode lock has its own
  window, above every sheet.
- **Motion**: `.smooth` only (`Theme/Motion.swift`), and new things are uncovered, not faded in. Titles
  write themselves letter by letter, the parts of a page arrive one after another, a face melts into
  the next one while its colour spreads, a card grows into the page it opens and back, a test result
  and the streak open as a circle, and a new plant grows up out of its pot. Everything is SwiftUI
  (`TextRenderer`, `Transition`, `MeshGradient`, `Canvas`), with no Metal and no package. Reduce Motion
  turns all of it into short fades and stills the sea. Haptics on answers, swipes, saves, the streak,
  and passcode errors.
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
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: in App Store Connect create one weekly auto-renewable subscription with a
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

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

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
  RootView.swift             onboarding → paywall → app, behind a tide; toasts on top
  Config/                    AppConfig, OnboardingConfig, PaywallConfig, MoodConfig, JournalConfig,
                             RoutineConfig, BreathingConfig, GrowthConfig, StreakConfig, AffirmationConfig,
                             ReminderConfig and their types
    Tests/                   the test engine (definition, questions, scoring) and twelve tests
  State/                     AppModel (routing, profile, flags, tab), ReminderStore, ProfileStore,
                             FeelingStore, PasscodeStore, PrivacyWindow, ToastCenter, Appearance
  Purchases/                 PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                     Theme (colours, spacing, radii, sizes, type), Motion and the transitions,
                             buttons, chips, toasts
  Data/                      CheckIn, JournalEntry, RoutineTask, RoutineLog, TestRecord, InboxItem
                             (SwiftData), Mood, MoodInsight, JournalKind, RoutineDay, Streak, PlantStage,
                             SampleData, DataReset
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
- Not included: account sign-in (Apple, Google, Facebook, email), a tracking prompt, sponsored
  therapy or specialist cards, relaxing games, a one-time offer and social follow links.
- Simulator QA (iPhone, iOS 26): the whole onboarding to Home, one job of each kind and every screen
  that shows it, the passcode (set, lock over an open card, wrong code, forgot and erase), a paused and
  resumed breathing session, a quiz to its result, sample data in every tab. Dark mode and the largest
  text on the main pages; a small phone (375 x 647) on the onboarding, the paywall, Home and breathing.
  Every transition was recorded and read frame by frame, also with Reduce Motion.
- Not proven: a real iPhone (vibration, sound), VoiceOver by ear, and a real App Store purchase.
