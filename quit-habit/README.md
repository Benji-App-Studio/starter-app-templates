# Clearstreak

A native iPhone app for quitting smoking. It counts the time since your last cigarette and turns it
into money saved, cigarettes not smoked and time given back; nine goal timelines and twelve trophies
mark the way; a + button logs cravings (with what you did instead), slips, memories, breathing
sessions and substitutes; a daily check-in records how you feel and how confident you are. Diary,
a private Circle for your own posts, and Explore articles round it out. Everything stays on the
device. Its flow, screens and paywall follow Kwit screen by screen, with its own art (Sume), copy and
colours, and none of Kwit's brand, mascot or illustrations. SwiftUI, iOS 26, Swift 6, SwiftData,
RevenueCat. No health or medical claims anywhere in the copy.

## Why this niche

People paying to stop something convert on emotion and pay yearly or lifetime up front; the
$9.99 a month and $30–40 a year, with hard paywalls behind a short trial, and a one-person app can
match them because the whole product is a counter, a craving screen and a milestone list. The
template is written for smoking (cigarettes, packs, pack price) and avoids medical content, which
keeps App Store review simple.

| App | Prices (US App Store, Nov 27 2026) | Revenue signal |
|---|---|---|
| I Am Sober | $9.99/mo, $27.49/6 mo, $29.99–39.99/yr; 192K ratings [64] | ~$100K/mo (Adapty) [69]; $200–250K (ScreensDesign) [70] |
| Reframe (alcohol) | $13.99/mo, $79.99/yr, 7-day trial [65] | ~$250K/mo (ScreensDesign) [71] |
| Quitzilla | $5.99/wk, $5.99–7.99/mo, $29.99/yr, $89.99 lifetime, no trial [66] | $100K+/mo (AppGoblin) vs under $5K (ScreensDesign) [72] |
| QUITTR | $9.99–14.99/mo, $19.99–29.99/yr, $49.99 lifetime [67] | $16K–350K/mo (ScreensDesign, conflicting) [73] |
| Smoke Free Plan | $69.99/yr, 7-day trial [68] | smoking-cessation category average ~$116K/mo [74] |

Paywall patterns seen: QUITTR runs a hard paywall with a timed discount and then a 3-day trial;
I Am Sober asks 20 identity questions, then a soft paywall with a 7-day trial and the yearly plan
tagged as the saving [70][73]. Clearstreak now follows Kwit, a long-running smoking-cessation app,
and its soft paywall: quarterly ($14.99), yearly with a 3-day trial ($29.99, selected) and lifetime
($49.99), with "Continue with the free version" under the button.

Sources: [64] apps.apple.com/us/app/i-am-sober/id672904239 · [65] apps.apple.com/us/app/reframe-drink-less-thrive/id1485756576 ·
[66] apps.apple.com/us/app/quitzilla-quit-tracker/id1533076568 · [67] adapty.io/paywall-library/quittr/ ·
[68] apps.apple.com/app/id6771210594 · [69] adapty.io/paywall-library/i-am-sober/ · [70] screensdesign.com/showcase/i-am-sober ·
[71] screensdesign.com/apps/quitzilla-quit-tracker/ · [72] appgoblin.info/apps/com.despdev.quitzilla ·
[73] screensdesign.com/showcase/quittr-quit-porn-now · [74] screensdesign.com/categories/smoking-cessation-apps/

## Features

