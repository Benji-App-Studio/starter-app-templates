# Nestling

A native iPhone baby tracker whose home screen is a nest. Everything a family logs is woven into the
nest at its hour: blossoms for feeds, feathers for diapers, blue yarn for sleep, berries for pumping.
It tracks feeds (breast with a two-side timer, bottle, solids, combo), pumping, sleep, diapers,
routines, firsts, growth, milestones, medical and vaccines, plus an optional page for the parent's own
recovery. Everything stays on the device: no account, no sync, no server. The art was made for this
template. SwiftUI, iOS 26, Swift 6.

## Features

- **The nest**: a 24-hour dial with midnight at the bottom and noon at the top. A sun by day and a moon
  by night stand at the time of now. The chick sleeps in the bowl while a sleep runs, and the bowl turns
  dark. A new entry flies to its hour. A baby on the way is an egg, and it hatches when you say the baby is here
- **Onboarding**: nine steps with one nest that weaves itself further round with each answer. Two ways:
  the baby is here, or on the way (a name is optional then). Twins and more, what to track, a page for the
  parent or not, a notification preview, and a welcome letter
- **Logging**: a sleep starts and ends with one button on the home screen; four tiles for feed, diaper,
  sleep and pump say how long ago the last one was.
  A bottle you fill by dragging, a nursing timer that hands over from side to side, "Same as last time", and a
  row to change the kind of feed without starting again. Notes and a photo on every entry
- **Timers** run on when the app is closed, and a local notification asks if one runs too long
- **Undo**: a deleted entry comes back with one tap
- **Reminders**: feed and pump (counted from the last session), naps (fixed times or wake windows),
  daily and one-time reminders, all local notifications
- **History**: the days of a week with totals and a timeline, or the week as a 24-hour grid, with filters
- **Trends**: averages for 1, 7 or 14 days against the time before; each number opens its days, its hours and
  its entries. Today is not counted in an average until it is over
- **Growth, milestones, health**: charts from the baby's own entries, a milestone checklist by age, medicine
  doses, temperatures and vaccines
- **You**: hydration, meals, health, mood, journal, routines and sleep on a page of your own
- **Guides**: seven illustrated articles with a table of contents
- **Trial**: 7 free days that start with the first saved entry, with no payment details. After it the app is
  read-only: everything stays visible, a running timer can still be stopped, and the rest opens the plans,
  which always close
- fl oz or mL, lb and in or kg and cm, °F or °C, light and dark, every text size, Reduce Motion,
  VoiceOver labels
- SwiftUI, SwiftData, Swift Charts, RevenueCat. No other packages

## Left out on purpose

Nestling is offline, so it has no accounts, family sharing, caregiver invites or cloud sync. It also
has no Apple Watch app, Siri, Live Activities or WHO percentile curves; the growth chart plots only
the baby's own measurements.

## Set up

1. Open `Nestling.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. No key is
   needed: purchases use a built-in mock.
2. Edit `Config/App.xcconfig` for the name, bundle id, links and accent colours.
3. To sell real plans, follow [SETUP.md](SETUP.md). Only if you prefer RevenueCat to Superwall: put its public key in `Config/Secrets.xcconfig`.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Folder map

```
Sources/
  NestlingApp.swift       app entry, SwiftData container (LogEntry, Baby, Reminder)
  RootView.swift          onboarding → app, changed behind the dawn cover
  Config/                 copy and content: paywall, trial, guides, milestones, foods, vaccines
  Domain/                 log kinds, LogBook (save, stop, delete, undo), stats, nap plan, reminders
  Data/                   SwiftData models and sample data
  State/                  AppModel (settings, trial), Navigator (tab, pages, sheets), profiles
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, transitions, buttons
  Features/               Shell (header, tab strip, sheets), Activity (Nest/ is the dial), Log, History, Trends,
                          Guides, Reminders, Account, Paywall, Onboarding, Dawn, Shared
scripts/check.sh          type-check every Swift file for iOS, no simulator
```

## Notes

- Guides and milestones are general information, not medical advice; the app says so on each article.
- Milestones are adapted from the CDC's "Learn the Signs. Act Early." checklists (public domain).
- Motion has no overshoot and no loops (`Theme/Motion.swift`), and becomes short fades under Reduce Motion.
- Old installs keep their data: the stored names in `LogEntry`, `Baby` and `Reminder` did not change.
- Load sample data (two weeks) is in Account › Help › Advanced settings, in debug builds only.
