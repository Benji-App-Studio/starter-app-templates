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

- `Sources/Config/` is the copy a non-coder edits: paywall text and plans, links. First-run pages are in `Features/FirstRun`.
- `Sources/Planner/` holds all rules about days, repeats, free time and alerts. It has no views. Screens change tasks only through
  `TaskActions`, which saves, rebuilds the alerts and gives back an `Undo`.
- `Sources/Theme/Fabric/` draws rope, cloth and pegs. Use `Cloth`, `RopeCurve` and the `context.rope/peg/pulley` helpers.
- `Features/Shared/AlertPermission.swift` goes around each control that switches an alert on. It asks iOS, or says that iOS says no.
- `SETUP.md` connects App Store Connect, Superwall, Supabase and Mixpanel. Follow it step by step; its SQL is in `setup/`.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData.
- `RootView` decides first run → plans → app. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`. One type per file.
- Cloth and rope have weight; nothing else bounces, and nothing just fades in. Use `Theme/Motion.swift` and respect Reduce Motion.
- A day is a key (`PlanDay.key`), not a moment. Set it with `setDay`, and test a change in another time zone.
- Groups of rows are rounded cards with a 20 pt margin. Nothing touches the edge of the screen.
- The paywall is soft: the X opens the app on the free plan, and locked features open it as a sheet.
- No TODO comments, placeholder text or unused code in finished work.
