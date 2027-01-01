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
  controls (answer rows, chips, face tiles, buttons, icon wells, progress bar). A shadow belongs to a
  surface, never to what stands on it: fill the shape with `Theme.surface.raised`. `Theme/Sky/` draws the
  sky, clouds and hills; `Theme/Wind/` holds the movements.
- `Sources/Shared/Art.swift` names every illustration; `scripts/check-art.sh` fails if one is missing.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens read `AppModel.entitled` and
  buy through `PurchaseStore`.

## How the app is wired

- `RootView` shows onboarding until `AppModel.onboardingDone`, then `MainView`. Onboarding pushes its
  visited steps on a path; Back pops the path, never "index − 1", so branches (quit timing, tries)
  go back the way they came.
- `MainView` owns the four tabs, the tab bar (a layout row, not a safe-area inset), the Undo bar and one
  cover, `FlowHost`, driven by `Router.path`. Open a flow with `router.open(_:)`; one opened from
  another comes back to it with everything filled in. `router.close()` goes one page back,
  `router.finish()` back to the tabs. Never present a cover or a sheet for a flow yourself.
- A flow page is a `FlowPage`: header, scrolling content, one pinned pill. It handles the keyboard. Its
  parts must stand directly in the content so that each can be carried by the wind.
- The wind has three levels, each with its own environment value (`stepPhase`, `flowPhase`, `heldPhase`), read
  together by `WindPhase`. Never set one of them again inside a page: SwiftUI then hides the transition's
  own value from the parts, and the page appears or goes with a cut.
- A page with text scrolls, or larger text is cut: use `.defaultScrollAnchor(.center, for: .alignment)` to
  centre a short one. Never fix a page to the height of the screen.
- `CloudCurtain.change(_:)` is for a change of the whole app (theme, delete, reset, end of onboarding).
- Trophies are written only by `TrophyAwarder.award(_:in:celebrations:date:celebrate:)`. Goal moments
  are queued by `GoalWatcher`. Both land in `Celebrations`, and `MainView` takes all of them as one `Moment`
  when no flow is up. Award inside a flow; the one page for everything it won appears after it closes. After a
  change that is not the person's progress (sample data, quit date, delete) call `AppModel.markGoalsSeen`.
- `SnapshotReader` is the one place that reads every model and the clock and hands screens
  `(QuitMath, ProgressSnapshot)`. Use it instead of new `@Query` + timer pairs.
- Points and level count goals in `AppModel.seenGoals` plus goals reached now, so a restart never
  lowers the level.
- `DataStore` deletes everything (Settings → Delete my data / Reset app) and loads sample data.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `@Observable`, `.sensoryFeedback`, no
  `AnyView`, no `DispatchQueue`, no `Binding(get:set:)` or other custom binding closures, no
  `.cornerRadius(`, no `UIScreen.main`. One type per file.
- Motion has no bounce, no swelling and no plain cross-fade. Use what is in `Theme/Wind` and the curves in
  `Theme/Motion.swift`, each through `Motion.reduced` so Reduce Motion gets a short fade. A page's parts
  take `.gust(order)`; what is the same on both pages takes `.gustStill()`. Rows that can be deleted take
  `.blownRow()`. Haptics follow a state change.
- Text never touches its box, and tiles side by side are equal in height: use `.card()` and `EvenGrid`. At
  accessibility text sizes rows stack (`AdaptiveStack`); symbols in fixed circles stop growing.
- Every control keeps selected, unselected, pressed and disabled states. Single answers do not
  deselect; face tiles do; chips toggle, and capped chip sets disable the rest at the cap.
- The paywall is soft: an X, "Continue with the free version", and locked items that reopen it.
- A restart stays undoable: "I smoked" can restart the counter, and the Undo bar puts it back.
- The live counter is one VoiceOver element whose value changes at most once a minute.
- Notifications are the only permission, asked after the app's own pre-prompt (daily check-in).
- Copy stays about time, money and effort. No health or medical claims, no user counts.
- All art is our own. Never add another app's brand, mascot, screenshots or art.
- No TODO comments, placeholder text or unused code in finished work.
