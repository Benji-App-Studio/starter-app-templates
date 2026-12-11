# Hushday: a migraine and headache diary (native SwiftUI)

A headache diary: log an attack in quick steps (time, pain, where it hurts on a drawn head, symptoms,
possible triggers, medication and what helped, notes), see every record on a calendar or a list, read
charts drawn from your own entries, and make a PDF report for your doctor on the phone. Local reminders
nudge you to finish open records and ask how a medication went. Native iOS only (SwiftUI, iOS 26,
Swift 6, SwiftData). Everything works offline: no server, no account, nothing uploaded.

It replicates the flow, layouts and paywall type of the App Store app "Migraine Buddy" under its own name,
copy, colours and art. None of the reference app's name, logo, characters or pictures are used.
Hushday is a personal diary, not a diagnosis: it never suggests a treatment or a dose, the charts are
plain counts of what was logged, and the app, the report and Discover all say so.

## Screens

- **Onboarding, 5 steps, in the reference's order**: welcome (art and "Get started"; no sign-up) ·
  notifications warm-up (what the reminders do, then the real iOS prompt; "Not now" skips it) · region
  (North America, Europe, Japan, Other; it only changes medication names, such as acetaminophen or
  paracetamol) with Terms, Privacy and age consents · goals (pick up to two) · "Your diary stays on this
  iPhone" (privacy and the not-a-diagnosis note).
- **Paywall (soft, free trial)**: hero art, a feature carousel, three plans (Monthly, Annual "Save 60%",
  Annual with 7 days free), trial wording on the button, Terms / Privacy / Restore. The X fades in after
  1.5 s. Buying shows a "Welcome to Plus" moment. Plus unlocks the pattern charts and two programs.
- **Tabs**: Home · Discover · the bolt (log) · Records · Reports, on a floating glass bar.
- **Log an attack**: one step per screen with a step count, Skip, Back and Review.
  1. Time: started now / earlier, still going or ended (quick picks or a picker), with checks.
  2. Pain 0–10: a column of coloured rows and a face that changes with the level.
  3. Where it hurts: a drawn head, front and back, 14 tappable areas.
  4. Symptoms, 5. Possible triggers: tile grids, "None" / "No idea" tiles, add your own.
  6. Medication: generic names; tapping one opens the amount (in halves) and the time taken.
  7. What helped: other things tried, and a "didn't help / somewhat / helped" rating for each.
  8. Notes.

  A summary card per step follows; tap one to change it. An unfinished new record can be saved for later.
  The menu has Copy from last record, Add an item, Arrange and hide items, Stop asking this step and
  Choose what you track.
