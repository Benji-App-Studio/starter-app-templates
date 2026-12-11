# Thankly: gratitude journal (native SwiftUI)

A gentle gratitude journal with daily prompts, affirmations, a Daily Zen feed, vision boards made of
your own photos, and multi-day challenges. Streaks come from your entries; reminders are local
notifications. Everything ships inside the app and stays on the phone: no account, no server, no
network. Native iOS only (SwiftUI, iOS 26, Swift 6, SwiftData, RevenueCat with a built-in mock
purchase).

The flow is modelled on "Gratitude: Self-Care Journal" (onboarding order, soft trial paywall, four
tabs, the profile sheet behind the avatar). The name, look, words and every picture are our own.

## Features

- **Onboarding, 9 steps** after a short launch quote: welcome, privacy promises, your name, "new to
  gratitude journaling?" (a single choice that moves on by itself), why you journal and what you want
  to feel grateful for (multi-select), benefits, two daily reminders with the system notification
  prompt, and "You're all set". A progress bar and back button on every step after the first.
- **Soft paywall**: a yearly plan with a 7-day free trial explained as a four-step timeline with the
  real end date, a price line, "View all plans" (yearly and monthly), Restore, Terms and Privacy. The
  close button fades in after 2.5 seconds. Starting the trial shows a full-screen "Your 7-day free
  trial has started" page with confetti, and a local notification is scheduled two days before the
  trial ends. Locked decks, challenges and extra boards bring the paywall back as a sheet.
- **Journal**: "Maya's Journal" with today's prompt, the running challenge, every entry on its paper
  colour, and search. The editor has a date, a prompt you can swap (New Prompt, Show All), the text,
  up to six photos (PhotosPicker, shrunk on import) and six paper colours. Saving shows "Splendid!"
  with your streak and total. The flame opens **My Streaks** (current, best, total entries, days
  journaled, and a month calendar); the trophy opens **Challenges**.
- **Affirmations**: "For You" folders of your own affirmations, then six bundled decks in three
  sections (62 lines). A deck can be played or copied line by line into a folder. A folder plays in
  order or shuffled; each card has a colour or a photo, a text colour and optionally your own voice
  (up to 15 seconds, recorded on the phone). The player shows one card at a time with segment
  progress, pause, loop and on-device read-aloud, asks before stopping, and ends with "Session
  complete" and a nudge to write in the journal (which can be switched off).
- **Daily Zen**: four cards a day: Quote of the Day, Spread Gratitude (a thank-you note to send),
  Dose of Motivation and Think Better (a kinder way to put a hard thought). Each can be shared, added
  to a folder or bookmarked.
- **Vision Board**: name a board and pick goal areas from wrapping chips (or type your own), then add
  your own photos to each section with captions. Switch boards, add sections, and play the board as a
  slow full-screen reel.
- **Challenges**: six bundled challenges (7 to 30 days). One runs at a time and one day unlocks per
  calendar day. Each day has a topic, a prompt, a note, pointers and examples; writing the answer in
  the journal completes the day ("Day 1 completed! Day 2 unlocks tomorrow").
- **Profile & Settings** (the avatar on every tab): name, Premium, Challenges, Reminders (journal
  morning, midday and evening, affirmations, vision board, Daily Zen), My Streaks, Bookmarks, My
  goals, Appearance, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version, Delete all
  data, and in debug builds Load sample data and Reset app.

## Free and Premium

| Free | Premium |
|---|---|
| The whole journal, streaks, reminders and Daily Zen | Everything in Free |
| The Self-Love and Calm decks, and your own folders | Healing, Confidence, Growing at Work, New Beginnings |
| The 7-Day Gratitude Challenge | The other five challenges |
| One vision board | As many boards as you like |

Free limits are in `Sources/Config/PaywallConfig.swift` (`freeBoards`) and on each deck and
challenge (`isFree`).

## Set up in five minutes

1. **Open it.** Double-click `Thankly.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: the paywall uses a mock purchase.
2. **Make it yours.** `Config/App.xcconfig` is the only setup file: name, bundle id, team id, support
   email, Terms and Privacy links, accent colors. Or run:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#6A4FC9" --email you@yourapp.com
   ```
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with `$rc_annual`
   (give it a 7-day free trial to get the timeline) and `$rc_monthly` packages. Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public
   iOS key. Set `PaywallConfig.style` to `.revenueCat` to use a paywall from the RevenueCat dashboard.
