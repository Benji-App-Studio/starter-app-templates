# Notes for AI coding agents

Brightwit: a native SwiftUI brain-training app. iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat. Offline only: no network calls, accounts or analytics.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, links.
- `Sources/Theme/` is the only place for colours, spacing, radii, type and motion (`Motion.swift`).
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on, plus settings and the
  achievement banner queue. Scores, workouts, self-checks and unlocks are SwiftData (`Sources/Data/`).
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.
- Games: `Sources/Games/Shell/GameRunner.swift` owns the clock, score, level, lives and phases for every
  game. Each game has an `@Observable` engine (rules, rounds, levels) and a board view. `ActiveGame`
  switches over them in a `@ViewBuilder`; `GamePlayView` saves the `GameResult` and runs
  `AchievementCenter.evaluate(in:)`.
- `GameKind.isFree` and `SelfTest.isFree` decide what needs Pro; `AppModel.canPlay` also opens the
  game of the day.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no overshoot: `.smooth` or `.spring(bounce: 0)` from `Theme/Motion.swift`, 0.15–0.35 s,
  through `.motion(_:value:)` so Reduce Motion turns it off. Haptics are `.sensoryFeedback` tied to
  state and respect `AppModel.hapticsOn` in games.
- The paywall is soft: the X dismisses it and the app opens on the free plan.
- Every game needs real rules, rising difficulty, a score and a clear end. Never ship a placeholder.
- White text only on fills that are the same in both appearances (`SkillCategory.tile`,
  `Theme.successFill`, `Theme.dangerFill`), never on `SkillCategory.color`.
- No TODO comments, placeholder text or unused code in finished work.
