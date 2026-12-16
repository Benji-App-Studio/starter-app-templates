# Supple

A native SwiftUI face-yoga app: a 22-step quiz that builds a seven-day personal programme, a soft
paywall with a free trial, then four tabs (Exercise, Today, Statistics, Me). Mira, an illustrated
coach, shows every move. Routines, the skin diary and progress photos stay on the phone in
SwiftData and the app's own folder; there is no account and no network. iOS 26, Swift 6, SwiftUI.

The flow, the order of every step and the screen structure follow an established face-yoga app on
the App Store (FaceYogi, studied from its ScreensDesign replay). The name, colours, type, copy,
coach and all art are this template's own. No brand, logo, face or artwork from the reference is used.

## Features

- **Onboarding** (`Sources/Config/OnboardingConfig.swift`, 22 steps, the paywall is the 23rd):
  welcome; a yes/no; the face with seven area bubbles (any number); goal cards; skin type, make-up
  and lines (one tap moves on); concerns (several, "None of the above" clears the rest); skincare
  routine; name; age (a number field); gender; the page before the camera; the Day 1 photo; a short
  celebration; two fact cards; three profiles (Today, Day 7, Day 21); a carousel of three sample
  stories; three full-screen yes/no pictures; and a "Generating" page whose four lines fill in
  turn. A back arrow on every step (it passes over the celebration and the camera, which only
  make sense going forward) and a progress line on the questions.
- **Paywall** (soft; the X opens the app): sample portraits edge to edge with the page rising
  over them, "Unlock All Features", three
  benefits, two plans side by side (1 Week, and 3 Months with its per-week price and a computed
  "SAVE %"), "No payment now", "Try It Free" with a "3 days free trial" tag, the renewal line, and
  Restore, Terms and Privacy. After a purchase: "Subscribed Successfully".
- **Set-up pages** after the paywall: a notification warm-up (Continue shows the system prompt
  and, when allowed, turns the training reminder on with its default days and time and gives its
  one-time points; "Not now" skips it), then a page that says where your data lives.
- **Exercise tab**: "{name}'s Personal Program" with seven day chips and a paging row of day cards
  (the days that match your focus areas come first), Target Area Exercise, Mira's Courses, Gua Sha
  Massage, Most Popular Program, Skincare Courses, Recommended Activities, Recommended Recipes and
  Beauty Tips, with a "What Is Face Yoga?" banner under the programme.
- **Routine and course pages**: About (opens on tap), Benefits, the moves or the lessons, focus
  areas, and Start Training.
- **Exercise player**: Mira's picture for the move, a 3-2-1 get-ready count, one segment per move,
  the running clock, the name with an info button (steps and benefits), "5 times" or "60 sec" with
  the live rep or seconds, previous, pause/play and next. Back asks "End practising?". At the end:
  "Amazing Job!" with steps, time, points and an optional "how did it feel?", then a dark page
  for each badge the routine earned (the medal, what it was for, the day, Continue and Share).
- **Today tab**: the month and minutes trained this month, a week strip, the day's progress photo
  in a ring, the day's steps, time and points, and the skin diary for that day.
- **Skin diary** (a sheet): skin condition, concerns with Mild / Moderate / Severe each, sleep,
  skincare routine, other factors, a 200-character note and the day's photo. Nothing is stored
  until Save; closing with changes asks first.
- **Progress photos**: taken with the front camera (AVFoundation) or chosen from the photo
  library. Stored as JPEG files in the app's Application Support folder, never uploaded and never
  added to the photo library. The capture screen has its own states for "no camera on this
  device", "access is off" (with Open Settings) and "the camera could not start", and each of them
  still lets you choose a photo.
- **Statistics tab**: Daily Goal (routine, diary, reminder), the progress comparison with a wipe
  slider between your first and latest photo (sample portraits marked "Demonstration" until you
  have two), minutes per face area, and training days, streak, total time and a two-week chart.
- **Me tab**: profile card, points with a daily check-in and a history, recent training, six
  badges, and a menu: What Is Face Yoga?, Membership, Training Goals (goal and focus areas, the
  same pickers as onboarding), Training Reminder (weekdays and a time, as local notifications),
  Rate Us, Support and Help, Feedback and Settings.
