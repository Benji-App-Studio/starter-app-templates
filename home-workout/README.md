# Rally

A native SwiftUI home-workout app: seven-minute bodyweight circuits with a drawn workout partner,
Juno or Remy, who demonstrates every move and talks you through it out loud. A 14-step onboarding
builds a four-week plan, a soft paywall offers a free trial, then four tabs: Today, Plans, Progress
and Settings. Streak hearts forgive a missed day. Finished workouts can be saved to Apple Health.
Everything stays on the phone in SwiftData; there is no account. iOS 26, Swift 6, SwiftUI only.

The name, colours, copy, characters and all art were made for this template.

### Works offline (no API, no server, no account)

- **No account or community**: one local "What should Juno call you?" step (it names your partner)
  takes the place of a sign-up, and there are no friends, clubs, challenges or leaderboards.
- **No sync** across devices or the web: history lives in SwiftData on the phone.
- **No filmed videos**: each move has bundled art (a still, and in the player a short silent loop of
  the partner doing the move). The partner's voice is bundled too, as short recordings. Nothing is
  streamed.

## Features

- **Onboarding** (14 steps, `Sources/Features/Onboarding`): a four-page welcome ("Welcome to Rally",
  one Get started button and the terms line under it), where the partners do the moves; goal as one red card of three rows (lose
  weight, get strong, get fit); partner (Juno and Remy side by side, the chosen
  one larger and waving, with a "Hear Juno" button that plays the voice); fitness level on a slider,
  with the partner doing a harder move at each level and three check lines for
  what the level means; limitations as three native switches (wrist pain, no jumping, knee pain)
  with a live count of swapped moves; workout days as weekday chips in a 4 + 3 layout; reminder time
  on a native wheel; a notification warm-up before the system prompt. Then the paywall (step 9) and
  All plans (10), name (11), "Building your plan" with a ring filling around the calendar badge
  while your own answers tick off (12), an optional Apple Health switch (13) and "Your plan is
  ready, Sam" with a summary card (goal, workouts, days a week) and your next four workout days
  (14). A back chevron and a short centred progress bar on every step after the welcome.
- **Soft paywall** (`Sources/Features/Paywall`): a red arc hero with the partner cheering, "Your
  Everyday Fit is ready" (the plan your goal picked) and four benefits; yearly (7-day trial,
  per-week price, the weekly price for a year struck through, a "Save N%" tag on the card edge) and
  weekly cards with a radio; "See all plans" opens a sheet of filled plan cards. A "Not sure yet? Try
  it free" switch flips between the plans. The switch, the CTA and the links (See all plans,
  Restore, Terms, Privacy) stay pinned; at accessibility sizes only the button stays pinned. The X continues free. Every lock in
  the app opens it as a sheet.
- **Today**: a red header with "Today", the streak and this month's hearts, the plan and week, and a
  week strip (today in a white capsule, dots on workout days, checks on done days). Today's workout
  card overlaps the header: icon, name and status, the summary with minutes and rounds, how many
  moves were swapped, Start workout (or Go again), every move with the partner's pose (a tap opens
  its form tip), and a link to the rounds and workout details. Plan progress with Pro, or an upsell
  card on the free tier.
