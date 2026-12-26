# Lithe

A native SwiftUI stretching app. Noa, a drawn coach, hosts a 15-step chat that picks your starting
level and a program. A soft paywall comes next, with a free trial and a trial timeline. Then come five
tabs: Home, Classes, Programs, Activity and Search. Classes play full screen: Noa does each stretch
in a short loop, while a timer counts each hold, she reads the cues aloud, and haptics mark each
change. Progress photos and milestones stay on the phone. Finished classes can be saved to Apple
Health. Everything is stored in SwiftData; there is no account. iOS 26, Swift 6, SwiftUI only.

### Everything runs on the phone (no API, no server, no account)

- **No log in or account**: your name and answers live on the phone; Profile edits them.
- **No streamed video**: classes use bundled drawings of Noa and one short silent loop for each
  pose, an on-screen timer and spoken cues from `AVSpeechSynthesizer`. There are no downloads and no
  casting.
- **No music**.
- **No friends or community challenges**: the month-long challenge is a local program, 30 Days of
  Splits, tracked on this phone only.
- **One coach**: classes are filtered by Focus (body area), not by trainer.
- **No notification prompt at launch**: Lithe asks only when you turn on a reminder (when you join a
  program, schedule a class or switch reminders on in Settings).
- **Simple props**: each prop names a household stand-in (books for blocks, a belt or towel for a
  strap).
- **No invented statistics in the onboarding**: Noa's lines explain what each answer changes instead.

## Features

- **Onboarding** (15 steps, `Sources/Features/Onboarding`): a welcome page, then a chat. Noa asks
  each question in a bubble after a short typing pause, and your answer appears as a reply on the
  right. Questions: main goal, where to start, how long you have stretched, how flexible you feel,
  your day (desk, on your feet, mixed), how often you exercise, birth date, activities you do (multi
  select), sleep, water and sex. "Building your program" fills a ring and ticks off your answers, then
  names the program Noa picked (and its starting level: from 65, one level gentler). The trial
  timeline is step 15. Back works on every chat step, the
  "n/15" bar shows progress, and a relaunch resumes where you left off with your picks restored.
- **Soft paywall** (`Sources/Features/Paywall`): Noa in your program's pose; "Unlock your Hip
  Mobility program" (the name comes from your answers); yearly with a 7-day trial and a per-week price
  with "Save N%" computed against monthly; monthly; four benefits. Restore, Terms and Privacy sit
  under the pinned button. The X continues free. Every locked class or program opens it as a sheet.
- **Setup**: "Track calories burned?" with sex, units, weight, height and birth date (all
  optional), then Noa's program offer. Joining asks your level and an optional daily reminder, then
  shows "You're in".
