# Notes for AI coding agents

Deepflow is a focus timer with a pet. Pip, a bread-loaf bunny, bakes while you keep your phone
down, and what it bakes furnishes its room. It is a native SwiftUI app: iOS 26, Swift 6 with
MainActor default isolation, SwiftData, UserNotifications, and StoreKit through RevenueCat. Read
`README.md` first. If this app lives in the templates repo, also read `../DESIGN-SWIFT.md`; its
"Deepflow" entry is this app's design direction.

## Commands

```bash
scripts/check.sh                 # type-check every Swift file; it must pass before you finish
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
  - the Pro paywall text and plans (`PaywallConfig`)
- **Game:** `Sources/Game/` holds the rules and the catalog:
  - `Catalog` lists every furniture piece and look with its price. Item ids must match the art names
    `item-<id>` and `skin-<id>`.
  - `RoomSlot` holds the fixed positions in the room, as fractions of the room art.
  - `Economy` sets cookies per minute, the Pro multiplier, pies, the timer ranges and the grace
    periods.
  - `RoomStore` holds the saved wallet, room and settings.
- **Theme:** `Sources/Theme/` is the only place for colors, spacing, sizes, type and motion. It also
  holds the ink button and switch styles.
- **Engine:** `Sources/Features/Focus/Engine/` is the timer.
  - `FocusTimer` stores the end time, never ticks, and pays out a finished session into
    `RoomStore`.
  - Strict focus: leaving the app for longer than the grace period burns the batch. Locking the
    screen does not.
- **Room:** `Sources/Features/Room/RoomView.swift` is the whole app after the story.
  - The bottom bar follows `RoomMode` and the timer.
  - Cards are a `RoomCard` value, and only one card shows at a time.
  - The shop is a full-screen cover.
- **Purchases:** `Sources/Purchases/` is the only code that talks to RevenueCat. Screens use
  `PurchaseStore`. The plans are monthly, yearly and lifetime.
- **Routing:** `RootView` chooses between the story and the room. There is no hard paywall: Pro is
  offered from the shop banner, the pie pill, once during a break, and from strict focus.

## Rules

- **SwiftUI:** use modern SwiftUI only: `foregroundStyle` and `@Observable`. Do not use `AnyView`,
  `DispatchQueue` or `Binding(get:set:)`. Keep one type per file, with folders by feature.
- **Motion:** never use bounce. Use the curves in `Theme/Motion.swift` (`spring(bounce: 0)`,
  `.smooth`) and respect Reduce Motion. The pet's slow breathing is the only loop, and it stops under
  Reduce Motion.
- **Art:** art lives in the asset catalog as transparent PNGs at @2x and @3x. When you add a
  furniture piece, add its art, add its `Catalog` line, and pick a `RoomSlot` (or add a new slot with
  its position and depth).
- **Copy:** keep every line in capitals, short and in the pet's voice.
- **Notifications:** the system prompt shows once, over the story's welcome. After that it comes only
  from the ding switch in Settings.
- **Finished work:** leave no TODO comments, placeholder text or unused code.
