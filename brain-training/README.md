# Brightwit

A native SwiftUI brain-training app. Six short mini-games (memory, speed, attention, maths, words and
logic) each run on a one-minute clock with rising levels, a target score, a results screen and a
personal best. A daily workout strings three to five of them together and keeps a streak, four
self-checks give a short report, and the Brain tab turns your scores into a skill radar, gauges and
twelve achievements. Pip, an orange fox cub, cheers you on throughout. Everything is stored on the phone with
SwiftData and works offline; there is no account and no backend. iOS 26, Swift 6, light and dark.

The structure follows a top brain-training app screen by screen (an eight-step onboarding, a soft
paywall with a free trial, four tabs: Games, Workout, Tests, Brain). The name, colours, copy,
games and art are Brightwit's own: all art is original Sume illustration (Pip in nine poses and six
game tiles).

## Why this niche

Brain games are an evergreen subscription category: short daily sessions, a streak to protect and a
score to beat, with no content treadmill because the games generate their own rounds. The reference
app ranks among the top brain-training games with a soft paywall, a weekly plan with a free trial and
a yearly plan. Its product is games plus local progress, so it needs no server.

The template ships two mock plans (`Sources/Config/PaywallConfig.swift`): Weekly at $7.99 with a
3-day free trial, and Yearly at $39.99. Set the real prices in App Store Connect.

## Features

