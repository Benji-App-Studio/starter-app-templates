# Notes for AI coding agents

Supple is a native SwiftUI face-yoga app: iOS 26, Swift 6 with MainActor default isolation, SwiftData,
AVFoundation for progress photos, StoreKit via RevenueCat. Read `README.md` first, then
`../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is everything a non-coder edits: onboarding steps, paywall copy and plans, the
  exercise library, the programme, courses, articles, recipes, diary chips, reminders, badges.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/Camera/` is the only code that talks to AVFoundation, and `SelfieStore` is the only
  code that reads or writes progress photos.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData;
  `Data/Journal.swift` holds the writes screens share.
- `RootView` decides quiz → paywall → set-up pages → app. Screens change `AppModel`; they never
  navigate there.

## Rules

- No network: no API, account, sync or AI service. Content is bundled; photos stay on the device.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce. Use the tokens in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: it always has a close button, and closing it opens the app.
- Keep the onboarding step ids and the answer keys in `Profile.Key`: the app reads them.
- Wellbeing wording only: no medical claims, no promised results, sample quotes marked as samples.
- No TODO comments, placeholder text or unused code in finished work.
