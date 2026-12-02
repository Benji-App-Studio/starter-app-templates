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

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms
  and Privacy links, and the accent. `Sources/Config/AppConfig.swift` reads it through Info.plist;
  never hard-code those values in Swift.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.
- `Sources/Config/JournalConfig.swift` holds the mood words, tags, prompts and reminder text. It reads
  the onboarding answers by question id (`focus`, `checkInTime`) and option id; change both together.
- `Sources/Features/MoodDial/` is the signature interaction. The face follows the finger continuously;
  the screen wash (`Theme/MoodWash.swift`) is keyed to the discrete mood and crossfades.
- Check-ins live in SwiftData (`CheckIn`, `CheckInTag`); write them through `ModelContext.saveCheckIn`
  so a day never has two.
- Unsaved edits are kept per day by `State/DraftStore.swift`; clear a day's draft whenever you save
  or remove that day yourself.
- The reminder never calls the system prompt directly: turning it on goes through
  `Features/Reminders/ReminderPermissionView` (pre-prompt, then the denied state with Open Settings).

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce and nothing loops. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The look is a paper journal: no cards, no shadows, colour only from the moods and the one accent.
- The paywall stays hard: no close button, no skip.
- No TODO comments, placeholder text or unused code in finished work.
