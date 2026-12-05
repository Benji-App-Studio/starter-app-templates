# Inkbloom

A native iPhone coloring book for adults: 32 pages of line art in eight collections, tap an area to
fill it, paint with eight brushes, build your own palettes, bring in a photo to color, and keep
everything you make in My Work. For anyone who colors to wind down. Everything runs on the device:
no account, no server, no AI service. Its flow, screens and paywall follow Pigment, an established
coloring app, with its own name, art, copy and colors. SwiftUI, iOS 26, Swift 6.

## Why this niche

Coloring is a quiet, long-lived category: Pigment has been on the store since 2015, holds a 4.6
rating and still earns an estimated $336K a month from about 250K downloads [1]. The product is the
art, so a new entrant wins on a lane (kids' pages, a faith or a fandom, a culture's patterns, a
single illustrator's style) and on feel. Line art is cheap to commission or generate, and the app
needs no backend.

| App | Paywall as recorded |
|---|---|
| Pigment | Soft. "Design your trial": 7 days free or 30 days for $3.99, then $4.99 a week |

Sources: [1] ScreensDesign estimates, Dec 2026 (revenue as a commercial signal, not conversion data).

## Features

- Pigment's onboarding, step for step: welcome, three multi-select questions (artwork, palettes,
  brushes) with a three-bar progress row, then a short "preparing" page. The answers change the app:
  the collections you pick lead Home, your first palette sits under the canvas, your brushes head
  the brush list
- A soft paywall, "Design your trial": what the app holds, a sample review, two trial cards (7 days
  free then weekly, or 30 days for a small price then yearly), one button, an X to close; then the
  trial timeline with an optional local reminder two days before billing
- Three tabs: Home, Library, My Work
- A library of 32 pages in eight collections (Mandalas, Animals, Flowers, Easy, Ocean, Fantasy,
  Patterns, Portraits). Two pages of each collection and one page a day are free
- A real coloring engine: tap to fill an area, paint and erase with a finger, a mode that keeps
  strokes inside the lines, undo and redo (buttons, or two- and three-finger taps), pinch to zoom
  and two-finger pan, a shade slider, an eyedropper, and a color for the line work
- Eight brushes painted in Core Graphics: Marker and Pencil free; Watercolor, Airbrush, Glitter,
  Halftone, Neon and Spray with the subscription
- Ten bundled palettes, your own palettes from a color wheel or a hex value, and recent colors
- Import a picture from Photos or Files, crop it square and turn it into line work on the device
  (Sketch, Light or Bold); or start from a blank canvas
- My Work, saved on the device: continue, mark as finished, rename, duplicate, delete, and share,
  print or save the picture to Photos
- Search, favorites, reminders to color (local notifications), light and dark themes
- Settings with status, restore, manage subscription, terms, privacy, rate, contact, version and
  "Delete my data"; "Load sample data" and "Reset app" in debug builds

## Screens

- **Onboarding**: one screen, five steps in place. The progress bars and the Continue pill never
  move. Welcome shows a painted mandala rising behind the mark. Each question is a scrolling set of
  cards: painted covers in two columns, palette cards with nine swatches, brush cards with a stroke
  painted by the real brush code. Tap picks, tap again unpicks; Continue wakes up after the first
  pick. The last page shows two rows of covers, a thank-you and a bar that fills, then moves on.
- **Paywall**: an X, "Design your trial", a laurel with the page count next to the brush and palette
  counts, a quoted sample review, two radio cards, "No payment due now", the Redeem button, the
  price in words, and Terms, Restore, Privacy. After the purchase it becomes "Your 7-day trial has
  started" with Today / 5 Days / 7 Days rows, Remind Me and Maybe later.
- **Home**: the mark and name with search and "…"; four pills (Discover, Categories, Import, Blank
  Canvas); a snapping "What's New" carousel of collections with dots; My Recent Work; Suggested For
  You; today's free page; 5-Minute Colorings; Featured Collections with See All.
