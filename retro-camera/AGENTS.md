# Notes for AI coding agents

Native SwiftUI app: iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # after adding, removing or renaming a Swift file, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: onboarding steps, paywall text and plans, links.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion. `Theme/Film/` holds the moves.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Feature data goes in SwiftData.
- `RootView` decides onboarding → paywall → app. Screens change `AppModel`; they never navigate there.

- `Sources/Film/` is the engine, free of SwiftUI. Check changes with `scripts/film-sheet.sh`.
- `Sources/Data/Darkroom.swift` is the only code that develops, files and deletes prints.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file.
- Motion comes from a film camera: blades, film advance, filter, print. No bounce, loops, plain fades or
  hard cuts. Use the curves in `Theme/Motion.swift`; with Reduce Motion each move is a short fade.
- The tabs are `Features/Main/TabStrip`, not a system `TabView`, which cuts from page to page. A new tab page
  needs `.modifier(TabBarRoom())` outside its own bottom bars. Change tabs with `StudioModel.tab` only.
- Work that waits for a movement uses `Motion.play`, which returns when it has ended on screen.
- A `confirmationDialog` goes on the button that opens it, because iOS shows it as a popover from there.
- Make pictures before their page comes (`SamplePicture.prepare`), so the first frame is complete.
- A clipped photo still takes touches outside its frame. Give it `contentShape` or `allowsHitTesting(false)`.
- Put `Uncovered` inside a real container. In a `Group` with an offset its mask stays behind.
- Fixed shapes (camera shelf, tool row, round buttons) have an upper text size; words and buttons always fit
  and pictures make room.
- The paywall is soft: it can be closed, and locked films and tools open it again.
- No TODO comments, placeholder text or unused code in finished work.
