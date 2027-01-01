# Lithe

A native SwiftUI stretching app. Noa, a drawn coach, lives in one room with one mat. The light in her
window follows the hour of the day. She asks eight short questions, does a first stretch with you and
picks a program. Then a class opens in the same room: the lights go down, Noa moves in each pose,
says calmly what to do, and gives you time to get there. Every class weaves a stripe into your own
mat. Progress photos and milestones stay on the phone. Finished classes can be saved to Apple Health.
Everything is stored in SwiftData; there is no account. iOS 26, Swift 6, SwiftUI only.

### Everything runs on the phone (no API, no server, no account)

- **No log in or account**: your name and answers live on the phone; Profile edits them.
- **No streamed video**: classes use bundled drawings of Noa, one short silent loop for each pose and
  61 short voice recordings. There are no downloads and no casting.
- **No music**: your own music plays on, and gets quieter while Noa talks.
- **No friends or community challenges**: the month-long challenge is a local program, 30 Days of
  Splits, tracked on this phone only.
- **One coach**: classes are filtered by Focus (body area), not by trainer.
- **No notification prompt at launch**: Lithe asks only when you turn on a reminder (when you start a
  program, plan a class or switch reminders on in Settings).
- **Simple props**: each prop names a household stand-in (books for blocks, a belt or towel for a
  strap).
- **No invented statistics**: Noa's lines answer what you said, and every number on the screen is yours.

## Features

- **Before the app** (`Sources/Features/Onboarding`): one room that never changes; only the sheet of
  paper in front of it does. A welcome, eight questions (goal, where to start, how long you have
  stretched, how flexible you feel, your day, exercise, activities, sleep), a first stretch of half a
  minute with Noa, and your plan. When you tap an answer, Noa moves into its pose. Back works
  everywhere, a stripe shows how far you are, and a relaunch goes on where you stopped.
- **Your plan**: the mat of your program rolls out, one stripe for each day, with the reasons for it
  (the first class, your level, and what your day adds to Home).
- **Soft paywall** (`Sources/Features/Paywall`): it names what you tapped. Yearly with a 7-day trial
  and monthly, the price you pay in large type, "Save N%" computed from the two prices, the trial as a
  thread with its real dates, and the price of the chosen plan always under the button. Restore, Terms
  and Privacy are below. The X continues free. A purchase that waits for approval says so.
- **Start**: the time you like to stretch, with the light of that hour in the room, or no reminder.
- **Home**: the class for now on the floor in front of Noa, with Start. It is the next day of your
  program, or a class that fits the hour. "Something else" asks three things and picks one. Below:
  your mat, your program, the 30-day challenge, planned classes, rows from your answers (desk days,
  active weeks, each activity) and a sleep card for short sleepers.
- **Classes**: your favorites, then seven categories (Flexibility, Mobility, Splits, Back care, Desk
  breaks, Recovery, Relax and sleep), each with its own thread color. Filters: duration, difficulty
  (1 to 4 bolts), props and focus, with a live "Show N classes".
- **Class page**: Noa in the main pose, minutes, focus and difficulty, props with stand-ins, and every
  pose with its hold at your level. Tap a pose to see her move in it. The heart keeps a class and the
  plus plans it. A card offers Apple Health until it is on.
- **Class** (full screen, always dark): time to settle, then for each pose time to get into it
  ("I'm in position" starts the hold early), a hold with a ring, a turn to the other side, and the next
  pose. "15 seconds longer", previous, pause and next. The top bar weaves your stripe. The X offers End
  and save (after your first pose) or End without saving. The screen stays awake, and the class pauses
  when the app leaves the screen. At the end your new stripe is on your mat.
- **Noa's voice**: calm recordings, one line at a time. The speaker button in a class sets it: Noa
  guides you, Counts only, or Quiet, with its own volume.
- **Programs**: your program first, then seven others. Each is a mat with one stripe for each day: pale
  before, its full color when done. A program page has the days, progress photos, Join or "Continue
  with day N", and Leave.
