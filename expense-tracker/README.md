# Tallyo

A native SwiftUI budget planner that works like paper envelopes. Each thing you spend on has an envelope with banknotes in it, and the notes
stand out as far as there is money left. Write an entry and a note flies out. When a new month starts, every envelope is filled again. What
you save for has an envelope too, and a goal that is reached gets a wax seal. Everything stays on the phone in SwiftData; there is no
account and no bank login. iOS 26, Swift 6, SwiftUI only, light and dark.

The flow: six short pages that fill the first envelopes, a soft paywall, then four tabs. All art, copy and colours were made for this template.

## Features

- **Envelopes**: what is left to spend, what that is a day, and an envelope for every budget. An empty one is flat, a full one stands open,
  and one that went over says by how much. The arrows go to other periods.
- **An envelope's page**: what went out, the last six periods against the budget, move money, change it.
- **Move money** from one envelope to another, for this period only. The budgets stay as they are.
- **Fill the envelopes**: a budget for each, as the sum of the envelopes or from a fixed sum. Per day, week, two weeks, month or year, from
  the day you choose. With Carry over, what is left stays in its envelope.
- **A new period** starts with a page of its own: the envelopes are filled, and what was left can go to a savings account.
- **New entry**: money out, in, or from one account to another; the envelope on top shows what will be left while you type. Repeats, paid
  or not paid, a note.
- **Activity**: every entry by day, or a calendar with the days you spent on; search and filters; hold a row to change, tick or delete it.
- **Insights**: one banknote cut into the parts that went out, each part with its change since the last period, and the last six periods.
- **Accounts**: daily spending, savings as envelopes with a goal, debts with what is paid off.
- **Settings**: categories and their order, the period, currency, usual account, paid by default, cents, theme, haptics, CSV export, help,
  delete all data, and in debug builds sample data and a full reset.
- Dynamic Type up to the largest size, VoiceOver, Reduce Motion.

### Free and Premium

The paywall is soft: the X opens the app. All envelopes and entries are free, and two accounts (`Sources/Config/FreeTier.swift`). Premium
adds accounts without a limit, entries that repeat, and the export to CSV. Each lock opens the price page with its own title
(`PremiumFeature`). The template sells one payment, $9.99, as a mock plan in `Sources/Config/PaywallConfig.swift`. Set the real price in
App Store Connect. The price page also has rows for more than one plan, if you want to sell subscriptions.

## Screens

First run → price page → app, in `RootView` by `AppModel.stage`. Tabs: Envelopes · Activity · Insights · Accounts, and a round button for a
new entry. The pages of envelopes and accounts are pushed; editors, the fill page, settings and the price page come as sheets.

The first run (`Sources/Config/OnboardingStep.swift`), six pages:

1. Welcome: an envelope opens and the app writes its name.
2. How often does money come in? It sets the length and the first day of a period.
3. How much is there to spend? And the currency. "I do not know it yet" is fine.
4. Which envelopes do you want? 5. Fill them: a first split, ready to change.
6. Do you save for something? It becomes a savings envelope with the amount as its goal.

## Design

- **World**: a desk with paper envelopes on it. Watercolour paper in eight colours, green banknotes, red sealing wax.
- **One rule**: how far the notes stand out says how much is left. It holds on the first page, in the editor, and for savings.
- **Type**: Cormorant Garamond Italic for titles, names and big amounts; Mrs Saint Delafield only when the app writes something itself
  (its name, a new month); SF for the rest. All of them scale with Dynamic Type. Both fonts are under the OFL (`Sources/Resources/Fonts`).
- **Surfaces**: a fine paper texture, rounded cards, a 20 pt margin everywhere. No row touches the edge of the screen.
- **Motion**: flaps, notes and paper. Pages lie next to each other; the first run goes into an envelope and the app comes out of it. Each
  movement has a quiet form with Reduce Motion.

## Set up in five minutes

