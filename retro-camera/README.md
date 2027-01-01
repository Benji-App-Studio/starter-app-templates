# Grainbox

Grainbox is a native iPhone retro camera and photo lab. You pick one of four film cameras and shoot; the film develops the moment you take the photo. You can also bring in any photo and give it one of 12 hand-tuned films, light leaks, dust, a print border and a crop. Your looks save as mixes, and photos go into collages with a paper colour and a caption. Prints stay in the app's own roll until you save them to Photos. Everything runs on the phone: there is no account, no server and no AI service.

Built with SwiftUI, iOS 26 and Swift 6.

## Features

- **Seven-step onboarding.**
  - Four pages show what the app does.
  - Three "try it" steps run a real film, border and throwaway look on one of our photos, then show the result.
- **A soft paywall chain** after onboarding: the offer, a trial reminder, how the trial works, then the plans.
  - The plans step has a free-trial switch and an X to close.
  - The same plans open from any locked film or tool.
  - The trial reminder is a local notification. Nothing goes through a server.
- **Camera tab** (AVFoundation) with four bodies drawn for this app:
  - Pocket: flash, Pocket Flash film.
  - Ranger: Honey 200 film, 3:4.
  - Instant: Milkglass film, square, instant border.
  - Twin: Ash 400 black and white, square.
  - Each body sets the viewfinder shape. There are flash and flip controls. The shutter blades close, the print comes out blank and develops in your hand, then goes to the last-print button and the roll.
- **Camera fallback.** With no camera (the simulator), access turned off, access not yet asked or a camera that does not start, the viewfinder says why. You can pick a photo instead and the shutter develops that.
- **Film engine** (Core Image).
  - 12 films, each a 33³ colour cube built from per-channel tone curves, split toning and saturation, with its own grain and vignette.
  - Strength slider.
  - Ten adjustments.
  - Light: leak, flare, dust and scratches.
  - Borders: instant, white border and film strip.
  - Six crops.
- **Editor.** Tools: Films, Adjust, Light, Frame, Crop and Mix. Hold the photo to compare it with the original.
  - Films sit on five shelves (Warm, Cool, Flash and night, Faded, Black and white) as tall thumbs of your photo. Tap the chosen film again to set its strength.
  - Every value (strength, the ten adjustments, the light amount) is set on one ruler that replaces the tool row, with ✕ to undo and ✓ to keep. Closing with changes asks first.
  - The film's name sits over the photo with "No film" on the left and a heart on the right.
  - Save mix (Pro) opens a card with the photo and a name field.