4. **Change the words.** Onboarding: `Sources/Config/OnboardingConfig.swift`. Paywall copy, plans,
   timeline and free limits: `Sources/Config/PaywallConfig.swift`. Prompts, decks, Daily Zen and
   challenges: `Sources/Content/*Library.swift`. Vision chips: `Features/Vision/VisionSuggestions.swift`.
   Reminder texts: `Sources/State/ReminderSlot.swift`.
5. **Hand the rest to your AI tool.** "Read AGENTS.md and ../DESIGN-SWIFT.md, then …"

## What the answers do

| Answer | What changes |
|---|---|
| Name | Titles the journal ("Maya's Journal"), greets later steps, the celebration and the avatar |
| New to journaling | Changes the journal's empty-state message |
| Why you journal | Kept in Profile › My goals |
| Grateful for (focuses) | Steers the daily prompt and the "Show All" list; edited in My goals |
| Reminder switches and times | Become the journal reminders; edited in Profile › Reminders |

## Reference flow and ours

| Reference | Ours |
|---|---|
| Launch quote | Same, with our own line |
| 1 Welcome: Get Started / Existing User | Same; "I already have a subscription" restores purchases (no accounts) |
| 2 Privacy promises, with a tracking line | The promises only; the app tracks nothing, so there is no tracking prompt |
| 3 Name | Same, with Skip |
| 4 New to journaling | Same, single choice that moves on by itself |
| 5 Why keep a journal (5) | Same, multi-select |
| 6 Grateful for what (6, with icons) | Same, with our own icons |
| 7 Benefits (3) | Same |
| 8 Daily reminders (after waking, before sleeping), system prompt | Same |
| 9 You're all set (4 points) | Same, with the real bundled counts |
| Trial paywall with timeline, "View all plans" | Same structure, soft, with a real monthly plan |
| "Your free trial has started" with confetti | Same |

## Left out, and why

Everything works offline, so the networked parts of the reference are gone or local:

- **Stock photo library for vision boards**: you use your own photos; six bundled sample photos fill
  the board when you load sample data.
- **Existing User sign-in, backup and sync**: no accounts. "I already have a subscription" restores
  purchases; data stays on the phone and "Delete all data" clears it.
- **Ambient music in the player**: left out. Read-aloud uses the on-device voice, and your own
  recordings play when a card has one.
- **Courses, podcast, newsletter, blog, invite a friend**: left out.
- **Widgets and import/export**: left out.
- **Testimonials and user counts**: not used; the ready step shows what actually ships.
- **Tracking prompt**: no tracking, no prompt.

## Art

49 pictures generated with Sume (google/nano-banana-pro), all ours: the mascot Pip (drawn from one
character sheet so it stays the same), onboarding and empty-state scenes, 15 icons, six deck covers,
six challenge pictures, four Daily Zen landscapes, six sample photos without faces, and the app icon.
The trial timeline, confetti, calendar and progress bars are drawn in SwiftUI.

## Folder map

```
project.yml               XcodeGen spec
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig (RevenueCat key)
Sources/
  ThanklyApp.swift        app entry, model container, environment
  RootView.swift          onboarding → paywall → trial welcome → tabs, crossfaded
  Config/                 AppConfig, OnboardingConfig, PaywallConfig: the copy a non-coder edits
  Content/                bundled prompts, decks, Daily Zen, challenges and their types
  State/                  AppModel (routing, entitlement, answers), Router (tab and sheets), reminders
  Data/                   SwiftData models, Streaks, ImageImport, SampleData, DataReset
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colors, spacing, type, motion, buttons, toast, backdrop
  Features/
    Onboarding/           launch quote and one view per step
    Paywall/              soft paywall, trial timeline, all plans, trial welcome, confetti
    Main/                 the four tabs and their shared header
    Journal/              journal list, editor, celebration, streaks
    Affirmations/         folders, decks, card editor, Player/, Voice/ (recording and read-aloud)
    Zen/                  Daily Zen cards and bookmarks
    Vision/               boards, setup, sections, photo editor, switcher, reel
    Challenges/           list, detail, accepted, day page
    Settings/             Profile & Settings, Reminders, My goals
    Reminders/            local notifications
    Shared/               art, chips, flow layout, photo view, empty state
  Resources/              Assets (Art/ and AppIcon), Info.plist
scripts/check.sh          type-checks every file for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the app (RevenueCat files are compiled by Xcode).
- Photos are shrunk to 1600 px on import and stored outside the database file. Recordings live in
  Application Support/Voices; deleting a card, a folder or all data removes them.
- Motion uses one curve family with no overshoot (`Theme/Motion.swift`) and falls back to fades
  under Reduce Motion.