- **Library**: chips (All, Favorites, the eight collections) over a two-column grid of pages.
  A lock marks subscription pages, a tag marks today's free one.
- **Page sheet**: the line art, a heart ("Saved to Favorites" toast), Share and Color, and the
  pieces you already started from this page.
- **Canvas**: close and coloring options on the left of the top bar, undo, redo and "…" on the
  right; the page on a desk; then the shade slider, the active palette's nine swatches, and the tool
  row (colors, then fill / eraser / brush, then brush settings). The color sheet has four tabs:
  Palettes, My Colors, Color Wheel, Outline.
- **Finish**: shown when the canvas closes. The picture, "Mark as finished", and Print, Save, Share.
- **My Work**: an initial and your name, counts for works, finished and favorites, "All Work" and
  "Finished" text tabs with a sliding underline, and a two-column grid; "…" under a piece opens its
  actions.
- **Import**: pick a picture, "Crop & Rotate" (pinch, drag, quarter turns, Reset), then "Adjust"
  with Sketch / Light / Bold and a live preview.
- **Settings** (the "…" on Home and My Work): profile, create, reminders, theme, subscription,
  support and info, delete my data, and the development rows.

## Design decisions

- **Reference**: Pigment (ScreensDesign recording, Dec 2026, 120 screens). The step order and
  question types, the paywall's structure, the tab bar, Home's sections, the library chips, the page
  sheet, the canvas chrome and its sheets, the import steps and the finish screen follow it.
  Nothing of its brand, art or copy is used; references stay outside the repo.
- **Dropped for the no-server rule**: the Gallery tab and everything social (accounts, publishing,
  likes, comments, follows, hashtags, blocking), iCloud syncing, the tracking prompt, the video
  tutorials and the artist books. Where the reference published to the Gallery, the finish screen
  marks a piece as finished. My Work's follower counts became counts of your own works. "Take a
  Picture" was left out; Photos and Files cover import. The daily page is picked on the device from
  the bundled library. Pinch zooms but does not rotate the page.
- **Palette** (`Theme/Theme.swift`): warm paper `#FAF6EF`, white cards, ink `#1F1A17`, one accent,
  persimmon `#E4572E` (dark: `#15130F`, `#211E19`, `#F1ECE4`, `#FF7F57`). The page itself is always
  white so colors read the same in both themes. The art is the only bright thing on a screen.
- **Type**: SF Pro Rounded for titles and labels, SF Pro for body text, monospaced digits for
  prices and counts. Everything scales with Dynamic Type; grids drop to one column and the paywall's
  button joins the scrolling page at accessibility sizes.
- **Art** (`Resources/Pages`, `Resources/Assets.xcassets`): made on Sume. 32 line-art pages and the
  app icon with `google/nano-banana-2.1` (one page with `bytedance-seed/seedream-5.5`), and eight
  painted covers made by coloring the first page of each collection with the same model. 54 images
  including rejected takes, about $3.04. The prompt log is kept with the references.
- **Pages that fill cleanly**: every raw page goes through `process_pages.py` (kept with the
  references): scaled to 1536 px, levels set so no pixel sits near the fill threshold, narrow necks
  between areas sealed, pockets of background behind a small gap closed off, specks removed. The
  check then runs on the PNG that ships, at three thresholds. All 32 pages pass: no wall opens and
  no part of a subject is joined to the background. Pages are plain bundle files, not asset catalog
  entries, so the engine reads exactly the pixels that were checked.
- **Engine** (`Features/Canvas`): a page is a grey ink layer over a 1536 px paint layer. Fill is a
  scanline flood on the ink layer that then reaches two pixels under the lines, so no pale rim
  shows. A stroke is painted into its own layer and lands at the brush's opacity. Undo keeps only
  the box each step changed. The line work is drawn as a color cut out by the ink, so the outline
  can be any color.
- **Navigation**: `TabView` with the `Tab` API. The canvas and the paywall are full-screen covers;
  everything else is a sheet. Root crossfades onboarding, paywall and app; screens change
  `AppModel` and never navigate there.
