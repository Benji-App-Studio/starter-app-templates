# Sipwell

A native SwiftUI water tracker in which your phone is the glass. Every drink you log is poured in from the top, and the water on the
screen really rises until it reaches the line. A friend in a swim ring floats on it: it rides the waves, blinks, and dives when a new
friend comes. Everything stays on the phone in SwiftData; there is no account. iOS 26, Swift 6, SwiftUI only, light and dark.

The flow: eleven short pages over the same water, a soft paywall under its surface, then four pages.
All art, copy and colours were made for this template.

## Features

- **Today**: the amount, the goal, and the water. Tap a cup and it is poured in and saved; for six seconds you can undo or change it. Hold
  a cup for another amount. A scale runs up the side of the glass, and a small mark shows where the water should stand at this hour.
  Touch the water and it moves.
- **A full glass** brings a new friend: "Let in", and the old one dives while the next one jumps in. Share the day as a picture.
- **Days**: full days in a row, the average and the full glasses of the last seven days; a month of small glasses; the drinks of any day, to add, change
  or delete; and the hours at which you drink.
- **Friends**: twenty of them. One comes for each full glass, one a day; four come for a challenge of ten days (no sugary drinks, no caffeine, no
  alcohol, an early first glass). Tap a friend to let it float on Today.
- **Letters**: a bottle drifts in with a short read about drinking well, and the letter rolls open. Three a day, twenty in all.
- **Drinks**: twenty, each counted by the water in it (coffee counts 60%). Choose which cups stand on Today, their order and their size, or make your own.
- **Your glass**: the goal from five answers, with its sum shown, or your own number, for example from a doctor.
- **Reminders** between waking up and going to sleep, also when that is after midnight. Quiet after a drink and after a full glass. "Log a glass" in the reminder
  saves a drink without opening the app.
- **Me**: goal, reminders, drinks, letters, millilitres or ounces, kilograms or pounds, look, moving water, taps in the hand, plan, restore, contact,
  rate, terms, privacy, version, delete all data, and in debug builds sample data and a full reset.
- Dynamic Type up to the largest size, VoiceOver, Reduce Motion.

### Free and Pro

The paywall is soft: the X opens the app. Free is the whole glass with water, green tea, coffee and juice, all days, reminders, the first
four friends and three letters a day. Pro adds 16 drinks, the other friends, the challenges, own drinks and all letters. Each lock opens the plans with
its own title (`PaywallReason`), so a person always sees what they asked for, and closing them goes back to the same page.

The template has two mock plans (`Sources/Config/PaywallConfig.swift`): $9.99 a year with 7 free days, and $24.99 once. Set the real
prices in App Store Connect.

## Screens

First start → plans → app, in `RootView` by `AppModel.stage`. Pages: Today · Days · Friends · Me. Everything else is a sheet (`AppSheet`), except
the plans, which lie under the water.

The first start (`OnboardingStep.swift`), eleven pages. A start that is broken off goes on at the same page:

1. Welcome. 2. Millilitres or ounces? 3. Who drinks from this glass? 4. What do you weigh? 5. How much do you move?
6. What is it like outside? 7. Did a doctor tell you how much to drink? With "Yes" you set the number yourself.
8. When does your day start and end? It sets the reminders and the hour mark.
9. The plan: the goal and how it adds up. 10. Pour your first glass, a real one. 11. The reminders, before iOS asks.

## Design

- **One body of water** (`Sources/Water`) from the first page to the last. It is never swapped, it only changes its level. Words, cards and
  buttons come and go around it. Between Today and the other pages it rises over the screen and runs down again.
- **The surface** is a row of springs: a drink, a finger and a friend push it, and the waves run out to the edges. Water, ring, bottle and cups are
  drawn in code in one canvas; only the friends are pictures.
- **Colour**: the accent in `App.xcconfig` is the colour of the water. The app makes it darker by itself until white text on it has a contrast of 4.8:1, so
  blue, green, violet and red stay clean, and a pale yellow turns olive.
- **Type**: SF Expanded for titles and numbers, SF for the rest; both scale with Dynamic Type.
- **Motion**: with Reduce Motion, or "Moving water" off, the water stands still, nothing falls and pages cross-fade.

## Set up in five minutes

