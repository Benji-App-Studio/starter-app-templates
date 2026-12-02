# Tallyo — budget and expense tracker (native SwiftUI)

Tallyo turns a monthly budget into one daily number. You log what you spend on an in-app keypad in
three taps, and the "left today" amount on the first tab counts down with every entry. Budgets per
category, a six-month report, a hard paywall and an onboarding that builds the person's plan are all
in the box. Everything stays on the phone: no bank connection, no account, no backend. It is for
people who want to know what they can still spend this month without linking a bank.

## Why this niche

Budgeting is a permanent App Store search term and the leaders charge $99–109 a year, so a manual
tracker at $39.99 undercuts them while looking premium. The daily number and the month runway give
control in the first minute with no bank connection, so the app is cheap to run and fast to approve.

| App | Monthly | Yearly | Trial | Source |
|---|---|---|---|---|
| Copilot | $18 | $109 | 1 month | [App Store](https://apps.apple.com/us/app/copilot-track-budget-money/id1447330651) |
| YNAB | $14.99 | $109 | 30 days | [App Store](https://apps.apple.com/us/app/ynab/id1010865877) |
| Monarch | $14.99 | $99.99 | 7 days | [Penny Hoarder](https://www.thepennyhoarder.com/budgeting/best-budgeting-apps/), [Kiplinger](https://www.kiplinger.com/personal-finance/how-to-save-money/best-budgeting-apps) |
| Rocket Money | free + $6–12 pay what you want | | | same |
| Buddy | $9.99 | $49.99 | | same |

Price pattern used by the template: a weekly plan and a yearly plan with a 7-day trial, yearly
pre-selected. Revenue signals: Copilot about $100K/month ([Adapty](https://adapty.io/paywall-library/copilot-track-budget-money/))
to $250–310K/month ([ScreensDesign](https://screensdesign.com/showcase/copilot-track-budget-money)).

## Features

- Onboarding on one ledger page: monthly budget, biggest spending category, payday. Each answer
  collapses into a ruled line ("Monthly budget ........ $2,750"), the daily number under the answers
  is rewritten as you pick, and the last step writes the plan in line by line from the answers.
- Hard paywall as a printed statement: the daily number from the plan, what is included, weekly and
  yearly plans with dotted leaders to their prices, the weekly price and the saving on yearly, and
  the trial as dated statement lines. RevenueCat, with a built-in mock so it runs without keys.
- Today: the daily allowance in a large serif numeral over the month runway (one ruled cell per day,
  filled with what that day cost, today outlined, a dotted daily-plan line), then spending grouped
  by day. The add button is pinned above the tab bar.
- Add and edit expense: a sheet with an in-app keypad (no system keyboard), a category strip, a note
  and today or yesterday. Hold delete to clear. The keypad says why a key did nothing (eighth whole
  digit, a second decimal separator, a third decimal) and uses the region's separator. On save the
  Today number counts down; after a delete an Undo line stays for a few seconds.
- Budgets: a ring where each category owns an arc as long as its limit and fills it as it spends,
  then one ruled line per category with what is left and a meter rule. Limits are edited on the
  same keypad.
- Report: six months of bars against the budget line, the selected month by category, every expense
  of that month.
- Settings: monthly budget, reset day, currency, delete all expenses, theme (system, light, dark),
  status, restore, manage subscription, terms, privacy, rate, contact, version. In debug builds:
  load sample data (six months) and reset app.
- The budget maths of the React Native version, line for line: daily allowance, pace against plan,
  the first month prorated from the day onboarding finished, budget months that start on the 1st,
  15th or 25th (clamped in short months), category limits seeded from the answers.

## Screens

| Screen | What is on it |
|---|---|
| Onboarding (5 steps on one screen) | Back and progress rules fixed at the top, the ledger page heading (name, date, double rule), answered questions as ruled lines, the running "Your daily number" line, the current question with its answers as ruled lines; Continue fixed at the bottom |
| Your plan (last onboarding step) | Days in this month and the three biggest category budgets written in one after another, then the daily number set under a double rule; Get started enables when the plan is built |
| Paywall | Page heading, "Your plan is ready", the daily number and three included items as statement lines, the two plans with leaders and the saving, the trial as Today / Day 5 / Day 7 lines with dates; the button, footnote, Restore, Terms and Privacy pinned at the bottom |
| Today | Month as the title and days left, "Left today" numeral, the subline (left this month and under or over plan), the runway, spent and daily plan, spending by day; Add expense pinned |
| Add / edit expense | Typed amount, category strip, note on a ruled line, day choice, the keypad, Add expense or Save changes; Close, and Delete with a confirmation when editing |
| Budgets | Title with the month and budget, the category ring with the month's spend in the middle, one line per category with a meter |
| Category limit | Category symbol, "Monthly limit", the typed limit, what was spent this month, the keypad, Save limit; Remove limit with a confirmation |
| Report | "Spent in November" in serif, six tappable bars and the dotted budget line with a legend, under or over the budget, by category with shares, every expense of the month |
| Settings | A ruled page: Budget, Appearance, Subscription, About, and Development in debug builds |

## Design decisions

- **World**: a paper ledger and a bank statement: ink on paper, hairline rules, dotted leaders, one
  ledger green. Character: calm, exact, adult.
- **Palette** (`Theme.swift`, the accent from `Config/App.xcconfig`): paper `#F4F2EC`, ink `#14211D`, secondary `#5E6A64`, ledger green
  `#1F6F5F`, over budget `#B8452E`. Dark: paper `#101614`, the raised sheet `#18201D`, green `#6FB59E`,
  over `#E38A73`. Eight muted category tints appear only where categories must be told apart (the
  ring, its rows, the report breakdown); everywhere else a category is its SF Symbol in the
  secondary color.
- **Type**: DM Serif Display for money and screen titles (`Font.custom(_:size:relativeTo:)`, so it
  scales with Dynamic Type), system SF for everything else. Every number uses tabular figures,
  one line and a minimum scale factor.
- **Surfaces**: cardless. Content sits on the paper separated by hairline rules like ledger lines,
  amounts align right in one column. The only raised object is the keypad sheet (a lifted paper).
  No shadows, no gradients.
- **Navigation**: `TabView` with the `Tab` API: Today, Budgets, Report, Settings. Sheets for the
  expense and the category limit. `RootView` crossfades onboarding → paywall → app.
- **Signature interaction**: the "left today" numeral over the runway, and the keypad sheet.
  `TodayLedger` builds a SwiftData query for the current budget month; `PeriodSummary` and
  `Allowance` turn it into the number. The numeral is `MoneyText`, which uses
  `.contentTransition(.numericText(value:))` with the smooth `Motion.count` curve, so when the sheet
  saves and dismisses the number counts down to its new value while today's runway cell grows to
  its new height. The keypad is a ledger calculator: digits separated by hairline rules, a pressed
  key only darkens the paper under it. The success haptic fires on save.
- **Onboarding form**: one `OnboardingView`. The header (back, progress rules) and the button never
  move. Answered questions are rows of a `ForEach` above the question slot and appear with an opacity
  transition, so each answer collapses into its ruled line; the question slot is a `ZStack` whose
  content is keyed by step id with `Motion.stepTransition` (old content fades in place, new content
  fades in rising 10 pt). Nothing is pushed or paged. The plan step's build moment writes four lines
  and then the total, 280 ms apart (about 1.4 s), from the real answers; Reduce Motion shows it at once.
- **Paywall form**: a printed statement on the same paper, with the pinned button where the
  onboarding button was.
- **Motion tempo**: calm. One curve family, `.smooth`, 0.30–0.40 s; no bounce, no looping animation.
  Under Reduce Motion numbers crossfade instead of counting, bars and cells change without moving and
  step changes are plain fades.

## Set up in five minutes

1. **Open it.** Double-click `Tallyo.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase,
   so you can walk onboarding → paywall → tabs straight away. In debug builds Settings has "Load sample
   data" (six months of expenses) and "Reset app" (back to the first launch).
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and the accent colours (ledger green
   `1F6F5F` / `6FB59E` out of the box). Or run:
   ```bash
   scripts/rebrand.sh --name "Pennywise" --bundle com.you.pennywise --accent "#1F6F5F" --accent-dark "#6FB59E" --email you@pennywise.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024, opaque).
3. **Connect RevenueCat.** In App Store Connect create a weekly and a yearly auto-renewable
   subscription in one group (give the yearly one a 7-day free trial). In RevenueCat create the `pro`
   entitlement and a default offering with `$rc_weekly` and `$rc_annual` packages attached to those
   products. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste
   your public iOS key (starts with `appl_`). The statement paywall then shows the real prices and trial.
   Set `PaywallConfig.style` to `.revenueCat` if you want the paywall designed in the RevenueCat dashboard.
   Test purchases on a device with a Sandbox account or with a StoreKit configuration.
4. **Change the words.** Onboarding questions, paywall copy and plans are in `Sources/Config/`. The
   spending categories (labels, SF Symbols, default shares) are in
   `Sources/Features/Ledger/SpendingCategory.swift`, their tints in `Theme.categoryTints`.
5. **Hand the rest to your AI tool.** Run in this folder:

> Read README.md and AGENTS.md first. In `Sources/Config/OnboardingConfig.swift` rewrite the copy for
> `<my audience>` and keep the three question ids (`budget`, `topCategory`, `payday`); their option ids
> map to amounts and days in `Sources/Features/Ledger/BudgetPlan.swift`, so change those two files
> together. Rewrite the headline, subheadline and three benefits in `Sources/Config/PaywallConfig.swift`
> and keep the plan and package ids. Keep the ledger look: paper, hairline rules, one accent, serif only
> for money and titles. Finish with `scripts/check.sh` passing, and `xcodegen generate` if you added
> files. No TODOs, placeholder text or unused code.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode set your team under Signing & Capabilities.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   fill in the listing (screenshots, description, privacy policy URL, the two subscriptions).
4. Product › Archive, then Distribute App to upload the build.
5. Test the paywall with a Sandbox account, then submit for review. Apple asks for a terms-of-use
   link in the description of subscription apps; `TERMS_URL` in `Config/App.xcconfig` is the same link
   the app uses.

## Folder map

```
project.yml                 XcodeGen spec the .xcodeproj was generated from
Tallyo.xcodeproj            open this
Config/                     App.xcconfig (the one setup file: name, bundle id, team, links, accent),
                            Secrets.example.xcconfig (RevenueCat key)
Sources/
  TallyoApp.swift           app entry, model container, environment
  RootView.swift            onboarding → paywall → app, crossfaded
  MainView.swift, AppTab    the four tabs; seeds category limits from the plan
  Config/                   AppConfig (reads App.xcconfig), onboarding steps, paywall copy and plans
  State/                    AppModel (routing, answers, currency, reset day, start date), Appearance
  Purchases/                PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                    Theme (palette, spacing, sizes, type), Motion, Rule, LeaderRow,
                            DottedLeader, MoneyText, ScreenHeader, PrimaryButton, press styles, alerts
  Data/                     Expense and CategoryBudget models, LedgerStore, SampleData
  Features/
    Ledger/                 the budget maths (Foundation only): periods, plan, proration, allowance,
                            summary, categories, keypad input, money
    Today/                  Today tab, hero, runway, expense list
    Expense/                add/edit sheet, keypad and its messages, category strip, day choice,
                            the Undo line after a delete
    Budgets/                Budgets tab, category ring, rows, limit editor sheet
    Report/                 Report tab, six-month chart, category breakdown
    Onboarding/             the ledger onboarding and the plan step
    Paywall/                statement paywall (plan skeleton and retry), RevenueCat dashboard paywall
    Settings/               Settings
  Resources/                Assets (icon, accent, launch background), Fonts, Info.plist
scripts/check.sh            type-check every Swift file for iOS, no simulator
scripts/rebrand.sh          fills in Config/App.xcconfig from the command line
```

## Checks and what is untested

- `scripts/check.sh` passes: it type-checks every Swift file for iOS 26 with Swift 6 and MainActor
  default isolation. The RevenueCat files are skipped by `#if canImport` there and compile in Xcode
  once the package resolves.
- The budget maths in `Features/Ledger/` was compiled on the Mac and checked against the React
  Native numbers: the plan for the $2,000–3,500 band with food on top ($830, $360, $240, $360, $480,
  $240, $120, $120), a start on Nov 27 with $2,750 giving $366.67 for the month and $91.66 left
  today, short-month start days, keypad input and formatting.
- Nothing was run in a simulator or built with `xcodebuild`. Untested at runtime: the layout on
  small phones and at accessibility text sizes, the per-month SwiftData queries, the custom font
  registration (`UIAppFonts` lists `DMSerifDisplay_400Regular.ttf`; the code uses the PostScript
  name `DMSerifDisplay-Regular`), the keypad long-press, and the RevenueCat path.
- Data: `Expense` (amount in cents, category id, note, time) and `CategoryBudget` (one monthly limit
  per category; 0 means no limit). A budget month runs from the reset day to the next;
  `BudgetPeriod.containing(_:startDay:)` is the only place that decides it.

### Polish pass

- One setup file: `Config/App.xcconfig` carries name, bundle id, version, team, support email, links
  and both accents; `AppConfig` reads them through Info.plist and `Theme.accent` derives from them.
- Paywall: redacted plan and trial lines while prices load, "Plans did not load" with Try again on
  failure, purchase errors that say nothing was charged, success haptic when the purchase lets the
  person in, 44 pt Restore, Terms and Privacy targets.
- Keypad: a reserved line under the amount says why a key was refused (with a warning haptic and a
  VoiceOver announcement); the decimal key, its label and the typed amount use the region's
  separator; key faces stop growing at the first accessibility size.
- Note field: Return closes the keyboard, the sheet scrolls so the amount and category strip stay in
  view, it dismisses interactively, and the last ten characters of the 60-character limit are counted.
- Delete: still confirmed, then an Undo line above the Add button (Today) or tab bar (Report); it
  stays while VoiceOver is on. Failed saves, deletes, limit changes, delete-all and Contact us with no
  mail app each say what happened and what to do.
- Empty and no-budget states: a month with nothing logged offers Add an expense or Show this month;
  Today with no limits offers Set limits in Budgets; Budgets with no limits says how to add one.
- Dynamic Type: leader rows, expense, budget and breakdown rows, the hero's summary line, day chips,
  plan details, the paywall links and the ledger heading stack at accessibility sizes; the paywall
  footnote moves into the page there; the ring centre caps at the largest standard size.
- VoiceOver: the hero reads as one sentence, the six-month chart has a summary, the hidden Back on the
  first step is not focusable.
- Tokens: drawing strokes, opacities and sizes moved into `Theme`; the hold-to-clear time into `Motion`.
- Needs a device or simulator to confirm: keyboard avoidance around the note, the accessibility-size
  layouts, hold-to-clear on the delete key, the Undo line's place above the tab bar, hairlines in dark
  mode, the Contact us fallback, and the RevenueCat path (not compiled by `scripts/check.sh`).
