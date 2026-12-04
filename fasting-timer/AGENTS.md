# Notes for AI coding agents

Native SwiftUI app (Lean Hours, a fasting and weight app modelled on the flow of the top fasting
apps): iOS 26, Swift 6 with MainActor default isolation, SwiftData, UserNotifications, StoreKit via
RevenueCat, Swift Charts. Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the
templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with no warnings before you finish
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, links,
  accent. `Sources/Config/AppConfig.swift` reads it through Info.plist; never hard-code those values.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text, plans and invite
  codes, recipes, habits, the notification pre-prompt.
- Onboarding answers are stored by step id in `AppModel.answers`. `State/Profile.swift` turns them
  into typed values; read the profile, not the raw answers. Keep these step ids and their option
  ids: `name`, `gender`, `birthday`, `heightCm`, `weightKg`, `targetKg`, `units`, `activity`,
  `level`, `experience`, `water`, `meals`, `eatStart`, `eatEnd`. The end of the eating window
  (`eatEnd`) is when fasts start.
- `State/BodyMath.swift` holds BMI, the calorie target and the goal date. It is `nonisolated`, as is
  `Profile`.
- `Sources/Theme/` is the only place for colours, spacing, radii, type and motion. Pip is
  `Mascot(pose:)`; add a pose to `MascotPose` and its `pip-*` image together.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` decides onboarding → `PaywallFlow` → app. Screens change `AppModel`; they never
  navigate there. A locked tap calls `model.presentPaywall()` with a warning haptic.
- Writes that affect notifications go through `FastActions`, so the goal alert stays in step.
  Never ask iOS for notification permission directly; open `NotificationPrompt`, whose Allow button
  calls `Reminders.requestPermission()`.
- Days are keyed with `FastCalendar.dayNumber` (local midnight to midnight). Use it for every
  per-day lookup (`DayLog`, score, streaks, charts).
- Each recipe needs its own `plate-*` image so the art matches the title.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`, no `AnyView` (use
  `AnyLayout` to switch stacks), no `DispatchQueue`, no `Binding(get:set:)`, no `.cornerRadius(`,
  no `UIScreen.main`. One type per file.
- Motion has no overshoot. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- At accessibility text sizes, side-by-side rows switch to stacks; only chrome inside a fixed shape
  (the ring centre, the stats pill, charts) and pinned bottom bars are capped with
  `Theme.denseTypeLimit`; drawn illustrations (onboarding visuals, the projection, the wheel) stop
  at `Theme.illustrationTypeLimit`. Every full-screen scroll view keeps the page colour behind the
  status bar with `.statusBarScrim()` (pass the fill on coloured pages such as the hero).
- The paywall is soft: every paywall screen has a close button. Make no claims about health or the
  body.
- A file that uses `@Environment(\.modelContext)` or `@Query` imports SwiftData.
- No TODO comments, `print`, placeholder text or unused code in finished work.
