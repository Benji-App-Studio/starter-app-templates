# Notes for AI coding agents

Clearstreak: a native SwiftUI quit-smoking companion. iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat (a mock purchase runs when no key is set). Read `README.md`, then
`../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file, then check-art.sh; must pass with zero warnings
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms and
  Privacy links, light and dark accent (`scripts/rebrand.sh` fills it in). `AppConfig` reads it through
  Info.plist; never hard-code those values in Swift.
- `Sources/Config/` is the copy a non-coder edits: paywall text and plans, program numbers (minutes
  per cigarette, points per goal, free challenge limit), Explore articles, affirmations, tips.
- `Sources/Domain/` is pure logic and option lists: onboarding answers (`Profile/`), moods, contexts,
  strategies, breathing, substitutes (`Logging/`), quit math, goals and trophies (`Progress/`).
- `Sources/Data/` holds the SwiftData models; `Schema.swift` lists them for the container.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion, plus the shared
  controls (answer rows, chips, face tiles, buttons, progress bar). `Card.swift` is the only file that
  draws a shadow.
- `Sources/Shared/Art.swift` names every illustration; `scripts/check-art.sh` fails if one is missing.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens read `AppModel.entitled` and
  buy through `PurchaseStore`.

## How the app is wired

- `RootView` shows onboarding until `AppModel.onboardingDone`, then `MainView`. Onboarding pushes its
  visited steps on a path; Back pops the path, never "index − 1", so branches (quit timing, tries)
  go back the way they came.
- `MainView` owns the four tabs, the tab bar (a layout row, not a safe-area inset), the Undo bar, and
  one `fullScreenCover` driven by `Router.sheet`. Every flow opens with `router.open(_:)` and closes
  with `router.close()`; never present a cover from inside a tab.
- Trophies are written only by `TrophyAwarder.award(_:in:celebrations:date:celebrate:)`. Goal moments
  are queued by `GoalWatcher`. Both land in `Celebrations`, and `MainView` shows the next one only when
  no sheet is up (after the sheet's `onDismiss`). Award inside a flow; the moment appears after it closes.
- `SnapshotReader` is the one place that reads every model and the clock and hands screens
  `(QuitMath, ProgressSnapshot)`. Use it instead of new `@Query` + timer pairs.
- Points and level count goals in `AppModel.seenGoals` plus goals reached now, so a restart never
  lowers the level.
- `DataStore` deletes everything (Settings → Delete my data / Reset app) and loads sample data.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`, `.sensoryFeedback`, no
  `AnyView`, no `DispatchQueue`, no `Binding(get:set:)` or other custom binding closures, no
  `.cornerRadius(`, no `UIScreen.main`. One type per file.
- Motion has no bounce: `.smooth` curves from `Theme/Motion.swift` (0.18–0.35 s), each routed through
  `Motion.reduced` so Reduce Motion gets a fade or nothing. Haptics follow a state change.
- Every control keeps selected, unselected, pressed and disabled states. Single answers do not
  deselect; face tiles do; chips toggle, and capped chip sets disable the rest at the cap.
- The paywall is soft: an X, "Continue with the free version", and locked items that reopen it.
- A restart stays undoable: "I smoked" can restart the counter, and the Undo bar puts it back.
- The live counter is one VoiceOver element whose value changes at most once a minute.
- Notifications are the only permission, asked after the app's own pre-prompt (daily check-in).
- Copy stays about time, money and effort. No health or medical claims, no user counts.
- All art is our own (Sume). Never add another app's brand, mascot, screenshots or art.
- No TODO comments, placeholder text or unused code in finished work.
