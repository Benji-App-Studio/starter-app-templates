# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, Swift Charts,
StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings before you finish
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, Terms
  and Privacy links, and the accent. `Sources/Config/AppConfig.swift` reads it through Info.plist;
  never hard-code those values in Swift.
- `Sources/Config/` is the copy a non-coder edits: onboarding, paywall and plan, mood words and
  feelings, journal prompts, routine picks, affirmations, notification text.
- `Sources/Config/Tests/` is the test engine and one file per test. A test is data
  (`TestDefinition`): questions, a `TestScoring` rule and outcomes. Add a test by writing its file and
  listing it in `TestCatalog.all`; the onboarding swipe cards and `PaywallConfig.freeTests` refer to
  test ids. Keep outcomes worded as reflections, never diagnoses.
- `Sources/Theme/` is the only place for colours, spacing, radii, sizes, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
  Prices, periods and trial length shown anywhere come from `Plan` (see `TrialInfo`), never literals.
- `Sources/State/AppModel.swift` holds what the root view routes on (onboarding, the soft paywall,
  the app), the profile, one-time flags and the selected tab. `model.open(test)` opens a test or the
  paywall; `model.recordActivity()` must follow anything that counts toward the streak.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.
- The passcode lock is `PrivacyShield` in its own window (`PrivacyWindow`), so it covers open sheets and
  the app switcher. Do not move it into the view tree.
- `Data/PlantStage.swift` works the plant out from the active days; nothing is stored. A missed
  day never makes it smaller.
- Breathing patterns and lengths are data in `BreathingConfig`.
- Routine completion is derived in `Data/RoutineDay.swift`: mood, journaling and test tasks count the
  real entries of that day; only breathing and check-off tasks write `RoutineLog` (via `RoutineLogger`).
- Toasts go through `ToastCenter.show`; apply `.toastHost()` to every sheet root so they show above it.
- Yes/no confirmations use `.centeredDialog` (and `.dialogCover` with `RingDialog` for the trial prompts).
  `confirmationDialog` is kept for action menus (a feed card's Edit/Delete) and `.alert` for plain notices.
  Pickers that float over a dim use `.floatingCard`.
- Anything that leaves the app goes to Mail (`MailLink`) or the share sheet, and says so when Mail
  isn't set up. Do not add "sent" messages for things the app cannot send.
- `DataReset.eraseEverything` must clear every store you add (SwiftData, files, Keychain, defaults,
  notifications). `SampleData` should fill every tab.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)`. One type per file.
- Motion is `.smooth` with no bounce, and never a hard cut. A plain fade is only for small
  things (a dim, a check, a photo that has loaded). For a page, a picture, a title or a card use the
  parts in `Theme/`: `.ink(text)` for a title that writes itself in and `InkTransition` for words that change,
  `.reveal(order)` for the parts of a page, `MeltTransition` for one picture or card becoming another,
  `zoomSource` / `zooms(from:in:)` for a page that opens out of its card, `IrisTransition` for a page
  that opens from a point. The whole app changes behind `TideCurtain` (`AppModel.stage`, or
  `AppModel.turnOver` for work that empties the app). Only the breathing sea (`TideScene`) loops.
- Under Reduce Motion each of them is a short fade, never a cut. A new effect needs that too.
- A cover that can end a day's first activity carries `.holdsStreak()`, so the streak page waits for it.
- Haptics through `.sensoryFeedback`.
- Pip and the art come from the asset catalog; never draw a stand-in mascot in code.
- Shadows go on a background shape: `.background(Theme.card.shadow(Theme.Shadow.card), in: shape)`.
  `.shadow()` on a view with content also darkens every word and chip inside it.
- Words are never cut. On a short phone or with large text the art gets smaller; pages with a pinned
  button use the text limits in `Theme.Size`.
- Lists sorted by a number need a second key (a name), or equal rows change places.
- The paywall is soft: Skip opens the app and locked tests bring it back.
- No TODO comments, placeholder text or unused code in finished work.
