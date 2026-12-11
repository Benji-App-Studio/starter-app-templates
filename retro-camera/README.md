# Grainbox

Grainbox is a native iPhone retro camera and photo lab. You pick one of four film cameras and shoot; the film develops the moment you take the photo. You can also bring in any photo and give it one of 12 hand-tuned films, light leaks, dust, a print border and a crop. Your looks save as mixes, and photos go into collages with a paper colour and a caption. Prints stay in the app's own roll until you save them to Photos. Everything runs on the phone: there is no account, no server and no AI service.

The flow, screens and soft paywall follow "ism: Retro Camera & Vintage", with Grainbox's own name, art, films, copy and colours. Built with SwiftUI, iOS 26 and Swift 6.

## Features

- **Seven-step onboarding** in the reference's order.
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
  - Each body sets the viewfinder shape. There are flash and flip controls, and the shutter develops straight into the roll.
- **Camera fallback.** With no camera (the simulator), access turned off or access not yet asked, the viewfinder says why. You can pick a photo instead and the shutter develops that.
- **Film engine** (Core Image).
  - 12 films, each a 33³ colour cube built from per-channel tone curves, split toning and saturation, with its own grain and vignette.
  - Strength slider.
  - Ten adjustments.
  - Light: leak, flare, dust and scratches.
  - Borders: instant, white border and film strip.
  - Six crops.
- **Editor.** Tools: Films (a strip of your photo in every film), Adjust, Light, Frame, Crop and Mix. Hold the photo to compare it with the original.
- **Roll.** A grid of every print and collage, with filters for All, Photos, Collages and Loved.
  - Select mode: save several to Photos or delete them.
  - Print detail: edit again, love, share, save to Photos or delete.
- **Collage.** Five templates (Pair, Trio, Four up, Photo booth, Feature). Pick one film for every photo, one of six paper colours and a caption. The collage renders at 1600 × 2000 into the roll.
- **Mixes.** Five lab mixes and your own saved looks. Pick one, pick a photo, and the editor opens with it applied.
- **Films.** All 12 films shown on our sample photos, with a heart to keep favourites and "try" on any photo.
- **Settings.**
  - Theme, Pro status, Restore, Manage subscription.
  - Delete my data: prints, collages, originals, mixes, loved films and the reminder. It never touches Photos.
  - Terms, Privacy, Rate, Contact, Version.
  - In debug builds: Load sample data, a camera state picker and Reset.

## Screens

- **Onboarding**: a back chevron and seven progress dashes on top, the art, a serif title and one line of text. The button stays in the same place on every step. On try steps it reads "Try Honey 200", "Try the instant border" or "Try Pocket Flash", then "Continue".
- **Paywall chain**:
  - Offer: a before and after, then "No payment due now".
  - Reminder: a bell, "Remind me" (which asks for notifications) or "Not now".
  - Timeline: Today, the reminder day and the last day, taken from the plan's trial length.
  - Plans: a before and after, three benefits, plan rows, the free-trial switch, Restore, Terms and Privacy.
- **Camera**: always the darkroom. Flash, film name and flip on top; the viewfinder; the row of four cameras; then the last print, the shutter and the photo picker.
- **Editor**: Close, the film name and Save on top; the photo; one tool panel; the tool row.
- **Roll**: a large title and a menu button (Settings). Select and import are on the top right, the filter is a segmented control, and the grid has 2 pt gaps.
- **Collage, Mixes, Films**: large titles on the paper background, with cards drawn from our own sample photos.

## Design decisions

- **Reference**: "ism: Retro Camera & Vintage", from the ScreensDesign recording (79 screens).
  - Followed from it: the onboarding count and order, the three "try" steps, the four-part soft paywall with the trial timeline and switch, the tab order with the camera in the centre, the editor's tool row, mixes, collage templates and select mode.
  - Not used: its brand, art, camera names or copy. References stay outside the repo.
- **Palette** (`Theme/Theme.swift`):
  - Paper and darkroom. Light mode is print paper `#F4F1EB` with white cards and ink `#1B1916`. Dark mode is `#121110` with `#1C1A18` cards.
  - One tomato accent, `#D9482B` (dark `#FF7A52`), used for selection and primary actions only.
  - Gold `#B7862A` for the Pro lock.
  - The camera, editor and collage maker are always the darkroom (`Theme.Darkroom`), whatever the appearance, so photos are judged on near-black.
- **Type**: New York (the system serif) for titles, like a photo lab's envelope, and SF for everything else. All text uses Dynamic Type styles.
- **Art**: made on Sume, never with OpenAI image models. 11 Sume calls in total cost $0.76; the prompt log is kept with the references, outside the repo.
  - Four camera bodies in one consistent style: one `google/nano-banana-pro` sheet, cut out with Sume's background remover and split locally.
  - Eight sample photos (`google/nano-banana-2.1`).
  - The app icon (`google/nano-banana-pro`), drawn from our own sheet.
  - No real camera brand, model or logo appears anywhere. The cameras are generic archetypes, and the films have invented names.