- **Motion**: `.smooth` and `.spring(bounce: 0)` only (`Theme/Motion.swift`). New steps rise 12 pt
  as they fade in; a ring opens where a fill lands; counts roll; the My Work underline slides.
  Reduce Motion turns movement into fades and drops the ring. Haptics on picks, fills, undo, tool and
  color changes, favorites, finishing and deleting.
- **Honesty**: the paywall's counts are read from the bundled library, and its review is labelled
  "Sample review" until you replace it in `PaywallConfig`.

## Run it

Double-click `Inkbloom.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode
fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase. In
Settings (the "…" on Home; debug builds) "Load sample data" colors five pieces, adds a palette and
favorites; "Reset app" goes back to first launch.

## Connect RevenueCat

In App Store Connect create two auto-renewable subscriptions in one group: a weekly one with a 7-day
free introductory offer, and a yearly one with a 30-day pay-up-front introductory offer. In
RevenueCat create the `pro` entitlement and a default offering with `$rc_weekly` and `$rc_annual`
packages attached to them. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`
(git-ignored) and paste your public iOS key. The paywall reads prices and offers from the store, so
its cards, button and small print follow whatever you set there. Set `PaywallConfig.style` to
`.revenueCat` to use a paywall designed in the RevenueCat dashboard instead.

## Rebrand

1. Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id, Apple team id,
   support email, Terms and Privacy links and the accent colors. Or run:
   ```bash
   scripts/rebrand.sh --name "Tintwork" --bundle com.yourname.tintwork --accent "#2F6FD6" --accent-dark "#7FA8F2" --email you@tintwork.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024).
2. Change the words in `Sources/Config/`: onboarding copy and options, paywall copy and plans,
   palettes, and the library (collections, page titles, which pages are free).
3. Replace the art. A page is a square PNG named after its id in `Sources/Resources/Pages`
   (`<collection>-<n>.png`, dark lines on white). A cover is `cover-<collection>` in the asset
   catalog. Lines must close: a gap lets a fill run into the next area.
4. Hand the rest to your AI tool. Paste this, in the app folder, and fill in the angle brackets:

   > Rebrand this coloring app for `<your lane, e.g. kids / botanical / a faith / a fandom>`.
   > Read AGENTS.md and README.md first (and ../DESIGN-SWIFT.md if it exists).
   > 1. Rewrite `Sources/Config/OnboardingConfig.swift` and `PaywallConfig.swift` for `<lane>`.
   >    Keep the five steps, the question ids `art`, `palettes` and `brushes`, the plan ids and
   >    package ids.
   > 2. Rewrite `Sources/Config/LibraryConfig.swift` for my pages: `<collections and page titles>`.
   >    Page ids stay `<collection>-<n>` and match the PNG names in `Sources/Resources/Pages`.
   > 3. Keep the canvas in `Sources/Features/Canvas/`, the tab layout and the motion unless I say
   >    otherwise.
   > 4. Finish with `scripts/check.sh` passing and no TODOs, placeholder text or unused code.

## Ship it

1. Put your Apple team id in `APP_TEAM_ID` in `Config/App.xcconfig` (or pick it under Signing &
   Capabilities). The app asks for one permission, adding to Photos, when Save is first used
   (`NSPhotoLibraryAddUsageDescription` in `project.yml`), and for notifications only if a reminder
   is turned on.
2. In App Store Connect create the app with the same bundle id, the two subscriptions and the
   listing (screenshots, description, privacy policy URL). Apple asks for a terms-of-use link in the
   description for subscription apps; use the same link as `TERMS_URL`.
3. Replace the sample review in `PaywallConfig` with a real one, or remove it.
4. Product › Archive, then upload from the Organizer. Test the paywall with a sandbox tester, then
   submit for review.

## Folder map

```
project.yml                  XcodeGen spec the .xcodeproj was generated from (Photos add-only key)
Inkbloom.xcodeproj           open this
Config/                      App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  InkbloomApp.swift          app entry: SwiftData container, AppModel, PurchaseStore
  RootView.swift             onboarding → paywall → app, crossfaded
  MainView.swift             three tabs; the canvas and paywall covers
  Config/                    AppConfig, OnboardingConfig, PaywallConfig (copy, plans, intro offers),
                             LibraryConfig (collections and pages), PaletteConfig
  State/                     AppModel (routing, answers, favorites, recent colors, canvas options,
                             reminders, theme), AppTab, LibraryFilter, CanvasRequest, Appearance
  Purchases/                 PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                     Theme (colors, spacing, radii, sizes, type), Motion, PressStyle, alerts
  Data/                      Paint, ColorPalette, BrushKind, ColoringPage, PageCategory, Library,
                             Artwork and CustomPalette (SwiftData), WorkStore (files), PageArt,
                             ImageFiles, WorkRenderer, SampleData, AutoColorist
  Features/
    Shared/                  PillButton, CircleButton, SheetHeader, SwatchDot, Toast, BloomMark,
                             PageThumbnail, WorkThumbnail, RowButton, GroupLabel, ShareSheet
    Onboarding/              OnboardingView and one view per step, SelectableCard, SegmentProgress
    Paywall/                 PaywallView, CustomPaywall, TrialOptionCard, ProofRow, TrialStartedView,
                             PaywallCover (the `.paywallCover` and `.canvasCover` modifiers)
    Canvas/                  the engine (InkLayer, PaintLayer, FloodFill, StrokePainter, UndoHistory,
                             CanvasEngine, PageCompositor), the touch surface, and the screen with
                             its sheets (colors, brush, options, menu), finish, tutorial
    Home/ Library/ Works/    the three tabs and their sheets
    Import/                  ImportSheet, CropView, AdjustView, PhotoInk (Core Image)
    Settings/                SettingsView, RemindersView, AppearanceView, ReminderScheduler
  Resources/                 Assets (covers, app icon), Pages (32 line-art PNGs), Info.plist
