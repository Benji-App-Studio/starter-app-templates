# Marigold: daily affirmations (native SwiftUI)

A full-screen feed of affirmations you swipe through, dressed in themes you pick. Topics, favorites,
your own lines, collections, practice sessions, reminders, alternate app icons and a widget. The whole
library ships inside the app: no account, no server, no network. Native iOS only (SwiftUI, iOS 26,
Swift 6, SwiftData, RevenueCat with a built-in mock purchase).

The flow is modelled on "I am - Daily Affirmations" (onboarding order, trial-timeline paywall, feed
layout, sheets). The name, look, words and every picture are our own.

## Features

- **Onboarding, 24 steps** in the reference order: welcome, 15 questions (single answers move on by
  themselves, multi answers have Continue, Skip where the reference has it), a benefits page, the
  reminder schedule with the system notification prompt, an app-icon picker, a theme picker and a
  library page. Every answer changes something you can see (see "What the answers do").
- **Soft paywall**: one yearly plan explained as a four-step trial timeline, a "remind me before the
  trial ends" switch that schedules a real local notification, and a close button that fades in after
  three seconds. Premium topics, themes and tools bring it back as a sheet.
- **Feed**: one card per affirmation, paged vertically. Share and heart under the words, a topic pill
  bottom left, themes and profile bottom right (Liquid Glass). Double tap to favorite.
- **First session**: welcome card, coach mark on the heart, "favorite 5" goal chip, streak sheet with a
  commitment, a share nudge, the system review prompt.
- **Topics**: General (a mix weighted by your answers), My favorites, My own affirmations, your own mix,
  and 26 topics in seven sections. Eight topics are free; the rest are Premium.
- **Themes**: 22 themes (12 photo backgrounds, 10 color gradients) with 12 typefaces, four theme mixes
  that change the theme on every card, and a theme editor (two colors, typeface, light or dark words).
- **Share screen**: card preview, Save image (Photos, add-only), Copy text, Add to collection,
  watermark on or off, Read aloud (on-device speech), and the system share sheet.
- **Profile**: streak ring and week, General settings, App icon (six icons), Reminders, widget how-to,
  Favorites, Collections, Your own affirmations, Practice, Search, History.
- **Reminders**: 1 to 20 a day between two times, as local notifications drawn from the topic you are
  reading. iOS keeps at most 64 pending notifications, so they are queued a few days ahead and topped
  up whenever the app is opened.
- **Widget**: small, medium and large Home Screen sizes plus two Lock Screen sizes. A new line every
  hour; "Edit Widget" picks the topic and the color.
- **Settings**: Premium status, Try Premium, Restore, Manage subscription, Voice, Content preferences,
  Muted content, Gender identity, Name, Goals, Streak, Appearance, Share, Review, Contact, Privacy,
  Terms, Version, Delete all data, and in debug builds Load sample data and Reset app.

## Set up in five minutes

1. **Open it.** Double-click `Marigold.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a mock purchase.
2. **Make it yours.** `Config/App.xcconfig` is the only setup file: name, bundle id, team id, support
   email, Terms and Privacy links, accent colors. Or run:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#C97F0A" --email you@yourapp.com
   ```
   The widget's bundle id follows as `<your bundle id>.widget`.
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with a `$rc_annual`
   package (give the product a 3-day free trial to get the timeline). Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public
   iOS key. Set `PaywallConfig.style` to `.revenueCat` to use a paywall from the RevenueCat dashboard.
