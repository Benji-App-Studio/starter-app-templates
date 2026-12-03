# Notes for AI coding agents

BiteCount is a native SwiftUI calorie counter: iOS 26, Swift 6 with MainActor default isolation,
SwiftData, StoreKit via RevenueCat. Read `README.md`, then `../DESIGN-SWIFT.md` (section 1 and the
BiteCount entry in section 3) if this app lives in the templates repo.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; must pass with zero warnings
xcodegen generate                # only after editing project.yml or adding/renaming files
```

Debug builds take `-stage <funnel>` to open any part of the funnel with sample answers.

## Where things live

- `Config/App.xcconfig` is the one setup file. `AppConfig` reads it through Info.plist; never
  hard-code the name, links or accent in Swift.
- `State/AppModel.swift` holds the funnel stage (`Funnel`), the quiz answers (`QuizAnswers`, a
  string dictionary), the offer deadline, the daily target override and app flags. `RootView`
  switches on `funnel`; screens change it and never navigate to each other.
- The quiz is data: `Features/Onboarding/Model/QuizSteps.swift` lists every step with its section,
  kind, `include` rule (branching) and optional feedback sheet. A new question is one entry there;
  a new kind of screen is a `QuizKind` case, a view in `Steps/` and a line in `QuizStepView`.
- `State/TargetMath.swift` reads the answer ids `gender`, `age`, `height`, `weight`, `target`,
  `goal`, `pace`, `active`, `workouts`. Change it and the steps together.
- Prices come from `PurchaseStore` plans; the wheel's discount is computed from them
  (`OfferMath`). Plan ids and package ids are in `Config/PaywallConfig.swift`.
- `Features/Upsell/UpsellSheet` is what every lock opens: the offer while its timer runs, otherwise
  the paywall. `PaywallView(onClose:)` and `OfferView(onClose:)` behave as sheets when given a close.
- SwiftData models: `FoodLog`, `WaterLog`, `WeightEntry`, `ActivityLog`, all keyed by local
  `yyyymmdd` days except weigh-ins. `SampleData.deleteAll` clears them for Settings.
- `Theme/` is the only place for colours, spacing, radii, sizes, type and motion. Art goes through
  `Art(_:height:)` and is decorative (hidden from VoiceOver).

## Rules

- No invented ratings, user counts, testimonials or guarantees. The guarantee step is a config switch.
- Never reuse another app's brand, mascot or artwork. Berry and every image here are ours.
- Draw backgrounds, charts and shapes in SwiftUI; generated art is only for cutouts.
- Modern SwiftUI only: `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`, no `AnyView`,
  no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file. A file that reads
  `\.modelContext` imports SwiftData. Custom `Shape.path(in:)` is `nonisolated`.
- Motion uses `Theme/Motion.swift` (`.smooth`, no overshoot) and respects Reduce Motion.
- Barcode, photo recognition and Health are left out until they really work; never ship a stub screen.
- No TODO comments, placeholder text or unused code in finished work.
