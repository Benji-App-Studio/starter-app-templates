# Deepflow

A focus timer with a friend, built natively in SwiftUI. Pip, a little bread-loaf bunny, lives in your
phone and bakes while you leave it alone. Set the toaster timer, put the phone down, and every focused
minute becomes cookies. Spend the cookies on furniture for Pip's room: a round window, a bookshelf,
a mushroom lamp. Pick the phone up halfway and the batch burns. For students, writers and anyone who
works better with someone cheering them on.

The character, art, copy and palette were made for this template.

## Features

- **The story.** Nine steps, no quiz. Pip waves, asks for a name, tells where it came from and why
  batches burn, then bakes one with you: hold the button, night falls, the oven glows and the first
  cookie comes out. Pip moves on every step, its words type on, small sounds mark the steps, and a line
  at the top shows how far you are, with a way back. The notification prompt shows once over the welcome.
- **A welcome gift.** The first room opens with 60 cookies and the decorate tray, so the first piece
  of furniture is in place within a minute.
- **The room.** One screen: an isometric room under a peach and lilac sky with drifting clouds, the
  treat pills, a speech bubble that types Pip's line, and a bottom bar of the book, the shop cart, the
  FOCUS! board, the paint roller, Pip and the settings cog. Pip looks around and blinks, and has
  something to say when you tap it. Furniture leans when tapped.
- **Two rooms.** Swipe to the garden terrace, a second room for 300 cookies with its own pieces: a
  swing, lanterns, sunflowers, a picnic blanket. Each room keeps its own furniture.
- **The toaster timer.** 5 to 120 minutes on a slider with a haptic tick, or one tap for 15, 25, 45, 60
  or 90. Pick what you are baking for and a background sound before you start.
- **A session.** The sky turns to night, the oven glows, Pip turns around to bake and a cookie rolls
  along the progress bar. For ten seconds the button reads CANCEL (n). After that you can PAUSE, or
  STOP BAKING, which asks first because stopping burns the batch. With KEEP BAKING on, the oven stays
  on past the end until you take the batch out, for an hour at most.
- **Lock Screen and Dynamic Island.** Pip, the time left and a progress bar while a session runs.
- **Rewards.** One cookie per focused minute, three with Pro, plus a pie every ten minutes with Pro.
  A result card shows what came out of the oven and how the day adds up, the treats fly into their
  pills, then a break is offered with its own timer.
- **Tags.** Work, study, reading, creative and chores to start with. Add your own, up to eight.
- **Bakery book.** Today, the streak and all time; a chart for every week; time by tag; and every
  batch, where a tag can still be changed.
- **Decorate.** Nine fixed spots in each room. Pick a spot and try a piece on in the room before you buy
  it. Owned pieces swap for free, and any spot can be emptied.
- **Shop.** Furniture, looks and rooms on three shelves, with a Pro banner. Four of the five looks are
  bought, one with cookies and three with pies. The edit card flips through looks and renames Pip.
- **Sounds.** Oven, buying, placing and burnt effects, plus rain, oven, garden and music to focus to,
  with their own volume. They mix with your own music and keep playing with the screen locked.
- **Strict focus (Pro).** Leave the app for more than ten seconds during a session and the batch
  burns. Locking the screen does not count, when the phone has a passcode.
- **Soft paywall.** Never in the story. Opens from the shop banner, the pie +, once during a break,
  and from strict focus. Monthly, yearly (with its saving) and lifetime, with restore, terms and
  privacy. RevenueCat, with a built-in mock so everything runs without keys.
- **Settings** as a card: sounds, keep baking, strict focus, the ding (with a heads-up two minutes
  before the end), screen always on, Pro status, restore, manage subscription, terms, privacy, rate,
  contact, credits, version, Delete all data, and in debug builds Load sample data, Fast oven (a minute
  lasts a second) and Reset app.
- The timer stores the moment a session ends, not a tick count: lock the phone, switch apps, even
  quit, and the batch is paid out when you come back.

Stack: SwiftUI, iOS 26, Swift 6 (MainActor by default), SwiftData, UserNotifications, ActivityKit and
WidgetKit, AVFoundation, RevenueCat (Swift Package). No other dependencies.

## Design

- **World.** A storybook bakery in the sky. Thick plum ink, flat warm colours, soft shading.
- **Palette** (`Sources/Theme/Theme.swift`; the accent pair is in `Config/App.xcconfig`). Sky peach
  `#F9DCCB` to lilac `#E6D6F2`, at night `#2B1E3D` to `#3E2A4F`. Plum ink `#3B2340` for every
  outline and for text on cream. Cream `#FBF1DC` cards and buttons, kept cream at night. Coral
  `#D9604F` accent, coral `#E0675F` for stop and cancel, sage `#8FAE86` for buy and collect, honey
  `#E9A84C` for badges.
- **Type.** Grandstander ExtraBold and SemiBold (SIL Open Font License), always in capitals. It grows
  with Dynamic Type up to a limit, because large capitals break words apart early.
- **Surfaces.** Cream cards with a 3 pt plum outline sitting on a solid 6 pt plum edge, no blur.
  Buttons are printed slabs that push down onto their edge when pressed.
