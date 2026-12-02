# Tallyo — budget and expense tracker (native SwiftUI)

Tallyo turns a monthly budget into one daily number. You log what you spend on an in-app keypad in
three taps, and the "left today" amount on the first tab counts down with every entry. Budgets per
category, a six-month report, a hard paywall and an onboarding that builds the person's plan are all
in the box. Everything stays on the phone: no bank connection, no account, no backend. It is for
people who want to know what they can still spend this month without linking a bank.

## Why this niche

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
  and today or yesterday. Hold delete to clear. On save the Today number counts down.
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
- **Palette** (`Theme.swift`): paper `#F4F2EC`, ink `#14211D`, secondary `#5E6A64`, ledger green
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

## Run it

Open `Tallyo.xcodeproj` in Xcode 26 or later, pick an iPhone simulator or your phone, press Run.
Xcode fetches the RevenueCat package the first time. No key is needed: the paywall uses the mock
purchase, so you can walk onboarding → paywall → tabs straight away. In Settings, debug builds have
"Load sample data" (six months of expenses) and "Reset app" (back to the first launch).

## Connect RevenueCat

1. In App Store Connect create two auto-renewable subscriptions (weekly and yearly) in one group;
   give the yearly one a 7-day free trial.
2. In RevenueCat create the `pro` entitlement, a default offering with `$rc_weekly` and `$rc_annual`
   packages, and attach the products.
3. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key (starts with `appl_`). The statement paywall then shows the real prices and trial.
   Set `PaywallConfig.style` to `.revenueCat` to show a paywall designed in the RevenueCat dashboard
   instead.
4. Test purchases on a device with a Sandbox account or with a StoreKit configuration.

## Rebrand

```bash
scripts/rebrand.sh --name "Pennywise" --bundle com.yourname.pennywise --accent "#1F6F5F"
```

It sets the home-screen name, the bundle id and the light accent (tune the dark accent in
`Sources/Theme/Theme.swift`). Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png`
(1024 × 1024, opaque) and set the support email and legal links in `Sources/Config/AppConfig.swift`.

Prompt for your AI coding agent, run in this folder:

> Rebrand this expense tracker. Read README.md and AGENTS.md first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"`.
> 2. In `Sources/Config/OnboardingConfig.swift` rewrite the copy for `<my audience>` and keep the
>    three question ids (`budget`, `topCategory`, `payday`). Their option ids map to amounts and days
>    in `Sources/Features/Ledger/BudgetPlan.swift`; change those two files together.
> 3. Rewrite the headline, subheadline and three benefits in `Sources/Config/PaywallConfig.swift`.
>    Keep the plan ids and package ids.
> 4. Edit the categories (labels, SF Symbols, default shares) in
>    `Sources/Features/Ledger/SpendingCategory.swift`, and their tints in `Theme.categoryTints`.
> 5. Set the support email and legal URLs in `Sources/Config/AppConfig.swift`, and replace the icon.
> 6. Keep the ledger look: paper, hairline rules, one accent, serif only for money and titles.
> 7. Finish with `scripts/check.sh` passing, and `xcodegen generate` if you added files. No TODOs,
>    placeholder text or unused code.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode set your team under Signing & Capabilities.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   fill in the listing (screenshots, description, privacy policy URL, the two subscriptions).
4. Product › Archive, then Distribute App to upload the build.
5. Test the paywall with a Sandbox account, then submit for review. Apple asks for a terms-of-use
   link in the description of subscription apps; `AppConfig.termsURL` is the same link used in the app.

## Folder map

```
project.yml                 XcodeGen spec the .xcodeproj was generated from
Tallyo.xcodeproj            open this
Config/                     App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  TallyoApp.swift           app entry, model container, environment
  RootView.swift            onboarding → paywall → app, crossfaded
  MainView.swift, AppTab    the four tabs; seeds category limits from the plan
  Config/                   AppConfig, onboarding steps, paywall copy and plans
  State/                    AppModel (routing, answers, currency, reset day, start date), Appearance
  Purchases/                PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                    Theme (palette, spacing, sizes, type), Motion, Rule, LeaderRow,
                            DottedLeader, MoneyText, ScreenHeader, PrimaryButton, press styles, alerts
  Data/                     Expense and CategoryBudget models, LedgerStore, SampleData
  Features/
    Ledger/                 the budget maths (Foundation only): periods, plan, proration, allowance,
                            summary, categories, keypad input, money
    Today/                  Today tab, hero, runway, expense list
    Expense/                add/edit sheet, keypad, category strip, day choice
    Budgets/                Budgets tab, category ring, rows, limit editor sheet
    Report/                 Report tab, six-month chart, category breakdown
    Onboarding/             the ledger onboarding and the plan step
    Paywall/                statement paywall, RevenueCat dashboard paywall
    Settings/               Settings
  Resources/                Assets (icon, accent, launch background), Fonts, Info.plist
scripts/check.sh            type-check every Swift file for iOS, no simulator
scripts/rebrand.sh          display name, bundle id, accent color
```

The React Native files (`app/`, `src/`, `assets/`, `package.json`, `DESIGN-NOTES.md`,
`screenshots/`, `scripts/rebrand.mjs`) are still in the folder for reference and are not used by
the Swift project.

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
