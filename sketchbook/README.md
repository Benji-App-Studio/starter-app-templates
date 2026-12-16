# Quire

A native iPhone sketchbook: a shelf of journals with painted covers, pages you draw on with Apple's
PencilKit (pencil, fountain pen, marker, felt pen, watercolour, crayon, eraser and a cut tool), your
own colour palettes, photos placed under the ink, a daily drawing prompt and short workbooks, all
exported as images or PDFs. For anyone who keeps a sketchbook, journals by hand or thinks with a pen.
Everything runs on the device: no account, no server, no AI service. Its flow, screens and paywall
follow Paper: Sketch, Draw & Create, an established drawing app, with its own name, art, copy and
colours. SwiftUI, iOS 26, Swift 6.

## Why this niche

Sketching and hand journaling is an old, steady category: the reference has been on the store since
2012, holds a 4.6 rating and still earns an estimated $152K a month from about 92K downloads [1]. The
drawing engine is the system's own (PencilKit), so a new entrant wins on a lane (bullet journals,
urban sketching, kids, a craft, one illustrator's workbooks) and on feel. Covers, prompts and
workbooks are cheap to make, and the app needs no backend.

| App | Paywall as recorded |
|---|---|
| Paper: Sketch, Draw & Create | Soft. A free-access switch, 7 days free then $9.99 a week or $99.99 a year, X to close |

Sources: [1] ScreensDesign estimates, Dec 2026 (revenue as a commercial signal, not conversion data).

## Features

- The reference's onboarding, slide for slide: three full-bleed illustrations with a bold serif
  headline that carries on in a regular serif lead, and four dots, then a closing slide (saved on your phone, share as image or PDF,
  prompts and lessons built in) in place of its account sign-up
- A soft paywall: "Already purchased?", the hero, a "Free access is on" switch with
  "Due today $0.00", Weekly ("Most popular") and Yearly cards, "Try for free", Other plans
  (Pro and Free side by side), what Pro adds in a card under the plans, Terms, Privacy, Restore
  and an X. At the default text size the plans and the button share the first screen. Turning the switch off buys the
  plans without a trial. After a purchase or restore: "You're all set"
- No tab bar. Home is a desk with a snapping shelf of journals; everything else opens from it
- Journals of pages: name, cover image, band colour and page ruling (plain, grid, dots, lined). Free
  people keep three journals; Pro is unlimited
- A PencilKit canvas on a fixed paper page: eight tools, each with small, medium and large sizes,
  undo and redo (buttons or a two-finger tap), pinch zoom to 6×, and page turns by swiping the edge
  (swiping past the last page adds one). Pencil, pen, marker, felt pen and eraser are free;
  watercolour, crayon and cut are Pro
- Colour palettes you page through under the tools; double-tap a swatch to mix a new shade, plus to
  start a palette (Pro)
- Photos from the library placed under the ink: drag, pinch to size, remove (Pro)
- Share a page as an image or a journal as a PDF, or save a page to Photos
- Start Here, a journal that teaches the basics on its own pages, and How to Use
- A daily drawing prompt on Home (31, picked by the day of the year) that opens as a new page
- Six workbooks of five exercises each; two are free, Pro unlocks the rest. Getting one adds a journal
- A two-question survey that picks your first journal's cover, title and ruling, with a two-part progress bar under its header
- Private journals behind a four-digit code (Pro): frosted covers on Home until unlocked. Sharing,
  customising, deleting or making one public asks for the code first (then opens the journal), and so
  does the Private journals screen in Settings. Search leaves them out until unlocked; the journals list shows them locked and asks for the code.
- A daily prompt reminder (local notification), Profile with your counts, light and dark themes
- Settings with status, restore, manage subscription, terms, privacy, rate, contact, version and
  "Delete my data"; "Load sample data" and "Reset app" in debug builds

## Screens

- **Onboarding**: a paged `TabView` over dark desk illustrations that fade into the copy. The dots
  and the Continue button never move.
- **Paywall**: as listed above, over a warm gradient with a painted stack of sketchbooks.
- **Home**: library, how to use, the app name, search and settings along the top; the shelf of
  journals in the middle with the centred one's title, page count and last edit; "…", share PDF, trash and
  "+" under it; then the survey card, or today's prompt once the survey is done.
- **Journal**: a grid of page thumbnails with "New page". Long-press a page to import an image,
  duplicate, move it to another journal, change its ruling or delete it. Customize is top right.
- **Canvas**: dark studio around the paper. Close, undo, redo, the page badge (turn or jump), share
  and the page menu (add photo, move photos, ruling, fit page, new page, delete page) at the top; a
  folding card for the prompt, exercise or lesson; a drawer at the bottom with the swatches in a
  dark well and the tool tray, where the picked tool stands up in colour and the rest sink and grey.
- **Workbooks**: a grid of covers; a sheet with the exercises and Get / Unlock with Pro / Open.
- **Settings**: Profile, Canvas settings, Private journals, Daily prompt reminder, How to use, Theme,
  Subscription, About, Delete my data and the development rows, each with a filled marigold icon.
  Private journals opens on a lock and a short explainer until a code exists.

