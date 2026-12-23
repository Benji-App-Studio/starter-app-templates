# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, links.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/Content/` is the bundled library: prompts, decks, Daily Zen, challenges. Nothing is fetched.
- `Sources/State/AppModel.swift` holds what the root view routes on and the onboarding answers.
  `Router` holds the tab and the app-wide sheets (Profile, paywall, a new entry). Entries, photos,
  folders, bookmarks, boards and challenge runs go in SwiftData.
- `RootView` decides onboarding → paywall → trial welcome → tabs. Screens change `AppModel`; they
  never navigate there.
- Streaks are worked out from entry dates (`Data/Streaks.swift`); never store a streak count.
- Photos go through `ImageImport.downsample` and `@Attribute(.externalStorage)`. Recordings live in
  `VoiceStore`; anything that deletes a card or folder deletes its recording too.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no overshoot. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: it can be closed. A locked feature calls `router.openPaywall()`, which closes
  Profile first when it is open (one sheet at a time).
- No network: no accounts, sync, remote content or AI calls. Notifications are local.
- No TODO comments, placeholder text or unused code in finished work.
