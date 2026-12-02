# Sipwell

A glass of water on a sunny windowsill, built natively in SwiftUI. Three questions (weight, activity,
weather) become a daily goal; the Today screen is a glass that fills as you log what you drink; a
shelf of cups sits above the tab bar so pouring is one tap from any screen; reminders nudge you
through the day between times you choose; History shows the week and the streak building. For anyone
who knows they should drink more and wants the lightest possible app to make it a habit. Everything
stays on the phone: no account, no backend.

## Why this niche

The cheapest app in the set to build, and it still pays. Waterllama sits at #118 Top Free in
Health & Fitness with 165K ratings on a $9.99 one-time unlock and makes about $100K/month
(Adapty); WaterMinder makes about $35K/month (ScreensDesign). A water app will not reach
habit-tracker money, but it converts on charm and ships in days. The core loop is simple: tap a
cup, fill the day's glass, get nudged until the goal is met.

| App | Price | Source |
|---|---|---|
| WaterMinder | $2.99/mo, $14.99–29.99/yr, 7-day trial | [App Store](https://apps.apple.com/us/app/water-tracker-by-waterminder/id653031147), [ScreensDesign](https://screensdesign.com/showcase/water-tracker-by-waterminder) |
| Waterllama | $0.99–3.99/mo, $8.99–19.99 one-time; ~$100K/mo | [App Store](https://apps.apple.com/us/app/water-tracker-waterllama/id1454778585), [Adapty](https://adapty.io/paywall-library/water-tracker-waterllama/) |
| Plant Nanny | $7.99/mo, $69.99/yr (Sparkful bundle); under $10K/mo | [App Store](https://apps.apple.com/us/app/plant-nanny-cute-water-tracker/id1424178757), [AppGoblin](https://appgoblin.info/apps/1424178757) |

Price pattern used here: $1.99/week, $19.99/year with a 7-day trial on the yearly plan (the
mock paywall shows these; real prices come from App Store Connect through RevenueCat).

## Features

- **The glass.** Drawn with `Canvas` inside a `TimelineView`: two slow sine layers of water in a
  tapered tumbler with quarter marks, a band of light on the wall and a soft shadow on the sill. Pour a
  cup and the level rises over 0.8 s while the surface swells and calms again, with a soft haptic.
- **One tap from anywhere.** Five cups (150, 250, 350, 500, 750 ml; or 6, 8, 12, 16, 24 oz) and a
  custom amount live in the tab bar's accessory. After a pour the shelf says "Added 250 ml" with Undo
  for two and a half seconds; tap the message to bring the cups straight back.
- **A goal that comes from you.** About 33 ml per kilogram plus allowances for activity (up to
  750 ml) and weather (up to 500 ml), rounded to 50 ml, kept between 1 and 6 litres. Set your own goal
  in Settings or go back to the recommended one at any time. The goal that applied each day is stored
  with that day, so History stays right after you change it.
- **A measuring glass and the day's glasses.** Today's glass has its scale printed beside it (a
  quarter, half and three quarters of your goal, and the goal itself), and under it the goal stands
  as standard glasses on a sill ("About 9 glasses of 250 ml") that fill one after another, the last
  one holding what is left of the goal. The next glass
  is a row you tap ("Pour glass 4 of 9"), so an empty day already shows the whole plan.
- **Today's log.** Every drink with its cup and time, and a track of where it took the day with the
  running total ("1,250 ml so far", "goal met"); remove one with its button or a swipe, and undo
  that from the shelf too.
- **History.** This week as seven glasses on a windowsill, each filled to its share of that day's
  goal; your streak (today counts once it is reached), goal days and the daily average; and the last
  30 days, each with a small glass, its share and a word for where it landed.
- **Reminders.** Repeating local notifications from a first to a last reminder at an interval you
  pick. Switching them on (in Settings or on the plan step) first shows the app's own explanation:
  an example reminder, how many come and between which times, "Allow notifications" or "Not now".
  Only "Allow notifications" shows the system prompt. If notifications are blocked, the same sheet
  says so and opens the Settings app, and finishes turning reminders on when you come back.
- **Units.** Millilitres or US fluid ounces, everywhere.
- One-screen onboarding that builds your plan from three answers, a hard paywall with weekly and
  yearly plans (RevenueCat, with a built-in mock so it runs without any keys), Settings, light and dark
  designed together, SwiftData storage, a rebrand script.

Stack: SwiftUI, iOS 26, Swift 6 (MainActor by default), SwiftData, UserNotifications, RevenueCat
(Swift Package). No other dependencies; every drawing is `Canvas`.

## Screens

1. **Onboarding** (one screen, five steps). Under the back button sits a small glass, which is the
   progress: it pours a quarter fuller with each step and is full on the plan. Beside it, the goal it
   is working towards ("Your goal so far, 2,550 ml, a day") updates the moment you pick an answer.
   Welcome (three plain lines on what the app does); weight (kg, with pounds under each); activity;
   weather; then "Your plan": for 1.2 s the glass pours full while the sum is laid out (base for your
   weight, extra for activity, extra for weather, the rounding to 50 ml), then the daily goal and the
   choice to turn reminders on appear. The button and the header never move.
2. **Paywall**: the glass full, "2.3 L a day" and "8 reminders from 8:00" centered as the hero, then
   "Your plan is ready", four plain lines of what is included, and the two plans as plain rows split by
   hairlines (yearly first, with its weekly price and saving). While prices load the same rows show
   redacted; if the App Store cannot be reached, "Plans did not load" with Try again takes their
   place. Pinned at the bottom: the trial wording,
   the button, and one 44 pt row of Restore, Terms, Privacy. Onboarding keeps the same 44 pt row empty
   under its button, so the button sits at exactly the same height when onboarding crossfades into
   the paywall.
3. **Today** tab: "Today" in a big bold rounded title with the date and a quiet "8 reminders"
   capsule (a tap opens Settings). The glass with its measuring scale printed on the right (575,
   1,150, 1,725 and "2,300 ml" at the goal line, in your unit), today's total large with its unit and
   one line ("52% of 2,300 ml, 1,100 ml to go", "Goal reached, 500 ml over"). Then "About 9 glasses
   of 250 ml" with "3 full": the goal as glasses standing on a sill, at most eight to a row and balanced
   (9 stand as 5 and 4), filling in order. Under them the next glass as a row in a pale pool of water,
   "Pour glass 4 of 9, 250 ml", gone once the goal is reached. Then "Logged today" with the count:
   each drink with its cup, amount and time, and under it a track (what came before in light water,
   this drink in deep water) with "1,250 ml so far" or "2,350 ml, goal met". **Empty:** the same
   screen with nothing poured: the scale shows the goal and its quarters, "2,300 ml to go, about 9
   glasses", nine empty glasses on the sill and "Pour your first glass".
4. **History** tab: "This week" with "4 of 7 days on goal", then the week as seven glasses on a
   windowsill (oldest left, today right), each filled to its share of that day's goal with the share
   printed above ("82%", accent ink once reached) and the weekday under the sill, and "A full glass is
   that day's goal". Streak, Goal days and Average as three large figures, then "Day by day": each day
   with a small glass, "1,800 of 2,300 ml", and on the right its share with "Goal met", "300 ml over",
   "450 ml short" or, for today, "500 ml to go". **Empty:** the same seven glasses standing empty on
   the sill and "Pour today's first glass", which pours from there and fills today's glass on the sill.
5. **Settings** tab, in the app's own surfaces instead of a grouped form: the title, then the goal as
   the one raised panel (a full glass, "Daily goal 2,300 ml", "About 9 glasses of 250 ml", where it
   came from, "Change goal" which opens the amount sheet, and "Use 2,550 ml" when you set your own).
   Then sections straight on the page with rounded titles and hairline rows: Reminders (the reminder
   times drawn across the waking day, a bead per reminder with the first and last times under them,
   deep water when on and muted when off; Remind me to drink; first reminder 5:00 to 12:00; last
   reminder 16:00 to 23:00; how often, every 1, 1.5, 2 or 3 hours), Display (units, theme),
   Subscription (status, restore, manage), About (terms, privacy, rate, contact, version), Data
   (Delete all drinks, with a confirmation), and in debug builds Development (Load sample data, Reset
   app).
6. **Cup shelf** (the tab bar's accessory, on every tab) and the **amount sheet** (type an amount or
   step it by 50 ml or 2 oz; the line under the field gives the allowed range, or says why an amount
   is not accepted: zero, more than 2,000 ml for one drink, or a goal outside 1,000 to 6,000 ml).
7. **Reminder sheet**: an example reminder (a small still glass, the app name, the first time, the
   real title and line), what is sent and when, "Allow notifications" and "Not now"; or, when iOS is
   blocking notifications, "Notifications are off" with Open Settings.

## Design decisions

- **World.** A glass of water on a sunny windowsill. Character: fresh, gentle, light. The glass is the
  one bright thing on every screen it appears on; everything around it stays quiet.
- **Palette** (`Sources/Theme/Theme.swift`; the accent comes from `Config/App.xcconfig`). Page `#EEF6FB`, ink `#0F2A3D`, secondary `#587487`,
  deep water (accent) `#1E8FCB`, light water `#7FD3F5`. Dark: page `#0A1A26`, lifted surface
  `#11283A`, ink `#E6F1F8`, accent `#4DB0E3`, light water `#5CC2E8`. The secondary is a touch darker
  than the direction's `#5E7A8C` so small grey text keeps 4.5:1 on the page. The accent is only 3.3:1
  on the page, so small accent text (Undo, a saving, "Goal reached") uses `accentInk`, the accent
  moved 30% towards ink in light mode and 20% towards white in dark mode (`#1A71A0`, 4.9:1 on the
  page / `#71C0E9`, 8.8:1). Hairlines are ink blended into the page (12% light, 16% dark), solid so
  they read the same on the page and on a sheet. The primary button is ink, not blue, so the blue stays with the water.
- **Type.** SF Rounded throughout (`.fontDesign(.rounded)` at the root and in every `Theme.Typeface`),
  semibold rounded numerals with monospaced digits; the hero number is large title scaled by 1.8 so it
  still follows Dynamic Type. Screen titles are drawn in the content, because the system's large
  navigation titles are not rounded; the tab bar's labels are drawn by the system in SF Pro.
- **Surfaces.** Airy, almost no containers. Every screen sits straight on the page, rows split by
  hairlines; History's figures sit on the page with no tiles. The raised things are Settings' goal
  panel, the amount sheet and the system's accessory capsule. One more surface, `Theme.pool` (the page
  moved a fifth of the way to light water), marks the rows that pour the next glass.
- **One world object per screen, carrying data.** Today: the measuring glass (its printed scale
  shows the goal even when empty) and the goal's glasses on the sill. History: the week's seven
  glasses on the windowsill in place of a bar chart, the rim of each glass being that day's goal.
  Settings: the goal panel with its full glass, and the reminder timeline. Rows carry one small
  picture of their data: a drink's track toward the goal, a day's small glass. Over the goal is
  always said in words ("500 ml over", "goal met"), never only coloured. The empty state of each
  screen is the same screen with nothing poured, and its empty slot (the next glass) is the action.
- **Titles.** Screen titles are large title rounded bold scaled by 1.25; section titles are title 3
  rounded semibold (`Theme.Typeface.display`, `.section`), so the screens speak in the glass's
  rounded voice instead of the system's.
- **Navigation.** `TabView` with Today, History, Settings and the cup shelf in `tabViewBottomAccessory`.
  No navigation stacks: every screen is one page, pickers are menus, the goal is a sheet. `RootView`
  crossfades onboarding, paywall and app; nothing is pushed.
- **Signature interaction: the pour** (`Features/Glass/`). `GlassDrawing` is an `@Animatable` view
  whose only animated value is `level`; its body is a `Canvas` that fills the glass, clips two sine
  paths to the outline (light water behind, deep water in front, drifting in opposite directions at
  3.4 s and 4.8 s a lap), then strokes the marks, the light on the wall and the rim. `WaterGlass` wraps
  it in `TimelineView(.animation)` and animates `level` with `.smooth(duration: 0.8)`. The swell is
  computed from the time since the last pour: it rises over 0.25 s along a quarter sine, then fades
  exponentially (0.7 s time constant), so the wave grows and calms but never rings. A tap on a cup
  goes through `DrinkLog`, which saves the drink and today's goal, stamps `lastPour` (the glass reads
  it) and keeps the change for Undo; `.sensoryFeedback(.impact(flexibility: .soft))` fires on the
  same stamp. Under Reduce Motion the timeline pauses, the surface holds still and each new level
  crossfades in. Every other glass (the day's glasses, the week's, the day rows', the goal panel's)
  is `StillGlass`, the same drawing without a timeline, so only Today's glass keeps the ambient loop;
  the still glasses rise to a new level with the pour's 0.8 s curve, and at once under Reduce Motion.
- **Onboarding form.** One `OnboardingView`: back button, the glass with the goal so far, the
  question, the button. Each answer is a plain row with a drop that fills when chosen. Steps fade out
  and the next fades in rising 8 pt. The plan step's build moment is real: the glass pours full while
  the sum (which adds up exactly, rounding included) is shown, then the total and the reminder choice
  appear. There are three questions plus the plan, one more question than the base flow, because the
  goal needs all three answers.
- **Paywall form.** The glass full as the hero with the plan it stands for, plain benefit lines with
  symbols in a fixed column, two plain plan rows with a drop for selection. No cards, no tinted icon
  tiles, no close button.
- **Motion tempo** (`Theme/Motion.swift`). Gentle: one family, `smooth` (no bounce), at 0.4 to 0.8 s;
  presses answer in 0.2 s. The glass's surface is the only loop. Numbers change with
  `.contentTransition(.numericText)`.

## Set up in five minutes

1. **Open it.** Double-click `Sipwell.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase, so you can walk onboarding → paywall → app right away. In debug builds Settings has
   "Load sample data" (three weeks of drinks) and "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and accent colours (light and dark). The
   small accent text (Undo, a saving, "Goal reached") is worked out from them, so a very pale accent
   may fall under 4.5:1 on the page; check it if you go much lighter than the default. Or run:
   ```bash
   scripts/rebrand.sh --name "Gulp" --bundle com.you.gulp --accent "#1E9BD7" --accent-dark "#5BB8E6" --email you@gulp.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024) with your icon.
   The light water colour of the glass (`Theme.water`) stays blue; change it in
   `Sources/Theme/Theme.swift` if your accent is not a blue.