## Design decisions

- **Reference**: Paper: Sketch, Draw & Create (ScreensDesign recording, Dec 2026, 122 screens). The
  slide onboarding, the paywall and its Other plans sheet, the desk Home with its shelf and button
  row, Customize Journal, the journal page actions, the canvas chrome and tool tray, the sizes
  popover, the tutorial journal, the store as workbooks, How to Use and the Settings rows follow
  it. Nothing of its brand, art or copy is used; references stay outside the repo.
- **Dropped for the no-server rule**: account sign-up and log-in and the partner app it promotes,
  AI handwriting transcription, the stock-photo search, iCloud journal sync and the diagnostic
  report. The store's paid credits became free bundled workbooks. Also left out: the Lite plan,
  Face ID for private journals (the code is enough on its own), text notes, the fill roller, the
  diagram tool and the rewind dial.
- **Palette** (`Theme/Theme.swift`): a moss-green desk `#3F6B5A` (dark `#1C2622`), warm paper
  `#F7F4EE` for the page in both themes, a near-black studio `#161518` around the canvas, ink
  `#1C1A17`, and one accent, marigold `#E8A030`. The covers are the bright thing on the desk, the
  page is the bright thing in the studio.
- **Type**: New York (serif) bold for titles and the onboarding headlines, SF Pro for everything
  else, monospaced digits for counts. Everything scales with Dynamic Type up to `Theme.typeLimit`
  (accessibility1), set on the root and on every sheet and cover so the shelf, the tool tray and the
  keypad keep their shape; at accessibility sizes the Home card stacks, New journal shows its icon and
  the Home caption drops the last-edit line.
  System alerts ignore that cap, so their messages use short words that never hyphenate at the
  largest size; the closing onboarding slide drops its covers and survey rows wrap.
- **Art** (`Resources/Assets.xcassets`): made on Sume with `google/nano-banana-2.1` in one
  paper-cut gouache collage style: eight journal covers, six workbook covers, three onboarding
  illustrations, the paywall's stack of sketchbooks (background removed) and the app icon. 19
  generations and one background removal, $0.78. The prompt log is kept with the references.
- **Canvas** (`Features/Canvas`): `QuireCanvasView` is a `PKCanvasView` with its own undo manager
  and a fixed 768×1024 page, so a drawing keeps its place at any zoom and exports at a known size.
  The paper colour, ruling and photos are a layer under the ink that scales with the zoom. Drawings
  save 0.6 s after the last stroke, as `PKDrawing` data in SwiftData, with a thumbnail rendered in
  light mode so ink colours stay true.
- **Navigation**: one `NavigationStack` from Home (journal, workbooks, how to use) with a zoom
  transition from the cover; the canvas and the paywall are full-screen covers; everything else is
  a sheet. Root crossfades onboarding, paywall and app; screens change `AppModel` and never
  navigate there.
- **Motion**: `.smooth` and `.spring(bounce: 0)` only (`Theme/Motion.swift`). Side journals scale
  down and dim as they leave the centre; a turned page slides in from the edge it came from; the
  picked tool rises out of the tray. Reduce Motion turns these into fades. Haptics on tool, colour
  and size changes, undo and redo, page turns, picks, a wrong code and deleting.

## Run it

Double-click `Quire.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run. Xcode fetches
RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase. In Settings
(debug builds) "Load sample data" adds three journals with drawings; "Reset app" goes back to first
launch and keeps your journals.

## Connect RevenueCat

In App Store Connect create two auto-renewable subscriptions in one group, weekly and yearly, each
with a 7-day free introductory offer, and two more without one if you want the "Free access" switch
to work. In RevenueCat create the `pro` entitlement and a default offering with `$rc_weekly` and
`$rc_annual` (with the trial) and `weekly_direct` and `annual_direct` (without). If the direct
packages are missing, the switch hides and every plan starts with the trial. Copy
`Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public
iOS key. Set `PaywallConfig.style` to `.revenueCat` to use a paywall designed in the RevenueCat
dashboard instead.

## Rebrand

1. Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id, Apple team id,
   support email, Terms and Privacy links and the accent colours. Or run:
   ```bash
   scripts/rebrand.sh --name "Inkwell" --bundle com.yourname.inkwell --accent "#2F6FD6" --accent-dark "#7FA8F2" --email you@inkwell.app
   ```
   Replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024×1024).
2. Change the words in `Sources/Config/`: onboarding slides, survey, paywall copy and plans, the
   free tier, palettes, prompts, the Start Here lessons, workbooks and How to Use.
3. Replace the art: `cover-<name>` and `workbook-<id>` (3:4), `onboarding-<name>` (9:16) and
   `paywall-books` (transparent PNG) in the asset catalog. Covers are listed in `CoverConfig`.
