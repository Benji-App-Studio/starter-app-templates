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

- `Sources/Config/` is the copy a non-coder edits: paywall text, plans and links. Onboarding steps are
  views in `Sources/Features/Onboarding`, ordered by `OnboardingStep`.
- `Sources/Data/` holds the exercises, workouts and plans; `Sources/Data/Streak.swift` is the hearts rule.
- `Sources/Services/` holds the voice (`Coach` plays one `CoachLine` at a time), Apple Health (`HealthWriter`) and reminders.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData.
  Give every stored property a default, so an update opens the data people already have.
- `RootView` decides intro → paywall → finish → app. Screens change `AppModel`; they never navigate there.
  Locked taps call `AppModel.requestPro()`, which opens the paywall sheet.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no bounce. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: its X continues on the free tier (the Classic Seven). Keep it that way.
- No network calls, accounts or analytics. Apple Health stays write-only and off until the user turns it on.
- No exclamation marks or emoji in copy.
- No TODO comments, placeholder text or unused code in finished work.