- **Player** (full screen, `Sources/Features/Player`): it opens holding on the first move (blue,
  "First up", the name and its form tip) and nothing counts until you tap Start. Start counts you in
  (5 seconds before the first move, "3, 2, 1, go" spoken) and the screen turns red while the move
  runs. By default it then runs as a continuous interval timer: each rest counts down and rolls into
  the next move with a spoken 3, 2, 1. Turning off "Start moves on their own" in Settings makes it
  wait instead: after each rest it holds on the next move ("Ready? 2 of 12") until you tap Start,
  and Start can end a rest early. Pause, or a tap on the partner, stops the clock and the voice;
  Resume counts a move back in from 3. Restart and skip (a
  skipped move is not counted) sit either side of the main button, which always says what it will
  do: Start, Resume or Pause. A panel at the bottom shows what is next and an info button with the
  move in motion, its form tip and the swap reason. A tap on the panel, or a pull up, opens the list
  of all moves by round, marked Done, Now or Next up; a tap on a move goes there and waits for Start.
  The X asks before ending. Juno and Remy each have a recorded voice: the
  first move on opening, "3, 2, 1, go", a form tip, "switch sides" at half time of a side move, the
  last three seconds, "rest" and the coming move, the round change and the finish. One line is said
  at a time: a count never waits behind a sentence, and a line with too little time is left out. The
  speaker button opens the voice sheet (Full coaching, Counts only, Off, and the volume) while the
  workout runs; a workout's page and Settings open the same sheet. The idle timer stays off and the
  player pauses when the app leaves the screen. The finish screen shows "Workout complete", the
  partner jumping for joy, minutes moving, moves and estimated calories, any new award, and the
  streak with hearts, with confetti. Share sends a picture of the workout.
- **Plans**: three four-week plans (Burn, Strength, Everyday Fit), yours first, the workouts you made,
  and all six bundled ones. "Make your own workout" takes a name, moves from a list of all 22 by part
  of the body, and their order; its page has a menu to edit or delete it. A workout opens its detail: Start (or Unlock), Partner, Rounds and Voice tiles (Rounds opens a
  sheet of one to three rounds with minutes, two and three locked on the free tier), and the move
  list with swaps named and an info button per move. The times beside "Moves" open a sheet to set
  your own move (20 to 90 s) and rest (10 to 60 s) for every workout.
- **Progress**: titled sections with a line under each. Streak (a flame badge, the streak, best
  streak and hearts; an info button explains the rule), awards (the newest four, and the next one with
  its progress; "See all awards" shows all 12, each with its date and a card to share), this month's calendar (done, workout day,
  missed), stats for All time, 30 days or 7 days as four badge tiles (workouts, minutes, active days,
  calories), and the history with swipe to delete. An empty state when there is nothing yet.
- **Settings**: name, partner, goal, level, move and rest times, limitations, voice and "Start moves on their own" (on by default); workout days, reminders and
  reminder time; Apple Health; theme; subscription (status, See Rally Pro, Restore, Manage); Terms,
  Privacy, Rate, Contact and Version; delete workout history. In debug builds, Development has
  "Quick timers (5 s moves)", "Load sample data" and "Reset app".
- Light and dark, Dynamic Type (cards, rows, the Today header and history stack at accessibility
  sizes, art shrinks or hides), VoiceOver labels and Reduce Motion fallbacks.

### Free and Pro

Free: the Classic Seven (12 moves) every day, one round, one workout of your own, every setting, your
own move and rest times, the streak, awards and history.
Pro: the four-week plan rotation, the five other workouts (Cardio Blast, Core Seven, Legs and
Glutes, Arms and Chest, Quiet Seven), switching plans, two or three rounds and any number of your own
workouts. The ones you made keep working when Pro ends. A locked tap calls
`AppModel.requestPro()` and `RootView` shows the paywall sheet.

### Streak hearts

You get three hearts each calendar month. A workout day that passes without a workout costs one
heart and the streak carries on. A miss with no hearts left resets the streak to zero and refills
the hearts. Today never counts as missed. The rule is in `Sources/Data/Streak.swift`.

### Awards

12 awards in `Sources/Data/Award.swift`: 1, 10, 25 and 100 workouts, streaks of 3, 7 and 30 days, 1 and
5 hours in all, an early start, a late one, and a workout you made. An award is stored with its date
(`EarnedAward`) when the workout that reaches it is saved, so a later change of workout days cannot
take it away. "Delete workout history" deletes awards too and leaves the workouts you made.

### Moves and timing

