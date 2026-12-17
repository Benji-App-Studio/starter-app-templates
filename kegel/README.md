# Holdfast: pelvic floor training for men (native SwiftUI)

A Kegel trainer for men: a 15-step quiz that builds a personal plan, a soft paywall with a one-time
offer, a daily plan with three short sessions, a full-screen player whose ember pulse closes for each
squeeze and opens for each release (with a tap on every change), bundled articles, progress and
reminders. Native iOS only (SwiftUI, iOS 26, Swift 6, SwiftData). Everything works offline: no server,
no account, nothing uploaded.

It replicates the flow, layouts and paywall of the App Store app "Kegel Men: Men's Health" under its own
name, copy, colours and art. None of the reference app's name, logo, characters or pictures are used.
All health copy is general and modest, and the app says plainly that it is not medical advice.

## Screens

- **Onboarding, 15 steps, in the reference's order**: goals (emblem and three goals, pick any number; no
  progress bar on this first page) · age (three busts) · body type (four rows with a figure and a radio) ·
  a value page (three bronze busts of different ages) · "Heard of Kegels?" (No/Yes tiles and a note) ·
  erection trouble · daily reminder warm-up (a swinging bronze bell, sample notification, time and days,
  then the real iOS prompt; "Maybe later" under the button skips it) · finishing sooner · sleep · habits (multi-select) · stress · bladder and digestion
  (multi-select) · four short lessons · "Building your plan" (ring, percent and four ticking lines) ·
  "Your plan is ready" (before/after strength bars and an honest note). Single-answer steps move on by
  themselves after the pick is shown; back works on every question.
- **Paywall (soft, no trial)**: two plans priced per day (1 Month, 6 Months "Most popular"), a 12-week
  journey chart through Activate, Strengthen and Maintain with Today and Week 12 tags (labelled
  illustrative), what's in the plan (Kegel, Core, Breathing with art), Free vs
  Premium table, why it works, Terms / Privacy / Restore and a sticky Continue. The X sits in a pinned top bar (the page fades under
  it) and appears after 1.5 s.
- **Special offer**: closing the paywall opens it: "Limited Time Offer!", 60% off, a 15-minute min:sec
  countdown, Yearly Premium with the struck regular price, Continue, "Annual billing. Cancel anytime.",
  Terms / Privacy / Restore. The clock starts once and runs across launches; while it runs, the Plan tab
  shows a gold countdown banner in the page that reopens it.
- **Plan tab**: the week strip (today in an ember pill, dots on trained days), the offer banner while it
  runs, the level ring (level 1–6, hold time, days to the next level) and today's plan as a timeline of
  cards, each with its bronze art (a tick or a padlock on the corner):
  1. How are Kegels done? (three-page guide)
  2. Find the right muscle (a four-point self check)
  3. Knowledge check (pick, Check, then a green or red panel with the reason)
  4. Kegel sessions 1, 2 and 3 (the third optional). Each opens **Before you start**: a 1-2-3 session
     picker, the sets in the session with a rhythm glyph and length, three pointers (position, breathing,
     the right muscle) and Start training.
  5. 5 core exercises
  6. Diaphragmatic breathing

  Free: steps 1–3 and session 1 every day. Premium: sessions 2–3, core, breathing and every article.
  Locked steps open the upgrade sheet.
- **Player** (full screen, always dark): phase name and seconds inside a pulse that closes to 62% for a
  squeeze and opens for a release, a ring of 60 ticks that lights through each phase, the set and rep
  ("Long holds · 3 of 8"), a cue line, a strip of set tiles that follows the session, vibration toggle,
  pause and skip, time left and an overall bar. Haptics: firm on squeeze, light on release.
  The screen stays awake; leaving the app pauses it; closing mid-session asks first. The end screen saves
  the session and shows a bronze medal, time, reps and level.
- **Learn**: a featured article card, the rest in a two-column grid (one column at accessibility sizes),
  category chips and a Saved shelf (bookmarks stay on the phone), then six common questions.
- **Progress**: a streak card with the bronze flame, training days, level, sessions and minutes; the last
  7 days (Swift Charts); this month's calendar; history. Laid out with zeros before the first session.
