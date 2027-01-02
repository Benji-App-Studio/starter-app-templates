# Lean Hours

A native SwiftUI fasting timer in which every fast is a candle. You light it after your last bite. It is exactly as tall as your fast, with
the time of day beside every few hours, and it burns down while you wait. When it is out, the kitchen opens. Pip, an otter in a blue scarf, sits at
the table with you. Everything stays on the phone in SwiftData; there is no account. iOS 26, Swift 6, SwiftUI, light and dark.

The flow: ten short pages at one kitchen table, a soft paywall on the same table, then four pages.
All art, copy and colours were made for this template.

## Features

- **Table**: the candle, how long it burns already, and when it is out. Hold the button and a match lights it; the room goes dark and the flame is the only light.
  "Blow it out" and Pip blows, the smoke writes the time you reached, and the day comes back. "I ate my last bite earlier" sets a start
  in the past. Slide a finger over the candle to read its hours; the flame bends away from it.
- **Cut it**: the scissors cut the candle to another length, from 12 to 23 hours, also while it burns.
- **Shelf**: each week is a board with a candle for each day, as tall as the hours you fasted and lit when it burned to the end. Days in a row, the
  longest and the average. Add, change or delete any fast, with undo, and say how it was.
- **Kitchen**: how long the kitchen is open, the meals of each day with energy and macros when you want them, and four recipes you can log with one tap. A
  meal while the candle burns asks if it ended your fast.
- **Water**: a glass beside the button. A tap drinks one; hold it to take one back or change the day.
- **Me**: length, usual times, reminders, weight with a chart, body, name, units, look, code, restore, contact, terms, privacy, version, delete all data,
  and in debug builds sample data and the first start again.
- **Reminders**: one when it is time to light the candle, never on an evening when it burns already, and one when it is out. Both have a button, so you
  can light it or end the fast without opening the app.
- **Look**: "With the candle" makes the whole app dark while a candle burns. Or always light, or always dark.
- Dynamic Type up to the largest size, VoiceOver, Reduce Motion.

### Care comes first

One page asks if something is true that makes long fasts unsafe: pregnancy or nursing, an age under 18, diabetes, an eating disorder, or medicine with food.
With one of these the candle is 12 hours at most, there is no weight goal, no aim for energy, and no plans page after the first start; "Ask your doctor first" stays on
the table. A weight goal under the healthy range is not accepted from anybody. Keep these rules (`CareConfig.swift`, `Profile.needsCare`).

### Free and Pro

The paywall is soft: the X opens the app. Free is the timer with candles up to 18 hours, the shelf, water, meals, two recipes and the weight of the last
week. Pro adds candles of 20 to 23 hours, every recipe, and the weight of a month and of all time. Each lock opens the plans with its own title
(`PaywallReason`), and closing them goes back to the same page.

The template has three practice plans (`Sources/Config/PaywallConfig.swift`): $79.99 a year, $29.99 for three months, $12.99 a month. A code under Me
(`LEANHOURS` or `FRIEND`) changes the year to $39.99. Set the real prices in App Store Connect.

## Screens

First start → plans → app, in `RootView` by `AppModel.stage`. Pages: Table · Shelf · Kitchen · Me. The table is always there; the other three slide in
front of it. Everything else is a sheet (`AppSheet`), except the plans and the cutting, which happen on the table.

The first start (`FirstStep.swift`), ten pages. A candle is made while you answer: it is dipped in the wax once for each answer.

1. Welcome. 2. Your last bite, most evenings. 3. Your first bite. 4. Have you fasted before? These three choose the length of the candle.
5. Is one of these true for you? See "Care comes first". 6. What else do you want to write down: meals, weight, or nothing?
7. Your body, only with a yes on page 6. 8. Your name. 9. Your candle, which you can cut. 10. Two reminders, before iOS asks.

## Design

- **One kitchen table** (`Sources/Candle`) from the first page to the last. Candle, flame, smoke, cloth and plate are drawn in code; Pip is a
  see-through clip for each pose.
