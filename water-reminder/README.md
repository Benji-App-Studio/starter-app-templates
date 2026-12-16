# Sipwell

A water tracker with a friend to fill. Every drink you log pours into today's character as a band of
its own colour; reach your goal and the character comes to life in full colour with confetti. Twenty
drinks counted by how much they really hydrate, a new character for every goal met, ten-day
challenges with characters to win, short illustrated tips, smart reminders that skip themselves when
you just drank, and a calendar of every day. Built natively in SwiftUI. Everything stays on the
phone: no account, no backend.

## Why this niche

Water trackers convert on charm. Waterllama sits near the top of Health & Fitness with 165K ratings
and makes about $100K/month (Adapty) on a character-collecting loop; WaterMinder makes about
$35K/month (ScreensDesign). This template follows the screen-by-screen structure of the category
leader: onboarding that logs a real first sip and builds the goal from a short quiz, a soft paywall
with a lifetime plan and a yearly trial, and a single home screen with the character at its centre.
All characters, art, names and copy are our own.

| App | Price | Source |
|---|---|---|
| Waterllama | $0.99–3.99/mo, $8.99–24.99 lifetime; ~$100K/mo | [App Store](https://apps.apple.com/us/app/water-tracker-waterllama/id1454778585), [Adapty](https://adapty.io/paywall-library/water-tracker-waterllama/) |
| WaterMinder | $2.99/mo, $14.99–29.99/yr, 7-day trial | [App Store](https://apps.apple.com/us/app/water-tracker-by-waterminder/id653031147) |
| Plant Nanny | $7.99/mo, $69.99/yr | [App Store](https://apps.apple.com/us/app/plant-nanny-cute-water-tracker/id1424178757) |

Price pattern used here: Lifetime $24.99, yearly $9.99 with a 7-day free trial (the mock paywall
shows these; real prices come from App Store Connect through RevenueCat).

## Screens

1. **Onboarding** (six steps, then the paywall)
   - *Intro*: a three-page carousel that turns by itself, each page a small drink icon, a title ("Log
     every drink", "Fill up your friend", "Make it a habit") and a character, then GET STARTED.
   - *Units*: the empty character under a card that rises from the bottom: "Which units do you use?",
     oz or ml. SKIP sits quietly top right on the skippable steps.
   - *Log your first drink*: the empty starter character over one breathing cup; tapping it opens the
     real add sheet, the drink is logged, the character fills and onboarding moves on.
   - *Gentle nudges*: the copy, then a sample notification sliding over an illustrated scene inside a
     speech bubble; REMIND ME TO DRINK asks for permission; SKIP leaves reminders off.
   - *Goal quiz* on a blue page under a wavy waterline, with Pip floating by: "Typical goal ⓘ 2,000 ml"
     and WORK OUT MY GOAL, then one sheet (no title, an X) that walks through sex (5 answers), weight
     (a two-column wheel, kg or lbs), activity (3) and weather (4). The summary shows the
     recommendation, the four answers as capsules to change, CUSTOM GOAL (a wheel) and a small DONE in
     the corner. "Your answers stay on this phone."
   - *Plan loader*: four rings of dots around Pip's face while "Reading your answers", "Tuning your
     daily goal" and "Getting your friend ready" fill in their own colours.
2. **Paywall** (soft, X to close; shown once after onboarding, then from any Pro feature or Settings):
   art and a coloured check line that change together every few seconds with what Pro unlocks, "Make
   every sip count", "Lifetime, pay once" and "Save with yearly" (price struck through, a SAVE 40%
   tab, "Cancel anytime"); the chosen yearly card shows "No payment until <date>" and "Remind me
   before the trial ends" (schedules a notification two days before). The trial switch, the button
   ("Start my 7 days free" in navy, or "Continue"), what Pro includes, Restore, Terms, Privacy.
3. **Home** (one screen, no tab bar): the streak badge (opens History) and Settings; today's amount
   with "Hydrated · 52% of today's goal" (tap for what is left); the character filling with stacked drink
   colours and a gentle ripple; the drink carousel with the active character first (opens the
   collection); a lime pill for today's tips, or the running challenge. At the goal: full colour, confetti,
   and a SHARE MY WIN chip. Scroll down for today's tip on its stack of peeking cards, the four challenges and the tips
   library.
4. **Add drink sheet**: the drink's own cup, drawn large; drag the white handle, tap the pale cup for
   the usual size, or open a keypad for an exact amount; "+ WATER" in the drink's colour.
5. **Collection sheet**: SHUFFLE, the next character in a soft circle; today's goal unlocks them
   (ADOPT THEM); a five-column grid where tapping any collected one makes it today's (a big check);
   challenge characters show what wins them; locked ones past the fourth need Pro.
6. **Challenges**: detail page (colour header with TELL FRIENDS, rule, benefits, START NOW), "Day one starts now!", ten day dots
   with today's status, TRY AGAIN after a missed day, GIVE UP, and "You won <character>!" at the end.
   Fizz-Free Fox (no sugary drinks), Cozy Koala (no caffeine), Mocktail Moose (no alcohol), Early
   Rooster (a drink before 10:00).
7. **Tips**: stories with progress bars (tap to go on), three free each day; the library by category, each a row of cards that
   scrolls sideways under a big coloured heading.
8. **Share my win**: a share card (the character, "Thursday, well watered!", the amount, drink count)
   through the share sheet. After the first character is collected, a one-time rating ask on the
   accent page with the new friend standing big and HIGH FIVE!
9. **History**: streak, 7-day average and goals met; the month as rings that fill with each day's share
   of its goal; the chosen day's drinks, tap to change the amount or delete.
10. **Settings**: the Pro pass; a reminders card and a goal card at the top, then each row on its own
    card. Reminders (on/off, Smart or Every time, From / Until rows that open a time wheel, every 30 min to 4 h, days of the
    week, with permission handling); Daily goal (the quiz's summary, recalculate or custom); Drinks
    (CREATE A DRINK on top, switch each on or off for Home, CHANGE ORDER to drag, edit size, cup, colour, hydration, caffeine,
    sugar, alcohol, Create drink with Pro); units, weight units, theme, animations, haptics;
    subscription status, Restore, Manage; Contact, Rate, Terms, Privacy, Version; Delete all data; and
    in debug builds Load sample data and Reset app.

## Design decisions

- **Palette** (`Sources/Theme/Theme.swift`; the accent comes from `Config/App.xcconfig`): a bright
  white page with navy ink `#13253F`, sky-blue accent `#2F8FF2` for amounts, coral `#F2675A` for the
  streak, mint for goals met, and every drink in its own colour. The goal quiz sits on deep water
  `#2D7FE0`. Dark mode keeps the roles on night blue `#0D1522`.
- **Type**: SF Rounded throughout, heavy uppercase labels on the pill buttons (GET STARTED, DONE).
- **The character is the progress bar** (`Features/Critters/`). Each character is artwork with a
  matching silhouette: `CritterFill` masks the art's alpha, paints the empty silhouette, then stacks the
  day's drinks from the bottom as colour bands in the order they were drunk, each as tall as its share
  of the goal (counted by hydration, so coffee counts 60%). One `TimelineView` ripple runs on the top
  band; Animations off or Reduce Motion holds it still. At the goal the art shows in full colour.
- **Cups are drawn**, not images: eight styles (glass, tall, mug, teacup, takeaway, bottle, can,
  stemmed) as `Shape`s, filled to a level, in the drink's colour.
- **Motion**: `.smooth` curves only, no overshoot (`Theme/Motion.swift`); haptics tied to state and
  silenced by Settings › Haptics.
- **Gating**: free covers water, green tea, coffee and juice, four daily characters, today's three
  tips and the full tracker, history and reminders. Pro adds the other drinks, characters, challenges,
  all tips and custom drinks.

## Art

All artwork was generated for this template with Sume (nano-banana-pro, cut out with rmbg-1.0): 20
characters and 20 scenes, poses and spot illustrations, 6.2 MB in the asset catalog. Prompts are logged outside the repo
with the reference material.

## Set up in five minutes

1. **Open it.** Double-click `Sipwell.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. No key is needed: the paywall uses a built-in mock purchase. In debug builds Settings has "Load
   sample data" (three weeks of drinks, characters and a running challenge) and "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file: name, bundle id, Apple team,
   support email, Terms and Privacy links, accent colours. Or run:
   ```bash
   scripts/rebrand.sh --name "Gulp" --bundle com.you.gulp --accent "#1E9BD7" --accent-dark "#5BB8E6" --email you@gulp.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (1024 × 1024).
3. **Connect RevenueCat.** In App Store Connect create a non-consumable lifetime product and a yearly
   subscription with a 7-day free trial; optionally a second yearly product with no trial in the same
   group (without it the trial switch is hidden). In RevenueCat create the `pro` entitlement and a
   default offering with `$rc_lifetime`, `$rc_annual` and (optional) `annual_no_trial` packages. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public
   iOS key. Set `PaywallConfig.style` to `.revenueCat` to show the dashboard paywall instead.
4. **Change the content.** Drinks, characters, challenges, tips, paywall copy and reminder wording are
   in `Sources/Config/`. A new character needs an image named `char-<id>` in
   `Assets.xcassets/Characters` with a transparent background (its alpha is the fill mask).
5. **Hand the rest to your AI tool.** "Read README.md and AGENTS.md. Rewrite the copy in
   Sources/Config for <who the app is for>. Keep the character fill, the soft paywall, the no-bounce
   motion and the Settings rows. Finish with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Sipwell target, Signing & Capabilities, and pick your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id and
   fill in the listing and the in-app purchases.
4. Product › Archive, then Distribute App › App Store Connect.
5. Test the paywall with a Sandbox tester, then submit for review.

## Folder map

```
project.yml                 XcodeGen spec the .xcodeproj was generated from
Config/                     App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  SipwellApp.swift          model container (Drink, DayGoal, Beverage), environment
  RootView.swift            onboarding → paywall → Home; keeps reminders scheduled
  Config/                   AppConfig and the editable content: drinks, characters, challenges,
                            tips, paywall, reminders, quiz answers
  Data/                     SwiftData: Drink, Beverage, DayGoal
  State/                    AppModel, Rewards, Appearance
  Purchases/                PurchaseService protocol, mock, RevenueCat, PurchaseStore, Plan
  Theme/                    Theme, Motion, Haptic, PillButton, CloseButton, TextAction, PressStyle
  Features/
    Home/                   HomeView and its parts (headline, carousel, pill, feed, cards)
    Critters/               CritterFill, BandStack, WaveCap, confetti, collection sheet
    Cups/                   drawn cup shapes and fills
    AddDrink/               add sheet, keypad sheet
    Drinks/                 BeverageLibrary (seeding), DayIntake, IntakeBand
    Challenges/             detail, started, progress, finished, judge
    Tips/                   story view, library
    Celebrate/              share card, celebrate sheet, rating ask
    GoalQuiz/               the quiz page, its sheet, summary cards, custom goal
    Onboarding/             the six steps and the loader
    Paywall/                custom and dashboard paywalls, plan card, ticker
    History/                month calendar, day rows, edit sheet
    Settings/               settings, reminders, drinks list and editor
    Hydration/              goal maths, units, days, preferences, drink log, streak, reminders,
                            sample data (debug)
  Resources/                Assets (characters, art, icon, accent, launch colour), Info.plist
scripts/check.sh            type-check every Swift file for iOS, no simulator
scripts/rebrand.sh          fills in Config/App.xcconfig from the command line
```

## Checks

```bash
scripts/check.sh      # swiftc type-check of every file, iOS 26, Swift 6, MainActor default
xcodegen generate     # after adding or removing files
```

## Ideas for version two

A widget and Apple Watch app, Health export, more challenges, seasonal characters.
