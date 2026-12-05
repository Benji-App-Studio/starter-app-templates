# Goodpup

A native SwiftUI dog training app. A short quiz about your dog builds a daily training plan, written
lessons walk you through each skill, a built-in clicker and a command trainer run the sessions, and a
walk log, care calendar and calming sounds cover the rest of the day. Biscuit, a cream puppy in a mint
bandana, appears on every screen. Everything is stored on the phone with SwiftData and works offline;
there is no account and no backend. iOS 26, Swift 6, light and dark.

The structure follows a top dog-training app screen by screen (onboarding quiz, soft paywall with a
free trial, four tabs, dog profile). The colours, copy, lessons and art are Goodpup's own: all art is
original Sume illustration (Biscuit in 33 poses).

## Why this niche

New dog owners pay to get through the first months (potty training, nipping, leash pulling), and the
problems come back with every new dog. The reference app is about #2 in dog training with roughly
$487K revenue and 160K downloads, a 4.6 rating and an 18-step quiz before a soft paywall. Its
product is content plus a clicker and simple logs, so it needs no server.

| App | Price (US App Store, recorded Sep 2025) | Notes | Source |
|---|---|---|---|
| Woofz | $9.99/week with a 3-day trial, $29.99 / 3 months, $39.99 / 6 months, $59.99/year | Soft paywall, four plans in a grid, per-day price on each | ScreensDesign replay |

The template keeps those four plans as mock prices (`Sources/Config/PaywallConfig.swift`) with the
3-day trial on the weekly plan; set the real prices in App Store Connect.

## Features

- **Onboarding** (14 pages in three sections, each with its own colour on a three-part progress
  bar): welcome; *Dog's personality*: girl or boy, age, breed (searchable list), name, adopted from a
  shelter; "in good company" page; *Command skills*: two pages of command chips; "learn a little every
  day" chart; *Training goals*: behaviours to work on (multi-select), minutes a day (which sets plan
  steps a day); "plan almost ready" page; a loader that pauses once to ask the dog's role in your
  life. Answers are saved as you go and fill the dog's profile, the plan and the copy (`{name}`).
- **Paywall** (soft): before/after art, "Choose your plan" with four plans in a two-by-two grid
  (per-day price, FREE TRIAL and BEST VALUE tags), then a trial reminder setup page. The X opens the
  app on the free plan; locked lessons open the same plans as a sheet. Restore, Terms and Privacy.
- **My plan**: the dog's level card and daily goal, today's steps as a winding path of nodes (done,
  current, locked), a tip, and the clicker.
- **Explore**: courses by kind (Basics, Troubleshooting, Programs, Games), a command catalog with
  filters and favourites, and a card for a walk in progress. A course opens its lessons; a lesson is a
  paged reader (text, checklist, rating, celebration with confetti); the dog parent commitment
  (five pledges answered "I do") issues the training passport. A command opens
  its steps and a trainer with a session clock, rep counter and summary saved as a training session.
- **Clicker**: a full-screen clicker with its own bundled click sound (AVFoundation) and tips.
- **Wellbeing**: Hygiene and Relaxation articles, and Sounds (calming noise generated on device,
  a mini player above the tab bar, a sleep timer). The care calendar opens from here: events with
  repeats and reminders (vet, grooming, meds) and health check-ins.
- **Walks**: start a walk (CoreLocation route on a MapKit map, live clock and distance), stop to
  save, or add one by hand; totals by today, week, month or all; edit or delete a walk.
- **Dog profile** (avatar on every tab): photo, info and stats, a training passport with one stamp
  per course, Moments (photos from your library with captions), edit the dog's details, and Settings.
- **Settings**: training reminder (days and time, real local notifications), distance unit, theme
  (System / Light / Dark), subscription (status, restore, manage), Terms, Privacy, Contact, Version,
  delete all data, and in debug builds Load sample data and Reset app.

### Dropped for the offline rule

The reference's chat assistant (its fourth tab is now Walks), account and log in, family sharing and
invite codes, video coaching and trainer videos, the language picker, the aromatherapy store links and
the one-time program purchase. Lessons are written text with Biscuit art instead of video.

## Screens

Onboarding → paywall → app, in `RootView` by `AppModel.stage`. Tabs: My plan · Explore · Wellbeing ·
Walks. The dog profile is a full-screen cover from the avatar; the clicker, trainer and calendar are
full-screen covers; the in-app paywall is a sheet.

## Design

- **World**: a sunny living room: warm cream pages, white cards, Biscuit in a pose that fits every
  screen (sitting for Sit, a stethoscope for the vet, a box for shelter dogs).
