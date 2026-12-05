# Nestling

A native iPhone baby tracker: feeds (breast with a two-side timer, bottle, solids, combo, pumping),
sleep, diapers, routines, firsts, growth, milestones, medical and vaccines, plus an optional profile
for the parent's own postpartum recovery (hydration, nutrition, health, mood, journal, routines and
sleep). History by day and week, Trends, reminders, and short guides. Everything stays on the device:
no account, no sync, no server. Its flow, screens and soft trial follow Nara Baby & Pregnancy Tracker,
with its own name, art (a hand-drawn nest and ink-and-pastel icons), copy and colours. SwiftUI,
iOS 26, Swift 6.

## Features

- Nine-step onboarding: welcome, "Is your baby here yet?", about you (first name and a relationship
  sheet), tell us about your baby (name, birthdate or due date, sex, first baby, Add Another Baby),
  baby activities (13 switches), "Track postpartum health for yourself?" (No skips the next page and
  Back follows the same path), your own activities (7 switches), a notification warm-up, and a
  "Welcome to the nest" letter
- A soft, local 7-day free trial that starts on the first save ("Your free trial has started").
  A banner shows the days left and opens the trial details; after the trial the app is read-only:
  everything stays visible, + buttons show a lock and open the plans, which always close
- Five tabs: Activity, History, Trends, Guides, Account
- Activity: profile switcher (each baby and You), Add child, reminders bell, Edit Activities, a card
  per activity group with the latest entry, "x ago", running timers, Show More and a + button.
  Every log sheet has its own form, notes, a photo, delete with confirmation and discard-changes
- Feed timers keep running across relaunch; a local notification fires if one runs too long
- Reminders: feed and pump (after the last session), naps (fixed times or wake windows within the
  baby's day) and custom daily or one-time reminders, all local notifications
- History: week strip, day timeline and a 24-hour × 7-day grid
- Trends: day, week and two-week ranges for feeds, sleep and diapers with change badges, and a detail
  page per metric with Calendar, Graph (with an average line) and Entries
- Growth chart (weight, length, head) from the baby's own entries; CDC milestone checklist by age
- Guides: seven illustrated articles in All, Feeding, Sleep and You, with a table of contents
- Account: children, your profile, postpartum switch, subscription status, restore and manage, theme,
  volume unit, reminders, notifications, contact, rate, share, terms, privacy, version, delete all
  data; Load sample data and Reset in debug builds
- SwiftUI, SwiftData, Swift Charts, Swift 6, iOS 26, RevenueCat. No other packages

## Left out on purpose

Nara has accounts, joining a family, inviting caregivers, cloud sync, an Apple Watch app, Siri, Live
Activities, WHO percentile curves and a founder photo. Nestling is offline and has none of these; the
growth chart plots only the baby's own measurements.

## Set up

1. Open `Nestling.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. No key is
   needed: purchases use a built-in mock.
2. Edit `Config/App.xcconfig` for the name, bundle id, links and accent colours.
3. Put a RevenueCat public key in `Config/Secrets.xcconfig` to sell real plans.

## Folder map

```
Sources/
  NestlingApp.swift       app entry, SwiftData container (LogEntry, Baby, Reminder)
  RootView.swift          onboarding → app; MainView.swift holds the five tabs
  Config/                 copy and content: paywall, trial, guides, milestones, foods, vaccines
  Domain/                 activity kinds, choices, formatting, notifications, stats
  Data/                   SwiftData models and sample data
  State/                  AppModel (settings, trial), profiles, tabs
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, buttons
  Features/               Onboarding, Activity, Log, History, Trends, Guides, Reminders, Account, Paywall, Shared
scripts/check.sh          type-check every Swift file for iOS, no simulator
```

## Notes

- Guides and milestones are general information, not medical advice; the app says so on each article.
- Milestones are adapted from the CDC's "Learn the Signs. Act Early." checklists (public domain).
- Motion uses one curve family with no overshoot (`Theme/Motion.swift`) and falls back to fades under
  Reduce Motion.