- **Settings**: theme, subscription (status, upgrade, restore, manage), terms, privacy, rate,
  contact, version, delete all data (also deletes every stored photo and cancels the reminder);
  in debug builds "Load sample data", a "Camera state" picker that forces each camera state for
  testing on a simulator, and "Reset app".
- Light and dark, Dynamic Type (cards and pickers restack at accessibility sizes), VoiceOver
  labels and Reduce Motion fallbacks.

### Free and PRO

Free keeps the first two days of the programme, the seven target-area courses, the first
activity, the first recipe, every article, the diary, photos and statistics. PRO unlocks the
other five days, Mira's courses, the gua sha course, the popular programmes, the other activities
and recipes. The two free days are fixed by id the first time the week is shown
(`AppModel.freeDayIDs`), so changing the focus areas later reorders the week without unlocking
more. Every entry point asks `AppModel.isLocked(_:)`; a locked tap plays a warning haptic and
calls `AppModel.presentPaywall()`, and `MainView` shows the plans as a sheet.

## What differs from the reference, and why

The app works fully offline: no API, server, account, sync or AI service.

- **Log in, promo code, invitation code, linked e-mail account, invite-a-friend**: dropped (they
  need a server). The profile is a nickname and a bundled avatar.
- **Face scan and "insights about your face condition"**: the reference analyses a selfie. Here
  the same two steps take an optional Day 1 progress photo. Nothing is analysed and no claim is made.
- **Tracking warm-up and the App Tracking Transparency prompt**: this app tracks nothing, so that
  page keeps its place and layout but says the data stays on the phone, with no system prompt.
- **Exercise videos and the 720p/1080p switch**: replaced by illustrated frames with timers.
- **Named experts and their courses**: replaced by courses from our own coach.
- **University citations, user counts and real testimonials**: replaced by neutral facts and
  sample quotes marked "Sample" in `ShowcaseConfig`. Replace them with your own permitted quotes.
- **"12 Weeks" plan**: the App Store has no 12-week period, so the second plan is 3 Months
  (`$rc_three_month`), shown with its per-week price like the reference.
- **Process video from photos, home-screen widget, article like counts, activities feed**: dropped.
- **Recipes and tips** load from the bundle, so there is no "failed to load" state.

## Design

- **Palette** (`Sources/Theme/Theme.swift`): ivory page `#FAF6F1` (dark `#171210`), white cards
  (dark `#221B18`), espresso ink `#2A1F1E`, terracotta accent `#B5533C` (`#E8927A` in dark, set in
  `Config/App.xcconfig`), sage `#4F7A5B` for what is done, gold for points, and five soft tints
  (peach, sage, butter, blush, sky) in `Config/Tint.swift` behind cards and thumbnails.
- **Type**: the system serif (New York) for titles and big numbers, SF Rounded for headlines and
  figures, SF for body text, all scaled with Dynamic Type.
- **Surfaces**: rounded white cards on the ivory page, tinted cards for content, capsule buttons,
  the system tab bar.
- **Art**: Mira in 19 poses, three recipes, three full-screen scenes, six sample portraits, a
  three-profile strip, two article covers, gua sha tools, a high five, a checklist and the app
  icon: 36 illustrations made with Sume (`google/nano-banana-pro`, cut out with `sume/rmbg-1.0`).
  Plus 48 small painted icons (`ic-*` and `badge-*`) for quiz answers, diary chips, paywall
  benefits and the six badge medals, sliced from three Sume sticker sheets. Each option in
  `OnboardingConfig`, `DiaryConfig` and `BadgesConfig` names its icon; the SF Symbol stays as
  the fallback when an option has none.
  The prompts and costs are logged in `../../template-references/faceyogi/gen/prompts.md`. Names
  are listed in `Sources/Config/Art.swift`; replace the files in the asset catalog and keep the names.
- **Motion** (`Sources/Theme/Motion.swift`): one smooth family with no overshoot. Steps rise and
  fade, answers light up before the quiz moves on, Mira breathes in time with each repetition,
  numbers roll, the chart and the rings draw once, and there is one confetti burst for a finished
  routine. Reduce Motion turns movement into fades and stops the loops. Haptics: selection on
  choices, a medium tap when the move changes, success on saves and a finished routine, warning
  on locked taps and deletions.

## Set up in five minutes

