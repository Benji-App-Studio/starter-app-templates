# Notes for AI coding agents

Goodpup is a native SwiftUI dog training app: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat. It works fully offline. Read `README.md`, then
`../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # only after editing project.yml or adding/renaming files
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, links,
  accent. `Sources/Config/AppConfig.swift` reads it through Info.plist and `Theme.accent` reads
  `AppConfig`; never hard-code those values.
- `Sources/Config/` is the copy a non-coder edits. `OnboardingConfig.steps` is the quiz in order;
  step ids that hold answers are the keys in `State/DogProfile.swift` (`DogProfile.Key`), and the
  rest of the app reads the dog through `DogProfile`, never the raw answers. `{name}` and `{app}` in copy
  are filled in by `OnboardingText`.
- Written content is JSON in `Sources/Resources/Content/` (courses with lessons and pages, commands,
  articles), loaded once by `Content/Library.swift`. Progress is stored against those ids
  (`LessonRecord`, `MasteredCommand`, `TrainingSession`), so never rename an id that has shipped.
- Biscuit is `Theme/Mascot.swift`. Every `MascotPose` case has a clip, `Resources/Motion/biscuit-<pose>.mov`,
  and a still, the `biscuit-<pose>` image set (two cases share one, see `assetName`): the clip starts and ends on
  that still. Content JSON refers to poses by raw value. `MascotPose.ground` is where his paws are.
- `Features/Stage/SceneStage.swift` is the painted scene with Biscuit in it. Change its `place` and he trots
  there; `ReaderLayout` puts words on a sheet under it. `BandanaSwitch` covers a change of the whole app.
- `Features/Plan/TrainingPlan.swift` turns the profile (minutes a day, goals, known commands) and the
  lesson records into today's path. Keep SwiftUI out of it.
- Walks: `Features/Walks/WalkTracker.swift` owns CoreLocation (`CLLocationUpdate.liveUpdates`, a
  service session and a background activity session while tracking). Views read its state; only the
  tracker starts or stops location.
- Sounds: `Features/Sounds/SoundPlayer.swift` generates the calming noise on device; the clicker plays
  the bundled `Resources/Sounds/clicker.wav`. `TabStrip` puts the mini player above the tab bar;
  pages keep clear of both through the `tabBarRoom` environment value.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`; locked
  content calls `AppModel.presentPaywall()`.
- `Sources/State/AppModel.swift` holds what the root view routes on, the answers, the tab, theme,
  favourites and reminders. Everything the user logs goes in SwiftData (`Sources/Data/`); a new model
  must also be added to the container in `GoodpupApp.swift` and to `DataReset.deleteAll`.
- Reminders: `MainView` builds a `ReminderPlan` from the settings and the calendar, and `Reminders.apply`
  replaces what iOS has waiting. Never schedule a notification anywhere else.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.
- `Sources/Theme/` is the only place for colors, spacing, radii, sizes, type and motion.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- The paywall is soft: the plans page has an X that opens the app on the free plan.
- No networked features: no accounts, sync, chat, feeds or AI services. Lessons are text and art.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion uses the curves in `Theme/Motion.swift` (smooth, no overshoot, no plain fades or bouncing) and respects
  Reduce Motion. Haptics use `.sensoryFeedback` tied to state changes, never to plain navigation.
- A tab's page that is not open is hidden from VoiceOver inside its navigation stack (`tabPage()`); from outside
  it has no effect.
- Anything that deletes asks first.
- No TODO comments, placeholder text or unused code in finished work.
