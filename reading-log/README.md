# Shelfmark

A native iPhone reading tracker: add your books by hand with a photo of the cover, time each
reading session, jot down quotes, thoughts, words and characters as you go, and watch goals, a
streak, statistics and achievements build from it. Quill, a hedgehog in round glasses and a green
scarf, guides the way. Everything stays on the phone in SwiftData: no account, no server, no AI.
iOS 26, Swift 6, SwiftUI only.

The flow, the order of every step and the screen structure follow Bookly: Book Tracker (studied
from its ScreensDesign replay). The name, colours, type, copy, mascot and all art are this
template's own. No brand, logo, mascot or artwork from the reference is used.

## Features

- **Onboarding** (`Sources/Config/OnboardingConfig.swift`, 16 steps): welcome; five questions asked
  by Quill in a speech bubble (what you want to achieve, multi-select; your relationship with
  reading; reading level; biggest obstacle; what makes reading hard); books a year and minutes a
  day on steppers you can also type into; reading days and time with the system notification
  prompt; add your first book by hand; your name; a three-line "preparing" loader; a personal plan
  built from the answers; then, after the paywall, how you heard about the app, your age and an
  invite step. Back and a progress line on every question, Skip where the reference has it.
- **Paywall** (soft, no trial, shown after the plan): a headline with a close button, a feature
  carousel that advances by itself, two laurel badges, Quill's notes, a Free / PRO table, three
  plans (1 month, 12 months with a computed "SAVE %", lifetime), the price in words, Buy, Restore,
  Privacy and Terms. Closing it once shows the **one-time offer**: the yearly plan at a lower
  price with the saving worked out from the two real prices. Closing that ends the offer.
- **My Books**: a top bar (add, shelves, options, search, Get Pro), the shelf being shown, and the
  books as one large card per page (cover over a blur of itself, dates, progress, Continue Reading
  / Start Reading / Share) or as a grid. A "..." menu on every book: Edit, Finish (half-star rating
  and date), Abandon, Restart, Delete. Shelves by status (To Read, Reading, Finished, Did Not
  Finish) plus your own; sort and hide options; search by title or author.
- **Add a book**: format, cover photo from the photo library, title, author, pages, shelves, genre,
  progress in pages or percent, and "read in the past" (rating, finish date) or "currently
  reading" (current page, start date).
- **Reading session**: a full-screen timer that keeps running when the app is closed. Change the
  starting page, add a quote, character, thought or word, set a countdown (with a notification when
  it ends), pause, stop. Stopping asks for the page you reached, then walks through a summary with
  confetti, a share card, any achievement, a level-up, the daily goal, the streak and, the first
  time, picking a streak to aim for. Sessions can also be added by hand.
- **Book page**: pages and time read, time left at your pace, sessions with averages, an end-date
  goal with the reading time a day it needs, a 7/14-day chart, notes and characters, a PDF summary
  (PRO), an infographic to share, and who the book is lent to.
- **Goals**: daily (minutes or pages), monthly (hours) and yearly (books) rings, the streak with the
  last seven days, up to three reminders, and a weekly or custom-range reading report.
- **Stats**: a calendar strip and month calendar with covers on reading days, "Your reading
  progress" for a week (free) or a month, year or all time (PRO) with Swift Charts (minutes by day
  or month, genres, formats), totals of notes, achievements and every session.
- **Quill**: where the reference has an AI assistant, a page built from your own numbers: level,
  last week's report, three suggestions, a word of the day from your saved words, your quotes.
- **Store**: leaves (one a minute read, 50 per achievement) buy colour looks, a streak freeze or
  repair and extra book slots; light, dark or system appearance; PRO unlocks every look.
- **More and Settings**: PRO card, invite, rate, contact, PRO features, F.A.Q; name, session flow
  switches, theme, subscription (status, upgrade, restore, manage), terms, privacy, version, delete
  all data (books, notes, cover photos, reminders, leaves); in debug builds "Load sample data"
  and "Reset app".
- Light and dark, five colour looks, Dynamic Type up to Accessibility 1 (`Theme.typeLimit`; the
  three-up plan cards, stat tiles and top bar are not laid out for the sizes beyond it), VoiceOver
  labels and Reduce Motion fallbacks.

### Free and PRO

Free keeps the timer, goals, reminders, notes, achievements, the Store, up to 10 books and 2 of
your own shelves, and the last week of statistics. PRO adds unlimited books and shelves, the
month, year and all-time statistics, pace details for every session, the PDF book summary and
every colour look. A locked tap plays a warning haptic and opens the plans
(`AppModel.lockedTap()`).

### Left out on purpose (no API, no server)

The reference leans on a book database and a server in places. This template has neither, so:

- **Book search and ISBN scan** are gone. Books are added by hand; the onboarding step that picks
  from a grid of popular books is an "add your first book" form instead.
- **The AI assistant** ("chat with the mascot", curated lists to discover) is gone. Its tab is
  Quill's page, worked out on the phone from your own sessions.
- **Email sign-up** is removed from onboarding and from More. Nothing is collected.
- The tracking prompt is not shown (nothing is tracked), press logos and store awards are replaced
  by plain facts about the app, and customer testimonials by Quill's own notes.
- Also not built: ambient sounds, dictation and text-from-photo for quotes, cloud backup, rewarded
  videos and buying currency, alternate app icons, mascot costumes, readathons, and import from
  other services.

## Design

