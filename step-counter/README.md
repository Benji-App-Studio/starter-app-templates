# Stridely

A native SwiftUI step counter. Today shows a big ring that fills toward your daily goal, with calories,
distance, active time and floors underneath, the week at a glance, your running challenge, weight and last
workout. Insights charts any metric by day, week, month or year against your average and goal. Workouts
records walks, runs and hikes with a live clock, pace and a GPS route. Awards hands out hexagon badges for
goals, streaks, big days and lifetime steps, and personal challenges give you a week or a month to beat.
Pip, a small orange pebble in a mint sweatband, guides you through onboarding. iOS 26, Swift 6, SwiftData,
light and dark.

The flow follows a top pedometer app screen by screen (onboarding, hard paywall, four tabs). The name,
palette, styling and every picture are Stridely's own: the art is original Sume illustration (Pip in five
poses, a sunrise trail hero, the app icon).

## Fully offline

Steps come from the phone itself, never from a server:

- **CoreMotion** (`CMPedometer`) counts steps, distance and floors for the last 7 days and live while the
  app is open.
- **Apple Health** is optional and read-only. When it is on, Stridely reads up to 60 days of steps,
  distance and floors from Health, which also covers an Apple Watch. It never writes to Health.
- **Location** is used only during a workout that records a route, and stays on the phone.
- **Reminders** are local notifications.

There is no account, no sign-in and no backend. RevenueCat is the only network call (the subscription), and
it falls back to a built-in mock purchase when no key is set.

**Left out because they need a server or a third-party API:** sign-in and cloud backup, the newsletter,
friends, the leaderboard, groups and chat, community challenges, and heart-rate or sleep import from other
services. Also left out: the calorie diary, Bio Age, the second "Ultra" tier and the app's tint colours,
because they are separate products. Challenges stay, but as personal ones that run on the phone.

## Features

- **Onboarding** (9 steps): welcome on the trail hero, name and avatar colour, motion permission, height,
  weight, sex and birth year, main goal, a step goal suggested from your goal and recent steps, a daily
  walk reminder, Apple Health, and "You're all set" with confetti. Answers are saved as you go.
- **Paywall** (hard): hero, six benefits that are real features, yearly with a 7-day trial and a
  "Save x%" badge computed from store prices, monthly, a privacy promise, restore, terms and privacy.
- **Today**: step ring, metric chips, week strip, goal-reached banner, goals card, running challenge,
  weight with sparkline, last workout. The + menu starts a workout or logs a weight.
- **Insights**: D / W / M / Y, a date pager, five metrics, a bar chart with average and goal lines, a
  comparison with the period before, average day by hour, active times, and all-time records.
- **Workouts**: W / M / Y totals and minutes chart, Start workout (walk, indoor walk, run, hike; open or a
  goal in steps, calories, minutes or distance), a 3-2-1 countdown, live clock, pause and resume, goal
  meter, the route on a map, a summary, and history with detail and delete.
- **Awards**: 18 badges in four sections, recent badges, a detail sheet with every date it was earned,
  and five personal challenges with join, leave and a day-by-day grid.
- **Weight**: chart, BMI scale, goal, history with delete.
- **Settings**: profile, units, body, goals, week start, Apple Health, reminder time, theme, subscription,
  terms, privacy, rate, contact, version, delete all data. Debug builds add Load sample data and Reset app.

## Sample data

In the simulator there is no pedometer. Open Settings (tap the avatar on Today) and choose **Load sample
data** in a debug build. You get 14 months of walking, workouts on looped routes, 30 weight entries and
two challenges, one of them running.

## Set up

1. Open `Stridely.xcodeproj` (Xcode 26 or later), pick an iPhone simulator and press Run. No key is needed.
2. Edit `Config/App.xcconfig` for the name, bundle id, team, email, links and accent, or run
   `scripts/rebrand.sh`.
3. In RevenueCat create the `pro` entitlement and an offering with `$rc_monthly` and `$rc_annual`, then
   put your public key in `Config/Secrets.xcconfig` (copy the example file).
4. In Signing & Capabilities keep HealthKit on, or remove it and the Health step if you don't want it.
5. Words for onboarding, the paywall, challenges and awards live in `Sources/Config/`.

## Folder map

```
Sources/
  Activity/     step sources (CoreMotion, Health), sync, totals, streaks, awards, challenges
  Config/       paywall, plans, challenges, awards
  Data/         SwiftData models and the sample-data loader
  Features/     Onboarding, Paywall, Today, Insights, Workouts, Awards, Challenges, Weight, Settings
  State/        AppModel (routing), Profile (answers and goals)
  Theme/        colours, spacing, type, motion and shared controls
```
