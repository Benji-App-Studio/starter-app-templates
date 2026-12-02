# Notes for AI coding agents

Nightmix, a native SwiftUI sleep-sounds mixer: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, AVFoundation, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` if this
app lives in the templates repo.

## Commands

```bash
scripts/check.sh                              # type-check every Swift file; must pass before you finish
xcodegen generate                             # only after editing project.yml (targets, packages, Info.plist keys)
scripts/make-sounds.sh Sources/Resources/Sounds   # regenerate the eight loops with ffmpeg
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms and
  Privacy links, accents and the RevenueCat key include. `Sources/Config/AppConfig.swift` reads it
  through Info.plist; `scripts/rebrand.sh` fills it from the command line.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans.
- `Sources/Theme/` is the only place for colors, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on, plus the default timer, the
  fade-out length, the appearance (dark by default) and the selected tab. Feature data is SwiftData.
- `Sources/Features/Mixer/Mixer.swift` is the only code that touches AVFoundation: one looping player
  per sound, the timer on wall-clock time, the fade-out, the night logged when the mix stops, and the
  held state when a call, another app or a route change pauses it.
- `Sources/Features/Mixer/NightPlanner.swift` turns the onboarding answers into the first mix and
  timer; the onboarding, the paywall and the mixer's first open all use it. Its ids must match
  `OnboardingConfig`.
- `Sources/Features/Shared/NightMesh.swift` is the app's one ambient loop. Do not add others.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `Tab`, `@Observable`, no `AnyView`, no `DispatchQueue`,
  no `Binding(get:set:)` in bodies. One type per file, folders by feature.
- Types used by SwiftData models or `Shape`s are `nonisolated` (the project is MainActor by default).
- Motion is slow and has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
