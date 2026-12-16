# Tallyo — budget planner on watercolour paper (native SwiftUI)

Tallyo is a budget planner that feels like a paper notebook. Headings are in handwritten script,
big figures in an italic serif, and soft watercolour washes sit on textured paper. Each budget period
(day, week, fortnight, month or year) shows four things:

- what came in and what went out;
- how much of the budget is left, as a tick bar;
- each category against its limit;
- every transaction, by day or on a calendar.

Accounts track net worth, with goal bars for savings and debts. Everything stays on the phone:
there is no bank connection, no account and no backend.

The template copies the flow, screens and motion of **Fleur – Budget Planner**. The brand, logo,
copy and art are not copied. Every image is our own, generated on Sume (prompt log kept outside
the repo).

## Why this niche

Budgeting is a permanent App Store search term, and the leaders charge $99–109 a year. A
manual planner that runs fully on the phone undercuts them and is cheap to run and quick to get
approved. The template sells a one-time lifetime unlock instead of a subscription; that is the
pitch the reference app uses.

| App | Monthly | Yearly | Source |
|---|---|---|---|
| Copilot | $18 | $109 | [App Store](https://apps.apple.com/us/app/copilot-track-budget-money/id1447330651) |
| YNAB | $14.99 | $109 | [App Store](https://apps.apple.com/us/app/ynab/id1010865877) |
| Monarch | $14.99 | $99.99 | [Kiplinger](https://www.kiplinger.com/personal-finance/how-to-save-money/best-budgeting-apps) |
| Buddy | $9.99 | $49.99 | [Penny Hoarder](https://www.thepennyhoarder.com/budgeting/best-budgeting-apps/) |

## Features

- **Onboarding** (seven steps):
  1. Welcome, with a watercolour sweet pea and a script title.
  2. "How did you hear about Tallyo?"
  3. What you want to save for (multi-choice).
  4. Your main financial goal (multi-choice).
  5. A tour of a budget.
  6. A tour of savings goals.
  7. A wall of reviews drifting upward.

  The first "save for" pick becomes a savings account with a goal on the Accounts tab
  (`OnboardingConfig.goalAccounts`).
- **Paywall**: soft, with a lifetime purchase. It has a launch-offer badge, four benefits with
  emoji, the price struck through against a compare-at price, "Pay once. No subscription!",
  Restore, Terms and Privacy. You can close it. RevenueCat runs it, with a built-in mock so it works
  without keys.
- **Home**:
  - the period navigator and the settings gear;
  - a premium card, with a wash in the corner;
  - Summary: balance, income and expenses, split by dashed rules;
  - the overall budget tick bar ("$750 left out of $2,235");
  - Income;
  - Expenses: each category with its spend, its limit and a thin progress line.

  A budget prompt card appears until a budget is set. The budget editor sets an automatic or a
  manual total, category limits and carry-over.
- **Add / edit transaction** (a sheet):
  - an expense, income or transfer pill;
  - a large italic amount;
  - category, date, an account chip row, repeating, paid and a note.

  Categories open in a searchable grid, where you can add a new category.
- **Transactions**: a list grouped by day (a watercolour day badge, the weekday in script and the
  day's net). Each row has a paid check. The calendar view marks the days that have spending.
  Search, and a filter by kind, category, account and paid.
- **Insights**: an expenses / income toggle and a hatched donut with the total in the middle. Below
  it, each category with its share and amount.
- **Accounts**: net worth in a large italic serif and a dashed card per account. Savings and loans
  get a goal bar with a percentage. Transfer balance and Create new account.
- **Tutorial**: a support card, four watercolour guide tiles that open guides, and an FAQ.
- **Settings** (sheet from the Home gear):
  - **Budget**: categories, budget, carry over, month start day, first day of week.
  - **Transactions**: currency, default account, paid by default, decimals.
  - **App**: theme, haptics.
  - **Data**: export CSV, delete all data.
  - **Premium**: upgrade, restore, manage.
  - **Support**: contact, rate, terms, privacy, version.
  - **Debug builds only**: Load sample data, Reset app.
- **Free tier** (`Sources/Config/FreeTier.swift`): 2 accounts. Repeating transactions and CSV export
  are premium.

## Screens

| Screen | What is on it |
|---|---|
| Welcome | Sprig art, "Welcome to" in script, the app name, a one-line promise, Get started |
| Question steps | Progress, a serif-italic question, option cards (an SF Symbol or emoji and a label); the selected card gains a rose edge and a filled check; Continue |
| Budget tour | A sample budget: categories with spent / limit lines, explained in one sentence |
| Goals tour | Sample goal cards with tick bars and centred percentages |
| Reviews | Placeholder review cards drifting up behind a fade, Continue |
| Paywall | Heart art, launch-offer badge, headline, four benefit rows, a price card with the compare-at price, Get now, links, close |
| Home | Period navigator, premium card, Summary, budget tick bar, Income, Expenses with limits; + button |
| Budget editor | Automatic or manual total, carry over, a limit field per category |
| Transaction sheet | Kind pills, amount, category, date, account chips, repeating, paid, note |
| Category picker / editor | Search, a 3-column grid of category cells, + to add a new one (name, symbol, colour, kind) |
| Transactions | Calendar toggle, period navigator, filter, search; day groups; calendar grid |
| Filter | Chips for kind, paid state, accounts, repeats and categories; applies as you tap; Reset |
| Insights | Kind toggle, hatched donut, category shares |
| Accounts | Net worth, account cards with goal bars, Transfer balance, Create new account |
| Account editor | Name, group and type, opening balance, goal or debt amount, delete |
| Tutorial | Support card, guide tiles, FAQ rows that expand |
| Settings | The sections above: a coloured symbol per row, native menus and switches, solid hairlines |

## Design decisions

- **World**: a planner notebook. Watercolour on cold-press paper, script headings, dashed rules.
  **Character**: soft, feminine, calm.
- **Palette** (`Theme.swift`; the accent comes from `Config/App.xcconfig`):

  | Role | Light | Dark |
  |---|---|---|
  | Paper (flat; the texture image sits on top) | `#F6F3EE` | `#2A2324` |
  | Ink | `#221C1E` | `#F3ECEC` |
  | Accent (raspberry) | `#D4537E` | `#E57FA0` |
  | Positive | `#3F9E5E` | `#7FCB92` |
  | Over | `#D0473C` | `#F07F72` |

  Eight watercolour category tints come from `Theme.categoryColors`.
- **Type**:
  - **Mrs Saint Delafield** (OFL): script headings such as Summary, Income, Expenses and weekdays.
  - **Cormorant Garamond Italic** (OFL): amounts and questions.
  - **SF**: everything else.

  Both custom fonts use `relativeTo:`, so they scale with Dynamic Type. Uppercase tracked captions
  are used for labels.
- **Surfaces**:
  - Paper texture fills every screen (`PaperBackground`).
  - Cards are dashed outlines (`dashedCard`) or a raised paper card (`paperCard`).
  - There are no shadows.
  - Buttons are a solid raspberry capsule (`.solid`) or an outlined capsule (`.outline`).
  - The tab bar is the system Liquid Glass bar.
- **Data drawings**:
  - `TickBar`: a row of vertical ticks drawn with Canvas, used for the budget, goals and debts.
  - `HatchedDonut`: segments with diagonal hatching.
  - `DayBadge`: a watercolour blot behind the day number.
- **Motion**: `.smooth` at 0.3–0.45 s, with no bounce. Steps slide and fade. The only loop is the
  slow drift of the reviews. With Reduce Motion, everything is plain fades and the reviews stand
  still. Numbers count with `.numericText`.

## Set up in five minutes

1. **Open it.** Double-click `Tallyo.xcodeproj` (Xcode 26 or later), pick an iPhone simulator and
   press Run.
   - No RevenueCat key is needed: the paywall uses a built-in mock purchase.
   - In debug builds, Settings has **Load sample data** (four accounts and about four months of
     transactions) and **Reset app**.
2. **Make it yours.** `Config/App.xcconfig` is the only setup file. Fill in:
   - name, bundle id and team id;
   - support email;
   - Terms and Privacy links;
   - accents (`D4537E` / `E57FA0` out of the box).

   Replace `AppIcon.appiconset/icon.png` (1024 × 1024, opaque).
3. **Connect RevenueCat.**
   1. In App Store Connect, create a non-consumable lifetime product.
   2. In RevenueCat, create the `pro` entitlement and a default offering with a `$rc_lifetime`
      package.
   3. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste your public
      `appl_` key.

   Plans, badge, benefits and the compare-at price are in `Sources/Config/PaywallConfig.swift`.
   Set its style to `.revenueCat` to use a paywall designed in the dashboard instead.
4. **Change the words.**
   - Onboarding questions and steps: `Sources/Config/OnboardingConfig.swift`.
   - Reviews: `Sources/Config/SampleReviews.swift`. They are **placeholders**; replace them with
     real ones before you ship.
   - Free-tier limits: `Sources/Config/FreeTier.swift`.
   - Default categories: `Sources/Data/DefaultCategories.swift`.
   - Guides and FAQ: `Sources/Features/Tutorial/TutorialContent.swift`.
5. **Hand the rest to your AI tool.** In this folder, ask:

> Read README.md and AGENTS.md first. Rewrite the onboarding copy in `Sources/Config/OnboardingConfig.swift`
> and the paywall copy in `Sources/Config/PaywallConfig.swift` for `<my audience>`, keep the question,
> plan and package ids. Replace `SampleReviews` with real reviews. Keep the paper, script headings and
> one accent. Finish with `scripts/check.sh` passing and `xcodegen generate` if you added files.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/).
2. Set your team under Signing & Capabilities.
3. In [App Store Connect](https://appstoreconnect.apple.com), create the app with the same bundle
   id, the lifetime in-app purchase and the listing.
4. Product › Archive, then Distribute App.
5. Test the purchase with a Sandbox account and submit.

## Folder map

```
project.yml                 XcodeGen spec
Tallyo.xcodeproj            open this
Config/                     App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  TallyoApp.swift           entry, SwiftData container (Entry, Category, Account)
  RootView.swift            onboarding → paywall → app; the paywall sheet
  MainView.swift, AppTab    five tabs; seeds categories and catches up repeating entries
  Config/                   AppConfig, onboarding questions and steps, paywall copy and plan,
                            FreeTier, placeholder reviews
  Model/                    kinds, account groups and types, repeat rules, budget frequency,
                            Period, Money, PeriodTotals, BudgetMath (auto / manual / carry over)
  Data/                     Entry, Category, Account models, DefaultCategories, LedgerStore,
                            SampleData, SeededRandom
  State/                    AppModel (routing, answers, every setting), Appearance
  Purchases/                PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                    Theme tokens, PaperBackground, ScriptTitle, NavTitle, CaptionText,
                            DashedLine, DashedRule and HairlineRule, dashed and paper cards, buttons, chips,
                            CategoryDisc, DayBadge, TickBar, HatchedDonut, PeriodNavigator,
                            AddButton, CheckCircle, FlowLayout, Motion
  Features/
    Onboarding/             welcome, question steps, budget and goals tours, reviews
    Paywall/                lifetime paywall, price card, links, RevenueCat dashboard paywall
    Home/                   header, premium card, summary, budget bar, income, expenses,
                            budget prompt and editor
    Transactions/           list, day groups, rows, calendar, filter
    Insights/               kind toggle, donut, share rows
    Accounts/               net worth, account cards
    Tutorial/               support card, guide tiles and sheet, FAQ
    Settings/               settings sheet, sections and rows, currency list, categories, CSV
    Shared/                 transaction editor, category picker and editor, account editor,
                            form rows, amount field, sheet toolbar
  Resources/                Assets (paper, sprig, heart, washes, icon), Fonts (+ OFL), Info.plist
scripts/check.sh            type-checks every Swift file for iOS 26, Swift 6, MainActor default
scripts/rebrand.sh          fills in Config/App.xcconfig from the command line
```

## Checks and notes

`scripts/check.sh` passes with 0 warnings, and the template was QA'd in the iPhone simulator:

- onboarding from start to finish, and the paywall (closes);
- every tab, empty and with sample data;
- the transaction sheet, category picker, calendar and Settings;
- light and dark mode;
- the largest accessibility text size. At that size the summary figures and transaction rows
  stack, and top bars stop growing at XL.

Not covered at runtime: the RevenueCat path with real keys, CSV export to Files, and Contact
support without a mail account.
