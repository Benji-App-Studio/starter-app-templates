# Notes for AI coding agents

Nightmix, a native SwiftUI sleep-sounds mixer: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, AVFoundation, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` if this
app lives in the templates repo.

## Commands

```bash
scripts/check.sh                              # type-check every Swift file; must pass before you finish
xcodegen generate                             # after adding or removing files, or editing project.yml
scripts/make-sounds.sh Sources/Resources/Sounds   # regenerate the 27 loops with ffmpeg
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms and
  Privacy links, accents and the RevenueCat key include. `Sources/Config/AppConfig.swift` reads it
  through Info.plist; `scripts/rebrand.sh` fills it from the command line.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans.
- `Sources/Theme/` is the only place for colors, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on (onboarding, paywall dismissed,
  tour done, entitled), the answers, sleep goal, favourites, default timer, fade-out, appearance, the
  selected tab and which sheet is up. Feature data is SwiftData.
- `Sources/Features/Mixer/Mixer.swift` is the only code that touches AVFoundation: one looping player
  per sound, the timer on wall-clock time, the fade-out, the night logged when the mix stops, and the
  held state when a call, another app or a route change pauses it.
- `Sources/Features/Mixer/NightPlanner.swift` turns the onboarding answers into the first mix (free
  sounds only) and timer, loaded the first time the app opens. Its ids must match `OnboardingConfig`.
- `Sources/Features/Player/Playback.swift` is what tapping a sound or a mix does on every tab: locked
  items open the paywall, a full mix (10 sounds) says so, anything else plays.
- `Sources/Data/SoundLibrary.swift` lists the 27 sounds and which are free; each has a loop in
  `Resources/Sounds/<raw value>.m4a` and an `icon-<raw value>` image. Art comes from Sume, never from
  an OpenAI image model.
- `RootView` decides onboarding → paywall → tour → app. Screens change `AppModel`; they never navigate.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `Tab`, `@Observable`, no `AnyView`, no `DispatchQueue`,
  no `Binding(get:set:)` in bodies. One type per file, folders by feature.
- Types used by SwiftData models or `Shape`s are `nonisolated` (the project is MainActor by default).
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft, as in the reference app: an X closes it, 10 sounds stay free, and locked sounds
  or mixes bring it back (`AppModel.presentsPaywall`).
- Onboarding, the paywall, the tour and the Sleep tab are always on the night sky (`NightBackdrop`,
  `Theme.sky*`); the other tabs follow the theme setting.
- No TODO comments, placeholder text or unused code in finished work.
