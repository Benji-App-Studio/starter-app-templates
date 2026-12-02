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
- Today: the week so far as seven watercolour dabs, the mood dial (the face's mouth and eyes morph
  as you drag, the page's wash crossfades to the mood), twelve tags, a gratitude or free line with
  your own prompt, then the saved day as a page with a streak and a plant that grows with it
- Journal: a year in pixels (tap a past square to open or add that day), a year switcher, the days
  as diary entries under month headings, each month with its strip of moods; a blank today leads
  the list as the way to write it
- Trends: a hand-drawn mood line over five faint mood washes for 7, 30 or 90 days (90 as weekly
  means), the average and the streak, the mix of moods, and the tags that lift you or weigh on you
  with a bar for how often each came up. The page keeps this shape from the first day
- Optional daily reminder at a chosen hour with UserNotifications. Turning it on (from the Settings
  switch or the reminder time sheet) first shows the app's own pre-prompt with the reminder exactly as
  it will arrive; only "Allow notifications" shows the system prompt, and a refusal shows how to turn
  notifications on in iOS Settings
- Unsaved check-ins are kept as a draft per day, and a removed day can be put back with Undo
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
- **Today**: the date in the serif's italic and "How are you today?" set large in the serif, then
  **this week as seven dabs of paint** (weekday letter, the day number on the dab, an ink dot under
  today): a written day is a translucent wash of its mood with a darker pooled edge, a missed day a
  dashed outline, days to come faint patches. It reads saved days only. Then the dial with the mood word (tap a mood on the arc or
  drag the face), the tags, "Grateful for" or "On my mind" with your prompt as the placeholder, Save
  (disabled until a mood is picked). Words typed but not saved are kept as a draft ("Draft kept"). Once
  saved: "A good day", the dial resting at that mood, the tags in the mood's colour, your line in the
  serif with a mood-coloured margin rule, when it was saved, the streak with the plant and how far it
  is to the next stage, and Edit today ("Continue editing" when a draft is waiting) / See the year.
  Today's dab in the week strip fills with the mood once saved.
- **Day sheet** (from Journal): "Edit check-in" or "Add a check-in", the day, remove (with a
  confirmation) and close; the same editor and wash. Days still to come cannot be written. After a
  remove, the Journal shows "Removed …" with Undo above the tab bar for six seconds.
- **Journal**: "Journal" with how many days the year holds and a year switcher, the year in pixels
  (future days outlined, today ringed), a legend, then the entries grouped by month. Each month has
  its name in the serif, how many days were written and a thin strip of its moods (awful to great,
  each as long as its share). Each entry is set like a diary page: the day number painted over in
  the day's mood in the margin with the weekday under it, then the mood, two lines of the note in
  the serif and the tags, with a hairline under it. While today is blank, its slot leads the list:
  a dashed dab with a plus, "Write today" and the date, which opens Today. An empty year keeps the
  whole grid and shows only that slot ("Your first check-in becomes the first colored square"); an
  empty past year says "Nothing written in 2025, tap a square above to add a day from memory".
- **Trends**: "Trends" with how many of the range's days are written, the 7 / 30 / 90 days switch as
  three words (the chosen one in ink and underlined, like the note switch), the mood line over five
  faint washes, one per mood band (dots in their mood's colour, gaps kept, today ringed, date labels
  that never collide), the average with its face and the streak with the best run, the mix of moods
  as thin bars, and "Lifts you" / "Weighs on you" from tags used at least twice, each tag with its
  face, its count and a thin bar of that count in the colour of its average. With fewer than two
  days nothing is swapped for a placeholder: the washes, rules and dates still show the range, a
  "Check in today" slot sits under the line (or "One day so far" once today is written), the
  average waits as a blank dab with "No average yet", and the mix shows empty bars.
- **Reminder time** (sheet from Settings): hours from 6 AM to 11 PM; picking one saves it and
  reschedules the reminder when it is on. When the reminder is off, the sheet turns into the
  pre-prompt in place.
- **Reminder pre-prompt** (sheet from the Settings switch, or in place in Reminder time): the
  reminder as a slip of paper with the face, the app name, the hour and the real text; "A nudge at
  8:00 PM"; "Allow notifications" (or "Turn on reminder" when notifications are already allowed)
  and "Not now". When notifications are refused it says so and offers Open Settings, and coming back
  with them allowed turns the reminder on.
- **Settings**: set on the journal page, not a stock form: the title large in the serif, serif
  section headings, and ruled lines (a symbol column, the title, a value or a chevron or an arrow
  for links that leave the app, a hairline under each). Journal leads with the reminder exactly as
  it will arrive, on its slip of paper at the chosen hour, then the daily reminder switch (rose),
  reminder time, and "Allow notifications in iOS Settings" when the reminder is on but iOS blocks
  it; Appearance (theme menu); Subscription (status, restore, manage); About (terms, privacy, rate,
  contact, version); Data (erase all check-ins, in brick red, with a confirmation); Development in
  debug builds (load sample data, reset app).

## Design decisions

- **World**: a paper journal with watercolour washes of the day. Character: warm, personal,
  reflective. Every screen is the page; nothing is a card.
- **Palette** (`Theme.swift`): paper `#FBF7F2`, ink `#2A2320`, secondary `#6F645D` (a step darker
  than the design doc's `#7A6F68`, so captions keep contrast under the mood washes), accent rose
  `#B94E6E` (set in `Config/App.xcconfig`); mood scale `#5B6CC8` `#7FA7D9` `#A9A28C` `#E9A54B` `#E2685A`. Dark is a warm
  near-black paper `#1A1614` with a lifted `#241F1C`, ink `#F3ECE5`, a lighter rose `#E08AA3` and
  slightly calmer mood colours so a year of pixels does not glow. The primary button is ink on paper
  (paper on ink in dark), so the mood colours stay the only colour on a page; the rose marks
  selection, the plan icons, the trial, the reminder switch and the plant's flower. Brick red
  `#A63D2C` (`#E8907F` in dark) appears only on the erase and reset rows.
- **Type**: Newsreader (Regular, Italic, Medium) for titles, mood words, the person's own words and
  the journal's prompts (italic); SF for controls, labels and numbers in rows. Screen titles are
  Newsreader Medium at 36 pt with the line above them (the date, a count) in the italic; every
  section heading (What shaped it, The mix, a month, Settings groups) is Newsreader Medium 20, so
  the page speaks in the journal's voice and only controls are in SF. Custom sizes go through
  `Font.custom(_:size:relativeTo:)` so they follow Dynamic Type.
- **Surfaces**: paper with the 20 pt gutter and generous vertical rhythm (24–32 pt between parts).
  Only the writing patch, the plans, the reply chips and the reminder slip sit on a faint lifted
  layer with a hairline. Rows are ruled with hairlines, never boxed. No shadows, no gradients except
  the dial's colour field itself.
- **Watercolour dabs** (`Theme/DabShape`, `Theme/DayDab`): the world's mark for a day. A soft,
  slightly uneven round (eight points on a circle, each nudged by a repeatable value from the day,
  joined by a closed Catmull-Rom curve), filled with the mood at 40 % (50 % in dark) and stroked at
  85–90 % so the edge reads like pigment pooling as it dries. A blank day is the same shape dashed,
  a day to come a faint patch. Used in the week strip, journal entries and blank-day slots, so a day
  looks the same wherever it appears. Colour on them always means a mood.
- **Empty is the plan, not a placeholder**: Today always shows the week; the Journal keeps the
  whole year grid and puts today's blank slot where its entry will go; Trends keeps its chart frame
  and figures. The empty slot itself is the action.
- **Navigation**: a `TabView` with Today, Journal, Trends, Settings; days and the reminder hour open
  as sheets; the root crossfades onboarding → paywall → app.
- **Signature interaction**: the mood dial (`Features/MoodDial`). An arc from 198° to 342° is stroked
  with the five mood colours over a soft band, with a dot at each mood; its radius is capped so the
  face stays inside the width at both ends. A `DragGesture(minimumDistance: 0)` maps the finger's x
  between the arc's ends to a position from 0 to 1, and the face rides the arc at that point. Only the
  face picks up a drag, so a vertical swipe that starts on the arc still scrolls the page; a tap
  anywhere on the arc (a `SpatialTapGesture`) sends the face to the nearest mood, so the dial works
  without dragging. The face
  is drawn from two `@Animatable` shapes, `MouthShape` (one quadratic curve whose bend runs from a
  frown to a smile) and `EyesShape` (eyes that droop low and squint high), plus a disc whose colour is
  blended along the scale, so it changes continuously under the finger. Crossing into a new mood
  ticks a selection haptic; on release the face settles onto the nearest mood with `.smooth` (no
  overshoot) and a success haptic. The screen's wash is keyed to the discrete mood, not the finger:
  `MoodWash` stacks one layer per mood and crossfades opacity over 0.45 s, so the colour moves in calm
  steps while the face follows the finger exactly. VoiceOver reads it as one adjustable "Mood" control whose values are the five moods ("Not chosen
  yet" until one is picked), with an action per mood and double-tap to keep the current one.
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

## Set up in five minutes

1. **Open it.** Double-click `Daymood.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock
   purchase, so you can walk onboarding → paywall → app at once. In Settings (debug builds), "Load
   sample data" fills ten weeks of days and "Reset app" returns to the first launch.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   version, Apple team id, support email, Terms and Privacy links, and the accent rose (light and dark;
   keep the dark one at 4.5:1 on the dark paper `#1A1614`). Or run:
   ```bash
   scripts/rebrand.sh --name "Moodling" --bundle com.you.moodling --accent "#B94E6E" --accent-dark "#E08AA3" --email you@moodling.com
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024) with your icon.
3. **Connect RevenueCat.** In App Store Connect create a weekly and a yearly auto-renewable
   subscription in one group, and give the yearly one a 7-day free introductory offer (or remove
   `trialDays` from `Sources/Config/PaywallConfig.swift`). In RevenueCat add your app with the bundle id
   from `Config/App.xcconfig`, create the `pro` entitlement and a **default** offering with
   `$rc_weekly` and `$rc_annual` packages attached to those products. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public
   iOS key (`appl_…`). The journal paywall sells through RevenueCat once the key is set; set
   `PaywallConfig.style` to `.revenueCat` if you want the paywall designed in the dashboard.
4. **Change the words.** Onboarding questions, paywall copy, benefits and plans are in
   `Sources/Config/`. The mood words, the twelve tags, the daily prompts and the reminder text are in
   `Sources/Config/JournalConfig.swift`. Keep the question ids `focus` and `checkInTime` and their
   option ids, because `JournalConfig` reads them for the prompt and the reminder hour (or change both
   together). Renaming a tag splits its history in Trends. The mood colours are `Theme.Hex.moodLight`
   and `moodDark`.
5. **Hand the rest to your AI tool.** "Read AGENTS.md and ../DESIGN-SWIFT.md. Rewrite the copy in
   Sources/Config for <audience>, keep the journal look (paper, serif headings, one wash of the mood per
   screen, no cards, no shadows, no colours outside Theme, motion without bounce) and the onboarding,
   paywall and Settings contracts. Finish with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Daymood target → Signing & Capabilities, pick your team and let Xcode manage
   signing.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id
   and the two subscriptions, and fill in the listing (screenshots, description, privacy policy URL).
   Apple asks for a terms-of-use link in the description of subscription apps; use your `TERMS_URL` from
   `Config/App.xcconfig`.
4. Set `Config/Secrets.xcconfig` with your RevenueCat key, then Product → Archive and upload from the
   Organizer.
5. Test the paywall with a Sandbox account in TestFlight, then submit for review.

## Folder map

```
project.yml, Daymood.xcodeproj   XcodeGen spec and the generated project (open this)
Config/                          App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  DaymoodApp.swift               entry, SwiftData container, environment, notification delegate
  RootView.swift                 onboarding → paywall → app, crossfaded
  MainView.swift, AppTab.swift   Today, Journal, Trends, Settings tabs
  Config/                        AppConfig, OnboardingConfig (+ step, kind, question, option types),
                                 PaywallConfig (+ plan, benefit, style types), JournalConfig (mood
                                 words, tags, prompts, reminder hours and text), TagOption, NotePrompt
  State/                         AppModel (routing, answers), Appearance, ReminderStore and
                                 ReminderAccess (daily reminder, UserNotifications), NotificationPresenter,
                                 DraftStore and CheckInDraft (unsaved check-ins per day)
  Data/                          CheckIn and CheckInTag (@Model), CheckInWriting (one check-in per
                                 day, remove and restore), CheckInSnapshot (Undo), Mood, NoteKind,
                                 DayKey (local yyyy-MM-dd days), Streak,
                                 GrowthStage, TagStat, SampleData
  Features/
    MoodDial/                    MoodDial, DialGeometry, DialArc, DialTrack, DialFaceToken,
                                 MoodFace, MouthShape, EyesShape, metrics
    Today/                       TodayView, WeekStrip, CheckInEditor, MoodReadout, TagPicker, TagChip,
                                 NoteKindSwitch, NoteField, SavedDayView, CheckInSummary,
                                 StreakPanel, StreakPlant (PlantGrowth, PlantPot, PlantLeaf)
    Journal/                     JournalView, YearPixels, PixelGrid, MoodLegend, MoodScale,
                                 YearSwitcher, EntryMonth, MonthHeading, MonthMoodStrip, EntryRow,
                                 DaySheet, DaySheetHeader, UndoRemoveBar
    Trends/                      TrendsView, RangeSwitch, TrendsContent, TrendLine, TrendPoint,
                                 SmoothPath, TrendFigures, MoodMix, TagColumn, metrics
    Reminders/                   ReminderTimeSheet, HourList, ReminderPermissionView (pre-prompt
                                 and denied state), ReminderPermissionMode, ReminderPreview
    Onboarding/                  OnboardingView, OnboardingHeader, AnsweredLine, OnboardingTitle,
                                 WelcomePrompt, QuestionPrompt (ReplyChip, PromptPreview, SkyArc),
                                 PlanPrompt (PlanLine)
    Paywall/                     PaywallView, JournalPaywall, PaywallYear, PlanChoiceRow,
                                 BenefitLine, TrialTimeline, PlansUnavailable, DashboardPaywall
    Settings/                    SettingsView, SettingsGroup, SettingsLine, SettingsRow, SettingsValue
  Purchases/                     PurchaseService, PurchaseStore, mock and RevenueCat services
  Theme/                         Theme (palette, spacing, radii, sizes, type, mood hex), MoodColors,
                                 ColorHex, Motion, MoodWash, BottomActionBar, PrimaryButton,
                                 SecondaryButton, TextLink, PageHeader, SectionLabel, BarShape,
                                 DabShape, DayDab, BlankDayRow, FlowLayout, AdaptiveStack,
                                 PressStyle, Notice
  Resources/                     Assets (AppIcon, AccentColor, LaunchBackground), Fonts (Newsreader),
                                 Info.plist
scripts/check.sh                 swiftc type-check for iOS, no simulator
scripts/rebrand.sh               fills in Config/App.xcconfig from the command line
```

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
  the hour reschedules it only when it is on. Permission is read with `notificationSettings()` when
  Settings appears and whenever the app becomes active, so a reminder blocked later in iOS Settings
  shows that it cannot arrive. A schedule that iOS refuses is reported, not swallowed.
- Sample data matches the original template: 70 days back with a few gaps, ten notes, two tags a
  day; existing days are overwritten.
- **Untested**: nothing was run in a simulator or built with `xcodebuild`; the code passes the swiftc
  type-check only. Worth checking on first run: only the face picking up a drag inside the Today scroll
  view and the day sheet (a tap on the arc should pick a mood and a swipe from the arc should scroll);
  the keyboard scrolling the note and Save into view and the Done button above it (also in the day
  sheet); the pre-prompt opening from the Settings switch and in place inside Reminder time, the system
  prompt only after "Allow notifications", and the denied state turning the reminder on after a trip
  to iOS Settings; the redacted plan rows swapping to real prices; the Undo line sitting above the tab
  bar and clearing after six seconds; a draft surviving a quit; the Newsreader PostScript names
  (`Newsreader-Regular`, `Newsreader-Italic`, `Newsreader-Medium`); the reminder banner while the app
  is open; the paywall fitting both plans above the button on a 4.7-inch screen; the watercolour
  dabs' shapes and edges in light and dark; the week strip fitting seven dabs at 320 pt; the hard
  scroll edge over Today's mood wash; the Settings switch and theme menu rows; and the five mood
  washes behind the mood line.
- Kept from the original on purpose, changed by the Swift design rules: the last onboarding button
  says "Get started" (template contract); the paywall hero is the filling year rather than the dial;
  plans sit above the benefits so they fit small phones; the "Best value" pill, the trend line's
  gradient fill and the sun's glow are gone; every spring became a `.smooth` curve.
- Drawing coordinates for the plant and the sky are kept as the original SVG's box coordinates
  inside those drawing types, and the dab's point count and wobble live in `DabShape`; every other
  size lives in `Theme` or a metrics type.

### Polish pass

- **Setup**: `Config/App.xcconfig` is the one setup file (name, bundle id, version, build, team,
  support email, Terms, Privacy, accent light and dark); `AppConfig` reads it through Info.plist and
  `Theme.accent` follows it. `scripts/rebrand.sh` (from `base/`) fills it in. Contact us builds its
  mail link safely and says where to write when no mail app is set up.
- **Paywall**: redacted plan rows of the same shape while prices load; "Plans did not load" with Try
  again on the same paper patch; purchase and restore errors say what to check.
- **Reminder**: the system prompt is never shown cold. The Settings switch and the reminder time
  sheet open the pre-prompt (the real reminder on a slip of paper, "Allow notifications", "Not now");
  a refusal, now or earlier, shows the denied state with Open Settings; Settings says when iOS blocks
  a reminder that is on, and picking a new hour then opens the denied state instead of failing; a schedule iOS refuses is reported.
- **Dial**: tap a mood on the arc or drag the face (only the face takes a drag, so the page still
  scrolls); VoiceOver reads one adjustable "Mood" with the five moods, "Not chosen yet" until one is
  picked, an action per mood and double-tap to keep the current one. Tapping okay in the middle now
  enables Save.
- **Note**: placeholder in the secondary ink (5.6:1 on the writing patch, 6.7:1 in dark); Done above the keyboard; a count
  under the field near the 2,000-character limit, and a plain line (and a VoiceOver announcement) at
  it; a per-day draft (mood, tags, note type, words) that survives switching tabs, swiping the day
  sheet away and quitting, cleared on save, remove, erase and reset.
- **Errors and undo**: a failed save keeps the words and says so under Save; removing a day confirms,
  then offers Undo for six seconds and puts it back with its original dates.
- **VoiceOver**: the year in pixels reads days written, the most common mood, the count of each and
  today's square, with an Open today action; the mood line reads the range, days written, average,
  direction and the high and low days (weekly averages for 90 days); the hidden Back on the first
  onboarding page is skipped; journal entries say they open the day.
- **Dynamic Type**: the saved day's two buttons, the streak figure, the Trends figures, the tag
  columns, the trial moments and the paywall's plan rows (price under the name) stack at
  accessibility sizes (`AdaptiveStack`); the
  legend's hint drops under the scale; long replies wrap inside the flow layout; the mood mix labels
  scale; titles take a third line; the primary button and the links row scale their text inside their
  fixed heights and stop growing at the second accessibility size.
- **Colour**: secondary text `#6F645D` (was `#7A6F68`) and muted `#82776F` / `#958A81` so captions and
  chart labels keep contrast on the paper and under the washes; dark hairlines and empty days a step
  stronger so they read on the near-black paper.
- **Feel**: haptics on the purchase unlocking the app, a day saved from the Journal, Undo and the
  reminder turning on; Reduce Motion also drops the press scale, the sun's travel and the bar fills (progress line,
  streak, mood mix); the two header
  buttons in the day sheet sit 8 pt apart.
- **Tokens**: the namespaces match base (`Theme.Spacing`, `Theme.Radius`, `Motion`) with Daymood's own
  values; the last stray literals (outline and band opacities, drawing sizes, the undo window, the
  keyboard delay) moved into `Theme` and `Motion`. There is no elevation token on purpose: the journal
  has no shadows.
