# Deepflow

A focus timer with a friend, built natively in SwiftUI. Pip, a little bread-loaf bunny, lives in your
phone and bakes while you leave it alone. Set the toaster timer, put the phone down, and every focused
minute becomes cookies. Spend the cookies on furniture for Pip's room: a round window, a bookshelf,
a mushroom lamp. Pick the phone up halfway and the batch burns. For students, writers and anyone who
works better with someone cheering them on.

The flow, story beats, layouts and motion follow Focus Friend, by Hank Green, a companion focus app.
The character, art, copy, palette and type are our own.

## Features

- **The story.** Fourteen beats, no quiz. Pip waves, asks for a name, explains where it came from,
  why your phone is a noisy place to bake, and the deal: you focus, it bakes, the bakes buy furniture.
  The notification prompt shows once over the welcome.
- **The room.** One screen: an isometric room under a peach and lilac sky, with the treat pills, a
  speech bubble that types Pip's line, and a bottom bar of the shop cart, the FOCUS! board, and a
  stack of the paint roller, Pip and the settings cog.
- **The toaster timer.** 5 to 120 minutes in five-minute steps on a slider with a haptic tick. A
  session dims the room and turns Pip around to bake. For ten seconds the button reads CANCEL (n);
  after that STOP BAKING asks first, because stopping burns the batch.
- **Rewards.** One cookie per focused minute, three with Pro, plus a pie every ten minutes with Pro.
  A result card shows what came out of the oven, then offers a break with its own timer.
- **Decorate.** Nine fixed slots in the room, each with a + marker. Pick a piece, buy it with cookies
  or pies, and it appears in place. Owned pieces swap for free; any slot can be emptied.
- **Shop.** Full screen on strawberry wallpaper: a Pro banner and five looks for Pip, bought with
  pies. The edit card flips through looks and renames Pip.
- **Strict focus (Pro).** Leave the app for more than ten seconds during a session and the batch
  burns. Locking the screen does not count, when the phone has a passcode.
- **Soft paywall.** Never in the story. Opens from the shop banner, the pie +, once during a break,
  and from strict focus. Monthly, yearly (with its saving) and lifetime, with restore, terms and
  privacy. RevenueCat, with a built-in mock so everything runs without keys.
- **Settings** as a card: sound effects, strict focus, the end-of-session ding, screen always on,
  Pro status, restore, manage subscription, terms, privacy, rate, contact, credits, version, Delete
  all data, and in debug builds Load sample data and Reset app.
- The timer stores the moment a session ends, not a tick count: lock the phone, switch apps, even
  quit, and the batch is paid out when you come back.

Stack: SwiftUI, iOS 26, Swift 6 (MainActor by default), SwiftData, UserNotifications, RevenueCat
(Swift Package). No other dependencies.

## Design

- **World.** A storybook bakery in the sky. Thick plum ink, flat warm colours, soft shading.
- **Palette** (`Sources/Theme/Theme.swift`; the accent pair is in `Config/App.xcconfig`). Sky peach
  `#F9DCCB` to lilac `#E6D6F2`, at night `#2B1E3D` to `#3E2A4F`. Plum ink `#3B2340` for every
  outline and for text on cream. Cream `#FBF1DC` cards and buttons, kept cream at night. Coral
  `#D9604F` accent, coral `#E0675F` for stop and cancel, sage `#8FAE86` for buy and collect, honey
  `#E9A84C` for badges.
- **Type.** Grandstander ExtraBold and SemiBold (SIL Open Font License), always in capitals, scaled
  with Dynamic Type.
- **Surfaces.** Cream cards with a 3 pt plum outline sitting on a solid 6 pt plum edge, no blur.
  Buttons are printed slabs that push down onto their edge when pressed.
- **Motion** (`Sources/Theme/Motion.swift`). Zero-bounce springs and `.smooth`, 0.28 to 0.5 s. Cards
  drop in 28 pt and fade, story beats rise 10 pt, Pip's line types on, Pip breathes slowly. Under
  Reduce Motion nothing loops, nothing types, and cards only fade.