- **Roll.** Every print and collage in three columns of tall cells, newest first.
  - Two banner cards at the top lead to Collage and Films. The heart in the masthead shows only loved prints.
  - Select mode puts a dock above the tab bar: Edit (one photo), Copy look, Paste look (onto any number of photos, keeping each one's crop), Save to Photos and Delete.
  - Print detail: edit again, love, share, save to Photos or delete.
- **Collage.** Five templates on three shelves (Everyday, Night out, Postcards), each shelf with its own paper, film and caption on our photos. A template opens on that shelf's paper. Pick one film for every photo, one of six paper colours and a caption. The collage renders at 1600 × 2000 into the roll.
- **Mixes.** Six lab mixes in a row of tall "Lab pick" cards, then your own in a grid. Pick one, pick a photo, and the editor opens with it applied.
- **Films.** All 12 films on the same five shelves, each a tall card on one of our photos with its name, "Try film" and a heart. The masthead heart shows only loved films.
- **Settings.**
  - Theme, Pro status, Restore, Manage subscription.
  - Delete my data: prints, collages, originals, mixes, loved films and the reminder. It never touches Photos.
  - Terms, Privacy, Rate, Contact, Version.
  - In debug builds: Load sample data, a camera state picker and Reset.

## Screens

- **Onboarding**: full-bleed photos under a dark scrim, always dark. A back chevron on top; prints, a camera and a collage board in the middle; a serif title, one line and the button at the foot, then the progress dashes. The button stays in the same place on every step. On try steps it is an outlined "Try Honey 200", "Try the instant border" or "Try Pocket Flash" until tried, then "Continue". Touch and hold the photo to see it before the film.
- **Paywall chain**:
  - Offer: a phone showing the camera, "No payment due now", then "Try it free".
  - Reminder: a bell with a badge, "Remind me" (which asks for notifications) or "Not now".
  - Timeline: a before and after split across the top, then Today, the reminder day and the last day on one dark rail, taken from the plan's trial length.
  - Plans: a split before and after with an X, the price in serif, a free-trial switch (or a plan picker when no plan has a trial), the button, Terms, Restore and Privacy.
- **Camera**: always the darkroom. Flash, film name and flip on top; the viewfinder; the row of four cameras; then the last print, the shutter and the photo picker.
- **Editor**: a round ✕, an outlined Save mix and a round save button on top; the photo with the film's name over its foot; the panel; the tool row, where the open tool is white and a tomato dot marks each tool in use.
- **Roll, Collage, Mixes, Films**: a centred serif italic title between round buttons instead of a navigation bar title, then shelves or a grid of tall 12 pt cards on our own photos.

## Design decisions

- **Palette** (`Theme/Theme.swift`):
  - Paper and darkroom. Light mode is print paper `#F4F1EB` with white cards and ink `#1B1916`. Dark mode is `#121110` with `#1C1A18` cards.
  - One tomato accent, `#D9482B` (dark `#FF7A52`), used for selection and primary actions only.
  - Gold `#B7862A` for the Pro lock.
  - The camera, editor and collage maker are always the darkroom (`Theme.Darkroom`), whatever the appearance, so photos are judged on near-black.
- **Type**: New York (the system serif) for titles, like a photo lab's envelope, and SF for everything else. All text uses Dynamic Type styles.
- **Art**: made for this template.
  - Four camera bodies in one consistent style.
  - Eight sample photos and six tall scenes (`scene-*`, 9:16) for the full-bleed onboarding, the paywall, film cards and banners.
  - Five scrapbook stickers (two tapes, a star, a stamp and a ticket).
  - The app icon.
  - No real camera brand, model or logo appears anywhere. The cameras are generic archetypes, and the films have invented names.
- **Films are code, not files.** Each look is numbers in `Film/FilmCatalog.swift`, so a buyer can tune or add films in one place. `scripts/film-sheet.sh` renders every film, overlay and frame onto the sample photos on the Mac, to check a change before running the app.
- **Free and Pro.**
  - Free: four films (Honey 200, Tidewater 400, Ash 400, Pocket Flash), every adjustment, the instant and white borders, every crop, collages and two lab mixes.
  - Pro: the other eight films, the light overlays, the film strip border, the Instant camera and saving your own mixes.
  - A locked item shows a gold lock. Trying it is allowed and opens the paywall at Save.
- **Storage.**
  - SwiftData holds a row per print (`RollItem`: kind, recipe, loved) and per mix.
  - The pixels are JPEG files in Application Support, under `Roll/`: the print at 3000 px, a 600 px thumbnail and the original at 3000 px, so a photo can be edited again from its original.
  - Saving to Photos uses add-only access and makes a copy.
- **Motion** (`Theme/Motion.swift` and `Theme/Film/`): eight moments from a film camera. Nothing bounces, breathes or loops, and no page or panel changes with a plain fade. Only a photo that is still loading fades in on its card.
  1. **Aperture blades** close over the whole app and open on the next part: onboarding, paywall, app and reset.
  2. **Film advance**: onboarding pages, paywall pages and the five tabs are frames on a strip, with the printed bar between two frames. Tabs are wound in the order of the tab bar.
  3. **Filter slide**: a new film is pushed over the photo from the right (try steps, paywall, editor, collage).
  4. **The shutter**: the same blades, fast, in the viewfinder.
  5. **A print comes out of the camera**, develops from blank paper, and is filed at the last-print button.
  6. **Developing**: a new print or collage appears on its paper in the roll.
  7. **Drawers**: the editor's panels, ruler, dock and messages slide out of their own edge.
  8. **A deleted print** slips off the sheet, then the others close up. The heart filter moves prints the same way.
  - Words that change in place are uncovered from the left. A print grows out of its cell into its page.
  - Under Reduce Motion each of these is a short fade.
  - Haptics: selection, the shutter, saves and the trial step.

### Not included

The template has no API and needs nothing online, so it has:

- No AI image editing or background removal.
- No video. It works with photos only.
- No promo codes and no tracking prompt.
- No custom collage fonts. Captions use the system serif.

## Run it

1. Double-click `Grainbox.xcodeproj` (Xcode 26 or later), pick an iPhone simulator and press Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a mock purchase.
2. The simulator has no camera. The camera tab shows "No camera on this device", and picking a photo stands in for the shutter.
3. In Settings (the menu button on Roll), debug builds offer three tools:
   - **Load sample data**: eight prints, a collage and two mixes.
   - **Camera**: forces the camera tab's state (not asked, denied, no camera, allowed).
   - **Reset app**: goes back to first launch.
4. To pick photos in the simulator, drag images onto it or run:
   ```bash
   xcrun simctl addmedia booted ~/Pictures/some-photo.jpg
   ```

## Connect RevenueCat

[SETUP.md](SETUP.md) uses Superwall for the paywall. This is the other way, only if you prefer RevenueCat.

1. In App Store Connect create two auto-renewable subscriptions in one group: weekly and yearly. Give the weekly one a 3-day free introductory offer, which is what the paywall chain describes.
2. In RevenueCat:
   - Create the `pro` entitlement.
   - Create a default offering with `$rc_weekly` and `$rc_annual` packages attached to those products.
3. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key.
4. Optional: set `PaywallConfig.style` to `.revenueCat` to use a paywall designed in the dashboard. It gets an X to close, as the soft paywall does.

## Rebrand

1. **One setup file.** Open `Config/App.xcconfig` and set the name, bundle id, team, support email, links and accents. Or run:
   ```bash
   scripts/rebrand.sh --name "Darkroom" --bundle com.you.darkroom --accent "#D9482B" --email you@darkroom.app
   ```
2. **The words.** They live in `Sources/Config/`:
   - `OnboardingConfig.swift`: the seven steps and their try recipes.
   - `PaywallConfig.swift`: copy, plans and trial.
   - `MixCatalog.swift`: the lab mixes.
3. **The looks.** Edit `Sources/Film/FilmCatalog.swift` (which films are free is `isPro`), then run `scripts/film-sheet.sh` to see every film on the samples.
4. **The art.** Replace `camera-*.imageset`, the `sample-*.dataset` photos and `AppIcon.appiconset/icon.png` in `Sources/Resources/Assets.xcassets`. Keep the names.
5. **Hand the rest to your AI tool:**

   > Read AGENTS.md and README.md. Rebrand Grainbox for `<your angle, e.g. film for weddings / skate video stills>`.
   > Rewrite the copy in `Sources/Config/`, tune or add films in `Sources/Film/FilmCatalog.swift` and check
   > them with `scripts/film-sheet.sh`. Keep the engine in `Sources/Film/`, the roll storage in `Sources/Data/`,
   > the camera fallback and the paywall contract. Finish with `scripts/check.sh` passing.

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

## Ship it

1. Set `APP_TEAM_ID` in `Config/App.xcconfig`. The usage strings are in `project.yml`:
   - Camera.
   - Add-only photo library access.
2. In App Store Connect, create the app, the two subscriptions and the listing. Put the terms-of-use link in the description.
3. Product › Archive, upload, then test the paywall with a sandbox tester and the camera on a real iPhone.

## Folder map

```
project.yml                 XcodeGen spec (camera and add-to-Photos usage strings)
Config/                     App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  GrainboxApp.swift         entry, SwiftData container (RollItem, Mix), environment
  RootView.swift            onboarding → paywall chain → app, behind the aperture blades
  Config/                   AppConfig, OnboardingConfig, PaywallConfig (plans, style), MixCatalog, FilmShelf, CollageShelf
  State/                    AppModel (persisted prefs), StudioModel (what is presented), tabs
  Film/                     the engine: catalog, colour cube, tone curves, recipe, FilmEngine actor
  Camera/                   AVFoundation capture actor, preview, access states, camera bodies
  Data/                     RollItem, Mix, RollFiles, Darkroom (develop and file), eraser, sample data
  Library/                  Photos saver (add-only), picker, sample photos and their finished pictures, trial reminder, file loads
  Components/               RenderedPhoto, ScenePhoto, SnapPrint, Sticker, Masthead, round buttons, the asking ✕, room for the tab bar, Pro badge, toast
  Features/                 Main (the tab strip and its glass bar, covers, toast), Onboarding, Paywall, Camera, Editor, Roll, Collage, Mixes, Films, Settings
  Purchases/                PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                    colours, spacing, type, motion, buttons, alerts; Film/ holds the film-camera motion
  Resources/                Assets (cameras, samples, icon), Info.plist
scripts/check.sh            type-check every Swift file for iOS, no simulator
scripts/rebrand.sh          fills in Config/App.xcconfig from the command line
scripts/film-sheet.sh       renders every film, overlay and frame on the samples (macOS)
```

## Checks and notes

- `scripts/check.sh` passes, and a clean `xcodebuild` for a generic iOS Simulator destination succeeds with no Swift warnings, RevenueCat included. The only build output that is not an error is the usual App Intents metadata note.
- The Sources contain no `bounce`, `foregroundColor`, `AnyView`, `DispatchQueue`, computed bindings, `.cornerRadius(`, `UIScreen.main`, TODO or `print(`.
- **Not verified: live camera capture.** The simulator has no camera. The capture path (AVFoundation session, flash, front-camera mirroring, develop on shot) is written and type-checked but was not run. Test it on an iPhone before shipping.
- The trial reminder and the RevenueCat purchase flow were checked with the mock purchase only.
- Checked on the iOS 26 simulator with photos and frame-by-frame recordings, in light and dark, at the default and the largest text size, in a small-phone frame (375 × 647) and with Reduce Motion (the main screens in each mode, not every step in every mode):
  - the seven onboarding steps with Try, and the blades into the paywall and the app;
  - the paywall chain, trial switch on and off, the mock purchase, and the paywall as a sheet;
  - the camera tab with no camera and with access off, and a picked photo from shutter to roll;
  - the editor: films, tools, the ruler, Save mix with the keyboard up, and the question before closing with changes;
  - a collage filled, changed to another film, given a caption and saved;
  - the roll empty and full, print detail, Select, delete, and saving to Photos allowed and refused;
  - the Collage shelves, Mixes, Films, Settings, Delete my data, Load sample data and Reset app.
- Not checked: a Restore, the share sheet, hold to compare in the editor, and Reduce Motion for the shutter, delete and heart filter.
- Every icon-only control has a VoiceOver label and a 44 pt tap area that covers its whole drawn shape (`GlyphButton`). The pictures in onboarding and the roll banner are marked hidden from VoiceOver in code, because the text beside them says what they show. This was not checked with VoiceOver running.
- Photos runs the save block on its own queue. `PhotoLibrarySaver` builds that block in a `nonisolated` function. A block written inline in main-actor code inherits main-actor isolation, and Swift 6 traps when Photos runs it off the main thread.
- Known: after switching the theme from Dark to System inside Settings, the Settings sheet keeps the old look until it is closed. This is how SwiftUI handles `preferredColorScheme(nil)` on a sheet that is already open; the rest of the app updates at once.