- **Home**: the top card shows an attack in progress (a live timer, Update, It's over), a record to
  finish, time since the last attack, or how to log the first one; two "To know you better" questions;
  this month in numbers with the last 14 days as dots; a "Your first steps" checklist with a percentage;
  Adjust home screen. The menu button opens Profile, the bell Reminders.
- **Discover**: Programs (four short series, two of them Plus, with lessons marked as read) and Insights
  (six articles). Lessons end in a button into the app.
- **Records**: Calendar (each day coloured by its highest pain, a legend, the picked day's records, or
  log one for that day) and Attacks (newest first, by month). Share opens the doctor report.
- **Doctor report**: choose 30 days, 90 days, All or Custom, include notes or not, and a name. Page one
  has the headline numbers, attacks per week, medication days per week, the most logged triggers,
  symptoms, medication, what was marked helpful and where it hurt; the next pages list every record.
  Drawn with ImageRenderer into a PDF, previewed with PDFKit and shared with the share sheet.
- **Reports**: 30 days / 90 days / All. Free: attacks, attack days, medication days and average pain,
  attacks per week and medication days per week (Swift Charts). Plus: possible triggers, symptoms, what
  you marked as helpful, time of day, weekday and where it hurt.
- **Profile**: name, Plus status, Try Plus, Restore, Manage subscription, Report for your doctor,
  Recording screens, the four lists, region, Reminders, theme, Terms, Privacy, Rate, Contact, Version,
  Delete all data; in debug builds Load sample data, Fast reminders and Reset app.
- **Reminders** (all local): a daily diary reminder at a chosen time; a medication follow-up two hours
  after each dose ("How did it work?"); "Still going?" every four hours, three times, while a record is
  open. Tapping one opens that record.

## Dropped or changed for the no-API rule

- **Weather and barometric pressure feed**: dropped. "Weather change" stays as a trigger you log yourself.
- **Community chats and the "what others said" percentages**: dropped.
- **Account, sign-up, login and sync**: dropped; the welcome screen just starts.
- **Research data sharing** (onboarding step 5): replaced by a privacy page.
- **Any AI features** (assistant, predictions): dropped. Reports only count what you logged.
- **Sleep and health-event tabs in Records, HealthKit**: left out; this template keeps to attacks.
- **Report by web link or the app's email**: replaced by a PDF made on the phone and the share sheet.
- **Articles and programs**: written for this template and bundled; nothing is fetched.

## Set up in five minutes

1. **Open it.** Double-click `Hushday.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press
   Run. Xcode fetches RevenueCat the first time. No key is needed: purchases use a built-in mock.
2. **Make it yours.** Edit `Config/App.xcconfig` (name, bundle id, team, support email, links, accent), or:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#22766A" --email you@yourapp.com
   ```
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with `$rc_monthly`,
   `$rc_annual` and a custom `annual_trial` package (the annual plan with the 7-day trial). Copy
   `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` (git-ignored) and paste your public key.
4. **Change the words.** Plans and paywall copy: `Sources/Config/PaywallConfig.swift`. Built-in lists
   (symptoms, triggers, medication by region, reliefs): `Sources/Data/ItemCatalog.swift`. Articles and
   programs: `Sources/Data/Library/Library.swift`. Reminder wording: `Features/Notifications/Reminders.swift`.

## Sample data

In a debug build, Profile › Development › Load sample data adds 13 records over the last ten weeks,
with triggers, medication and ratings, so every chart, the calendar and the report have something to
show. Fast reminders turns the two-hour follow-up into one minute so it can be watched.

## Design

Calm dusk: the app starts dark (Profile › Theme offers Light and System). Deep teal page `#0E1B1A`
(light: warm paper `#F6F1EA`), teal accent `#6FCDB9` (light `#22766A`), apricot `#F2A07B` for an attack
in progress and for Plus. Pain runs from green to red on one hue ramp and is always shown with its number
too. SF Rounded throughout; all Dynamic Type, with dense rows capped where they would break. A small
flat-illustrated character, made from one character sheet, appears on onboarding, the paywall, Home and
empty states. One motion family (`.smooth`, no overshoot); Reduce Motion turns movement into fades and
stops the carousel. The PDF is always light.

## Assets

20 images made with Sume (`google/nano-banana-pro`, 2K): one character sheet used as the reference for
every other picture, the app icon, two spot illustrations, six poses, six article covers and four program
pictures, plus background removal (`sume/rmbg-1.0`) on eight of them. Total about $2.76. Stored as
trimmed PNG at @2x/@3x in `Sources/Resources/Assets.xcassets` (about 11 MB).

## Folder map

```
project.yml               XcodeGen spec
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  HushdayApp.swift        app entry, model container, notification presenter
  RootView.swift          onboarding → paywall → app; the upgrade sheet and Plus welcome
  MainView.swift          tabs and the floating bar with the log button
  Config/                 app config, paywall copy and plans, notification copy
  State/                  AppModel, reminders, tabs, steps, region, goals, appearance
  Data/                   SwiftData models (Attack, DiaryItem), catalog, stats, sample data, Library/
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, buttons, cards, art plate
  Features/               Onboarding, Paywall, Log, Home, Discover, Records, Report (PDF), Reports,
                          Profile, Settings, Notifications, Shared
  Resources/              Assets, Info.plist
scripts/check.sh          type-check every Swift file for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app with 0 warnings.
- Reminders and haptics need a real iPhone to feel and receive; the simulator shows the flow only.