- **Activity**: your mat with everything you did and a picture of it to share; points to the next size
  of mat; Week, Month, Year and All totals; the last days; recent classes; progress photos (camera
  where there is one, or the photo library); nine achievements, plus milestones you report yourself
  (splits, touching your toes, palms flat, deep squat) with a date and an optional photo.
- **Search**: classes by name, body part, muscle or pose, with body areas and Noa's favorites before
  you type.
- **Profile** (your initial in every header): name, level, every answer, activities, and the body
  stats for calories.
- **Settings** (gear in every header): level, Noa's voice, class tips; daily reminder and time; Apple
  Health; theme; subscription (status, See Lithe Pro, Restore, Manage); Terms, Privacy, Rate, Contact
  and Version; Delete my data. In debug builds, Development has "Quick timers (5 s holds)", "Load
  sample data" and "Reset app".
- **Reminders**: one a day at your time, none on a day you already stretched, and the next one names
  your next class. Each planned class has its own.
- Light and dark mode, Dynamic Type (art gives way to words), VoiceOver labels and a calm version of
  every movement for Reduce Motion.

### Free and Pro

Free: seven classes (Daily Stretch, Morning Wake-Up, Hip Opener Basics, Gentle Back Relief,
Quick Desk Break, Post-Gym Cool Down, Bedtime Stretch) and the Full Body Health program built from them, plus favorites, scheduling,
photos and achievements. Pro: the other 21 classes and all other programs, including the 30-day
splits challenge.

### Classes, levels and points

23 poses in `Sources/Data/Catalog/Catalog+Poses.swift`, each with a cue, a body area, muscles and
whether it is sided. 28 classes in `Catalog+Classes.swift` and 8 programs in `Catalog+Programs.swift`.
Your level scales every hold: Beginner 0.8×, Intermediate as written, Advanced 1.25×, rounded to
5 s. `ClassTimeline` adds 16 s to settle, 12 s to get into each next pose and 5 s to turn. The player,
the minutes on every card and the calories all use that one list. One point per minute stretched. Calories use a MET of 2.3 and your weight (or an estimate from
your sex), and are always estimates.

### How the answers are used

Where to start picks the program, and familiarity plus flexibility set the level. Desk days add desk
classes to Home and frequent exercise adds recovery classes. Activities add rows by body area, and
short sleep suggests Better Sleep. The goal drives "Something else". In Profile you can add water (a
tip on Home), and sex, birth date and weight for the calorie estimate.

## Screens

Welcome · Questions (8) · First stretch · Your plan · Paywall · Start · Home · Something else ·
Plan a class · Classes · Filters · Category · Class page · Before a class · Class · Noa's voice ·
Finish · Programs · Program page · Join · Photo · Activity · New milestone · Milestone · Search ·
Profile · Activities · Settings

## Design decisions

- **One room, one mat**: the room (`Sources/Room`) is the place of the whole app. It has four lights:
  morning, day, evening and night. Pages are paper that lies over its floor. The mat (`Sources/Mat`) is
  the one picture of progress: a class is a stripe, a kind of class is a thread color, a program is a
  mat with a stripe for each day.
- **Palette** (`Sources/Theme/Theme.swift`): plum `#7B3F8C` (dark `#C08AD8`, set in
  `Config/App.xcconfig`), a soft plum wash `#F2E7F4`, warm oat page `#F7F3EF` (dark `#140E18`), white
  surfaces (dark `#211926`), aubergine ink `#2B1B33` to match the art's outlines, amber bolts. The
  threads are in `Sources/Mat/Thread.swift`.
- **Type**: SF throughout. SF Rounded bold for titles, the timer and stats, with monospaced digits.
- **Surfaces**: white 22 pt cards with a 20 pt margin, answer boxes with a plum edge when chosen, one
  plum button for each screen. No row touches the edge of the screen.
