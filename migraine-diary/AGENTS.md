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

- `Sources/Config/` is the copy a non-coder edits: app name and links, paywall text and plans.
- `Sources/Features/Onboarding/` holds the five onboarding steps; `Sources/Data/ItemCatalog.swift` the
  built-in lists (symptoms, triggers, medication by region, reliefs); `Sources/Data/Library/` the
  Discover articles and programs.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion, including the fixed
  sizes of the printed report (`Theme.Print`).
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on and small preferences. Records
  (`Attack`) and list items (`DiaryItem`) live in SwiftData; records copy item names so old records
  never change.
- `Sources/Features/Notifications/Reminders.swift` schedules every local notification.
- `Sources/Features/Report/` draws the doctor PDF with ImageRenderer; `Sources/Data/DiaryStats.swift`
  computes every count the charts and the report show.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: the close button fades in after a short delay and leads into the app.
- Medical wording: a diary, not a diagnosis. Never suggest a treatment, a dose or a cause; charts
  describe what was logged. Medication uses generic names only.
- Offline only: no server, account, sync, analytics or AI service.
- No TODO comments, placeholder text or unused code in finished work.
