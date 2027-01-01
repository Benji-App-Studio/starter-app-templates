# Template contract

Every niche template in this repo starts from `base/`. These rules keep the plumbing identical where it
does not matter, so one set of docs, one rebrand script and one review checklist cover all of them. The
look is the opposite: each template is designed on its own (see `DESIGN-SWIFT.md`).

## 1. Making a template

```bash
cp -R base <niche>                       # e.g. habit-tracker
cd <niche>
# rename the target in project.yml (name + target), StarterApp.swift → <AppName>App.swift
scripts/rebrand.sh --name "<App Name>" --bundle com.example.<niche-no-dashes> --accent "#RRGGBB"   # writes Config/App.xcconfig
xcodegen generate                        # regenerate the committed .xcodeproj
scripts/check.sh
```

The bundle id stays under `com.example.` in the repo; the buyer runs the rebrand script with their own.

## 2. Folder layout (fixed)

```
project.yml, <AppName>.xcodeproj
Config/                 App.xcconfig (the one setup file: name, bundle id, team, links, accent),
                        Secrets.example.xcconfig (RevenueCat key)
Sources/
  <AppName>App.swift    entry, model container, environment
  RootView.swift        onboarding → paywall → app
  Config/               AppConfig, OnboardingConfig, PaywallConfig: everything a non-coder edits
  State/AppModel.swift  persisted routing state and onboarding answers
  Purchases/            the only code that talks to RevenueCat
  Theme/                the only place colors, spacing, radii, type and motion are defined
  Data/                 SwiftData models, one file per model
  Features/<feature>/   one folder per feature; the niche's core feature lives here
  Resources/            Assets.xcassets, Info.plist, Fonts/, Sounds/
scripts/check.sh, scripts/rebrand.sh
SETUP.md                the guide for the owner's accounts: App Store Connect, Superwall, Supabase, Mixpanel (section 10)
setup/                  supabase.sql, superwall-prompt.md, paywall/ (pictures of the paywall)
```

Do not add top-level folders. Do not move code between these folders.

## 3. What a niche may change

- `Sources/Features/` — replace Home with the core feature; add feature folders as needed.
- `MainView` — tabs for the niche's screens (three or four at most), or no tab bar when the niche is one
  screen. Settings stays reachable.
- `Sources/Config/` — rewrite copy and options; keep the types.
- `Sources/Data/` — the niche's SwiftData models; register them in the app's `modelContainer`.
- `Sources/Theme/` — palette (light and dark), type scale, fonts, motion tempo.
- Onboarding and paywall views — designed per niche, within the behaviour rules below.
- `project.yml` — Info.plist keys and capabilities the niche needs (background audio, fonts). Identity
  (name, bundle id, version, team, links, accent) is never hard-coded: it comes from `Config/App.xcconfig`.

## 4. What must stay

- Root routing in `RootView`: first launch → onboarding; onboarding done → paywall until entitled →
  app. Screens never navigate to the paywall or the app themselves; they change `AppModel`.
- The paywall is hard: no close button, no "continue free", no skip that could ship. The mock purchase
  exists only when no RevenueCat key is set.
- `PurchaseService` / `PurchaseStore` API. Screens never import RevenueCat (the dashboard paywall view is
  the one exception for `RevenueCatUI`).
- Entitlement id `pro`, default offering, package ids `$rc_weekly` and `$rc_annual`. Plan ids `weekly`
  and `yearly`.
- `AppModel`: `onboardingDone`, `answers`, `entitled`, `appearance`. Add app-wide flags if needed; feature
  data goes in SwiftData.
- Settings rows: Theme, Status, Restore purchases, Manage subscription, Terms, Privacy, Rate the app,
  Contact us, Version, and Reset app in debug builds. Add rows; do not remove these.
- Stack: SwiftUI, SwiftData, UserDefaults for settings, RevenueCat for billing. No backend, no auth, no
  analytics SDK, no ads, no third-party UI libraries.

## 5. Onboarding behaviour

A welcome, two or three questions (as many as the app's maths needs), and a closing step, which is
usually a computed "your plan" step.
One screen: the header and primary button never move; each step appears in place (fade, at most a
12 pt rise), never pushed. The button is disabled until the question is answered; the last one says
"Get started" and sets `onboardingDone`. Read answers with `model.answer("<questionID>")`.

## 6. Paywall behaviour

- Shown whenever `onboardingDone && !entitled`. Nothing else shows a paywall.
- With a key and `PaywallConfig.style == .revenueCat` the RevenueCat dashboard paywall is shown,
  otherwise the custom one.
- The custom paywall shows the headline, benefits, both plans (yearly preselected with its weekly price
  and savings), trial wording when a trial exists, one pinned primary button, the footnote, Restore,
  Terms, Privacy.
- Purchase and restore outcomes update `AppModel.entitled`; the root does the rest. A cancelled purchase
  is silent; errors show a plain alert.

## 7. Code quality bar

- Swift 6 language mode, MainActor default isolation, no warnings you can fix, no force unwraps except
  constant URLs.
- Modern SwiftUI (see `swiftui-pro`): `foregroundStyle`, `NavigationStack`, `Tab`, `@Observable`; no
  `AnyView`, no `DispatchQueue`, no `Binding(get:set:)` in bodies. One type per file, folders by feature.
- Motion without bounce, Reduce Motion respected, Dynamic Type and VoiceOver supported.
- No TODO/FIXME, no placeholder copy, no commented-out code, no `print`.
- Copy is written for the buyer's user: short, plain, no superlatives, no exclamation marks.

## 8. README sections (in this order)

1. Title + one paragraph  2. Features  3. Screens  4. Design decisions  5. Run it  6. Connect RevenueCat
7. Rebrand  8. Ship it  9. Folder map  10. Checks and notes

Before "Ship it" comes "Connect your own accounts", which links to `SETUP.md` and `setup/`.

## 9. Definition of done

- `scripts/check.sh` passes (swiftc type-check for iOS, no simulator).
- The project opens in Xcode, resolves RevenueCat and builds for a generic iOS destination.
- README complete per section 8 and mentions nothing that is not in the code.
- Running the app from a fresh install walks onboarding → paywall → mock purchase → app, and "Reset app"
  in Settings brings it back to onboarding.

## 10. SETUP.md and setup/

The app itself keeps its practice paywall and has no backend and no analytics (section 4). `SETUP.md` holds the code that
connects them, so the owner adds it only when they want it. `dog-training/` is the example to follow.

- `SETUP.md`: products for every `packageID`; the Superwall entitlement `pro`, the placements and the code; a table for every
  `@Model` with the function that saves it; every onboarding step in order with its id, answers and column; every event with its
  place in the code; what must never be sent; the promises in the app ("stays on this iPhone") that change; a last check.
- `setup/supabase.sql`: one table per model and `profiles`, row level security on each, `delete_my_account()`. Safe to run twice.
- `setup/superwall-prompt.md`: the exact sizes, colours, words and states of this app's paywall. No typed price.
- `setup/paywall/`: the paywall in light and dark, more pages or states, and the art to upload, each under 700 KB.
- When the onboarding, a model, a plan or the paywall changes, change these files in the same commit.
- The code in the guide is applied to a clean copy of the app and built before it is pushed.
