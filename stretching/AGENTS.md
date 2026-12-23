# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: paywall text, plans, the trial timeline and links.
- The onboarding chat is ordered by `Sources/State/ChatStep.swift`, which also holds Noa's lines. Each
  question's answers are an enum in `Sources/State/Answers/`, saved in `AppModel` as soon as they are
  picked, so a relaunch resumes the chat.
- `Sources/Data/Catalog/` holds the poses, classes and programs. Every class step names a pose id;
  every program day names a class id. Pose art is `noa-<name>` in the asset catalog.
- `Sources/Data/Models/` holds the SwiftData models and the derived stats (`StretchStats`).
- `Sources/Services/` holds speech (`Coach`), Apple Health (`HealthWriter`) and reminders.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` decides chat → paywall → setup → app. Screens change `AppModel`; they never navigate there.
- Navigation inside the app goes through `.appRoutes()` (`Components/AppRoutes.swift`): push a
  `StretchClass`, `DayRoute`, `StretchProgram`, `ClassCategory` or `ClassListRoute`.
- Class and program pages present their own paywall sheet and player cover, so they work inside
  sheets too.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no overshoot. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: its X continues on the free tier (seven classes and Full Body Health). Keep it
  that way.
- No network calls, accounts or analytics. Apple Health stays write-only and off until the user turns
  it on. Photos stay on the phone.
- Ask for notification permission only when the user turns a reminder on, never at launch.
- No exclamation marks or emoji in copy, and no invented statistics.
- No TODO comments, placeholder text or unused code in finished work.
