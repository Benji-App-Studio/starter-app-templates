# Notes for AI coding agents

Native SwiftUI app (Shelfmark, a reading tracker modelled on the flow of a top book-tracking app):
iOS 26, Swift 6 with MainActor default isolation, SwiftData, Swift Charts, PhotosUI,
UserNotifications, StoreKit via RevenueCat. No server, no account, no AI. Read `README.md`, then
`../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with no warnings before you finish
xcodegen generate                # after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support email, links,
  accent. `Sources/Config/AppConfig.swift` reads it through Info.plist; never hard-code those values.
- `Sources/Config/` is the copy a non-coder edits: onboarding steps and the plan page's lines,
  paywall text and plans, achievements, Store prices, genres, the F.A.Q and Quill's tips.
- `Sources/Theme/` is the only place for colours, spacing, radii, type and motion. Colours are
  `ThemeColor` tokens, not `Color`: a token is a `ShapeStyle` that resolves against the look in the
  environment (`\.palette`, set in `RootView`), which is how the Store's colour looks recolour the
  whole app. Use tokens everywhere; call `token.color(in: palette)` only where a real `Color` is
  required (gradient stops, `Canvas`, images rendered for sharing).
- Quill is `Mascot(pose:)` or `QuillAvatar()`; add a pose to `MascotPose` and its `quill-*` image together.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `RootView` decides onboarding or app. The paywall and the one-time offer are steps of the
  onboarding flow (`OnboardingConfig.steps`); inside the app the paywall is a sheet opened with
  `model.presentPaywall()`. A locked feature calls `model.lockedTap()` (warning haptic, then plans).
- `State/AppModel.swift` holds what is not a book: answers, goals, reminders, leaves, looks,
  achievements, library options and the running session. Books, sessions, notes, characters and
  shelves are SwiftData models in `Sources/Data/`.
- `State/LibraryRouter.swift` is how any screen opens a library sheet, the session timer or the
  wrap-up; `MainView` presents them.
- A reading session is written only through `SessionActions.log`, which moves the book's page, pays
  leaves and unlocks achievements. Deleting a book goes through `SessionActions.delete` so its cover
  photo is removed too.
- Cover photos are files managed by `Data/CoverStore.swift` (Application Support/Covers).
  `DataReset.deleteEverything` removes them with everything else.
- Days are keyed with `DayKey.number` (local midnight to midnight). Use it for every per-day lookup
  (streaks, goals, charts, the calendar). `ReadingStats` does the sums.
- Never ask iOS for notification permission outside `Reminders.requestPermission()`; schedule
  through `Reminders.sync`.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`, no
  `DispatchQueue`, no `Binding(get:set:)`, no `.cornerRadius(`, no `UIScreen.main`. One type per file.
- Motion has no overshoot. Use the curves in `Theme/Motion.swift` and respect Reduce Motion.
- Text follows Dynamic Type up to `Theme.typeLimit` (Accessibility 1), set once in `RootView`. Chrome
  inside a fixed shape (rings, the timer, plan cards, charts, segmented bars) and pinned bottom bars
  stop earlier, at `Theme.denseTypeLimit`; drawn illustrations at `Theme.illustrationTypeLimit`. If
  you raise `typeLimit`, re-lay-out the three-up rows (plan cards, stat tiles, the library top bar).
- Never read a property of a model while writing to it through an optional chain
  (`model.activeSession?.x = f(model.activeSession)`): work the value out first. Add notes, characters
  and sessions through the book's own array (`book.notes.append`) so open screens update at once, and
  remove them from that array before `context.delete`.
- The paywall is soft: every paywall screen has a close button. Free readers keep the timer, goals,
  notes and the week of stats; PRO adds unlimited books, longer stat spans, session details, the
  PDF summary, every look and unlimited shelves.
- No network code. The app must work in airplane mode. No health or outcome claims in copy; the
  paywall's proof lines are facts about the app, and its "notes" are the mascot's, not customers'.
- A file that uses `@Environment(\.modelContext)` or `@Query` imports SwiftData.
- No TODO comments, `print`, placeholder text or unused code in finished work.
