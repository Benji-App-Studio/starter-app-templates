# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # after adding, moving or removing a file, and after editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: paywall text and plans, trial length, guides, milestones, foods.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData.
- `RootView` decides onboarding → app. Screens change `AppModel`; they never navigate there.
- Every log is one `LogEntry` with a `LogKind`; `LogDraft` edits a copy and commits on save.
- `Domain/LogBook.swift` is the only place that settles, stops, deletes and restores entries. It also plans
  the notifications again, so do not save or delete entries around it.
- `State/Navigator.swift` holds the tab, the page stack, the open sheet and the note at the bottom. Views call
  it (`navigator.log(...)`, `navigator.edit(...)`); they do not keep their own copies.
- `Features/Shell` is the frame that stands still: header, tab strip, sheets. `Features/Activity/Nest` is the dial.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Rows never touch the edges of the screen. Put every group in `FormGroup` or `ListSection` (a rounded card
  with inset dividers) on a page with `Theme.Spacing.gutter` at both sides.
- Motion has no bounce, no loops and no plain fades. Use the curves in `Theme/Motion.swift` and the transitions
  `WordSwap`, `StepSwap`, `TimeSlide`, `Unfold` and `ComesIn`; each has its own Reduce Motion form.
- Set the direction of a slide before the change, not in `onChange`: see `TimePages`.
- Keep the stored property names of the SwiftData models. Give a new property a default value, or an update loses data.
- The names in `FoodsConfig` and `HealthConfig` and the ids in `MilestonesConfig` are saved in entries. Add new
  ones, but do not rename: an old entry would lose its picture and its place in the list.
- Text must fit at the largest text size: use `RowStack` for a label with a value.
- Do not write medical advice or health promises. Be kind on the pages about the parent.
- The paywall is soft: a local 7-day trial starts on the first save; after it the app is read-only
  and every lock opens `PlansView`, which always has a close button. A running timer can still be stopped.
- Fully offline: no accounts, sync, servers or AI services.
- No TODO comments, placeholder text or unused code in finished work.