22 exercises in `Sources/Data/Exercise.swift`, each with a form cue. Limitations swap moves in a
chain (jumping jacks become step jacks and high knees become marching; with sore wrists push-ups
become glute bridges and the plank a forearm plank; with sore knees squats become calf raises,
lunges side leg raises and step-ups standing crunches). When two moves would become the same one,
the second gets another gentle move, so a workout does not repeat a move while one is left.
Level sets work and rest: Beginner 30 s / 15 s, Intermediate 30 s / 10 s, Advanced 40 s / 10 s and two rounds.
Your own times take the place of the level's until you pick another level.
Calories are estimated at 8 kcal per active minute and always shown as "about".

## Screens

Onboarding (14) · Paywall · All plans · Today · Plans · Workout detail · Your own workout · Pick moves ·
Move and rest times · Player · Moves in the workout · Finish · Progress · Awards · Award ·
How hearts work · Settings · Limitations settings

## Design decisions

- **Palette** (`Sources/Theme/Theme.swift`): signal red `#E5262B` (dark `#F23B35`, set in
  `Config/App.xcconfig`), red wash `#FCE4E3`, warm page `#F7F5F2` (dark navy `#0F1224`), white
  surfaces (dark `#1A1E36`), ink navy `#1B1F3B` to match the art's outlines, rest blue `#2D6CDF`,
  done green `#1F9D6B`.
- **Type**: SF throughout; large-title semibold for questions and workout names; SF Rounded bold for
  the countdown, streak and stats, with monospaced digits.
- **Surfaces**: white 20 pt cards with a hairline edge; grouped rows (white, 14 pt, inset
  hairlines) for switches and lists, as in the system Settings; red capsule buttons; choices shown
  by filled red, never by a border alone; the art on a soft round stage. Native controls: switches,
  a slider, a wheel time picker, a segmented range picker.
- **Art**: Juno and Remy in 24 poses each (22 moves plus ready and cheer), 14 badges (calendar,
  hearts, and one for each of the 12 awards) and the app icon: art made for this template, stored as
  transparent PNGs. Rings, bars, hearts, the arc, the calendar and confetti are drawn in SwiftUI.
- **Move loops** (`Sources/Resources/Motion`, `Sources/Components/PartnerMotion.swift`): in the
  player the partner does the move. Each of the 17 moves with a repeated motion has one silent 4
  second loop for each partner (`<partner>-<move>.mp4`, 480 x 480, white background, about 80 KB
  each, 34 files, 2.7 MB in all). The loop plays while the clock runs and stops on pause. The five
  holds (wall sit, plank, side plank, forearm plank, superman) have no file: the still breathes
  slowly. A move with no file, and Reduce Motion, show the still. To change a loop, replace the file
  and keep its name; to add a move, add the two files and run `xcodegen generate`. Four more loops,
  the wave (`<partner>-ready.mov`) and the jump for joy (`<partner>-cheer.mov`), have a clear
  background (HEVC with alpha, 1.9 MB in all) and can stand on any colour. Show the white ones in
  `MotionDisc`.
- **Card to share** (`Sources/Features/Awards/ShareCard.swift`): drawn on the phone at 1080 x 1350 and
  given to the system share sheet. Save Image asks to add to Photos; the reason is in `project.yml`.
- **Voice** (`Sources/Resources/Voice`): one short recording for each line and partner, named
  `<partner>-<line>.m4a`. `CoachLine` lists the lines and their words. To change a voice, replace the
  files and keep the names. A line with no file is read by the phone's own voice, so a new move works
  before you record it. Run `xcodegen generate` after you add a file.
- **Motion** (`Sources/Theme/Motion.swift`): one `.smooth` family with no overshoot. Steps rise and
  fade, digits roll, the ring fills through each phase and the move art crossfades. Reduce Motion
  turns movement into fades and skips the confetti. Haptics: selection on choices, a light tap on
  the last three seconds of a phase, medium on each new move, success on finishing and on Pro.
- **Apple Health** is off by default. Turning it on (step 13 or Settings) asks for write access to
  workouts and active energy only; Rally reads nothing.

## Run it