3. **Connect RevenueCat.** In App Store Connect create a weekly and a yearly auto-renewable
   subscription in one group (give the yearly one a 7-day free trial). In RevenueCat create the `pro`
   entitlement and a default offering with `$rc_weekly` and `$rc_annual` packages attached to those
   products. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and
   paste your public iOS key (starts with `appl_`). The built-in paywall reads the trial length from
   the store, computes the weekly price and the saving, and says "Start my 7-day free trial" only when
   the plan has a trial; set `PaywallConfig.style` to `.revenueCat` if you want the paywall designed
   in the RevenueCat dashboard instead. Test purchases on a device with a Sandbox account.
4. **Change the words.** Onboarding questions, paywall copy and plans, cup sizes, reminder wording and
   the amount limits are in `Sources/Config/` (`OnboardingConfig`, `PaywallConfig`, `CupConfig`,
   `ReminderConfig`, `AmountLimits`).
5. **Hand the rest to your AI tool.** "Read README.md, AGENTS.md and ../DESIGN-SWIFT.md. Rewrite the
   onboarding and paywall copy in Sources/Config for <who the app is for>, keeping the question ids
   `weight`, `activity` and `climate` and their option ids (GoalMath reads them) and the plan ids.
   Keep the glass in Features/Glass, the cup shelf, the pinned button position, the no-bounce motion,
   the reminder pre-prompt, and the onboarding, paywall and Settings contracts. Finish with
   scripts/check.sh passing with zero warnings."

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Sipwell target, Signing & Capabilities, and pick your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   fill in the listing (screenshots, description, privacy policy URL, the two subscriptions).
4. Product › Archive, then Distribute App › App Store Connect.
5. Test the paywall with a Sandbox tester, then submit for review. Apple asks for a terms-of-use link
   in the description of subscription apps; use the same `TERMS_URL` you set in `Config/App.xcconfig`.