1. **Open it.** Double-click `Sipwell.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches RevenueCat
   the first time. No key is needed: the paywall uses a built-in mock purchase. At the end of Me (debug builds) there is "Load
   sample data" and "Reset app".
2. **Make it yours.** Fill in `Config/App.xcconfig`, the only setup file (name, bundle id, version, team, support email, Terms and
   Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Gulp" --bundle com.you.gulp --accent "#1E9E8A" --accent-dark "#5FD3BF" --email you@gulp.app
   ```
   Replace `AppIcon.png` in `Sources/Resources/Assets.xcassets/AppIcon.appiconset` (1024×1024, no text), and the small copy of it in
   `AppMark.imageset` (84 and 126 pixels), which the reminder page shows.
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create a yearly subscription with a 7-day trial and a non-consumable product in App Store Connect, a
   `pro` entitlement and a default offering with `$rc_annual` and `$rc_lifetime`. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` and paste your public iOS key. `PaywallConfig.style = .revenueCat` shows the dashboard paywall.
4. **Change the words.** Drinks, friends, challenges, letters, plans and reminders are in `Sources/Config/`, the questions in `OnboardingStep.swift`.
5. **Hand the rest to your AI tool.** Use the prompt below.

### Prompt for your AI coding tool

> Rebrand this water tracker as `<App Name>`. Read README.md, AGENTS.md and, if present, ../DESIGN-SWIFT.md first.
> 1. Fill in `Config/App.xcconfig` or run `scripts/rebrand.sh`. The accent is the colour of the water.
> 2. Rewrite the copy in `Sources/Config` and `OnboardingStep.swift` for <who the app is for>. Keep the ids of drinks, friends, challenges and letters, the raw values of the answers, the plan ids and the package ids.
> 3. A new friend is a picture `char-<id>` on a transparent background, standing and seen from the front. Add it to `CritterCatalog.swift`, with a `FloatFit` so that the ring sits at its waist, and in `FriendFace.swift` if it should blink.
> 4. Keep one body of water. A new page gets its words and cards around it, never a second water.
> 5. Finish with `scripts/check.sh` passing with zero warnings. No TODOs, placeholder text or unused code.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Ship it

1. Join the Apple Developer Program, then set `APP_TEAM_ID` and `APP_BUNDLE_ID` in `Config/App.xcconfig`.
2. Create the app and the two products in App Store Connect with the same bundle id.
3. Product › Archive, then Distribute App.
4. Fill in the listing (screenshots: load the sample data in a debug build; the Terms link, same as `TERMS_URL`), test the paywall with
   a Sandbox tester and submit. The app asks only for notifications. The goal is general advice, not medical advice: keep that line.

## Folder map

```
project.yml, Sipwell.xcodeproj  XcodeGen spec and the generated project
SETUP.md, setup/           the guide for your accounts, the tables, the Superwall prompt, pictures of the paywall
Config/                    App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  SipwellApp.swift         entry, model container (Drink, DayGoal, Beverage), the answer to a reminder
  RootView.swift           the one water, and what lies behind and in front of it
  App/                     Navigator, the bar, the pages behind the water, the sheets, the reasons for the plans
  Water/                   the body of water: its surface, what floats in it, the painter, text that turns white under water
  Config/                  drinks, friends, challenges, letters, answers, plans, reminders
  Data/                    Drink, DayGoal, Beverage (SwiftData)
  State/                   AppModel, Rewards, DayClock (the day the app believes it is), Appearance
  Purchases/               PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                   Theme, Motion, buttons, notices
  Parts/                   cards, rows, the frame of a page and of a sheet
  Features/
    Today/  Days/  Friends/  Me/      the four pages
    Amount/  MyDrinks/  Cups/         how much, which drinks, the drawn cups
    Challenges/  Letters/  Share/  Plans/  Onboarding/
    Drinks/                the book: a day, a month, days in a row
    Hydration/             goal sums, units, days, settings, the drink log, reminders, sample data (debug)
  Resources/               Assets, Info.plist
scripts/check.sh           type-check every Swift file for iOS
scripts/rebrand.sh         fills in Config/App.xcconfig
```

Data: `Drink` copies the name, colour and water of its beverage when it is logged, so a later change of the beverage never changes the past.
`DayGoal` keeps the goal of each day. Friends, the challenge and read letters are in UserDefaults (`Rewards`).

## Checks and notes

```bash
scripts/check.sh
```

It passes with zero warnings and skips the RevenueCat files, which Xcode compiles once the package resolves.