1. Double-click `Rally.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. No
   RevenueCat key is needed: purchases use a built-in mock.
2. In Settings › Development, turn on "Quick timers (5 s moves)" to walk a whole workout in about two
   minutes, and use "Load sample data" for three weeks of history with one missed day.
3. The voice needs the device volume up; the simulator speaks through the Mac.

## Connect RevenueCat

[SETUP.md](SETUP.md) uses Superwall for the paywall. This is the other way, only if you prefer RevenueCat.

Create the subscriptions in App Store Connect, a `pro` entitlement and a default offering with
`$rc_annual` (with the 7-day trial) and `$rc_weekly`. Copy `Config/Secrets.example.xcconfig` to
`Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key. Set `PaywallConfig.style` to
`.revenueCat` to use a paywall designed in the RevenueCat dashboard instead of the built-in one.

## Rebrand

Fill in `Config/App.xcconfig` (name, bundle id, team, support email, Terms and Privacy links, accent
colours), or run:

```bash
scripts/rebrand.sh --name "Sweat Seven" --bundle com.you.sweatseven --accent "#E5262B" --accent-dark "#F23B35" --email you@sweatseven.app
```

Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024 x 1024, no alpha). Paywall
copy and plans are in `Sources/Config/PaywallConfig.swift`; workouts in `Sources/Data/Workout.swift`;
plans in `Sources/Data/WorkoutPlan.swift`.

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
project.yml, Rally.xcodeproj   XcodeGen spec and the generated project
Config/                        App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  RallyApp.swift               entry: model container, AppModel, purchases
  RootView.swift               intro → paywall → finish → app, paywall sheet, player cover
  MainView.swift               the four tabs
  Config/                      AppConfig, PaywallConfig (copy and plans)
  State/                       AppModel (persisted answers and settings), Trainer (what to train),
                               Goal, Partner, FitnessLevel, Limitation, Appearance, ReminderClock
  Data/                        Exercise, Workout, Move, WorkoutPlan, WorkoutTiming, WorkoutLaunch,
                               WorkoutSession, OwnWorkout and EarnedAward (SwiftData), Award, AwardBook,
                               BodyArea, Streak, Counted, SampleData
  Services/                    Coach (voice), CoachLine, MusicDucker, HealthWriter, Reminders
  Purchases/                   PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                       colours, spacing, type, motion, buttons, alerts
  Components/                  grouped rows, flow layout, arc and medallion, partner art and move
                               loops, hearts, weekday chips, cards, bars
  Features/                    Onboarding, Paywall, Today, Plans, OwnWorkouts, Player, Awards,
                               Progress, Settings
  Resources/                   Assets (Juno and Remy poses, badges, icon), Motion (move loops), Voice,
                               Info.plist
scripts/check.sh               type-check every Swift file for iOS, no simulator
scripts/rebrand.sh             fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the app with zero warnings (RevenueCat files are compiled by Xcode).
- A full `xcodebuild` for the simulator succeeds. The onboarding steps with moving art, the paywall, the
  four tabs, the player, the finish screen, awards, the workout editor and the times sheet were looked
  at in light and dark, at the largest Dynamic Type size, and most of them on a small phone. Reduce
  Motion shows stills in place of the loops.
- An own workout was made, reordered, done in the player, edited and deleted. The shared card was saved
  to Photos.
- The player was checked with quick timers: it holds before the first move, counts in, pauses (by
  the button and by tapping the partner) and resumes, rests, holds again before the next move,
  skips, and finishes counting only completed moves. With "Start moves on their own" on, the rest
  rolls straight into the next move. The start of each spoken line was timed: counts are one second
  apart, also after quick pauses, restarts and skips. This also holds for the
  shortest and the longest move and rest times. Every recording was checked word for word.
- Not verifiable on the simulator: hearing the voice on a phone, how other music gets quieter under it, saving to Apple Health on a
  device, and haptics. They are wired with the system APIs and need a device check before shipping.