## Folder map

```
project.yml                     XcodeGen spec the .xcodeproj was generated from
Sipwell.xcodeproj               open this
Config/                         App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  SipwellApp.swift              app entry: model container (Drink, DayGoal), environment
  RootView.swift                onboarding → paywall → app, crossfaded; keeps reminders scheduled
  MainView.swift, MainTab.swift Today, History, Settings tabs and the cup shelf accessory
  Config/                       AppConfig (reads App.xcconfig) and the copy a non-coder edits:
                                OnboardingConfig, PaywallConfig, CupConfig, ReminderConfig,
                                AmountLimits and their small types
  State/                        AppModel (onboarding, answers, entitlement, appearance), Appearance
  Purchases/                    PurchaseService protocol, mock, RevenueCat, PurchaseStore, Plan
  Theme/                        Theme (colors, spacing, sizes, glass and wave, type), Motion,
                                HexColor, PrimaryButton, QuietButton, PressStyle, Notice
  Data/                         SwiftData models: Drink, DayGoal
  Features/
    Glass/                      WaterGlass (timeline), GlassDrawing (Canvas), GlassGeometry,
                                StillGlass, GlassScale (the printed scale), CupGlyph
    Hydration/                  GoalMath, GoalBreakdown, GlassPlan, Volume, VolumeUnit, DayKey,
                                HydrationSettings, DrinkLog, DrinkChange, HydrationStats,
                                DaySummary, Reminders, NotificationAccess, ReminderSchedule,
                                SampleData (debug)
    Reminders/                  ReminderPromptSheet (the pre-prompt and denied state),
                                ReminderPreview, ReminderPromptMode, SystemSettings
    Shelf/                      CupShelf, CupRow, CupButton, ShelfConfirmation, AmountSheet,
                                FieldMessage
    Today/                      TodayView, TodayContent, TodayHeader, TodayHero, DayGlasses,
                                DrinkRow, PourTrack, ReminderChip
    History/                    HistoryView, HistoryContent, WeekSection, WeekSill, SillDay,
                                figures, DayRow
    Onboarding/                 OnboardingView, header, GoalPreview, step view, options,
                                WelcomeLines, PlanSummary, BreakdownLine
    Paywall/                    PaywallView, CustomPaywall, hero, plan rows, PlansUnavailable, footer
    Settings/                   SettingsView, SettingsSection, SettingsRow, GoalPanel,
                                ReminderTimeline, OutboundMark
    Shared/                     ReminderToggle, ReminderBlockedLine, ScreenTitle, SectionHeader,
                                NextGlassRow, PlainLine, PlainRow
  Resources/                    Assets (icon, accent, launch color), Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
```

