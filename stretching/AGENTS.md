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

- `Sources/Config/` is the copy a non-coder edits: paywall text, plans, the trial thread and links.
- Everything before the app is one view, `Features/Onboarding/OnboardingView`: the room and Noa stay,
  and a panel (paper) changes with the step. `State/OnboardingStep.swift` orders the steps. Its raw
  values are saved on people's phones: never change them. Each question's answers, poses and replies
  are an enum in `State/Answers/`, saved in `AppModel` as soon as they are picked.
- `Sources/Data/Catalog/` holds the poses, classes and programs. Every class step names a pose id;
  every program day names a class id. Pose art is `noa-<name>` in the asset catalog, its loop is
  `Resources/Motion/noa-<name>.mov`. `ClassTimeline` turns a class into timed parts. Use it for every
  length, never the raw seconds.
- `Sources/Data/Models/` holds the SwiftData models and the derived stats (`StretchStats`).
- `Sources/Room/` is the room, its light by the hour and `RoomPage`, the page that lies over it.
  `Sources/Mat/` draws progress: a class is a stripe, a category is a thread color.
- `Sources/Services/` holds the voice (`Coach` plays, `CoachLine` lists every sentence), Apple Health
  (`HealthWriter`) and reminders. `ReminderPlan` decides, `ReminderPlanner` plans again after a change.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` shows `OnboardingView` or the tabs. Screens change `AppModel`; they never navigate there.
- Navigation inside the app goes through `.appRoutes()` (`Components/AppRoutes.swift`): push a
  `ClassRoute`, `ProgramRoute`, `ClassCategory` or `ClassListRoute`.
- A page that can start a class has a `ClassStart` and `.presentsClass(start)`: tips, paywall and
  player come with it, also inside sheets.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion has no overshoot. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- Noa speaks calmly. One line at a time, never speed up a recording, and never shorten the time to get
  into a pose. Change the words of a `CoachLine` only together with its recording.
- No row or list touches the edges of the screen: rounded cards with `Theme.Spacing.gutter` beside them.
- With very large text the art gets smaller, and the words and buttons stay whole.
- The paywall is soft: its X continues on the free tier (seven classes and Full Body Health). Keep it
  that way.
- No network calls, accounts or analytics. Apple Health stays write-only and off until the user turns
  it on. Photos stay on the phone.
- Ask for notification permission only when the user turns a reminder on, never at launch.
- No exclamation marks or emoji in copy, and no invented statistics.
- No TODO comments, placeholder text or unused code in finished work.
