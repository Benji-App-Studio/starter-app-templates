# Dayline

A native SwiftUI day planner that works like a washing line. Your day is one rope, from getting up to going to bed. Each thing you plan
hangs on it as a cloth, as long as it takes. Where nothing hangs, birds sit: that is your free time. Done things are folded and lie on a
shelf, and what has no time yet waits in a basket. Everything stays on the phone in SwiftData; there is no account.
iOS 26, Swift 6, SwiftUI only, light and dark.

The flow: five short pages that string the first line, a soft paywall, then three tabs. All art, copy and colours were made for this template.

## Features

- **Line**: the day on a rope under a sky that goes from morning to night. Cloths with their time and steps, free time with its length and
  birds, and Lumi walking on the rope at the present minute. A swipe pulls the rope to another day; small cloths show what hangs in the week.
- **Type it in one go**: "Call Mia tomorrow 4pm 20 min" becomes a thing with a day, a time and a length. It is read on the phone, in English.
- **Running late**: turn a wheel, and everything that is still to do today moves on. With a way back.
- **What was left over**: in the morning a card asks where each open thing of the last days goes: today, the basket, or let go.
- **A good day holds**: you say how many hours are enough. The line tells you when it is more. It never stops you.
- **Thing**: steps, a note, seven colours with their own weave, 96 signs (a sign is guessed from the words), alerts at the start, at the
  end or before, and repeats by day, week or month. A change or a delete of a repeat asks: this day, from this day, or every day.
- **Basket**: things without a time. "Hang it" finds the next free place today.
- **Folded**: a shelf with what you did, by day and week.
- **Alerts**: local notifications for the next 30 days, at most 60 at a time, rebuilt after every change.
- **Settings**: the two ends of the day, hours of a good day, first weekday, alerts, look, colour of the app, purchases, delete everything,
  and in debug builds Start over.
- Dynamic Type up to the largest size, VoiceOver, Reduce Motion. Days stay on their date in another time zone.

### Free and Pro

The paywall is soft: the X opens the app. Free without paying: the whole line, the basket, the shelf, running late, steps, 24 signs, and
alerts at the start, at the end and 5 minutes before. Pro adds repeats, your own alerts and all signs. Each lock opens the plans and names
what was tapped (`Sources/Config/PaywallReason.swift`). The template has yearly (3 free days), monthly and lifetime as mock plans, at
$14.99, $4.99 and $49.99. Set the real prices in App Store Connect.

## Screens

First run → plans → app, in `RootView` by `AppModel.stage`; a large bed sheet is pulled across between them. Tabs: Line · Basket · Folded,
with a field above them to add something. A thing opens as a page out of its cloth; the editor, the month, running late, the plans and
Settings are sheets.

The first run (`Sources/Features/FirstRun`), five pages:

1. Welcome: a cloth drops on an empty rope.
2. When do you get up, and when do you go to bed? These are the two ends of the line.
3. How much is a good day? It sets when the line says "full".
4. What is on today? Tap ideas or write your own. They hang on the line afterwards.
5. Shall we remind you? With Yes, iOS asks.

## Design

- **World**: a washing line in the open air. Rope, wooden pegs and wheels, woven cloth, a wicker basket, birds, and Lumi, a small sun.
- **One rule**: what you planned hangs, what is free is empty rope. You see how full a day is before you read a word.
- **Type**: SF Rounded for titles and numbers, SF for the rest. All of it scales with Dynamic Type.
- **Surfaces**: rounded cards with a 20 pt margin. No row touches the edge of the screen. Rope, cloth and basket are drawn in code
  (`Sources/Theme/Fabric`); Lumi, the sun and the moon are pictures.
- **Motion**: cloth and rope with weight. A new cloth drops, the rope gives way, pegs go on. A done one is folded up and the pegs fly off.
  The line is pulled over its wheels to another day. Each movement has a quiet form with Reduce Motion.

## Set up in five minutes

1. **Open it.** Double-click `Dayline.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat the
   first time. No key is needed: the paywall uses a built-in mock purchase. Only test builds have it. A release build without a key sells
   nothing, so Pro is never given away.
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file (name, bundle id, version, team, support email, Terms and Privacy
   links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#4C5FD5" --email you@yourapp.com
   ```
   Text on the accent is white in light and near-black in dark, so keep 4.5:1. Replace the three icons in
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024×1024, no text).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create a `pro` entitlement and a default offering with `$rc_annual`, `$rc_monthly` and `$rc_lifetime`
   packages. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste your public `appl_` key.
   `PaywallConfig.style = .revenueCat` shows the paywall from its dashboard.
4. **Change the words.**
   - First run: one file for each page in `Sources/Features/FirstRun`. The ideas: `Sources/Planner/TaskIdea.swift`.
   - Plans: `Sources/Config/PaywallConfig.swift` and `PaywallReason.swift`.
   - Words that the typed line understands: `Sources/Planner/QuickText.swift`. Signs and their words: `Sources/Planner/TaskSymbols.swift`.

## Folder map

```
project.yml               XcodeGen spec the .xcodeproj was generated from
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
setup/                    for SETUP.md: the tables, the paywall prompt and its pictures
Sources/
  App/                    DaylineApp, RootView (first run → plans → app), MainView (tabs), QuickAdd, AlertScheduler
  Config/                 AppConfig and the words and plans of the paywall
  State/                  AppModel (settings, routing, the clock) and its small types
  Data/                   PlannerTask, the one SwiftData model, and its values
  Planner/                the day without views: what occurs when, free time, edits with undo, typed text, alerts
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, buttons; Fabric/ draws rope, cloth and pegs
  Features/               FirstRun, Paywall, Line, Thing, Editor, Basket, Folded, Settings, Linen, Shared
  Resources/              Assets (Lumi, sun, moon, app icon), Info.plist
scripts/check.sh          type-check every Swift file for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app (RevenueCat files are compiled by Xcode, not by this script).
- A repeating thing is one row. What happened on one day is kept in lists of day keys (`completedKeys`, `skippedKeys`), never in copies.
- Minutes of a day may pass 1440: 1470 is half past midnight and belongs to the evening before.
- Left out: calendar import, sync between phones, widgets.