1. **Open it.** Double-click `Tallyo.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat the
   first time. No key is needed: the paywall uses a built-in mock purchase. In Settings › Development (debug builds) there is "Load sample
   data" and "Reset the app".
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file (name, bundle id, version, team, support email, Terms and Privacy
   links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Pocket Plan" --bundle com.you.pocketplan --accent "#2F6F8F" --accent-dark "#8CC4DD" --email you@pocketplan.app
   ```
   Text on the accent is white in light and near-black in dark, so keep 4.5:1. Replace `icon.png` and `icon-dark.png` in
   `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024×1024, no text).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create a non-consumable product in App Store Connect, a `pro` entitlement and a default offering with a
   `$rc_lifetime` package. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste your public `appl_` key.
   `PaywallConfig.style = .revenueCat` shows the paywall from its dashboard.
4. **Change the words.**
   - First run: the choices, the first split and the goals are in `Sources/Config/FirstRunConfig.swift`, the pages in `Features/Onboarding`.
   - Starter categories: `Sources/Data/DefaultCategories.swift`. Their names are used in `FirstRunConfig` too.
   - Paywall: `Sources/Config/PaywallConfig.swift` and `PremiumFeature.swift`. Free tier: `FreeTier.swift`.
   - Guides and questions in Help: `Sources/Features/Help/HelpContent.swift`.
5. **Hand the rest to your AI tool.** In this folder, ask:

> Read README.md and AGENTS.md first. Make this budget planner for `<my audience>`: change the starter categories, the first split and the
> goals, and the words of the first run and the paywall. Keep the plan and package ids, the envelopes and the one accent colour. Claim only
> what the app does. Finish with `scripts/check.sh` passing, and `xcodegen generate` if you added files.

## Connect your own accounts

[SETUP.md](SETUP.md) goes through App Store Connect, Superwall, Supabase and Mixpanel, with all code that is needed. It comes with the tables
([`setup/supabase.sql`](setup/supabase.sql)), a prompt that builds the paywall in Superwall ([`setup/superwall-prompt.md`](setup/superwall-prompt.md))
and pictures of it ([`setup/paywall/`](setup/paywall)).

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) and set your team under Signing & Capabilities.
2. In [App Store Connect](https://appstoreconnect.apple.com), create the app with the same bundle id, the in-app purchase and the listing.
3. Product › Archive, then Distribute App. Test the purchase with a sandbox account, then submit.

## Folder map

```
project.yml                 XcodeGen spec
Tallyo.xcodeproj            open this
Config/                     App.xcconfig (the one setup file), Secrets.example.xcconfig
SETUP.md, setup/            your accounts: guide, tables, paywall prompt and pictures
Sources/
  TallyoApp.swift           entry, SwiftData container
  RootView.swift            first run → price page → app, and the envelope between them
  Shell/                    the four tabs, the bar, the new-entry button
  Config/                   the words and numbers that you change
  State/                    AppModel (where the person is, every setting), Appearance
  Model/                    periods, money, and Board: what is in each envelope
  Data/                     Entry, Category, Account, EnvelopeMove, LedgerStore, starter and sample data
  Envelope/                 the envelope, the banknote, the wax seal, the rolling amount
  Purchases/                PurchaseService with a mock and RevenueCat, PurchaseStore
  Theme/                    colours, spacing, type, motion, cards, buttons
  Features/                 one folder for each screen; Shared has the editors and rows
  Resources/                Assets, Fonts (+ OFL), Info.plist
scripts/check.sh            type-checks every Swift file for iOS 26, Swift 6, MainActor default
scripts/rebrand.sh          fills in Config/App.xcconfig from the command line
```

## Checks and notes

`scripts/check.sh` and the Xcode build pass with 0 warnings. Tested in the iPhone simulator: the whole first run; every screen empty, with
sample data and with very long names and amounts; light and dark; a small screen; the largest text size; Reduce Motion; the names VoiceOver
reads; a purchase that works, is cancelled, waits, or fails; an update over the version before with its data; delete all data. The sums
were tested with random budgets and periods in six time zones.

Not tested: the real RevenueCat purchase, and a real iPhone. The app sends no reminders and does not sync between devices.