- **Films are code, not files.** Each look is numbers in `Film/FilmCatalog.swift`, so a buyer can tune or add films in one place. `scripts/film-sheet.sh` renders every film, overlay and frame onto the sample photos on the Mac, to check a change before running the app.
- **Free and Pro.**
  - Free: four films (Honey 200, Tidewater 400, Ash 400, Pocket Flash), every adjustment, the instant and white borders, every crop, collages and two lab mixes.
  - Pro: the other eight films, the light overlays, the film strip border, the Instant camera and saving your own mixes.
  - A locked item shows a gold lock. Trying it is allowed and opens the paywall at Save.
- **Storage.**
  - SwiftData holds a row per print (`RollItem`: kind, recipe, loved) and per mix.
  - The pixels are JPEG files in Application Support, under `Roll/`: the print at 3000 px, a 600 px thumbnail and the original at 2400 px, so a photo can be edited again from its original.
  - Saving to Photos uses add-only access and makes a copy.
- **Motion** (`Theme/Motion.swift`): `.smooth` only, 180–350 ms.
  - The one exception is the 0.6 s "develop", where a new print fades up from blank paper.
  - The shutter blinks.
  - Under Reduce Motion, steps crossfade, the blink is skipped and prints appear at once.
  - Haptics: selection, the shutter, saves and the trial step.

### Dropped from the reference

The template has no API and needs nothing online, so these were dropped:

- **AI Edits** (server image generation) and **Remove background**. The Films tab takes the AI Edits tab's place.
- **Video**: import, trim and filtered clips.
- **Promo codes**, the Instagram link and the tracking prompt.
- **Custom collage fonts.** Captions use the system serif.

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
  RootView.swift            onboarding → paywall chain → app, crossfaded
  MainView.swift            tabs; editor, collage and paywall covers; the toast
  Config/                   AppConfig, OnboardingConfig, PaywallConfig, MixCatalog
  State/                    AppModel (persisted prefs), StudioModel (what is presented), tabs
  Film/                     the engine: catalog, colour cube, tone curves, recipe, FilmEngine actor
  Camera/                   AVFoundation capture actor, preview, access states, camera bodies
  Data/                     RollItem, Mix, RollFiles, Darkroom (develop and file), eraser, sample data
  Library/                  Photos saver (add-only), picker, sample photos, trial reminder, file loads
  Components/               RenderedPhoto, StoredImage, Pro badge, toast, section header
  Features/                 Onboarding, Paywall, Camera, Editor, Roll, Collage, Mixes, Films, Settings
  Purchases/                PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                    colours, spacing, type, motion, primary button, alerts
  Resources/                Assets (cameras, samples, icon), Info.plist
scripts/check.sh            type-check every Swift file for iOS, no simulator
scripts/rebrand.sh          fills in Config/App.xcconfig from the command line
scripts/film-sheet.sh       renders every film, overlay and frame on the samples (macOS)
```

## Checks and notes

- `scripts/check.sh` passes with 0 warnings.
- A full `xcodebuild` for a generic iOS Simulator destination succeeds with 0 warnings, RevenueCat included.
- The Sources contain no `bounce`, `foregroundColor`, `AnyView`, `DispatchQueue`, computed bindings, `.cornerRadius(`, `UIScreen.main`, TODO or `print(`.
- **Not verified: live camera capture.** The simulator has no camera. The capture path (AVFoundation session, flash, front-camera mirroring, develop on shot) is written and type-checked but was not run. Test it on an iPhone before shipping. Every non-camera state, including picking a photo and developing it through the shutter, was checked on the simulator.
- The trial reminder and the RevenueCat purchase flow were checked with the mock purchase only.
- Checked on the simulator, in light and dark:
  - onboarding and the paywall chain, at the default and the largest text size;
  - every tab, empty and with sample data;
  - the camera states (no camera, not asked, denied, and a forced "allowed" that falls back to no camera);
  - picking a photo and developing it with all 13 films, and the editor tools;
  - building and saving a collage;
  - Save to Photos, including the first permission prompt;
  - the roll after a relaunch;
  - Delete my data: the roll, mixes and image files are gone and the Photos library keeps its copies.
- Photos runs the save block on its own queue. `PhotoLibrarySaver` builds that block in a `nonisolated` function. A block written inline in main-actor code inherits main-actor isolation, and Swift 6 traps when Photos runs it off the main thread.
- Known: after switching the theme from Dark to System inside Settings, the Settings sheet keeps the old look until it is closed. This is how SwiftUI handles `preferredColorScheme(nil)` on a sheet that is already open; the rest of the app updates at once.
