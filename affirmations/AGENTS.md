# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat,
plus a WidgetKit extension. Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check the app and the widget; must pass before you finish
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plan, links.
- `Sources/Resources/Library/affirmations.json` is the whole library. Nothing is fetched.
- `Sources/Library/` is shared with the widget: keep it free of SwiftUI state and app-only types.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on and the onboarding `Profile`.
  `FeedSettings` holds the feed's choices. Saved affirmations go in SwiftData.
- `RootView` decides onboarding → paywall → widget pages → feed. Screens change `AppModel`; they never
  navigate there.
- `Features/Feed/FeedBuilder.swift` turns the profile and the chosen topic into the list of lines.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file (small private helpers may
  share their owner's file).
- Motion has no overshoot. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- The paywall is soft: it can be closed. A locked feature opens it with `.paywallSheet(isPresented:)`
  from the sheet that is on screen, never from the root.
- No network: no accounts, sync, remote content or AI calls. The widget needs no app group.
- The widget target is not MainActor by default; `Sources/Library` must compile both ways.
- No TODO comments, placeholder text or unused code in finished work.