- **Palette** (`Sources/Theme/Theme.swift`): warm paper `#FAF5EC` (dark `#16120E`), white cards
  (dark `#231D17`), ink brown `#2B2118`, terracotta accent `#B9472A` (`#F08A63` in dark, set in
  `Config/App.xcconfig`), gold `#E3A02C` for streaks, offers and stars, forest `#2F6E52` for goals
  met and leaves. Four more looks (Forest, Harbour, Plum, Graphite) swap the accent family.
- **Colour tokens** are `ThemeColor` values that resolve against the look in the environment, so a
  look change recolours every screen at once.
- **Type**: New York (system serif) for titles and big numbers, SF Rounded for labels and
  buttons, SF for body text. Text follows Dynamic Type up to `Theme.typeLimit`.
- **Surfaces**: rounded white cards on paper, 14 pt rounded-rectangle buttons, sheets with a serif
  title and a close button, a dark "night" card for recommendations and quotes.
- **Art**: Quill in twelve poses plus two scenes, eight spot illustrations (the six PRO features,
  the streak flame and the level star), eighteen achievement medallions (`badge-<id>`), eight invented sample book covers and the app icon, generated
  with Sume (`google/nano-banana-pro`, cut out with `sume/rmbg-1.0`). Prompts and costs are logged
  in `../../template-references/bookly/gen/prompts.md`. Books without a photo get a cloth cover
  drawn in SwiftUI from the title.
- **Motion** (`Sources/Theme/Motion.swift`): one smooth family with no overshoot. Steps rise and
  fade, numbers roll, rings and bars fill, charts draw in once, Quill breathes while idle, confetti
  falls once after a session. Reduce Motion turns movement into fades and stops the loops.
  Haptics: selection on choices, light impact on toggles, success on saves and goals, warning on
  deletes and locked taps.

## Set up in five minutes

1. **Open it.** Double-click `Shelfmark.xcodeproj` (Xcode 26 or later), pick an iPhone simulator,
   press Run. No RevenueCat key is needed: purchases use a built-in mock. More › Settings ›
   Development has "Load sample data" and "Reset app".
2. **Make it yours.** Fill in `Config/App.xcconfig` (name, bundle id, team, support email, Terms and
   Privacy links, accent colours), or run:
   ```bash
   scripts/rebrand.sh --name "Page Turner" --bundle com.you.pageturner --accent "#2F6E52" --accent-dark "#7CC6A0" --email you@pageturner.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 x 1024, no alpha).
3. **Connect RevenueCat.** Create the products in App Store Connect, a `pro` entitlement and a
   current offering with `$rc_monthly`, `$rc_annual`, `$rc_lifetime` and `offer_annual` (the
   one-time offer). Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and paste
   your public iOS key.
4. **Change the words.** Onboarding, the plan page's lines, paywall copy and plans, achievements,
   Store prices, genres, the F.A.Q and Quill's tips live in `Sources/Config/`.
5. **Hand the rest to your AI tool.** "Read README.md and AGENTS.md. Rewrite the copy in
   Sources/Config for <who the app is for>, keeping the step ids, answer ids and plan ids. Finish
   with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the Apple Developer Program and set your team in Signing & Capabilities.
2. Create the app, the two subscriptions and the lifetime purchase in App Store Connect.
3. Product › Archive, then Distribute App.
4. Fill in the listing (Terms URL from `Config/App.xcconfig`), test the paywall with a Sandbox
   tester and submit.

## Folder map

```
project.yml, Shelfmark.xcodeproj   XcodeGen spec and the generated project
Config/                            App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  ShelfmarkApp.swift               entry: model container, AppModel, purchases, notifications
  RootView.swift                   onboarding or app; hands the colour look to the theme
  MainView.swift                   the five tabs; presents library sheets, the timer, the paywall
  Config/                          AppConfig, OnboardingConfig and its step types, PaywallConfig,
                                   plans, AchievementsConfig, StoreConfig, LibraryConfig, FAQConfig,
                                   QuillConfig
  State/                           AppModel, LibraryRouter, library options, reminders, the running
                                   session, goal unit, appearance
  Purchases/                       the only code that talks to RevenueCat; mock without a key
  Theme/                           Theme, ThemeColor, Palette, Motion, Mascot, buttons, ring, stars
  Data/                            Book, ReadingSession, BookNote, BookCharacter, Shelf (SwiftData),
                                   CoverStore, SampleData, DataReset
  Features/
    Onboarding/  Paywall/  Library/  BookForm/  BookDetail/  Session/  WrapUp/  Notes/
    Goals/  Stats/  Achievements/  Quill/  Store/  More/  Settings/  Reminders/  Shared/
  Resources/                       Assets (Quill, sample covers, icon), Info.plist
scripts/check.sh                   type-check every Swift file for iOS
scripts/rebrand.sh                 fills in Config/App.xcconfig
```

Data: `Book` (title, author, pages, format, genre, status, current page, rating, dates, cover
file, shelves, end goal, lent to), `ReadingSession` (book, end date, seconds, start and end page),
`BookNote` (quote, thought or word), `BookCharacter`, `Shelf`. Cover photos are JPEG files in
Application Support/Covers, named by `Book.coverFile`. Goals, reminders, leaves, looks,
achievements and onboarding answers are in `AppModel` (UserDefaults). Answer ids read outside
onboarding: `goals`, `level`, `obstacle`, `difficulty`.

## Checks

```bash
scripts/check.sh                 # type-check of every file for iOS 26; passes with zero warnings
xcodegen generate                # after adding or removing files
```