- **The height is real time.** One hour of wax for each hour of the fast, and the hours beside it are the clock times.
- **Light**: the room is painted by day. In the evening the light of the flame is laid over it.
- **Colour**: cool morning blue and warm plum, honey for wax and light, and the accent of `App.xcconfig` for buttons and links.
- **Type**: Sora for titles and numbers, its light cut for the time; the iPhone's font for the rest. Both scale with Dynamic Type.
- **Motion**: nothing bounces or breathes. With Reduce Motion the flame and Pip stand still and things change with a short fade.

## Set up in five minutes

1. **Open it.** Double-click `LeanHours.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat
   the first time. No key is needed: the paywall uses a built-in practice purchase. At the end of Me (debug builds) there is "Load
   sample data" and "First start again".
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file (name, bundle id, version, team, support email, Terms and
   Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Night Kitchen" --bundle com.you.nightkitchen --accent "#1F7A5C" --accent-dark "#5FC9A4" --email you@nightkitchen.app
   ```
   Replace the picture in `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024×1024, no transparency).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create the four subscriptions in App Store Connect, a `pro` entitlement and a default offering with
   `$rc_annual`, `$rc_three_month`, `$rc_monthly` and `offer_annual`. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` and paste your public iOS key. `PaywallConfig.style = .revenueCat` shows the dashboard paywall.
4. **Change the words.** Plans, codes, recipes, reminders and the words of care are in `Sources/Config/`, the questions in
   `OnboardingView.swift`, the lengths in `FastingProtocol.swift`.
5. **Hand the rest to your AI tool.** Use the prompt below.

### Prompt for your AI coding tool

> Rebrand this fasting timer as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` or run `scripts/rebrand.sh`.
> 2. Rewrite the copy in `Sources/Config` and `Sources/Features/FirstStart` for <who the app is for>. Keep the answer ids, the ids of the lengths ("16:8"), the plan ids and the package ids.
> 3. Keep the question about health and everything that follows from it. Make no claim about health, weight or the body.
> 4. Keep one table and one candle. A new page lies on the table or slides in front of it.
> 5. A new recipe needs its own `plate-*` picture, so that the picture is the meal.
> 6. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the first start and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Ship it

1. Join the Apple Developer Program, then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`.
2. Create the app and the subscriptions in App Store Connect with the same bundle id.
3. Product › Archive, then Distribute App.
4. Fill in the listing (screenshots: load the sample data in a debug build; the Terms link, same as `TERMS_URL`), test the paywall with
   a Sandbox tester and submit. The app asks only for notifications. Keep the listing free of health claims, as the app is.

## Folder map

```
project.yml, LeanHours.xcodeproj   XcodeGen spec and the generated project
SETUP.md, setup/           the guide for your accounts, the tables, the Superwall prompt, pictures of the paywall
Config/                    App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  App/                     entry, RootView (the one table and what lies on it), Navigator, tab bar, sheets, the reasons for the plans
  Candle/                  the candle and its state, the table, the light, the cloth, the room, Pip
  Config/                  care, plans and codes, recipes, reminders
  Data/                    Fast, MealEntry, WeightEntry, DayLog (SwiftData), sample data (debug)
  State/                   AppModel, Profile (the answers), DayClock (what time it is), units, look
  Purchases/               PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                   Theme, Motion, buttons, notices
  Parts/                   cards, rows, the dial, the frame of a page and of a sheet, the panel on the table
  Features/
    Table/  Shelf/  Kitchen/  Me/     the four pages
    FirstStart/  Plans/  Water/
    Fasting/               the log, the book (days in a row, average), lengths, times, reminders
  Resources/               Assets, Motion (Pip's clips), Fonts (Sora), Info.plist
scripts/check.sh           type-check every Swift file for iOS
scripts/rebrand.sh         fills in Config/App.xcconfig
```

Data: a `Fast` without an end still burns. It keeps its own length, so a later change of the plan never changes the past. Answers are stored by id in
`AppModel.answers` and read through `Profile`. `DayLog` holds the water of a day; its `steps` and `habits` come from an older version and are no longer shown.

## Checks and notes

```bash
scripts/check.sh
```

It passes with zero warnings and skips the RevenueCat files, which Xcode compiles once the package resolves.