- **Motion** (`Sources/Theme/Motion.swift`). Zero-bounce springs and `.smooth`, 0.28 to 0.5 s. Cards
  drop in 28 pt and fade, story steps rise 10 pt, Pip's words type on. Pip moves in short loops
  (`Sources/Resources/Motion/`: every look when idle, baking and sleepy; Sourdough also when happy, sad,
  burnt, waving, thinking, on its star and with a cookie), the clouds drift and the oven glow breathes. Under Reduce Motion nothing loops, nothing
  types, and cards only fade.
- **Art.** 78 images made for this template from one character sheet: Pip in 13 poses, four more looks
  in 6 poses each, two rooms, 27 furniture pieces, 6 icons, the toaster, the board, a cloud and the
  app icon. Transparent PNGs at @2x and @3x in the asset catalog.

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
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: in App Store Connect create a monthly and a yearly auto-renewable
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

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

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
Widgets/                        the Lock Screen and Dynamic Island timer, with its small pictures
Sources/
  DeepflowApp.swift             app entry: model container, room store, timer, purchases
  RootView.swift                story → room; tells the timer when the app leaves and returns
  Config/                       copy: StoryConfig (+ StoryBeat), RoomCopy, TagConfig, PaywallConfig (+ ProBenefit,
                                PlanConfig, PlanID, PaywallStyle); AppConfig reads App.xcconfig
  Game/                         Catalog, DecorItem, RoomPlace, RoomSlot, Skin, Pose, Ware, Price,
                                Currency, Economy, Reward, RoomState, RoomStore
  State/                        AppModel (story done, entitlement), RoomMode, RoomCard, RoomPage
  Purchases/                    PurchaseService protocol, mock, RevenueCat, PurchaseStore, Plan
  Theme/                        Theme, Motion, InkButtonStyle, InkToggleStyle, PressStyle, Notice
  Data/FocusSession.swift       the SwiftData model: one finished session and what it baked
  Features/
    Story/                      StoryView, welcome, step, art, first bake, back and progress, sample room, name field
    Room/                       RoomView, RoomArt (furniture by slot), room switcher, top bar, home bar,
                                slot marker, treat flight, gift card, break prompt, dimming
    Focus/                      TimerDevice, setup panel, FocusBoardButton, countdown, bake progress,
                                oven glow, running bar, stop confirm and result cards
      Engine/                   FocusTimer, TimerState, TimerSession, SessionAlerts, AlertPresenter,
                                FocusActivity (Lock Screen and Dynamic Island)
    Tags/                       TagCard, colours
    Book/                       BookView, week chart, time by tag, batches; BakeryLog does the sums
    Sound/                      effects, background sounds, SoundCard
    Decorate/                   the tray and its tiles
    Pet/                        EditPetCard
    Shop/                       ShopView, Pro banner, tiles, wallpaper, purchase and not-enough cards
    Paywall/                    PaywallCard, plan tile, benefit row, upsell and Pro-needed cards
    Settings/                   SettingsCard, section, switch, link, credits, SampleData
    Shared/                     CardShell, close button, pills, speech bubble, typed words, cookie bar, sky, stars,
                                pet and its loops, toast
  Resources/                    Assets (art, icon, accent, launch colour), Motion (Pip's loops), Sounds,
                                Fonts (Grandstander + OFL), Info.plist
scripts/check.sh                type-check the app and the widget for iOS, no simulator
scripts/rebrand.sh              fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `./scripts/check.sh` passes with 0 warnings. `xcodebuild` for the simulator builds clean.
- Walked through on an iOS 26 simulator with the mock purchases:
  - First launch: the story with every step, going back, naming with the keyboard up, letting go of the
    first bake too early, the gift, trying on and buying the first piece.
  - The timer: the one-tap lengths, tags, CANCEL (n), PAUSE and CARRY ON, STOP BAKING and the burnt card,
    KEEP BAKING past the end, COLLECT, the break and its end.
  - A session survives quitting the app, with its background sound.
  - The Lock Screen card and the Dynamic Island.
  - Strict focus as Pro: leaving the app burns the batch.
  - The book: the chart, a tag changed on an old batch, the totals after it.
  - Adding and removing a tag, and renaming the pet, with the keyboard up.
  - Both alerts: the heads-up two minutes before the end, and the end. The Lock Screen card turns to
    "A FRESH BATCH IS READY!" while the app sleeps.
  - The shop's three shelves, buying with pies, NOT ENOUGH PIES, the paywall and the thank-you card.
  - Opening the garden, decorating both rooms, settings scrolled to the end, and Reset app.
  - An update over an older install keeps the wallet, the room, the look and every session.
  - Light and dark, a small phone's size, the largest text, and Reduce Motion (nothing in the room moves).
- Not tried on a real iPhone yet: how the sounds and haptics feel, and strict focus
  with a locked screen.
- Known gaps:
  - Strict focus can only tell a screen lock from leaving the app when the device has a passcode
    (`protectedDataWillBecomeUnavailable`). Without one, a lock counts as leaving after the grace
    period.
  - The four bought looks have 6 poses, against 13 for Sourdough. Where a look has no drawing (thinking,
    holding a mug) it shows its portrait.
  - The Lock Screen timer is a display only. It has no buttons.