- **Settings**: daily reminder (time and weekdays, with a note and a link when notifications are off in iOS),
  Exercise settings (rest between sets 5–25 s with Save, vibrations on or off), theme, subscription status, upgrade, restore, manage, Terms, Privacy, Rate, Contact, Version, Delete all
  data; in debug builds Load sample data and Reset app.

## How the program works

Everything is generated on the phone from the level (`Sources/Content/Program.swift`). The level rises
every 5 days that had at least one Kegel session, up to 6. Long holds last 2 + level seconds (3 s to 8 s).
Session 1 is quick flicks then long holds, session 2 the reverse, session 3 endurance holds. Core is five
floor moves with 15 s rests; breathing is eight slow belly breaths with a longer exhale.

## Dropped or changed for the no-API rule

- **Community** (the reference's feed of posts): dropped. It needs a server and accounts.
- **Ask** (live chat with an assistant): replaced by six bundled questions and answers in Learn.
- **Blog**: kept as eight articles bundled with the app, written for this template; nothing is fetched.
- **Profile, sign-in and sync**: dropped; Settings takes the Profile tab's place.
- **Tracking prompt (ATT) and analytics**: dropped. The reference's reminder step stays, as a local notification.
- **Reviews, user counts, press and expert quotes, the money-back badge**: dropped (we have none to show).
- **Videos**: replaced by the animated pulse player and SF Symbols for the core moves.

## Set up in five minutes

1. **Open it.** Double-click `Holdfast.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: purchases use a built-in mock.
2. **Make it yours.** Edit `Config/App.xcconfig` (name, bundle id, team, support email, links, accent), or:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#C8441B" --email you@yourapp.com
   ```
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with `$rc_monthly`,
   `$rc_six_month` and a custom `yearly_offer` package (the special offer). Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public key.
4. **Change the words.** Quiz, lessons and loader lines: `Sources/Config/OnboardingConfig.swift`. Plans,
   prices and paywall copy: `PaywallConfig.swift` and `OfferConfig.swift`. Articles, questions and the
   quiz: `Sources/Content/`.

## Design

A forge at night: the app starts dark (Settings › Theme offers Light and System). Near-black page `#0B0D10` (light: warm stone `#F4F1EC`), charcoal cards, ember accent
`#FF6A2B` (light `#C8441B`), steel blue for release, green for done, gold for premium. SF Pro with rounded
digits for timers and numbers; all Dynamic Type, with dense rows capped where they would break. Art sits on
a fixed dark plinth so the bronze reads the same in light and dark. One motion family (`.smooth`, no
overshoot, 150–350 ms); Reduce Motion turns movement into fades and stops loops. The motion and haptic
inventory is in `Theme/Motion.swift` and the notes alongside this template.

## Assets

31 images, all made with Sume (`google/nano-banana-2.1`, 1K): a bronze-statue character sheet used as the
reference for every other image, the app icon, the goal emblem, three age busts, four body types, the
value and lesson pictures, before/after, the offer background, the Kegel/Core/Breathing tiles and four
article covers ($1.00); then a curated pass added three busts of different ages and five small objects
with the background cut out (stopwatch, book, bell, medal, flame) for $0.34. Total $1.34. Stored as JPEG in `Sources/Resources/Assets.xcassets/Art/` (about 2.4 MB).

## Folder map

```
project.yml               XcodeGen spec
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  HoldfastApp.swift       app entry, model container, notification presenter
  RootView.swift          onboarding → paywall and offer → app; the upgrade sheet
  MainView.swift          tabs: Plan, Learn, Progress, Settings
  Config/                 onboarding, paywall, offer, notification copy
  Content/                program, routines and phases, plan steps, articles, questions, quiz
  State/                  AppModel, reminder, tabs, paywall entry, appearance
  Data/                   SwiftData models (SessionRecord, StepCompletion), stats, sample data, reset
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, buttons, cards, art plate
  Features/               Onboarding, Paywall, Plan, Player, Learn, Progress, Settings, Notifications, Shared
  Resources/              Assets, Info.plist
scripts/check.sh          type-check every Swift file for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app with 0 warnings.
- Reminders and haptics need a real iPhone to feel and receive; the simulator shows the flow only.