4. **Change the words.** Onboarding steps and copy: `Sources/Config/OnboardingConfig.swift`. Paywall
   copy, plan and free limits: `Sources/Config/PaywallConfig.swift`. The library:
   `Sources/Resources/Library/affirmations.json` (one line per affirmation; `{name}` is replaced with
   the person's name). Topics: `Sources/Library/LibraryCategory.swift`. Themes:
   `Sources/Features/Themes/ThemeCatalog.swift`.
5. **Hand the rest to your AI tool.** "Read AGENTS.md and ../DESIGN-SWIFT.md, then …"

## What the answers do

| Answer | What changes |
|---|---|
| Name | Fills `{name}` in the lines that use it, the welcome card and later questions |
| Age | 13 to 17 leaves love, single, heartbreak, work and money topics out of General |
| Gender | Shows the few lines written for women or for men |
| Star sign | Adds five lines for that sign to General and narrows "Your sign" to it |
| Religious | Yes adds Faith and Spirituality to General, "spiritual" adds Spirituality, No leaves Faith out |
| Love life | Adds the matching topics (Love, Happily single, Healing a broken heart …) or leaves them out |
| Familiarity | Sets the first reminder count: 6, 10 or 14 a day |
| Time a day | Sets the practice session length: 5, 12 or 30 lines |
| Mood and its reasons | Leans General toward Hard days, Rest, Family, Health, Friendship, Work … |
| What to work on | The eight free topics; the strongest weight in General. Edited later in Content preferences |
| Practices, accepting, achieving | Smaller weights for the matching topics |
| Goals | Shown at the end of every practice session; edited in Settings › Goals |

Free accounts draw General from the eight free topics. The weights are in
`Features/Feed/FeedBuilder.swift`.

## Reference flow and ours

| Reference step | Ours |
|---|---|
| 1 Tracking (ATT) prompt | Dropped: the app tracks nothing, so there is nothing to ask |
| 2 Welcome with a user count and review quotes | Welcome with the real library size and lines from the library |
| 3–10 Heard about us, name, age, gender, zodiac, religious, relationship, familiarity | Same order, same answer types |
| 11 Benefits | Same |
| 12 Time a day | Same |
| 13–14 Reminder schedule, system notification prompt | Same |
| 15 App icon | Same (six icons) |
| 16 Theme | Same (six free themes) |
| 17 Cross-sell of the publisher's app bundle | "Your library is ready": the topics that ship in the app, with a browsable list |
| 18–24 Mood, reasons, improve, practices, accepting, goals, achieve | Same order, same answer types |
| 25 Free-trial paywall | Same structure: timeline, reminder switch, one button, price line, late close button |
| After: Lock Screen widget, Home Screen widget, trial started | Same three, in the same order |

That is 24 steps counted the way the reference counts its 25 (22 screens, the system notification
prompt, the paywall). A back button is shown on every step after the first; the reference shows it on
one step only.

## Left out, and why

Everything here works offline, so the networked parts of the reference are gone or local:

- **Tracking prompt**: no tracking, no prompt.
- **App bundle cross-sell and "More by" list**: replaced by the library page; nothing is sold there.
- **Sign in, backup and restore, delete account**: no accounts. Data stays on the phone and
  "Delete all data" clears it.
- **AI "emotional coach" topic**: left out (no AI service).
- **Posting straight to social apps**: one system Share button replaces the row of brand buttons.
- **Feedback form, feature voting, social links, language picker**: Contact us opens Mail; the rest
  are left out.
- **Animated video themes and theme sound**: themes are stills and gradients.
- **Watch app**: left out.
- **Widgets and your choices**: the widget reads the bundled library and its own "Edit Widget"
  settings (topic, color). It does not know your name, favorites or Premium status, because sharing
  those needs an app group. Add one, and a shared `UserDefaults(suiteName:)`, if you want that.
- **"Install widget"**: iOS does not let an app add a widget, so the page shows the steps instead.

## Art

All pictures were generated with Sume and are ours: 12 theme backgrounds (Seedream 5.5), 29 topic
tiles, six illustrations and the icon blossom (Nano Banana 2.1), cutouts with Sume's background
removal. The six app icons are the blossom composed on six backgrounds. Trial timeline, widget
diagrams, mood glyphs, rings and the notification sample are drawn in SwiftUI.

## Folder map

```
project.yml               XcodeGen spec for the app and the widget extension
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  MarigoldApp.swift       app entry, model container, environment
  RootView.swift          onboarding → paywall → widget pages → feed, crossfaded
  Config/                 AppConfig, OnboardingConfig, PaywallConfig: the copy a non-coder edits
  Library/                Affirmation, the library loader, topics, signs (shared with the widget)
  State/                  AppModel (routing, entitlement), Profile (answers), FeedSettings/FeedState
  Data/                   SwiftData models, SampleData, DataActions
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colors, spacing, type, motion, buttons, toast, backdrop
  Features/
    Onboarding/           one view per kind of step
    Paywall/              trial timeline paywall, dashboard paywall, trial-started sheet
    Feed/                 FeedView, FeedBuilder, streaks, first-session sheets
    Share/ Collections/ Own/ Practice/
    Categories/           topics sheet, mix builder
    Themes/               catalog, tiles, themes sheet, theme editor
    Profile/ Settings/    profile sheet and everything pushed from it
    Reminders/            local notifications and the schedule form
    AppIcon/ Widgets/     icon picker, widget how-to
  Resources/              Assets, Library/affirmations.json, Info.plist
Widget/                   the WidgetKit extension (reads Sources/Library and the bundled JSON)
scripts/check.sh          type-checks the app and the widget for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the app and the widget (RevenueCat files are compiled by Xcode).
- Adding an app icon: add an `AppIcon-Name` set and an `icon-name` image set, list the set in
  `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES` in `project.yml`, add a row to `AppIconOption.all`,
  then run `xcodegen generate`.
- The welcome page shows the real library count and real lines instead of review quotes. Put your own
  reviews there once you have them.
- Motion uses one curve family with no overshoot (`Theme/Motion.swift`) and falls back to fades
  under Reduce Motion.
