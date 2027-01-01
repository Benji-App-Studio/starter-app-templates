# Clearstreak

A native iPhone app for quitting smoking. It counts the time since your last cigarette and turns it
into money saved, cigarettes not smoked and time given back; nine goal timelines and twelve trophies
mark the way; a + button logs cravings (with what you did instead), slips, memories, breathing
sessions and substitutes; a daily check-in records how you feel and how confident you are. Diary,
a private Circle for your own posts, and Explore articles round it out. Everything stays on the
device. SwiftUI, iOS 26, Swift 6, SwiftData, RevenueCat. No health or medical claims anywhere in the
copy.

## Why this niche

People paying to stop something convert on emotion and pay yearly or lifetime up front. Apps in this
category often charge around $9.99 a month or $30–40 a year, and a one-person app can match them
because the whole product is a counter, a craving screen and a milestone list. The template is written
for smoking (cigarettes, packs, pack price) and avoids medical content, which keeps App Store review
simple.

The template ships with a soft paywall: quarterly ($14.99), yearly with a 3-day trial ($29.99,
selected) and lifetime ($49.99), with "Continue with the free version" under the button.

## Features

- **Onboarding (up to 28 pages)**: one sky behind all of it, which clears as you go; a welcome over the hills; three chat pages with
  Nimbus the cloud and Pip the star; name, identity, birth year, main reason, fears (multi-select)
  and one reassurance card per fear; when you quit (Now / Soon / Already / I don't know) with the
  date page; "Stay a non-smoker" only when the date has passed; age you started, past tries and, if
  you tried before, what made it hard; a "space that's yours" page; cigarettes a day, per pack, pack
  price and currency (your region's to start with; number pages offer quick picks); the theme picker
  (Light / Dark / Automatic); "Keep your
  progress on this iPhone"; what one year without smoking gives back; the "A fresh start" trophy; a
  2.4 s loader; the paywall. Back pops the pages you visited, never index − 1.
- **Soft paywall**: Premium benefits, quarterly, yearly with a 3-day trial (selected) and lifetime
  "No subscription", "Try free & Subscribe", Restore, Terms, Privacy, "Continue with the free
  version". A purchase shows "Congratulations! You are a Premium member!" and the "The winning
  trial" trophy. Locked items in the app show a lock and bring the paywall back.
- **Progress tab**: a living scene on top: the sun stands where it is at this hour, the haze lifts with
  each smoke-free day, and Nimbus walks and says a new line when tapped. On it "Smoke-free for" with
  the days large and the running clock under them (or "Your quit day" with a countdown or "Set my quit
  date" before you quit), the avatar with its level (opens the profile) and Settings. On the sheet
  below: the next goal as a trail your avatar walks; "I feel like smoking"; the daily check-in with this
  week's faces; money, cigarettes and time, each opening a page with per day / week / month / year
  forecasts; nine goal categories with their timelines; trophies; challenges; daily statistics (six
  check-ins unlock the history) and today's tip; Undo for 8 s (20 s with VoiceOver) after a slip
  restarts the counter.
- **+ sheet**: "I feel like smoking" and six tiles: I overcame a craving, I smoked, I write a memory,
  I breathe, I get motivated, I configure my substitutes.
- **Craving flow**: strength slider and eight mood faces, thirteen contexts, six alternatives (let it
  go, get motivated, breathe, drink water, smoke with awareness, smoke), then "Awesome!" with
  encouragement and how strong it is now. Overcoming one wins "Motivated and strong"; choosing
  "breathe" opens the breathing exercises.
- **Breathing**: Calm (free), Energy, Heal and Focus (Premium); each with its length, benefits and
  steps; a guided two-minute session: Pip rides a line that rises and falls with the breath, the sun
  comes up and goes down with it, and the sky clears towards the end. It waits while the app is in the
  background. Then "Well done!" and the "First breath" trophy.
- **Daily check-in**: six emotions in a ring or "I'm feeling indifferent today"; up to three finer
  words (the rest disable at three); because (text or a suggestion); confidence as weather or "I
  prefer not to answer today"; a summary. The first one wins "Checked in" and offers a daily
  reminder (the app's own pre-prompt before the system one; yes wins "Stay alert").
- **Challenges**: budget or date, name, amount or day, icon, effort, confidence, why, first step, a
  review card and "Save my challenge"; progress on the dashboard, where a tap opens it to change it.
  One is free.
- **Diary**: every check-in, craving, slip, memory, challenge, trophy, breathing session and post on
  one timeline, grouped by day and ending with your first day. Chips with counts narrow it to one
  kind of entry; a card opens the entry in full (every value logged, the note, and a line on what it
  means) and can delete it. Until something is written, a card shows how to start.
- **Circle**: house rules, your own posts with categories, likes and delete, "Create a post" (wins
  "Share your experience"), and "Ask us a question" by email. No accounts and no strangers.
- **Explore**: four sections of three illustrated articles (the first of each is free), topic pages,
  articles with "Mark as read" ("First read", then "Curious explorer" at five).
- **Profile and avatar**: name, level and points, "On my way since", my compass (main reason and your
  own sentence); six characters, seven backgrounds, five accessories (the crown wins "Royalty"; party
  hat, bow tie and headphones are Premium).
- **Settings**: old habits (quit date, cigarettes a day, per pack, pack price, currency), the daily
  reminder and its time, theme, subscription (status, Get Premium, Restore, Manage), about (Terms,
  Privacy, Rate, Contact, Version), Delete my data, and in debug builds Load sample data and Reset app.

## Screens

| Screen | What is on it |
|---|---|
| Onboarding | Morning sky; an edge-to-edge progress bar and a quiet Back on quiz pages; Nimbus asks each question in a tailed bubble; outlined answer rows and chips (bold accent text when picked), centred accent fields, native wheels docked where the keyboard would be (quit date, currency); chat pages with name-tagged bubbles over the characters on the hill; a compact centred Continue pill |
| Paywall | Hero art, accent headline with a short rule, ticked benefits, three plan cards with a round check, Restore, Terms - Privacy; pinned below: the button, the billing line with the price after the trial, the free version |
| Progress | The sky scene with the counter, Nimbus and his line; on the sheet: next goal trail, "I feel like smoking", check-in and week, three figures, 3 × 3 goal grid, challenges, statistics and tip |
| Progress, before quitting | "Your quit day" countdown or "Set my quit date"; figures at 0 with "These start counting on your quit day" |
| Metric page | The figure set large, how it's worked out, four forecast rows (or Change my quit date) |
| Check-in history | Week / Month / Year; how often each emotion came up, with its face; confidence as weather over time |
| Goal category | Title in the category colour, "n / total", a timeline of goals with percentages |
| Trophies | "n / 12", a note, two columns of badges with dates; locked ones grey with how to win them |
| + sheet | Close, "I feel like smoking", six coloured tiles |
| Craving, check-in, challenge, substitutes | Back/Close, an accent title, the page's control, a compact pill in the flow's colour (mint, sun, coral) near the bottom |
| Breathing session | Breathe in / Hold / Breathe out with the seconds, Nimbus in the lotus seat, Pip on the breath line, time left |
| Trophy / goal moment | One page for all that one action won: clouds part, the trophy comes up like the sun, then its words, the goals reached and the points; Share, Continue |
| Diary | Filter chips, day headings, a rail of entry cards (face, note, craving strength, tags) |
| Diary entry | Type and date, face and title, the logged values in rows, the note, a closing line |
| Circle | Rules card, Create a post, category chips, posts (or "No posts yet"), Ask us a question |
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
  challenges, mint `#1E9E74` for cravings and breathing, lilac `#7B5CD6`. Dark mode is a night of its own:
  stars, a moon in place of the sun, dark hills.
- **Type**: Manrope Bold for figures, titles and buttons, Manrope Medium for labels, SF for body. All
  sizes scale with Dynamic Type; changing numbers use monospaced digits.
- **Surfaces**: white rounded cards (22 pt) with one soft shadow, 16 pt from the screen edge and 16 pt
  inside; tiles in a grid are always equal in height (`EvenGrid`); selected controls get a 2 pt accent
  outline and a wash; symbols stand in round tinted wells (`IconWell`); locks are a small badge.
- **Art**: 70 illustrations made for this template: Nimbus, Pip, six avatar characters, four
  accessories, twelve trophies, twelve emotion faces, five weather states, four substitutes, ten
  Explore scenes, the paywall hero and the campfire. The sky, sun, moon, stars, clouds and hills are drawn
  in code (`Theme/Sky`), so they move and follow the time of day.
- **Motion**: everything moves like the sky, nothing swells or bounces. A page turn is wind: each part of
  the old page is carried off and each part of the new one comes in a moment after the other, while
  the header and the button stand still. A flow rides up on a crest of clouds and sinks again. When the
  whole app changes (into the app, theme, delete, reset) two cloud banks close and part. Tabs
  slide past each other; the avatar walks its trail; a trophy rises like the sun; a deleted row is blown
  away. With Reduce Motion every one of these is a short fade. Haptics follow state changes
  (selection, success, a warning when the counter restarts).

## Set up in five minutes

1. **Open it.** Double-click `Clearstreak.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. No key is needed: the paywall uses a built-in mock purchase, and "Reset app" in Settings
   (debug builds) brings it back to the first launch.
2. **Make it yours.** Open `Config/App.xcconfig`, the only setup file: name, bundle id, version, Apple
   team id, support email (also used by "Ask us a question"), Terms and Privacy links, light and dark accent. Or run:
   ```bash
   scripts/rebrand.sh --name "Clearair" --bundle com.you.clearair --accent "#2F5BD3" --accent-dark "#8EA8FF" --email you@clearair.app
   ```
   Then replace `Sources/Resources/Assets.xcassets/AppIcon.appiconset/icon.png` (1024 × 1024).
3. **Connect your accounts.** Follow [SETUP.md](SETUP.md): it uses Superwall for the paywall.
   Only if you prefer RevenueCat: create the `pro` entitlement and a default offering with `$rc_three_month`,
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

## Connect your own accounts

[SETUP.md](SETUP.md) takes you and your AI coding tool from the practice paywall to your own app, step by step: App Store Connect products,
the same paywall made real in Superwall, your own Supabase database, and Mixpanel events for the onboarding and the main actions.

- [`setup/superwall-prompt.md`](setup/superwall-prompt.md) builds this app's paywall in the Superwall editor
- [`setup/supabase.sql`](setup/supabase.sql) makes this app's tables
- [`setup/paywall/`](setup/paywall) has pictures of the paywall to compare with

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
  RootView.swift                onboarding → app, behind the cloud curtain
  Config/                       AppConfig, PaywallConfig, ProgramConfig, ExploreLibrary, Affirmations, Tips
  Domain/                       Profile (answers, avatar, reminder), Logging (moods, contexts, strategies,
                                breathing, substitutes), Progress (quit math, goals, trophies), Explore
  Data/                         SwiftData models and AppSchema
  State/                        AppModel, Appearance, Celebrations (queue) and Moment, Router and MainSheet (every
                                flow), CloudCurtain (whole-app changes), SlipUndo
  Services/                     Tally, TrophyAwarder (the only trophy writer), DataStore (delete, sample),
                                ReminderScheduler, CommunityService
  Purchases/                    PurchaseService, mock, RevenueCat, PurchaseStore
  Theme/                        palette, spacing, type, motion, the shared controls (answer rows, chips,
                                face tiles, buttons, progress bar, header, footer button);
                                Sky/ (the drawn sky and clouds), Wind/ (page turns, covers, deleted rows)
  Shared/                       Art (asset names, checked by scripts/check-art.sh)
  Features/
    Onboarding/ Paywall/ Celebrations/ Main/ Dashboard/ Flows/ Diary/ Circle/ Explore/ Profile/ Settings/
  Resources/                    Assets (icon, accent, Art/ with 70 images), Fonts (Manrope), Info.plist
scripts/check.sh                type-check every Swift file for iOS, then check-art.sh
scripts/rebrand.sh              fills in Config/App.xcconfig
```

Data: SwiftData holds check-ins, cravings, slips, memories, challenges, trophy unlocks, breathing
sessions, Circle posts, article reads and substitutes. The profile (answers, rates, quit date), avatar,
reminder, seen goals and flags are in UserDefaults through `AppModel`.

## Checks and notes

- `scripts/check.sh` passes with zero warnings (type-check of every Swift file, then `check-art.sh`
  for the 70 images). The Debug build for the simulator has no warnings from our code.
- Walked through in the iOS 27 simulator:
  - Onboarding with "I have already quit" and with "I don't know", the paywall (close, restore with nothing
    to restore, purchase), the free version with its locks, delete my data and reset.
  - Every flow to its end: craving, slip with Undo, memory, all of a breathing session with a trip to the
    background, substitutes, both kinds of challenge, check-in with the reminder question (allowed and refused),
    a post.
  - Progress with a past, a future and no quit date; metric, goal and trophy pages; the check-in history;
    the Diary with a deleted entry; articles; profile, avatar and Settings.
  - The main pages in light and dark, at the largest text, with Reduce Motion, and on an iPhone SE.
- Not tried: a real iPhone, VoiceOver, a real purchase through RevenueCat, the reminder arriving, and the app
  staying open over midnight or into a new week.

How it behaves, on purpose:

- Not included: accounts and sign-in, inviting friends, testimonials, expert chat (there is an email
  link instead), user-count claims, life expectancy and an FAQ.
- The one-year page shows three figures: money, cigarettes and hours.
- Circle is local to the device: your posts and the rules card, no backend and no invented posts.
- "Stay a non-smoker" shows when the quit date is today or earlier, and the last-challenge question
  shows unless tries is "Never".
- Points are kept once earned: a restart resets time goals but never lowers your level.