- **Onboarding (29 pages, Kwit's order)**: welcome over the morning hills; three chat pages with
  Nimbus the cloud and Pip the star; name, identity, birth year, main reason, fears (multi-select)
  and one reassurance card per fear; when you quit (Now / Soon / Already / I don't know) with the
  date page; "Stay a non-smoker" only when the date has passed; age you started, past tries and, if
  you tried before, what made it hard; a "space that's yours" page; cigarettes a day, per pack, pack
  price and currency; the theme picker (Light / Dark / Automatic, applied at once); "Keep your
  progress on this iPhone"; what one year without smoking gives back; the "A fresh start" trophy; a
  2.4 s loader; the paywall. Back pops the pages you visited, never index − 1.
- **Soft paywall**: Premium benefits, quarterly, yearly with a 3-day trial (selected) and lifetime
  "No subscription", "Try free & Subscribe", Restore, Terms, Privacy, "Continue with the free
  version". A purchase shows "Congratulations! You are a Premium member!" and the "The winning
  trial" trophy. Locked items in the app show a lock and bring the paywall back.
- **Progress tab**: avatar with its level (opens the profile) and Settings; "How are you today?"
  until today's check-in; this week's faces; "Smoke-free for" days, hours, minutes and seconds (or
  "Your quit day" with a countdown or "Set my quit date" before you quit); money, cigarettes and
  time, each opening a page with per day / week / month / year forecasts; the next goal and nine
  goal categories with their timelines; trophies; challenges; daily statistics (six check-ins unlock
  the history) and today's tip; Undo for 8 s (20 s with VoiceOver) after a slip restarts the counter.
- **+ sheet**: "I feel like smoking" and six tiles: I overcame a craving, I smoked, I write a memory,
  I breathe, I get motivated, I configure my substitutes.
- **Craving flow**: strength slider and eight mood faces, thirteen contexts, six alternatives (let it
  go, get motivated, breathe, drink water, smoke with awareness, smoke), then "Awesome!" with
  encouragement and how strong it is now. Overcoming one wins "Motivated and strong"; choosing
  "breathe" opens the breathing exercises.
- **Breathing**: Calm (free), Energy, Heal and Focus (Premium); each with its length, benefits and
  steps; a guided two-minute session with a circle that grows and shrinks per phase; "Well done!" and
  the "First breath" trophy.
- **Daily check-in**: six emotions in a ring or "I'm feeling indifferent today"; up to three finer
  words (the rest disable at three); because (text or a suggestion); confidence as weather or "I
  prefer not to answer today"; a summary. The first one wins "First check-in" and offers a daily
  reminder (the app's own pre-prompt before the system one; yes wins "Stay alert").
- **Challenges**: budget or date, name, amount or day, icon, effort, confidence, why, first step, a
  review card and "Save my challenge"; progress on the dashboard. One is free.
- **Diary**: every check-in, craving, slip, memory, challenge, trophy, breathing session and post on
  one timeline, ending with your first day.
- **Circle**: house rules, your own posts with categories, likes and delete, "Create a post" (wins
  "Share your experience"), and "Ask an expert" by email. No accounts and no strangers.
- **Explore**: four sections of three illustrated articles (the first of each is free), topic pages,
  articles with "Mark as read" ("First read", then "Curious explorer" at five).
- **Profile and avatar**: name, level and points, "On my way since", my compass (main reason and your
  own sentence); six characters, seven backgrounds, five accessories (the crown wins "Royal"; party
  hat, bow tie and headphones are Premium).
- **Settings**: old habits (quit date, cigarettes a day, per pack, pack price, currency), the daily
  reminder and its time, theme, subscription (status, Get Premium, Restore, Manage), about (Terms,
  Privacy, Rate, Contact, Version), Delete my data, and in debug builds Load sample data and Reset app.

## Screens

| Screen | What is on it |
|---|---|
| Onboarding | Morning sky; an edge-to-edge progress bar and a quiet Back on quiz pages; Nimbus asks each question in a tailed bubble; outlined answer rows and chips (bold accent text when picked), centred accent fields, native wheels docked where the keyboard would be (quit date, currency); chat pages with name-tagged bubbles over the characters on the hill; a compact centred Continue pill |
| Paywall | Hero art, accent headline with a short rule, ring-bullet benefits, three plan rows between hairlines with a round check, the button, billing line, free version, Restore, Terms - Privacy |
| Progress | Avatar and level, check-in pill, week strip, smoke-free card, three figures, next goal, 3 × 3 goal grid, challenges, statistics and tip |
| Progress, before quitting | "Your quit day" countdown or "Set my quit date"; figures at 0 with "These start counting on your quit day" |
| Metric page | The figure set large, how it's worked out, four forecast rows (or Change my quit date) |
| Goal category | Title in the category colour, "n / total", a timeline of goals with percentages |
| Trophies | "n / 12", a note, two columns of badges with dates; locked ones grey with how to win them |
| + sheet | Close, "I feel like smoking", six coloured tiles |
| Craving, check-in, challenge, substitutes | Back/Close, an accent title, the page's control, a compact pill in the flow's colour (mint, sun, coral) near the bottom |
| Breathing session | Time left, the circle, Breathe in / Hold / Breathe out |
| Trophy / goal moment | Deep blue page, the badge or category icon, title, reason and date or "+50", Share / Next |
| Diary | Timeline with faces and icons |
| Circle | Rules card, Create a post, category chips, posts (or "No posts yet"), Ask an expert |
| Explore | Sections of horizontal cards with lock or read marks |
| Profile / avatar | Avatar, name, level; journey and compass cards / live preview and three pickers |
| Settings | Old habits, notifications, appearance, subscription, about, data, development |

Open Settings and tap "Load sample data" (debug builds) to see every screen filled: a quit date 24
days back, seven check-ins, nine cravings, a memory, a breathing session, a read article, a
challenge and six trophies.

## Design decisions

- **World**: a bright morning sky over soft hills, with Nimbus (a round cloud) and Pip (a small yellow star)
  as guides. Character: cheerful, warm, never preachy.
- **Palette** (`Sources/Theme/Theme.swift`): background `#F2F6FC` / `#0D1226`, surface `#FFFFFF` /
  `#182042`, ink `#1B2444` / `#EEF1FF`, accent sky blue `#2F5BD3` / `#8EA8FF` (`ACCENT_LIGHT` and
  `ACCENT_DARK` in `Config/App.xcconfig`); sun yellow `#FFC93C` for the check-in, coral `#E8624C` for
  challenges, mint `#1E9E74` for cravings and breathing, lilac `#7B5CD6`; celebrations on deep blue
  `#2A3F9E` → `#16205A`. Kwit's dark navy and mint became a light sky with a blue accent; dark mode is
  designed, not inverted.
- **Type**: Manrope Bold for figures, titles and buttons, Manrope Medium for labels, SF for body. All
  sizes scale with Dynamic Type; changing numbers use monospaced digits.
- **Surfaces**: white rounded cards (22 pt) on the sky-tinted page; selected controls get a 2 pt
  accent outline and a wash; locks are a small badge.
- **Art**: 67 illustrations made with Sume (Nano Banana Pro) from one character sheet: Nimbus, Pip,
  six avatar characters, four accessories, twelve trophies, twelve emotion faces, five weather
  states, four substitutes, ten Explore scenes, the hills, the paywall hero and the campfire.
- **Motion**: `.smooth` 0.18–0.35 s, no bounce; pages slide and fade, fades only under Reduce Motion;
  the breathing circle eases over each phase. Haptics follow state changes (selection, success,
  a warning when the counter restarts).

## Set up in five minutes

1. **Open it.** Double-click `Clearstreak.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. No key is needed: the paywall uses a built-in mock purchase, and "Reset app" in Settings
   (debug builds) brings it back to the first launch.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file: name, bundle id, version, Apple
   team id, support email (also used by "Ask an expert"), Terms and Privacy links, light and dark accent. Or run:
   ```bash
   scripts/rebrand.sh --name "Clearair" --bundle com.you.clearair --accent "#2F5BD3" --accent-dark "#8EA8FF" --email you@clearair.app
   ```
   Then replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024).
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with `$rc_three_month`,
   `$rc_annual` and `$rc_lifetime` packages. Copy `Config/Secrets.example.xcconfig` to
   `Config/Secrets.xcconfig` (git-ignored) and paste your public iOS key. A trial on the yearly
   product shows "3 days free trial" and "Try free & Subscribe" on its own.
4. **Change the words.** Paywall copy and plans: `Sources/Config/PaywallConfig.swift`; numbers such as
   minutes per cigarette, points per goal and the free challenge limit: `ProgramConfig.swift`;
   articles: `ExploreLibrary.swift`; affirmations and tips: `Affirmations.swift`, `Tips.swift`;
   onboarding questions and answers: `Sources/Domain/Profile/`. Keep them free of health claims.
5. **Hand the rest to your AI tool.** "Read AGENTS.md and ../DESIGN-SWIFT.md. Rebrand Clearstreak for
   <your audience>: rewrite the copy in Sources/Config and Sources/Domain, keep the onboarding order,
   the paywall plan ids and the Settings rows, and finish with scripts/check.sh passing with zero warnings."

## Ship it

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) ($99 a year).
2. In Xcode select the Clearstreak target → Signing & Capabilities, choose your team.
3. In [App Store Connect](https://appstoreconnect.apple.com) create the app with the same bundle id,
   the two subscriptions and the lifetime purchase, and fill in the listing.
4. Product → Archive, then Distribute App → App Store Connect.
5. Test the paywall with a Sandbox tester, then submit. Keep the description free of health claims.

## Folder map

```
project.yml                     XcodeGen spec the .xcodeproj was generated from
Clearstreak.xcodeproj           open this
Config/                         App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  ClearstreakApp.swift          entry, SwiftData container (AppSchema.models), environment
  RootView.swift                onboarding → app, crossfaded
  Config/                       AppConfig, PaywallConfig, ProgramConfig, ExploreLibrary, Affirmations, Tips
  Domain/                       Profile (answers, avatar, reminder), Logging (moods, contexts, strategies,
                                breathing, substitutes), Progress (quit math, goals, trophies), Explore
  Data/                         SwiftData models and AppSchema
  State/                        AppModel, Appearance, Celebrations (queue), Router (every modal), SlipUndo
  Services/                     Tally, TrophyAwarder (the only trophy writer), DataStore (delete, sample),
                                ReminderScheduler, CommunityService
  Purchases/                    PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                        palette, spacing, type, motion, the shared controls (answer rows, chips,
                                face tiles, buttons, progress bar, header, footer button)
  Shared/                       Art (asset names, checked by scripts/check-art.sh)
  Features/
    Onboarding/ Paywall/ Celebrations/ Main/ Dashboard/ Flows/ Diary/ Circle/ Explore/ Profile/ Settings/
  Resources/                    Assets (icon, accent, Art/ with 67 images), Fonts (Manrope), Info.plist
scripts/check.sh                type-check every Swift file for iOS, then check-art.sh
scripts/rebrand.sh              fills in Config/App.xcconfig
```

Data: SwiftData holds check-ins, cravings, slips, memories, challenges, trophy unlocks, breathing
sessions, Circle posts, article reads and substitutes. The profile (answers, rates, quit date), avatar,
reminder, seen goals and flags are in UserDefaults through `AppModel`.

## Checks and notes

- `scripts/check.sh` passes with zero warnings (type-check of every Swift file, then `check-art.sh`
  for the 67 images). The Debug build for the simulator has no warnings from our code.
- Walked through in the iOS 26 simulator, light and dark:
  - Onboarding, both branches: "I have already quit" (date page, then "Stay a non-smoker") and
    "I don't know" (no date pages, pre-quit dashboard). Also checked: Back keeps answers, "Never"
    skips the last-challenge question, and number fields validate.
  - The paywall: buying shows the alert and then the trophy; "Continue with the free version" leads to
    the free tier, where locked items show a lock and reopen the paywall.
  - On the dashboard: metric pages, goals, the + sheet, and the craving flow (trophy, then the goal
    moment, queued). Also "I smoked" with a restart and Undo, the check-in (at most 3 chips, the
    reminder pre-prompt, the check-in trophy), and Explore (Mark as read, the first-read trophy).
  - Settings: Reset app.
  - Data survives a reinstall and a relaunch.
- Fixed during QA: the tab bar covered pinned buttons on pushed pages and the Undo bar. A counter
  restart took back points already earned. Check-in titles were unreadable in dark mode. Progress
  bars overflowed, and hidden tabs were exposed to VoiceOver.
- Not walked through in the simulator this pass: breathing session to the end, memory, motivation,
  substitutes, challenge, check-in history chart, Circle post, profile and avatar crown, largest
  Dynamic Type. They type-check and share the controls above.

Not matched to the reference, on purpose:
- "I smoked", "I write a memory" and "I get motivated" are our own designs; the reference recording
  does not show them.
- Cut: accounts and sign-in, invite friends, activation codes, group search, testimonials, expert
  chat (replaced by email), user-count claims, life expectancy, water saved, FAQ.
- The one-year page shows three figures (money, cigarettes, hours) instead of a 2 × 2 grid.
- Circle is local to the device: your posts and the rules card, no backend and no invented posts.
- Two branch rules are inferred from one recording each: "Stay a non-smoker" shows when the quit
  date is today or earlier, and the last-challenge question shows unless tries is "Never".
- Points are kept once earned: a restart resets time goals but never lowers your level.