scripts/check.sh             type-check every Swift file for iOS, no simulator
scripts/rebrand.sh           fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` passes with no warnings: Swift 6, MainActor default isolation, iOS 26.
- Data: `Artwork` (page id, title, dates, finished, outline color, revision) and `CustomPalette`
  in SwiftData. Each work's pixels are files in Application Support/Works/<id>: `paint.png`, a
  `thumbnail.jpg`, and `ink.png` for imported pictures. Answers, favorites, recent colors and
  options are in UserDefaults. "Delete my data" removes the SwiftData rows, the Works folder,
  favorites, recent colors, the name and the coloring reminders.
- A page that is opened and closed without a mark is not saved. A piece is saved when the canvas
  closes and when the app goes to the background.
- A page is 1536 px square. The paint layer and the stroke layer are about 9 MB each while the
  canvas is open; the undo list is capped at 96 MB or 60 steps.
- The free tier: two pages per collection, today's page, Marker and Pencil, every palette, import
  and the blank canvas. Change it in `LibraryConfig` and `BrushKind.isFree`.
- Fills on an imported picture follow its light and dark areas, so they are rougher than on line
  art; Sketch gives the cleanest areas.
- Print uses the system print sheet; it needs an AirPrint printer to do more than preview.
- Checked on the simulator: onboarding, the paywall (also at the largest text size), the mock
  purchase from the first paywall, from a locked page and from a locked brush inside the canvas, the
  trial timeline and its notification prompt, fill, brushes, inside-the-lines, eraser, eyedropper,
  undo and redo (buttons and two-finger tap), zoom, save and reopen after a relaunch, share, Save to
  Photos, Photos import, sample data, delete my data, reset, light and dark. Not exercised there:
  Reduce Motion, the print sheet, the new-palette flow, reminders, search, Files import, and the
  dashboard paywall (it needs a RevenueCat key).