- **Art.** 48 images made on Sume with Nano Banana 2.1 from one character sheet: Pip in 13 poses and
  4 looks, the room, 19 furniture pieces, 5 icons, the toaster, the board, a cloud and the app icon.
  Transparent PNGs at @2x and @3x in the asset catalog.

## Set up in five minutes

1. **Open it.** Double-click `Deepflow.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a built-in mock purchase,
   so you can click through the story, the room, the shop and the paywall right away. In debug builds Settings has
   "Load sample data" and "Reset app".
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file, and fill in the name, bundle id,
   Apple team id, support email, Terms and Privacy links, and accent colours (light and dark). Or run:
   ```bash
   scripts/rebrand.sh --name "Tendtime" --bundle com.you.tendtime --accent "#1F6F5F" --accent-dark "#6FB59E" --email you@tendtime.app
   ```
   Then replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024).
3. **Connect RevenueCat.** In App Store Connect create a monthly and a yearly auto-renewable
   subscription in one group, plus a non-consumable lifetime purchase. In RevenueCat create the `pro`
   entitlement and a default offering with `$rc_monthly`, `$rc_annual` and `$rc_lifetime` packages
   attached to those products. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS
   key (starts with `appl_`).
4. **Change the words and the game.** The story, the pet's lines and the paywall copy are in
   `Sources/Config/`. Furniture, looks, prices and the economy are in `Sources/Game/`.
5. **Hand the rest to your AI tool.** Paste this in the app folder and fill in the angle brackets:
   > Read README.md and AGENTS.md. Turn Pip into `<your character>` who `<makes something>`:
   > rewrite `StoryConfig`, `RoomCopy` and the names in `Catalog`, keep every line in capitals and
   > short. Keep the item ids unless you also replace the art. Keep the motion (no bounce), the soft
   > paywall and the one-screen room. Finish with `scripts/check.sh` passing and no TODOs.

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year).
2. In Xcode, select the Deepflow target, Signing & Capabilities, and pick your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   fill in the listing (screenshots, description, privacy policy URL, the subscriptions and the lifetime purchase).
4. Product › Archive, then Distribute App › App Store Connect.
5. Test the paywall with a Sandbox tester, then submit for review. Apple asks for a terms-of-use link
   in the description of subscription apps; use the same `TERMS_URL` you set in `Config/App.xcconfig`.

## Folder map

```
project.yml                     XcodeGen spec the .xcodeproj was generated from
Deepflow.xcodeproj              open this
Config/                         App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  DeepflowApp.swift             app entry: model container, room store, timer, purchases
  RootView.swift                story → room; tells the timer when the app leaves and returns
  Config/                       copy: StoryConfig (+ StoryBeat), RoomCopy, PaywallConfig (+ ProBenefit,
                                PlanConfig, PlanID, PaywallStyle); AppConfig reads App.xcconfig
  Game/                         Catalog, DecorItem, RoomSlot, Skin, Pose, Price, Currency, Economy,
                                Reward, RoomState, RoomStore
  State/                        AppModel (story done, entitlement), RoomMode, RoomCard
  Purchases/                    PurchaseService protocol, mock, RevenueCat, PurchaseStore, Plan
  Theme/                        Theme, Motion, InkButtonStyle, InkToggleStyle, PressStyle, Notice
  Data/FocusSession.swift       the SwiftData model: one finished session and what it baked
  Features/
    Story/                      StoryView, welcome, beat, art, sample room, name field
    Room/                       RoomView, RoomArt (furniture by slot), top bar, home bar, slot marker,
                                break prompt, dimming
    Focus/                      TimerDevice, setup panel, FocusBoardButton, countdown, running bar,
                                stop confirm and result cards
      Engine/                   FocusTimer, TimerState, TimerSession, SessionAlerts, AlertPresenter
    Decorate/                   pick, purchase and not-enough cards, item tile
    Pet/                        EditPetCard
    Shop/                       ShopView, Pro banner, look tiles, wallpaper, not-enough-pies card
    Paywall/                    PaywallCard, plan tile, benefit row, upsell and Pro-needed cards
    Settings/                   SettingsCard, section, switch, link, credits, SampleData
    Shared/                     CardShell, close button, pills, speech bubble, sky, pet, toast, sounds
  Resources/                    Assets (art, icon, accent, launch colour), Fonts (Grandstander + OFL), Info.plist