1. **Open it.** Double-click `Supple.xcodeproj` (Xcode 26 or later), pick an iPhone simulator,
   press Run. No RevenueCat key is needed: purchases use a built-in mock. Me › Settings ›
   Development has "Load sample data", "Camera state" and "Reset app".
2. **Make it yours.** Fill in `Config/App.xcconfig` (name, bundle id, team, support email, Terms
   and Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Glow Daily" --bundle com.you.glowdaily --accent "#B5533C" --accent-dark "#E8927A" --email you@glowdaily.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 x 1024, no alpha),
   and the camera sentence (`NSCameraUsageDescription`) in `project.yml` if you rename the app.
3. **Connect RevenueCat.** Create the subscriptions in App Store Connect (each with a 3-day free
   trial), a `pro` entitlement and a default offering with `$rc_weekly` and `$rc_three_month`.
   Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste your public iOS key.
4. **Change the words.** Everything a non-coder edits is in `Sources/Config/`: the quiz, paywall
   copy, the exercises (`ExerciseLibrary`), the week (`ProgramConfig`), courses and activities
   (`CatalogConfig`), articles, recipes, diary chips, reminder copy, badges and help topics.
5. **Hand the rest to your AI tool.** "Read README.md and AGENTS.md. Rewrite the copy in
   Sources/Config for <who the app is for>, keeping the step ids, answer keys and plan ids. Finish
   with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the Apple Developer Program and set your team in Signing & Capabilities.
2. Create the app and the subscriptions in App Store Connect with the same bundle id.
3. Product › Archive, then Distribute App.
4. Fill in the listing (Terms URL from `Config/App.xcconfig`), test the paywall with a Sandbox
   tester and submit. Keep the listing free of medical claims and promised results, as the app is,
   and replace every sample quote and portrait with material you have the right to use.

## Folder map

```
project.yml, Supple.xcodeproj      XcodeGen spec and the generated project
Config/                            App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  SuppleApp.swift                  entry: model container, AppModel, purchases
  RootView.swift                   quiz → paywall → set-up pages → app
  MainView.swift                   the four tabs and the paywall sheet
  Config/                          AppConfig, OnboardingConfig and its step types, PaywallConfig,
                                   ExerciseLibrary, ProgramConfig, CatalogConfig, ArticlesConfig,
                                   RecipesConfig, DiaryConfig, RemindersConfig, BadgesConfig,
                                   SupportConfig, ShowcaseConfig, FaceArea, TrainingGoal, Tint, Art
  State/                           AppModel, Profile (read from the answers), AppTab, Appearance
  Data/                            WorkoutSession, DiaryEntry, PointsEvent (SwiftData), Journal
                                   (shared writes), TrainingStats, SampleData
  Camera/                          CameraAccess, CaptureService (AVFoundation), CameraPreview,
                                   SelfieCaptureView and its states, SelfieStore (photo files)
  Reminders/                       local notifications for the training reminder
  Purchases/                       the only code that talks to RevenueCat; mock without a key
  Theme/                           Theme, Motion, buttons, cards, art and icon views
  Features/
    Onboarding/  Paywall/  Setup/  Exercise/  Workout/  Player/  Today/  Diary/
    Statistics/  Explore/  Profile/  Settings/  Shared/
  Resources/                       Assets (art, icon, colours), Info.plist
scripts/check.sh                   type-check every Swift file for iOS
scripts/rebrand.sh                 fills in Config/App.xcconfig
```

Data: `WorkoutSession` (date, routine id and title, moves, seconds, areas, how it felt),
`DiaryEntry` (one per day: skin, concerns with a severity, sleep, routine, other, note, the photo's
file name) and `PointsEvent`. Onboarding answers are stored by step id in `AppModel.answers`;
`Profile` reads `name`, `age`, `goal` and `areas`. The reminder (on, weekdays, time), liked
articles and the avatar are in `UserDefaults` through `AppModel`.

## Checks

```bash
scripts/check.sh                 # type-check of every file for iOS 26; passes with zero warnings
xcodegen generate                # after adding or removing files
```

The front camera cannot be exercised on a simulator. The capture path (`Camera/CaptureService.swift`)
type-checks and builds, and the screen's other states were walked with the debug "Camera state"
picker, but take one real photo on a device before you ship.
