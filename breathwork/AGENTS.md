# Notes for AI coding agents

Native SwiftUI app (Ebbly, a breathing app): iOS 26, Swift 6 with MainActor default isolation, SwiftData, StoreKit via RevenueCat.
Read `README.md`, then `../DESIGN-SWIFT.md` if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass before you finish
xcodegen generate                # only after editing project.yml (targets, packages, Info.plist keys) or adding files
python3 scripts/make-audio.py    # makes every sound again; takes a few minutes
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- `Sources/Config/` is the copy a non-coder edits: paywall text and plans, links. First-run pages are in `Features/FirstRun`.
- `Sources/Catalog/` holds the patterns, the sets and the six kinds. Saved sessions, favorites and reminders keep the ids: never change one.
- `Sources/Session/` is the clock. `BreathTimeline` turns seconds into a `BreathFrame`; picture, word, sound and haptics all read that frame.
  Never add a second timer.
- `Sources/Theme/Instrument/` draws the concertina. Use `PaperedConcertina`, and mark its place on a page with `.instrumentSpot(_:)` so that
  it can fly there.
- `SETUP.md` connects App Store Connect, Superwall, Supabase and Mixpanel. Follow it step by step; its SQL is in `setup/`.
- `Sources/Theme/` is the only place for colors, spacing, radii, type and motion.
- `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use `PurchaseStore`.
- `Sources/State/AppModel.swift` holds what the root view routes on. Sessions, long breaths and reminders are in SwiftData.
- `RootView` decides first run → paywall → app, and the player. Screens change `AppModel`; they never navigate there.

## Rules

- Modern SwiftUI only: `foregroundStyle`, `Tab`, `@Observable`, no `AnyView`, no `DispatchQueue`. One type per file.
- Every group of rows is a rounded card with the 20 pt gutter. Nothing touches the edge of the screen.
- Motion is folding paper. Use the curves in `Theme/Motion.swift`, and give each movement a quiet form for Reduce Motion.
- Each part of the app that moves with the breath must also work with closed eyes (sound) and without sound (word and studs).
- No health claims, invented numbers, quotes or ratings. The long breath is a number of seconds, never a score.
- The paywall stays hard: no close button, no skip. The practice purchase exists only in test builds.
- No TODO comments, placeholder text or unused code in finished work.