scripts/check.sh                type-check every Swift file for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `./scripts/check.sh` passes with 0 warnings. `xcodebuild` for the simulator builds clean.
- QA on an iPhone 17 Pro simulator (iOS 26), walked end to end with the mock purchases:
  - The story: welcome, the notification prompt, naming the pet and every beat into the room.
  - The timer: 5–120 minutes in steps of 5, CANCEL (n) in the first 10 seconds, then STOP BAKING
    with KEEP BAKING. A finished batch pays out, rings the oven and offers a break.
  - The break: the Pro card shows once, then END BREAK.
  - Strict focus: Pro only, with the PRO NEEDED card.
  - A session survives leaving the app and relaunching.
  - Decorate: the 9 slots, picking, buying with cookies or pies, NOT ENOUGH COOKIES, swapping to
    an owned piece and TAKE IT OUT.
  - The pet: renaming, wearing a look and the locked look (SEE IN SHOP).
  - The shop: NOT ENOUGH PIES leads to the paywall. Buying Pro with the mock shows the thank-you
    card and hides the banner.
  - Strict focus as Pro: leaving for longer than the grace period burns the batch (OH NO, IT
    BURNT!).
  - Settings: both switches, restore ("Nothing to restore"), Terms (opens the link), credits and
    back, sample data, delete all data and reset. After a reset the story turns the ding back on.
  - Renaming the pet with the keyboard up: the card rises and the room keeps its size.
  - Tried in light and dark. At the largest text size, checked on the home screen and focus
    setup. The app launches and runs with Reduce Motion on; the fade-only fallback was checked
    in code.
  - Not run in the simulator, checked in code only: the Pro pie payout (needs a 10-minute
    batch), and pressed states and motion smoothness (stills can't show them).
- The recipe-board polish pass was toured again on the same simulator, against the reference
  frames: the story (naming with the keyboard up, the treats and room beats), focus setup, a
  running batch, STOP BAKING, OH NO IT BURNT, settings scrolled to the bottom, sample data,
  decorate, picking a piece and the purchase card, the shop scrolled, the paywall and EDIT PIPBUN
  in light; the welcome, the treats beat, the room, settings, the shop and the paywall in dark.
  Overlaps found there were fixed and rechecked. A last tour in dark from a fresh install
  checked naming with the keyboard up, EDIT PIP on a locked look, the shop band scrolled, NOT
  ENOUGH PIES, PRO NEEDED, NOT ENOUGH COOKIES, settings (the room chrome hidden behind it),
  credits, and TAKE IT OUT with CONFIRM after sample data. It found that NOT ENOUGH PIES had no
  way back without Pro; it now has the close button (built and type-checked, not re-toured).
  COLLECT, the break prompt and END BREAK were not re-run after this pass.
  Button labels were measured with the bundled font; side-by-side pairs share the row equally
  in smaller type and wrap, so they stay inside the sheet.
- Known gaps:
  - There is no music, only short system sounds.
  - Strict focus can only tell a screen lock from leaving the app when the device has a passcode
    (`protectedDataWillBecomeUnavailable`). Without one, a lock counts as leaving after the grace
    period.
  - Each of the four bought looks has a single portrait. Only Sourdough has the full set of poses
    (baking, sleepy, burnt and so on), so other looks show the portrait in every state.