- **Home**: the 30 Days of Splits challenge; your program as a strip of day cards that opens on the next
  day; "Help me choose a class" (time, body area, class or program, then Noa's pick); scheduled
  classes; the daily stretch; rows from your answers (desk days, active weeks, each activity); a
  sleep card for short sleepers; a water tip; new classes. Every class card has a heart and a +.
  The + schedules the class with an optional reminder.
- **Classes**: your favorites, then seven categories (Flexibility, Mobility, Splits, Back care, Desk
  breaks, Recovery, Relax and sleep) with "N classes | H hours". Filters: duration, difficulty (1 to 4 bolts),
  props and focus (a class's own focus, or a full-body class with poses for that area), with a live
  "Show N classes" and a badge with the filter count.
- **Class page**: Noa in the main pose, minutes, points and difficulty at your level, props with
  stand-ins, the summary, every pose with its hold, and Start training. "Please read" tips come first
  until you tick "Don't show this again". A card offers Apple Health until it is on.
- **Player** (full screen, dark): an 8-second get-ready, then each pose with Noa moving in it, the name
  and cue, and a countdown ring. A sided pose splits into two halves, with a "switch sides" cue between them. Controls:
  previous, back 15 s, play or pause, ahead 15 s, next. The top bar shows class progress and time
  left. The X offers End and save (when a pose is done), End without saving, or Keep going. The
  screen stays awake, and the class pauses when the app leaves the screen. The finish screen shows
  minutes, points and calories, saves to Apple Health when on, and marks the program day done.
- **Programs**: the challenge, then seven programs with your progress. A program page has "N out of
  M days completed", the day circles (each opens its class), the next classes, progress photos,
  Join or "Continue with day N", and Leave.
- **Activity**: status (Explorer to Master) with points to the next level; Week, Month, Year and
  All totals (classes, minutes, points, streak, calories); the last seven days; recent classes;
  progress photos (camera where there is one, or the photo library); achievements earned
  automatically, plus milestones you report yourself (splits, touching your toes, palms flat, deep
  squat) with a date and an optional photo.
- **Search**: classes by name, body part, muscle or pose, with body areas and the most popular
  classes before you type.
- **Profile** (avatar in every header): name, level, every chat answer, activities, and the body
  stats for calories.
- **Settings** (gear in every header): level, voice cues, class tips; daily reminder and time; Apple
  Health; theme; subscription (status, See Lithe Pro, Restore, Manage); Terms, Privacy, Rate, Contact
  and Version; Delete my data. In debug builds, Development has "Quick timers (5 s holds)", "Load
  sample data" and "Reset app".
- Light and dark mode, Dynamic Type (art hides and dense rows cap at accessibility sizes), VoiceOver
  labels and Reduce Motion fallbacks.

### Free and Pro

Free: seven classes (Daily Stretch, Morning Wake-Up, Hip Opener Basics, Gentle Back Relief,
Quick Desk Break, Post-Gym Cool Down, Bedtime Stretch) and the Full Body Health program built from them, plus favorites, scheduling,
photos and achievements. Pro: the other 21 classes and all other programs, including the 30-day
splits challenge.

### Classes, levels and points

23 poses in `Sources/Data/Catalog/Catalog+Poses.swift`, each with a cue, a body area, muscles and
whether it is sided. 28 classes in `Catalog+Classes.swift` and 8 programs in `Catalog+Programs.swift`.
Your level scales every hold: Beginner 0.8×, Intermediate as written, Advanced 1.25×, rounded to
5 s. One point per minute stretched. Calories use a MET of 2.3 and your weight (or an estimate from
your sex), and are always estimates.

### How the answers are used

The goal drives Help me choose and Profile. Where to start picks the program, and familiarity plus
flexibility set the level. Desk days add desk classes to Home and frequent exercise adds recovery
classes. Activities add rows by body area, short sleep suggests Better Sleep, and water adds a tip.
Sex, birth date and weight feed the calorie estimate.

## Screens

Welcome · Chat (2–13) · Building · Trial timeline · Paywall · Calories · Program offer · Join program ·
Home · Help me choose · Schedule · Classes · Filters · Category list · Class page · Please read ·
Player · Finish · Programs · Program page · Photo viewer · Activity · Report an achievement · Milestone ·
Search · Profile · Activities · Settings

## Design decisions

- **Palette** (`Sources/Theme/Theme.swift`): plum `#7B3F8C` (dark `#C08AD8`, set in
  `Config/App.xcconfig`), a soft plum wash `#F2E7F4`, warm oat page `#F7F3EF` (dark `#140E18`), white
  surfaces (dark `#211926`), aubergine ink `#2B1B33` to match the art's outlines, amber bolts, and a
  green for done. The player is always dark, an aubergine room with a lilac accent.
- **Type**: SF throughout. SF Rounded bold for titles, the timer and stats, with monospaced digits.
- **Surfaces**: white 22 pt cards, chat bubbles, plum-outlined answer pills that fill when picked, art
  on a soft plum stage, one pinned plum button per screen.
- **Art**: Noa (a flat-vector woman with a dark low bun, a plum top and oat leggings) in 25 poses
  and moods, plus the avatar crop and the app icon: 27 images made for this template. Each drawing
  has a transparent background, also inside a gap that the figure closes in (between an arm and
  the waist), because the player shows it on a dark stage. Rings, bars, bolts, day circles and
  confetti are drawn in SwiftUI.
- **Pose loops** (`Sources/Resources/Motion`, `Sources/Components/PoseMotion.swift`): in the player
  Noa does the stretch. Each of the 23 poses has one silent 4-second loop (`<drawing name>.mp4`,
  720 x 720, about 55 KB each, 1.2 MB in all): she eases a little deeper into the pose and comes
  back. The loop plays while the clock runs and stops on pause. Side two of a sided pose shows the
  same loop mirrored. The background of every clip is the stage colour of the player
  (`Theme.Player.stage`), so no edge shows: change the two together. A pose with no file, and
  Reduce Motion, show the drawing. To change a loop, replace the file and keep its name; to add a
  pose, add its file and run `xcodegen generate`.
- **Motion** (`Sources/Theme/Motion.swift`): one `.smooth` family with no overshoot. Chat lines
  type, then rise; pills fill; digits roll; the hold ring fills; Noa moves in each pose. Reduce
  Motion turns movement into fades, stills the typing dots and Noa, and skips the confetti.
- **Haptics**: a selection tick on choices, a light tap in the last three seconds of a hold, a
  medium tap on each new pose, a heavier one on switching sides, and success on finishing, joining
  and Pro.
- **Apple Health** is off by default. Turning it on asks for write access to workouts and active
  energy only (activity type Flexibility); Lithe reads nothing.

## Run it

1. Double-click `Lithe.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. No
   RevenueCat key is needed: purchases use a built-in mock.
2. In Settings › Development, turn on "Quick timers (5 s holds)" to walk a class in a minute or two,
   and use "Load sample data" for three weeks of classes, a program in progress, photos and a
   milestone.
3. Spoken cues need the volume up; the simulator speaks through the Mac. The simulator has no
   camera, so Add a photo opens the photo library there.

## Connect RevenueCat

Create the subscriptions in App Store Connect, a `pro` entitlement and a default offering with
`$rc_annual` (with the 7-day trial) and `$rc_monthly`. Copy `Config/Secrets.example.xcconfig` to
`Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key. Set `PaywallConfig.style` to
`.revenueCat` to use a paywall designed in the RevenueCat dashboard instead of the built-in one.

## Rebrand

Fill in `Config/App.xcconfig` (name, bundle id, team, support email, Terms and Privacy links, accent
colours), or run:

```bash
scripts/rebrand.sh --name "Limber" --bundle com.you.limber --accent "#7B3F8C" --accent-dark "#C08AD8" --email you@limber.app
```

Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024 x 1024, no alpha). Paywall
copy, plans and the trial timeline are in `Sources/Config/PaywallConfig.swift`. Poses, classes and
programs are in `Sources/Data/Catalog/`. Noa's chat lines are in `Sources/State/ChatStep.swift`.

## Ship it

1. Join the Apple Developer Program and set your team in Signing & Capabilities.
2. Create the app and the subscriptions in App Store Connect with the same bundle id. Add the
   HealthKit capability on the App ID.
3. Product › Archive, then Distribute App.
4. Fill in the listing (Terms URL from `Config/App.xcconfig`), test the paywall with a Sandbox tester
   and submit. Keep the listing free of medical claims; calories are estimates.

## Folder map

```
project.yml, Lithe.xcodeproj   XcodeGen spec and the generated project
Config/                        App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  LitheApp.swift               entry: model container, AppModel, purchases
  RootView.swift               chat → paywall → setup → app, paywall sheet
  MainView.swift               the five tabs, profile and settings sheets, toast
  Config/                      AppConfig, PaywallConfig (copy, plans, trial timeline)
  State/                       AppModel (answers, profile, settings), ChatStep, Answers/ (one enum
                               per chat question), ClassLaunch, routes, Appearance, ReminderClock
  Data/Catalog/                poses, classes, programs, categories, body areas, props, levels
  Data/Models/                 ClassSession, ProgressPhoto, ReportedAchievement, ScheduledClass,
                               FavoriteClass (SwiftData), stats, achievements, status levels
  Data/SampleData.swift        debug sample data
  Services/                    Coach (speech), HealthWriter, Reminders, NotificationPermission
  Purchases/                   PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                       colours, spacing, type, motion, buttons, alerts
  Components/                  class cards and rows, pose loops, heart, schedule, toast, avatars, bars,
                               bolts
  Features/                    Onboarding, Paywall, Setup, Home, Classes, Programs, Player,
                               Activity, Search, Profile, Settings
  Resources/                   Assets (Noa's poses, icon), Motion (pose loops), Info.plist
scripts/check.sh               type-check every Swift file for iOS, no simulator
scripts/rebrand.sh             fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the app with zero warnings (RevenueCat files are compiled by Xcode).
- A full `xcodebuild` for the simulator succeeds with zero warnings in the app's own code.
- Not verifiable on the simulator: hearing the spoken cues on a phone, saving to Apple Health on a
  device, the camera, and haptics. They use the system APIs and need a device check before shipping.