- **Type**: SF Pro Rounded, bold for titles and numbers.
- **Palette**: one coral-rust accent for actions and progress, mint (Biscuit's bandana) for done and
  calm states, caramel for rewards and Pro. Dark keeps the roles on warm brown.
- **Motion**: smooth curves with no overshoot, 0.15 to 0.35 s, a crossfade under Reduce Motion.

## Set up in five minutes

1. **Open it.** Double-click `Goodpup.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase, so you can walk onboarding → paywall → app right away. In Settings › Development (debug
   builds) there is "Load sample data" (lessons done, sessions, walks with routes, care events,
   moments) and "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   version, Apple team id, support email, Terms and Privacy links, and the light and dark accent. Or run:
   ```bash
   scripts/rebrand.sh --name "Pawsome" --bundle com.yourname.pawsome --accent "#C4552B" --accent-dark "#F08A5D" --email you@yourapp.com
   ```
   Text on the accent is white in light and near-black in dark, so keep 4.5:1. Replace
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024, no alpha, no text).
3. **Connect RevenueCat.** In App Store Connect create four auto-renewable subscriptions (1 week with a
   3-day trial, 3 months, 6 months, 1 year) in one group. In RevenueCat create the `pro` entitlement and
   a default offering with `$rc_weekly`, `$rc_three_month`, `$rc_six_month` and `$rc_annual` packages.
   Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key (`appl_…`). Test purchases with a Sandbox account or a StoreKit configuration.
4. **Change the words.** Onboarding questions and paywall copy are in `Sources/Config/`. Courses,
   lessons, commands and articles are JSON in `Sources/Resources/Content/` (16 courses, 36 lessons,
   18 commands, 10 articles); ids are what progress is stored against, so keep them stable.
5. **Hand the rest to your AI tool.** Use the prompt below.

### Prompt for your AI coding tool

> Rebrand this dog training app as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` (name, bundle id, team, support email, links, light and dark accent), or run `scripts/rebrand.sh`. Text on the accent must stay 4.5:1.
> 2. Rewrite the onboarding copy in `Sources/Config/OnboardingConfig.swift` for <who the app is for>. Keep the step ids and the keys in `DogProfile.Key`.
> 3. Edit or add lessons in `Sources/Resources/Content/*.json`. Keep existing ids; new lessons need a `MascotPose` that exists in the asset catalog.
> 4. Rewrite the headline and benefits in `Sources/Config/PaywallConfig.swift`. Keep the plan ids and package ids.
> 5. Replace Biscuit only with original art: one `biscuit-<pose>` image set per `MascotPose` case.
> 6. Keep the no-overshoot motion. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Ship it

1. Join the Apple Developer Program, then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`.
2. Create the app in App Store Connect with the same bundle id, and the four subscriptions.
3. Product › Archive, then Distribute App to upload the build.
4. Fill in the listing (screenshots: load the sample data in a debug build; privacy policy URL; the
   terms-of-use link, same as `TERMS_URL`). The app asks for location (walks, when in use, with
   background updates during a walk) and photo library access (dog photo and Moments); the purpose
   strings are in `project.yml`. Test the paywall with a Sandbox tester and submit.

## Folder map

```
project.yml, Goodpup.xcodeproj  XcodeGen spec and the generated project
Config/                         App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  GoodpupApp.swift              entry, model container, environment
  RootView.swift                onboarding → paywall → app
  MainView.swift                the four tabs, profile cover, paywall sheet
  Config/                       onboarding steps and options, paywall and plans, commitment, care
                                event kinds, health check items, notification copy
  Content/                      Library (reads the JSON), Course, Lesson, LessonPage, Command, Article
  State/                        AppModel (stage, answers, tab, theme, reminders), DogProfile, AppTab
  Purchases/                    PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                        palette, spacing, type, motion, buttons, chips, Mascot and poses, confetti
  Data/                         SwiftData: LessonRecord, MasteredCommand, TrainingSession, Walk,
                                CareEvent, HealthCheck, Moment, ChecklistTick
  Features/
    Onboarding/                 OnboardingView and one view per step kind, loader, role sheet
    Paywall/                    plans grid, plan tile, reminder setup, before/after art
    Plan/                       My plan: level card, path of nodes, goal sheet, plan maths
    Explore/                    courses, command catalog and filters, live walk card
    Lesson/                     course page, lesson reader and its page kinds
    Command/                    command page, trainer, session clock, summary
    Clicker/                    clicker, click sound, tips
    Wellbeing/                  hygiene and relaxation articles
    Sounds/                     generated calming sounds, player, mini player, sleep timer
    Calendar/                   care events, health check-ins, week strip, editors
    Walks/                      tracker, live panel, stats, walk list, detail, editor
    Profile/                    profile, passport, moments, edit dog
    Settings/                   settings, delete data, sample data
    Notifications/              permission, reminders, presenter
    Shared/                     routes, headers, avatar, tiles, progress, empty states
  Resources/                    Assets (icon, 33 Biscuit poses), Content JSON, clicker.wav, Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
```

## Checks and notes

```bash
scripts/check.sh                 # swiftc type-check for iOS, zero warnings
xcodegen generate                # after editing project.yml or adding files
```

- `scripts/check.sh` passes with zero warnings; a full `xcodebuild` for a generic iOS Simulator
  destination succeeds. RevenueCat files are compiled by Xcode, not by the script.
- Distances are stored in metres and walk times in seconds; units convert on display.
- A walk keeps fixes better than 50 m accuracy and ignores steps under 3 m, so standing still adds no
  distance.
- Art: Sume `google/nano-banana-pro` (a character sheet, then 33 poses from it) and `sume/rmbg-1.0`
  cutouts, about $5.08 in all. The prompt log is kept outside the repo with the reference notes.
