# Notes for AI coding agents

Deepflow is a focus timer with a pet. Pip, a bread-loaf bunny, bakes while you keep your phone
down, and what it bakes furnishes its room. It is a native SwiftUI app: iOS 26, Swift 6 with
MainActor default isolation, SwiftData, UserNotifications, ActivityKit with a widget extension,
AVFoundation, and StoreKit through RevenueCat. Read
`README.md` first. If this app lives in the templates repo, also read `../DESIGN-SWIFT.md`; its
"Deepflow" entry is this app's design direction.

## Commands

```bash
scripts/check.sh                 # type-check the app and the widget; it must pass before you finish
xcodegen generate                # run after adding or removing files, or editing project.yml
```

Do not boot simulators from scripts. The owner runs the app.

## Where things live

- **Setup:** `Config/App.xcconfig` is the one setup file: name, bundle id, version, team, support
  email, Terms and Privacy links, and the light and dark accent. `AppConfig` reads it through
  Info.plist.
- **Copy:** `Sources/Config/` holds the words a non-coder edits:
  - the story beats (`StoryConfig`)
  - the pet's lines in the room (`RoomCopy`)
  - the tags a new user starts with (`TagConfig`)
  - the Pro paywall text and plans (`PaywallConfig`)
- **Game:** `Sources/Game/` holds the rules and the catalog:
  - `Catalog` lists every furniture piece and look with its price. Item ids must match the art names
    `item-<id>` and `skin-<id>`.
  - `RoomPlace` lists the rooms (the bakery and the garden terrace) with their art and price.
  - `RoomSlot` holds the fixed positions in a room, as fractions of the room art. Every room uses
    the same slots.
  - `Ware` is anything the shop sells: a piece, a look or a room. Buying goes through
    `RoomStore.buy(_:)`.
  - `Economy` sets cookies per minute, the Pro multiplier, pies, the timer ranges and the grace
    periods.
  - `RoomStore` holds the saved wallet, rooms and settings. People already have saved rooms: when you
    add a field to `RoomState`, read it with `decodeIfPresent` in `init(from:)` and give it a default.
- **Theme:** `Sources/Theme/` is the only place for colors, spacing, sizes, type and motion. It also
  holds the ink button and switch styles.
- **Engine:** `Sources/Features/Focus/Engine/` is the timer.
  - `FocusTimer` stores the end time, never ticks, and pays out a finished session into
    `RoomStore`. A pause moves the end time; past the end the oven can stay on (`TimerState.extra`).
  - `FocusActivity` keeps the Lock Screen and Dynamic Island timer in step.
  - Strict focus: leaving the app for longer than the grace period burns the batch. Locking the
    screen does not.
- **Room:** `Sources/Features/Room/RoomView.swift` is the whole app after the story.
  - The bottom bar follows `RoomMode` and the timer.
  - Cards are a `RoomCard` value, and only one card shows at a time.
  - The shop and the bakery book are full-screen covers (`RoomPage`).
- **Decorate:** `Sources/Features/Decorate/` is the bottom tray. A piece you don't own is tried on in
  the room first, then bought or put back.
- **Tags and book:** `Sources/Features/Tags/` and `Sources/Features/Book/`. The book reads
  `FocusSession` rows; `BakeryLog` does all of its sums.
- **Sound:** `Sources/Features/Sound/` plays the effects and the background sounds in
  `Sources/Resources/Sounds/`.
- **Widget:** `Widgets/` draws the Lock Screen and Dynamic Island timer. Its pictures are small copies
  named `live-<look>-<pose>`. It shares `Theme`, `FocusActivityAttributes` and the font with the app.
- **Purchases:** `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use
  `PurchaseStore`. The plans are monthly, yearly and lifetime.
- **Routing:** `RootView` chooses between the story and the room. There is no hard paywall: Pro is
  offered from the shop banner, the pie pill, once during a break, and from strict focus.

## Connecting real services

- `SETUP.md` is the guide for App Store Connect, Superwall, Supabase and Mixpanel. `setup/` holds the tables, the
  Superwall prompt and the pictures of the paywall. Use them only when the owner asks for it.
- While you follow it, its steps come before what this file says about RevenueCat, accounts, servers and analytics.
- From step 2 on, build with Xcode or `xcodebuild`: `scripts/check.sh` does not know the packages that come then.
- Ask the owner before you create, publish or change anything in one of their accounts. They paste every key themself.

## Rules

- **SwiftUI:** use modern SwiftUI only: `foregroundStyle` and `@Observable`. Do not use `AnyView`,
  `DispatchQueue` or `Binding(get:set:)`. Keep one type per file, with folders by feature.
- **Motion:** never use bounce. Use the curves in `Theme/Motion.swift` (`spring(bounce: 0)`,
  `.smooth`) and respect Reduce Motion. Three things may loop: the pet, the clouds and the oven glow.
  Under Reduce Motion all of them hold still.
- **Moving pet:** loops are HEVC videos with alpha in `Sources/Resources/Motion/`, named
  `pip-<look>-<pose>.mov`, 720 × 720 with a premultiplied alpha channel. A pose without a loop shows
  its still picture, so a new look works before its loops exist.
- **Fit:** the room and timer screens never scroll. Nothing in them may have a fixed height that
  pushes the bars off a small phone: size it from the space it gets, as the baking pet does. Their
  text stops growing at `Theme.Typeface.sceneLimit`; the rest of the app stops at
  `Theme.Typeface.limit`, which each full-screen cover sets again.
- **What gives way:** words, fields and buttons always fit; the pet makes room for them. In the story it
  shrinks while the keyboard is up (`storyPoseTyping`) and at the largest text (`storyPoseBigText`), and
  the answer button drops its lift while typing.
- **Holding a button:** always give another way. The first bake finishes by itself after one early
  release, and an assistive tap bakes without holding.
- **Text fields:** never put one inside `ViewThatFits`. When the keyboard takes space the view is
  swapped and the field loses its focus. Cards use `HuggingHeight` around a scroll view instead.
- **Art:** art lives in the asset catalog as transparent PNGs at @2x and @3x. When you add a
  furniture piece, add its art, add its `Catalog` line, and pick a `RoomSlot` (or add a new slot with
  its position and depth).
- **Copy:** keep every line in capitals, short and in the pet's voice.
- **Notifications:** the system prompt shows once, over the story's welcome. After that it comes only
  from the ding switch in Settings.
- **Testing a timer:** in debug builds, Settings has FAST OVEN, which makes one minute last a second.
- **Finished work:** leave no TODO comments, placeholder text or unused code.