4. Hand the rest to your AI tool. Paste this, in the app folder, and fill in the angle brackets:

   > Rebrand this sketchbook app for `<your lane, e.g. bullet journals / urban sketching / kids>`.
   > Read AGENTS.md and README.md first (and ../DESIGN-SWIFT.md if it exists).
   > 1. Rewrite `Sources/Config/OnboardingConfig.swift`, `SurveyConfig.swift` and
   >    `PaywallConfig.swift` for `<lane>`. Keep the plan ids and package ids.
   > 2. Rewrite `PromptConfig.swift`, `WorkbookConfig.swift` and `TutorialConfig.swift` with
   >    `<prompts, workbooks and lessons>`. Workbook ids match `workbook-<id>` in the asset catalog.
   > 3. Keep the canvas in `Sources/Features/Canvas/`, the Home shelf and the motion unless I say
   >    otherwise.
   > 4. Finish with `scripts/check.sh` passing and no TODOs, placeholder text or unused code.

## Ship it

1. Put your Apple team id in `APP_TEAM_ID` in `Config/App.xcconfig` (or pick it under Signing &
   Capabilities). The app asks for adding to Photos when Save to Photos is first used
   (`NSPhotoLibraryAddUsageDescription` in `project.yml`) and for notifications only if the
   reminder is turned on. Picking photos uses the system picker and needs no permission.
2. In App Store Connect create the app with the same bundle id, the subscriptions and the listing
   (screenshots, description, privacy policy URL). Apple asks for a terms-of-use link in the
   description for subscription apps; use the same link as `TERMS_URL`.
3. Product › Archive, then upload from the Organizer. Test the paywall with a sandbox tester, then
   submit for review.

## Folder map

```
project.yml                  XcodeGen spec the .xcodeproj was generated from (Photos add-only key)
Quire.xcodeproj              open this
Config/                      App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  QuireApp.swift             app entry: SwiftData container, AppModel, PurchaseStore
  RootView.swift             onboarding → paywall → Home, crossfaded
  Config/                    AppConfig, OnboardingConfig, SurveyConfig, PaywallConfig (copy, plans),
                             FreeTier, CoverConfig, PaletteConfig, PromptConfig, TutorialConfig,
                             WorkbookConfig, HowToConfig
  State/                     AppModel (routing, answers, profile, canvas options, palettes,
                             reminder, theme), Appearance, PasscodeStore (Keychain), Reminders
  Purchases/                 PurchaseService protocol, mock, RevenueCat, PurchaseStore, PurchaseOutcome
  Theme/                     Theme (colours, spacing, radii, sizes, type), Motion, PrimaryButton, alerts
  Data/                      Journal, Page, PagePhoto (SwiftData), JournalStore, DrawingTool, ToolSize,
                             Palette, PageTemplate, PageGeometry, PageArtwork, PageRenderer (image,
                             PDF), StrokeFactory (demo ink), TutorialStep, Workbook, SampleData
  Features/
    Shared/                  CircleButton, SheetHeader, Toast, JournalCover, PageThumbnail, ShareSheet
    Onboarding/              OnboardingView, OnboardingSlideView
    Paywall/                 PaywallView, CustomPaywall, PlanCard, FreeAccessRow, DueTodayRow,
                             OtherPlansSheet, PaywallCover (the `.paywallCover` modifier)
    Home/                    HomeView (the shelf), journals list, search, survey, customize journal
    Journal/                 JournalView (page grid), MovePageSheet
    Canvas/                  QuireCanvasView, PencilCanvas, PageUnderlayView, CanvasController,
                             CanvasView, top bar, tool tray and glyphs, sizes, palette row,
                             colour mixer, photo adjust, page note card
    Workbooks/ HowTo/        workbook shelf and detail, How to Use
    Privacy/ Profile/        passcode sheet; profile and avatar
    Settings/                SettingsView, CanvasSettingsView, PrivateJournalsView, RemindersView
  Resources/                 Assets (covers, workbooks, onboarding, paywall art, app icon), Info.plist
scripts/check.sh             type-check every Swift file for iOS, no simulator
scripts/rebrand.sh           fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` passes with no warnings: Swift 6, MainActor default isolation, iOS 26.
- Data: `Journal` (title, cover, band, ruling, private, order, kind, workbook id), `Page` (index,
  drawing data and thumbnail stored outside the database, ruling, prompt or lesson, dates) and
  `PagePhoto` (image data, position and size as fractions of the page) in SwiftData. Survey answers,
  profile, canvas options, palettes and the reminder live in `AppModel` (UserDefaults); the private
  journal code lives in the Keychain. Delete my data removes all of it except the subscription.
- The Keychain needs a signed build. Built with `CODE_SIGNING_ALLOWED=NO`, saving a code fails and the
  passcode sheet says so instead of locking journals; a journal marked private with no code is made
  public again at launch.
- The page is always 768×1024 points. Images export at 2× on the paper colour (or white, from Canvas
  settings); PDFs have one page per journal page.
- Start Here is made on first launch and does not count toward the three free journals; neither do
  workbooks.