- **Onboarding** (8 steps, the reference's order): welcome with Pip and three facts; main goal;
  what you'd like to uncover about yourself (multi-select, picks a recommended self-check); areas to
  improve (multi-select over the six skills, puts those games first); gender; age (wheel); daily
  goal (5, 10 or 20 minutes, which sets the workout length to 3, 4 or 5 games); how you found
  Brightwit. Single-choice steps move on by themselves; there is a back button and a progress bar.
- **Paywall** (soft, three pages): "Try Pro for free!" with Pip holding a trophy; a trial-reminder
  timeline (asks for notification permission, so the app can remind you a day before the trial
  ends); then the offer: four Pro benefits, Weekly with the free trial, and under "See all plans"
  the Yearly plan with its saving against weekly. The X opens the app on the free plan. Locked games and self-checks open the same
  offer as a sheet. Restore, Terms and Privacy.
- **Games**: game of the day (free for everyone that day), category chips, and a colourful tile per
  game with its best score. A game page shows the stage (Iron → Bronze → Silver → Gold → Diamond),
  the skills it trains and recent rounds. Play: how-to card (first time, or from pause), target
  score, 3-2-1, then a one-minute round with a pause menu (resume, restart, how to play, exit). The
  end card shows the score ring and a new-best burst; results show right and wrong answers,
  accuracy, a three-face rating and play again.
  - **Flash Grid** (memory, free): remember which tiles light up, then tap them; the grid grows from
    3×3 to 5×5 and more tiles light each level.
  - **Swift Match** (speed, Pro): is this card the same as the one before? Streaks raise a multiplier.
  - **Ink Clash** (attention, free): does the word's meaning match its ink colour?
  - **Number Rush** (maths, free): pick the answer, from single-digit sums to mixed operations.
  - **Unscramble** (words, Pro): tap letters to spell a word from the jumble; any real anagram counts.
  - **Next in Line** (logic, free): find the next number in a sequence built from eight rules.
- **Workout**: today's three to five games (your focus areas first, rotated by day), started from
  one button and played back to back ("Next game (2 of 4)"), then a completion screen with confetti
  and the streak, and a week strip.
- **Tests** (self-checks): a recommended check from onboarding, then four checks (Reasoning Sprint, a quiz;
  Focus Check, a 0–4 scale; Memory Check; Mind Load Check). Each has an about page, questions that
  move on by themselves, an "analysing" step and a report with a result band and advice. Reports
  are general wellbeing content, not a diagnosis, and say so.
- **Brain**: brain score, a six-axis skill radar, a gauge per skill, games played, streak, the
  achievement grid with a detail sheet, and the self-check history. The gear opens Settings.
- **Achievements**: twelve, worked out from your saved scores (first game, 10 and 50 games, first
  workout, 3- and 7-day streaks, 1,000 points, a flawless round, all six games, first and all
  self-checks, level 8). A banner shows each one as it unlocks, also over a game in progress.
- **Settings**: daily workout reminder (time picker, real local notifications), game haptics, theme
  (System / Light / Dark), daily goal, subscription (status, restore, manage), Terms, Privacy,
  Contact, Version, delete all data, and in debug builds Load sample data and Reset app.

### Dropped for the offline rule

Game Center (sign-in, leaderboards and its achievements; Brightwit's achievements are local), the
tracking prompt and ads, web sign-in, "you're one of 98% of players" peer percentages, social links,
the language switcher, and game music and sounds (feedback is haptic and visual).

## Screens

Onboarding → paywall → app, in `RootView` by `AppModel.stage`. Tabs: Games · Workout · Tests ·
Brain. Game and self-check pages are pushed; a round, a workout and a self-check run as full-screen
covers; Settings is pushed from the Brain tab; the in-app paywall is a sheet.

## Design

- **World**: an evening study nook: deep ink-navy pages in dark, warm cream in light, and bright
  jewel-tone game tiles that look the same in both. Pip appears on empty states, the paywall and
  every celebration.
- **Type**: SF Pro Rounded, heavy for scores and titles; monospaced digits for every number that ticks.
- **Palette**: one orange accent (Pip's fur) for actions; one colour per skill (violet memory, red
  speed, teal attention, blue maths, pink words, amber logic); green and red for right and wrong.
- **Motion**: smooth curves with no overshoot, 0.15 to 0.35 s; the board flashes green or red on
  each answer with a "+N" pop; crossfades under Reduce Motion.

## Set up in five minutes

1. **Open it.** Double-click `Brightwit.xcodeproj` (Xcode 26 or later), pick an iPhone simulator,
   press Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in
   mock purchase, so you can walk onboarding → paywall → app right away. In Settings › Development
   (debug builds) there is "Load sample data" (two weeks of rounds, workouts and self-checks) and
   "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle
   id, version, Apple team id, support email, Terms and Privacy links, and the light and dark accent.
   Or run:
   ```bash
   scripts/rebrand.sh --name "Mindspark" --bundle com.yourname.mindspark --accent "#E0651F" --accent-dark "#FF9550" --email you@yourapp.com
   ```
   Keep text on the accent at 4.5:1. Replace
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024, no alpha, no text).
3. **Connect RevenueCat.** In App Store Connect create two auto-renewable subscriptions (1 week with a
   3-day free trial, and 1 year) in one group. In RevenueCat create the `pro` entitlement and a
   default offering with `$rc_weekly` and `$rc_annual` packages. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public
   iOS key (`appl_…`). Test purchases with a Sandbox account or a StoreKit configuration.
4. **Change the words.** Onboarding questions and paywall copy are in `Sources/Config/`. Self-checks
   are in `Sources/Content/TestLibrary.swift`, achievements in `Achievement.swift`, the Unscramble
   words in `Sources/Games/Unscramble/WordList.swift`. Game and test ids are what scores are stored
   against, so keep them stable.
5. **Hand the rest to your AI tool.** Use the prompt below.

### Prompt for your AI coding tool

> Rebrand this brain-training app as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` (name, bundle id, team, support email, links, light and dark accent), or run `scripts/rebrand.sh`. Text on the accent must stay 4.5:1.
> 2. Rewrite the onboarding copy in `Sources/Config/OnboardingConfig.swift` for <who the app is for>. Keep the step ids; the areas step must keep the `SkillCategory` raw values.
> 3. Rewrite the headline and benefits in `Sources/Config/PaywallConfig.swift`. Keep the plan ids and package ids.
> 4. To add a game: a `GameKind` case, an engine and a board view in `Sources/Games/<Name>/`, a case in `ActiveGame`, and a `game-<rawValue>` image set. Every game needs rules, rising levels, a score and an end.
> 5. Replace Pip only with original art: one `pip-<pose>` image set per `MascotPose` case.
> 6. Keep the no-overshoot motion. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Ship it

1. Join the Apple Developer Program, then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`.
2. Create the app in App Store Connect with the same bundle id, and the two subscriptions.
3. Product › Archive, then Distribute App to upload the build.
4. Fill in the listing (screenshots: load the sample data in a debug build; privacy policy URL; the
   terms-of-use link, same as `TERMS_URL`). The app asks only for notifications (the daily reminder
   and the trial reminder). Test the paywall with a Sandbox tester and submit.

## Folder map

```
project.yml, Brightwit.xcodeproj  XcodeGen spec and the generated project
Config/                           App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  BrightwitApp.swift              entry, model container, environment, notification presenter
  RootView.swift                  onboarding → paywall → app
  Config/                         onboarding steps and options, paywall copy and plans, notification copy
  Content/                        GameKind, SkillCategory, ScoreStage, Achievement, self-checks, WorkoutPlan
  State/                          AppModel (stage, answers, tab, theme, haptics, reminder, toasts), AppTab
  Purchases/                      PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                          palette, spacing, type, motion, buttons, cards, Mascot and poses, confetti
  Data/                           SwiftData: GameResult, TestResult, WorkoutDay, AchievementUnlock;
                                  ProgressFacts and AchievementCenter
  Games/
    Shell/                        GameRunner (clock, score, levels, lives), play view, HUD, how-to, target,
                                  countdown, pause menu, end card, results, haptics
    FlashGrid/ SwiftMatch/ InkClash/ NumberRush/ Unscramble/ NextInLine/   one engine and board each
  Features/
    Onboarding/                   OnboardingView, welcome, question step, option rows, progress
    Paywall/                      intro, reminder timeline, offer, plan rows
    Games/                        library, game of the day, tiles, category chips, game page
    Workout/                      today's plan, session, completion, week strip
    Tests/                        self-check list, about page, run, analysing, report
    Brain/                        score, radar, gauges, achievements, history
    Settings/                     settings, sample data, data reset
    Main/                         tabs, paywall sheet, achievement banner
    Notifications/                daily and trial reminders
```