## Checks and notes

```bash
scripts/check.sh      # swiftc type-check of every file, iOS 26, Swift 6, MainActor default
xcodegen generate     # only after editing project.yml
```

- `scripts/check.sh` passes with no warnings, and so does the same type-check with `-D DEBUG` (the
  sample data and Reset app). RevenueCat files sit behind `#if canImport(RevenueCat)`, so the script
  skips them; Xcode compiles them once the package is resolved.
- **Nothing was run in a simulator or built with `xcodebuild`.** Untested: the glass's look and frame
  rate on a device (it redraws every frame while on screen); `@Animatable` interpolating `level` on a
  `View` whose body is a `Canvas` inside a `TimelineView`; the accessory's height, how the cup shelf
  scrolls inside it, whether list content clears it, and what it looks like if the system shows it
  inline; the SwiftData predicates that compare day keys as strings in History; whether the plain
  `List` rows sit exactly on the 20 pt gutter; notifications firing;
  `Font.scaled(by:)` at the largest Dynamic Type sizes.
- **"Make it interesting" pass** (Dec 2 2026): the measuring scale and the day's glasses on Today,
  the week's glasses on the sill on History (the bar chart and Swift Charts are gone), drink rows with
  a track and running total, day rows with a small glass and a word for the result, the next glass
  as a row to tap on both empty screens, bigger rounded titles, and Settings out of the grouped form
  (goal panel, reminder timeline, hairline rows). Not built or run: check the scale's labels line up
  with the glass's quarter marks, the sill rows at 4, 9 and 24 glasses on a 320 pt screen, the week's
  glasses and weekday labels at 320 pt, the menu pickers' look outside a `Form`, the hairline after
  the reminder timeline, and the goal panel in dark mode.
