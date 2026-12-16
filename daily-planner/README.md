# Dayline

A native SwiftUI visual daily planner. Your day is one colourful timeline: tasks sit on a dashed line
with an icon in their colour, the free time between them is named ("A window: 2h 15m of potential"),
and a "now" marker counts down to what's next. To-dos without a time wait in the Inbox until you swipe
them onto a day. Lumi, a small sun-coloured creature, keeps you company in onboarding and empty states.
Everything is stored on the phone with SwiftData; there is no account, no server and no AI.
iOS 26, Swift 6, light and dark.

The structure follows a top visual daily-planner app screen by screen (11-step onboarding, soft
paywall, Timeline · Inbox · Settings, the task sheet). The name, palette, copy and art are Dayline's
own: all art is original Sume illustration.

## Why this niche

People plan their day every morning, so a planner is opened daily and kept for years. The reference app
leads the "cute planner" search set with a 4.8 rating, about 350k downloads and $319k revenue
(ScreensDesign estimate), on a soft paywall with a free trial and a lifetime offer. The whole product
is local: a timeline, an inbox, reminders. The template keeps the monthly, yearly (3-day trial) and
lifetime plans; mock prices are $4.99 / $14.99 / $49.99. Set the real prices in App Store Connect.

## Features

- **Onboarding** (11 steps, one shell): welcome, "A Timeline of your day", "Dayline helps you…"
  with three sticky notes, "Let's plan your first day", wake time and bedtime wheels (night sky, times
  past midnight marked ⁺¹), your first task (suggestions guess an icon), its time, duration and colour
  (with "Set as default" for the app colour), and a summary. A notification pre-prompt asks before
  the system one. The answers become your first plan: a daily Rise and Shine (already ticked
  off when you plan today after waking), a daily Wind Down,
  a "Get started with Dayline" checklist and your task.
- **Paywall** (soft): feature table (Free vs Pro), a three-step trial timeline, yearly with a 3-day
  trial by default, "All plans" sheet with monthly and lifetime. The X opens the app on the free plan.
  A purchase leads to a Pro welcome with an optional trial-ending reminder.
- **Timeline**: month header that opens a month grid, a swipeable week strip with colour dots,
  task rows (icon, time range, title, checklist progress, completion ring), named gaps with Add Task,
  a "now" row that counts down to the next task, and the + button. Tap a task for its card: checklist,
  notes, Delete, Duplicate, Complete, Edit.
- **Task sheet**: title with an icon guessed from the words (96 icons; 24 free), Inbox toggle, day,
  a quarter-hour time wheel, duration chips (1 min to 1.5 h, or any length), seven colours, repeat
  (once free; daily, weekly, monthly Pro), alerts (at start and 15 minutes before free; custom Pro),
  subtasks and notes.
- **Inbox**: quick add, swipe right for today, left to delete, a menu for tomorrow and edit, a Done section.
- **Alerts**: local notifications for the next 7 days, rebuilt when tasks change or the app opens.
- **Settings**: Pro card, Notifications & Alerts, Customization (app colour, System/Light/Dark with a
  live preview), Advanced (first weekday), Restore purchases, Manage subscription, Contact us, Rate,
  Terms, Privacy, Delete all tasks, Version; in debug builds, Load sample data and Reset app.

## Left out (no API)

The reference app's AI planner, cloud sync, Reminders and calendar import, third-party integrations
and web help centre are not in Dayline. Everything above works offline.

## Set up in five minutes

1. **Open it.** Double-click `Dayline.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and accent colours. Or run:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#4C5FD5" --email you@yourapp.com
   ```
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with `$rc_monthly`,
   `$rc_annual` and `$rc_lifetime` packages. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key.
4. **Change the words.** Paywall copy, features, trial steps and plans are in `Sources/Config/`.

## Folder map

```
project.yml               XcodeGen spec the .xcodeproj was generated from
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  App/                    DaylineApp, RootView (onboarding → paywall → app), MainView tabs, AlertScheduler
  Config/                 AppConfig, PaywallConfig: the copy a non-coder edits
  State/                  AppModel (persisted settings and routing), tabs, editor targets
  Planner/                PlannerTask (SwiftData), day plan, icons, reminders, sample data, task actions
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, buttons
  Features/               Onboarding, Paywall, Timeline, Editor, Inbox, Settings, Shared
  Resources/              Assets (Lumi, sticky notes, badge, app icon), Info.plist
scripts/check.sh          type-check every Swift file for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app (RevenueCat files are compiled by Xcode, not by this script).
- Motion uses one `.smooth` curve family with no overshoot (`Theme/Motion.swift`) and falls back to
  fades under Reduce Motion.
