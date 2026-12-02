# Notes for AI coding agents

Clearstreak: a native SwiftUI quit tracker. iOS 26, Swift 6 with MainActor default isolation, SwiftData,
StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # only after editing project.yml (targets, packages, fonts, Info.plist keys)
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms and
  Privacy links, light and dark accent (`scripts/rebrand.sh` fills it in). `AppConfig` reads it through
  Info.plist; never hard-code those values in Swift.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion. `Elevation.swift` is
  the only file that draws a shadow; use `.elevated()` for the counter panel and the craving card only
  (before the counter starts, the start card sits in the craving card's place and is raised instead).
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on, plus the habit profile (settings).
- `Sources/Features/Quit/` holds the pure logic (habits, durations, savings, milestones, breathing) and
  `CounterStore`, the only code that writes attempts and cravings. Its writes save at once and throw on
  failure (after a rollback); screens show `CounterStore.saveFailedMessage` where it happened.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion. The breathing
  circle is the only ambient motion, and only while the craving screen is open.
- Onboarding stays one screen: header, counter preview and button never move; questions change in place.
- The paywall stays hard: no close button, no skip. Its button sits in the same `ActionDock` as onboarding's.
- Copy stays about time, money and effort. No health or medical claims.
- A restart stays undoable: the slip sheet says what is kept, and Counter offers Undo right after.
- The live counter is one VoiceOver element whose value changes at most once a minute.
- The app asks for no permissions. Do not add any unless a feature schedules notifications, and then
  show the app's own pre-prompt first.
- No TODO comments, placeholder text or unused code in finished work.