- **Polish pass** (Dec 2026):
  - One setup file: `Config/App.xcconfig` holds the name, bundle id, version, build, team, support
    email, links and both accents; `AppConfig` reads them through Info.plist, `Theme.accent` and the
    small-text `accentInk` are worked out from them (`HexColor.mix`), the paywall line says the app
    name through `AppConfig.name`, and `scripts/rebrand.sh` (base's, unchanged) fills the file in.
  - Paywall: redacted plan rows while prices load (no spinner), "Plans did not load" with Try again,
    a purchase error that says what to check and to tap Restore if you were charged, a success haptic when the app
    opens after buying.
  - Reminders: the app's own pre-prompt before the system one, from the plan step's switch and from
    Settings; a denied state with Open Settings that finishes the job when you come back; a line
    under the switch and "Notifications off" on Today's capsule when iOS blocks them after reminders
    were turned on; reminders are re-scheduled whenever the app comes back to the front.
  - Amount sheet: scrolls, with the button pinned above the keyboard, a keyboard Done, and one line
    under the field that gives the range or explains a zero, a drink over 2,000 ml or a goal outside
    1,000 to 6,000 ml (the goal was silently clamped before); the steppers stay inside the range.
  - VoiceOver: the glass says "1.2 of 2.4 litres, 50 percent" (ounces in oz mode); the cups say their
    amount in your unit; after a pour or a removal focus moves to Undo ("Undo adding 250 ml") and the
    confirmation stays 10 s instead of 2.5 s with VoiceOver or Switch Control; drink rows are one
    element with Delete as their action; the week chart has a summary; day rows say their percent.
  - Failed saves roll back and say what to do instead of reporting "Added" anyway.
  - Accessibility text sizes: Today's header, History's figures and week header, day rows, drink
    rows, plan rows, Settings value rows and the amount sheet rearrange instead of squeezing; the cup
    shelf stops growing at xxxLarge and shows the large content viewer on a long press.
  - Cups are 8 pt apart; the dark hairline is stronger and both hairlines are solid; Reduce Motion
    drops the press scale; a success haptic when the pour that reaches the goal lands; shrink factors,
    the press values and the glass's drawing multipliers moved into `Theme`.
- **Untested after the polish pass**: nothing was built with `xcodebuild` or run. Check on a device:
  the pre-prompt → system prompt → denied → Open Settings → back flow (and that coming back with
  notifications allowed turns reminders on and closes the sheet), the keyboard Done in a sheet with no
  navigation stack, the amount sheet at the medium detent with the number pad up, VoiceOver focus
  landing on Undo in the tab bar accessory, the accessibility-size layouts, and the redacted plan rows.
- `PaywallConfig.style` is `.custom`, so the built-in paywall shows even with a RevenueCat key; the
  original template defaulted to the dashboard paywall when a key was set.
- Reminders are repeating daily notifications, re-scheduled at launch and whenever a reminder setting
  changes (never asking for permission then). iOS allows 64 pending notifications; the window and
  interval options keep the count under 20.
- The trial wording sits above the button ("Free for 7 days, then $19.99 a year.") instead of the
  original's three-stop trial timeline, which promised a reminder the app does not send.
- Changes from the original template: Undo was added (for a pour and for a removed drink) in the cup
  shelf; the cups moved from a shelf on Today into the tab bar's accessory; the plan step's sum shows
  the rounding line so it adds up; Today's goal-reached color is the accent instead of a separate
  green; the theme row is a System / Light / Dark picker instead of a read-only swatch.
- `supportsTablet` was false in the original; `TARGETED_DEVICE_FAMILY` is iPhone only here too.

## Ideas for version two

From the research's "leave out of version one": Apple Watch complications, caffeine and alcohol
adjustments to the goal, and social features (friends, challenges). Also natural next steps: editable
cup presets, a widget, and Health app export.