- **Art**: Noa (a flat-vector woman with a dark low bun, a plum top and oat leggings) in 25 poses
  and moods on transparent backgrounds, the room in four lights, and the app icon. All of it was made
  for this template. Mats, rings, bars and bolts are drawn in SwiftUI.
- **Pose loops** (`Sources/Resources/Motion`, `Sources/Components/PoseMotion.swift`): each of the 23
  poses has one silent 4-second loop (`<drawing name>.mov`, 3.8 MB in all) with a transparent
  background, so Noa moves in any light. She eases a little deeper into the pose and comes back. Side
  two of a pose shows the same loop mirrored. A pose with no file, and Reduce Motion, show the drawing.
  To add a pose, add its file and run `xcodegen generate`.
- **Voice** (`Sources/Resources/Voice`, `Sources/Services/Coach.swift`): one `noa-<line>.m4a` for each
  `CoachLine` (2 MB in all). A new line replaces the one before it, a line that is too long for its
  moment is left out, and the last three seconds are counted exactly on the second. A pose you add is
  read by the phone's own voice until you record `noa-name-<pose id>` and `noa-cue-<pose id>`.
- **Motion** (`Sources/Theme/Motion.swift`): one `.smooth` family with no overshoot. The room stays
  while paper and Noa move: she glides out on one side and in from the other, words are written, cards
  open from the picture you tapped, and mats roll out. Reduce Motion shows the same steps without
  travel.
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
   milestone. With quick timers Noa has no time for her longer lines; turn them off to hear a class.
3. Noa's voice needs the volume up; the simulator plays it through the Mac. The simulator has no
   camera, so Add a photo opens the photo library there.

## Connect RevenueCat

[SETUP.md](SETUP.md) uses Superwall for the paywall. This is the other way, only if you prefer RevenueCat.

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
programs are in `Sources/Data/Catalog/`. The first questions are in
`Sources/State/OnboardingStep.swift`, with the answers and Noa's replies in `Sources/State/Answers/`.
What she says in a class is in `Sources/Services/CoachLine.swift`: record a line again when you change it.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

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
  RootView.swift               before the app, or the app
  MainView.swift               the five tabs, profile and settings sheets, toast, reminders
  Config/                      AppConfig, PaywallConfig (words, plans, trial thread)
  State/                       AppModel (answers, profile, settings), OnboardingStep, Answers/ (one
                               enum for each question), ClassStart, routes, VoiceLevel
  Data/Catalog/                poses, classes, programs, ClassTimeline, categories, props, levels
  Data/Models/                 ClassSession, ProgressPhoto, ReportedAchievement, ScheduledClass,
                               FavoriteClass (SwiftData), stats, achievements, sizes of mat
  Data/TodayPlan.swift         which class Home offers now
  Data/SampleData.swift        debug sample data
  Room/                        the room, its light, Noa on her mat, pages over the room
  Mat/                         threads, woven stripes, your mat, program mats
  Photos/                      progress photos: camera, library, viewer
  Services/                    Coach and CoachLine (voice), HealthWriter, ReminderPlan, Reminders
  Purchases/                   PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                       colours, spacing, type, motion, buttons, alerts
  Components/                  class cards and rows, pose loops, answer boxes, sheets, toast
  Features/                    Onboarding, Paywall, Home, Classes, Programs, Player, Activity, Search,
                               Profile, Settings
  Resources/                   Assets (Noa, the room, icon), Motion (pose loops), Voice, Info.plist
scripts/check.sh               type-check every Swift file for iOS, no simulator
scripts/rebrand.sh             fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the app with zero warnings (RevenueCat files are compiled by Xcode).
- A full `xcodebuild` for the simulator succeeds with zero warnings in the app's own code.
- Not verifiable on the simulator: music getting quieter under the voice, saving to Apple Health on a
  device, the camera, and haptics. They use the system APIs and need a device check before shipping.
