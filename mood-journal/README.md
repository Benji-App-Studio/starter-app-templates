# Daymood

A mood and gratitude journal for iPhone, in native SwiftUI. Once a day you drag a face along a
curved colour field to how you feel, tap what shaped the day, and write a line. The page takes on a
faint wash of the mood as you drag. The days become a year in pixels, and Trends shows which parts of
life travel with your good days and your hard ones. For people who want one honest minute a day,
not a therapy app.

## Why this niche

Plain mood diaries earn little: Daylio makes under $10K a month on nine million installs
[[62]](https://appgoblin.info/apps/1194023242). The gamified, personal version makes about a million
a month: Finch is #16 in Top Free Health & Fitness with 780K ratings
[[16]](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748) and roughly $1M/month
[[58]](https://adapty.io/paywall-library/finch/), 9.7M active users in Dec 2025
[[61]](https://sensortower.com/blog/2025-q4-unified-top-5-health-and-fitness-units-us-600af518241bc16eb8dce802).
Daymood takes the journal, the streak and the personal prompt, and sells it at $39.99 a year.

| App | Monthly | Yearly | Lifetime | Source |
|---|---|---|---|---|
| Finch (Finch Plus) | $5.99–9.99 | $39.99–69.99 | — | [16](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748), [58](https://adapty.io/paywall-library/finch/) |
| Daylio | $4.99 | $35.99 | $59.99 | [59](https://apps.apple.com/us/app/daylio-journal-mood-tracker/id1194023242) |
| How We Feel | free (nonprofit) | — | — | [60](https://dev.to/astraedus/mood-trackers-without-a-subscription-free-no-paywall-3291) |

Finch's onboarding asks what you want help with, your current mood and your reminder times
[[63]](https://screensdesign.com/showcase/finch-self-care-pet); Daymood asks the first and the last.

## Features

- One-screen onboarding written like a journal conversation: try the mood dial, say what you want
  from a journal (sets the daily prompt), say when you check in (sets the reminder hour), then a
  short build moment shows the journal set up from those answers
- Hard paywall with weekly and yearly plans, the yearly one with a 7-day trial (RevenueCat, with a
  mock so it runs without keys)
- Today: the mood dial (the face's mouth and eyes morph as you drag, the page's wash crossfades to the
  mood), twelve tags, a gratitude or free line with your own prompt, then the saved day as a page
  with a streak and a plant that grows with it
- Journal: a year in pixels (tap a past square to open or add that day), a year switcher, the days
  as entries
- Trends: a hand-drawn mood line for 7, 30 or 90 days (90 as weekly means), the average and the
  streak, the mix of moods, and the tags that lift you or weigh on you
- Optional daily reminder at a chosen hour with UserNotifications; permission is asked when you
  turn it on in Settings, never on first launch
- Sample data and reset in debug builds; light and dark designed together
- SwiftUI, SwiftData, Swift 6, iOS 26, RevenueCat. No other packages

## Screens

- **Onboarding** (one screen; back and a thin progress line on top, the button pinned at the
  bottom). Page 1 is the dial: drag the face and the whole page takes on the mood; the progress line
  takes its colour too. Each answered page then folds into one quiet line at the top ("What brings
  you here?  Notice the good more often", the question in serif italic, the answer in ink) and the
  next prompt appears beneath it. Page 2 offers four answers as replies and shows the daily prompt the
  answer sets. Page 3 offers four times and moves a sun (or a moon) along the sky to that hour. Page 4
  writes the plan in line by line (about 1.5 s) while a seed sprouts: one slide a day, your prompt,
  your check-in hour, a year in pixels. "Get started" opens the paywall.
- **Paywall**: a year in pixels that fills with colour once, day by day; "Keep a year of you" in the
  serif with your check-in hour; the two plans (yearly preselected, its weekly price and the saving
  computed from the prices); three things the subscription keeps; the trial as three moments (today
  nothing charged, a reminder on day 5, billed on day 7). Above the button the trial line and the
  store's small print; below it Restore, Terms and Privacy in one 44 pt row. No close button.
- **Today**: the date and "How are you today?", the dial with the mood word, the tags, "Grateful for"
  or "On my mind" with your prompt as the placeholder, Save (disabled until the face is moved). Once
  saved: "A good day", the dial resting at that mood, the tags in the mood's colour, your line in the
  serif with a mood-coloured margin rule, when it was saved, the streak with the plant and how far it
  is to the next stage, and Edit today / See the year.
- **Day sheet** (from Journal): "Edit check-in" or "Add a check-in", the day, remove (with a
  confirmation) and close; the same editor and wash. Days still to come cannot be written.
- **Journal**: "Journal" with how many days the year holds and a year switcher, the year in pixels
  (future days outlined, today ringed), a legend, and the entries: face, mood, date, two lines of
  the note, the tags. An empty year shows an open-journal drawing, one sentence and "Check in today".
- **Trends**: a 7 / 30 / 90 day switch, the mood line (dots in their mood's colour, gaps kept, today
  ringed, date labels that never collide), the average with its face and the streak with the best
  run, the mix of moods as thin bars, and "Lifts you" / "Weighs on you" from tags used at least
  twice. Fewer than two days shows a drawing, one sentence and "Check in today".
- **Reminder time** (sheet from Settings): hours from 6 AM to 11 PM; picking one saves it and
  reschedules the reminder when it is on.
- **Settings**: a serif title; Journal (daily reminder switch, reminder time); Appearance (theme);
  Subscription (status, restore, manage); About (terms, privacy, rate, contact, version); Data
  (erase all check-ins); Development in debug builds (load sample data, reset app).

## Design decisions

- **World**: a paper journal with watercolour washes of the day. Character: warm, personal,
  reflective. Every screen is the page; nothing is a card.
- **Palette** (`Theme.swift`): paper `#FBF7F2`, ink `#2A2320`, secondary `#7A6F68`, accent rose
  `#B94E6E`; mood scale `#5B6CC8` `#7FA7D9` `#A9A28C` `#E9A54B` `#E2685A`. Dark is a warm
  near-black paper `#1A1614` with a lifted `#241F1C`, ink `#F3ECE5`, a lighter rose `#E08AA3` and
  slightly calmer mood colours so a year of pixels does not glow. The primary button is ink on paper
  (paper on ink in dark), so the mood colours stay the only colour on a page; the rose marks
  selection, the plan icons, the trial and the plant's flower.
- **Type**: Newsreader (Regular, Italic, Medium) for titles, mood words, the person's own words and
  the journal's prompts (italic); SF for controls, labels and numbers in rows. Custom sizes go through
  `Font.custom(_:size:relativeTo:)` so they follow Dynamic Type.
- **Surfaces**: paper with the 20 pt gutter and generous vertical rhythm (24–32 pt between parts).
  Only the writing patch, the plans and the reply chips sit on a faint lifted layer with a hairline.
  No shadows, no gradients except the dial's colour field itself.
- **Navigation**: a `TabView` with Today, Journal, Trends, Settings; days and the reminder hour open
  as sheets; the root crossfades onboarding → paywall → app.
- **Signature interaction**: the mood dial (`Features/MoodDial`). An arc from 198° to 342° is stroked
  with the five mood colours over a soft band, with a dot at each mood; its radius is capped so the
  face stays inside the width at both ends. A `DragGesture(minimumDistance: 0)` maps the finger's x
  between the arc's ends to a position from 0 to 1, and the face rides the arc at that point. The face
  is drawn from two `@Animatable` shapes, `MouthShape` (one quadratic curve whose bend runs from a
  frown to a smile) and `EyesShape` (eyes that droop low and squint high), plus a disc whose colour is
  blended along the scale, so it changes continuously under the finger. Crossing into a new mood
  ticks a selection haptic; on release the face settles onto the nearest mood with `.smooth` (no
  overshoot) and a success haptic. The screen's wash is keyed to the discrete mood, not the finger:
  `MoodWash` stacks one layer per mood and crossfades opacity over 0.45 s, so the colour moves in calm
  steps while the face follows the finger exactly. VoiceOver reads it as an adjustable "Mood" control.
- **Year in pixels**: a `Canvas` grid of twelve month columns, today ringed in ink, days to come
  outlined; a tap is mapped back to the day. On the paywall a short 12 × 31 band fills once through an
  `@Animatable` reveal value, with a soft edge so colour arrives day by day.
- **Onboarding form**: conversational. The prompt area fades the old prompt out in place first, then
  in one change the answered line fades in above and the new prompt rises 10 pt as it fades in, so
  the layout only shifts while nothing is visible there. Header and button never move; the button
  label crossfades to "Get started". The page keeps the wash of the mood tried on page 1.
- **Paywall form**: a journal page, not a feature list: the filling year as the hero, the serif
  headline with the person's hour, plans right under it (outlined in ink when chosen, no radio dots,
  no badge pill), then three benefits and the trial as three moments. The button sits at exactly the
  onboarding button's height: both use `BottomActionBar` (note → button → 44 pt links row, same
  bottom inset).
- **Motion tempo**: soft, 0.4–0.5 s colour crossfades and 0.42 s page changes, all `.smooth` (one
  easing family, never a bounce); 0.2 s for presses; the plant grows once per new stage over 0.6 s;
  the paywall year fills once over 1.6 s. Nothing loops. Reduce Motion turns the face's lift off,
  snaps the dial without animation, fills the paywall at once and turns rises into plain fades.

## Run it

Open `Daymood.xcodeproj` in Xcode 26 or later, pick an iPhone simulator and run. Xcode resolves the
RevenueCat package on first open. Without a RevenueCat key the app uses the built-in paywall and a
mock purchase, so you can walk onboarding → paywall → app at once. In Settings (debug builds), "Load
sample data" fills ten weeks of days and "Reset app" returns to the first launch.

## Connect RevenueCat

1. Create a project at [app.revenuecat.com](https://app.revenuecat.com) and add your iOS app with
   the bundle id from `project.yml` (or the one you set with `scripts/rebrand.sh`).
2. In App Store Connect create two auto-renewable subscriptions (weekly and yearly) in one group.
   Give the yearly one a 7-day free introductory offer, or remove `trialDays` from
   `Sources/Config/PaywallConfig.swift`. Add both products to RevenueCat.
3. Create the entitlement `pro` and attach both products.
4. Create an offering, make it the **default**, and add the packages **Weekly** (`$rc_weekly`) and
   **Annual** (`$rc_annual`) with the matching products.
5. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your
   public iOS key (`appl_…`). Build again; purchases are real now (sandbox while testing).
6. The journal paywall in `Features/Paywall` is the default (`PaywallConfig.style = .custom`) and
   sells through RevenueCat once the key is set. To show a paywall designed in the RevenueCat
   dashboard instead, publish one for the offering and set `.revenueCat`.

## Rebrand

```bash
scripts/rebrand.sh --name "Moodling" --bundle com.yourname.moodling --accent "#B94E6E"
```

This sets the home-screen name, the bundle id and the light accent. Then tune the dark accent in
`Sources/Theme/Theme.swift`, replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png`
(1024×1024), and set the support email and legal links in `Sources/Config/AppConfig.swift`. The mood
colours are `Theme.Hex.moodLight` and `moodDark`; the mood words, tags, prompts and reminder text are
in `Sources/Config/JournalConfig.swift`.

### Prompt for Claude Code or Cursor

> Rebrand this mood journal as `<App Name>` for `<audience>`. Read README.md, AGENTS.md and
> ../DESIGN-SWIFT.md (if present) first.
> 1. Run `scripts/rebrand.sh --name "<App Name>" --bundle <com.company.app> --accent "<#hex>"`, then set the dark accent in `Sources/Theme/Theme.swift` (lighter, less saturated; keep 4.5:1 on the dark paper).
> 2. In `Sources/Config/OnboardingConfig.swift` rewrite the copy in the new brand's voice. Keep the four steps, the question ids `focus` and `checkInTime` and their option ids, because `Sources/Config/JournalConfig.swift` reads them for the daily prompt and the reminder hour; or change both together.
> 3. In `Sources/Config/JournalConfig.swift` adjust the mood words, the twelve tags (SF Symbols), the four prompts and the reminder text for `<audience>`. Renaming a tag splits its history in Trends.
> 4. In `Sources/Config/PaywallConfig.swift` rewrite the headline, subheadline and three benefits. Keep the plan ids and package ids; set `trialDays` to match the App Store introductory offer.
> 5. Set the support email and legal URLs in `Sources/Config/AppConfig.swift`.
> 6. If the brand wants different mood colours, change only `Theme.Hex.moodLight` / `moodDark` (five each, cool to warm) and check the face ink still reads on each.
> 7. Replace the app icon with `<your glyph>` (no text in the icon).
> 8. Keep the journal look: paper, serif headings, one wash of the mood per screen, no cards, no shadows, no new colours outside `Theme`, motion without bounce.
> 9. Finish with `scripts/check.sh` passing with zero warnings, and `xcodegen generate` if you added files. No TODOs, placeholder text or unused code.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Daymood target → Signing & Capabilities, pick your team and let Xcode manage
   signing.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id
   and the two subscriptions, and fill in the listing (screenshots, description, privacy policy URL).
   Apple asks for a terms-of-use link in the description of subscription apps; use the URL from
   `AppConfig.termsURL`.
4. Set `Config/Secrets.xcconfig` with your RevenueCat key, then Product → Archive and upload from the
   Organizer.
5. Test the paywall with a Sandbox account in TestFlight, then submit for review.

## Folder map

```
project.yml, Daymood.xcodeproj   XcodeGen spec and the generated project (open this)
Config/                          App.xcconfig (display name), Secrets.example.xcconfig (RevenueCat key)
Sources/
  DaymoodApp.swift               entry, SwiftData container, environment, notification delegate
  RootView.swift                 onboarding → paywall → app, crossfaded
  MainView.swift, AppTab.swift   Today, Journal, Trends, Settings tabs
  Config/                        AppConfig, OnboardingConfig (+ step, kind, question, option types),
                                 PaywallConfig (+ plan, benefit, style types), JournalConfig (mood
                                 words, tags, prompts, reminder hours and text), TagOption, NotePrompt
  State/                         AppModel (routing, answers), Appearance, ReminderStore (daily
                                 reminder, UserNotifications), NotificationPresenter
  Data/                          CheckIn and CheckInTag (@Model), CheckInWriting (one check-in per
                                 day), Mood, NoteKind, DayKey (local yyyy-MM-dd days), Streak,
                                 GrowthStage, TagStat, SampleData
  Features/
    MoodDial/                    MoodDial, DialGeometry, DialArc, DialTrack, DialFaceToken,
                                 MoodFace, MouthShape, EyesShape, metrics
    Today/                       TodayView, CheckInEditor, MoodReadout, TagPicker, TagChip,
                                 NoteKindSwitch, NoteField, SavedDayView, CheckInSummary,
                                 StreakPanel, StreakPlant (PlantGrowth, PlantPot, PlantLeaf)
    Journal/                     JournalView, YearPixels, PixelGrid, MoodLegend, YearSwitcher,
                                 EntryRow, DaySheet, DaySheetHeader, empty state and drawing
    Trends/                      TrendsView, TrendsContent, TrendLine, TrendPoint, SmoothPath,
                                 TrendFigures, MoodMix, TagColumn, empty state and drawing
    Reminders/                   ReminderTimeSheet
    Onboarding/                  OnboardingView, OnboardingHeader, AnsweredLine, OnboardingTitle,
                                 WelcomePrompt, QuestionPrompt (ReplyChip, PromptPreview, SkyArc),
                                 PlanPrompt (PlanLine)
    Paywall/                     PaywallView, JournalPaywall, PaywallYear, PlanChoiceRow,
                                 BenefitLine, TrialTimeline, DashboardPaywall
    Settings/                    SettingsView
  Purchases/                     PurchaseService, PurchaseStore, mock and RevenueCat services
  Theme/                         Theme (palette, spacing, radii, sizes, type, mood hex), MoodColors,
                                 ColorHex, Motion, MoodWash, BottomActionBar, PrimaryButton,
                                 SecondaryButton, TextLink, PageHeader, SectionLabel, BarShape,
                                 FlowLayout, PressStyle, Notice
  Resources/                     Assets (AppIcon, AccentColor, LaunchBackground), Fonts (Newsreader),
                                 Info.plist
scripts/check.sh                 swiftc type-check for iOS, no simulator
scripts/rebrand.sh               display name, bundle id, accent
```

The React Native source (`app/`, `src/`, `assets/`, `package.json` and friends, `DESIGN-NOTES.md`,
`screenshots/`) is still in the folder for reference and is not part of the Xcode project.

## Checks and notes

```bash
scripts/check.sh                 # type-checks every Swift file for iOS; passes with zero warnings
xcodegen generate                # after editing project.yml or adding files
```

- Data stays on the device in SwiftData: `CheckIn` (one per local calendar day, enforced by
  fetch-then-update in `ModelContext.saveCheckIn`) and `CheckInTag` (one row per picked tag, deleted
  with its day). "Erase all check-ins" deletes row by row so every list updates at once.
- Streaks count consecutive days ending today, or yesterday if today is not written yet. The plant
  stages are seed, sprout (1 day), bud (3), bloom (7) and garden (21).
- Trends: 7 and 30 days plot each day; 90 days plot weekly means labelled by the week's last day.
  "Lifts you" / "Weighs on you" use tags picked on at least two days in the range, top three by mean
  mood, ties by name.
- The daily reminder is one repeating `UNCalendarNotificationTrigger` at the chosen hour. Changing
  the hour reschedules it only when it is on. A refused permission turns the switch back off and
  offers iOS Settings.
- Sample data matches the original template: 70 days back with a few gaps, ten notes, two tags a
  day; existing days are overwritten.
- **Untested**: nothing was run in a simulator or built with `xcodebuild`; the code passes the swiftc
  type-check only. Worth checking on first run: dragging the dial inside the Today scroll view and the
  day sheet (the drag should win over scrolling only on the dial), the keyboard scrolling the note
  and Save into view, the Newsreader PostScript names (`Newsreader-Regular`, `Newsreader-Italic`,
  `Newsreader-Medium`, read from the files with CoreText), the reminder banner while the app is open, whether the note's placeholder takes the serif italic (it is set on the prompt `Text`),
  and the paywall fitting both plans above the button on a 4.7-inch screen (worked out by arithmetic).
- Kept from the original on purpose, changed by the Swift design rules: the last onboarding button
  says "Get started" (template contract); the paywall hero is the filling year rather than the dial;
  plans sit above the benefits so they fit small phones; the "Best value" pill, the trend line's
  gradient fill and the sun's glow are gone; every spring became a `.smooth` curve.
- Drawing coordinates for the plant, the sky and the two empty-state drawings are kept as the
  original SVG's box coordinates inside those drawing types; every other size lives in `Theme` or a
  metrics type.
