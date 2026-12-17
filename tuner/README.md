# Tonic: tuner, lessons and chord tools (native SwiftUI)

A chromatic tuner with a live needle for 7 instruments and 26 tunings. It also has six guitar courses
that listen while you play, a metronome, a chord library drawn as diagrams, and a chord memory game,
plus a soft paywall with a free trial. Native iOS only (SwiftUI, iOS 26, Swift 6, SwiftData).
Everything works offline: pitch detection runs on the phone, nothing is uploaded, and there is no
account.

It replicates the flow, layouts and paywall of the App Store app "Tuner Pro: Guitar Tuner & Tab" under
its own name, copy, colours and art. None of the reference app's name, logo or pictures are used.

## Screens

- **Onboarding, in the reference's order.** Four feature slides, then three steps:
  - The slides: tune anywhere (hero art), change tunings and instruments, learn with lessons, and memorize chords.
  - "Which instrument do you play?": a grid of 7 headstocks.
  - Microphone access, with the real iOS prompt.
  - The paywall.
- **Paywall (soft, trial).**
  - An intro page with a phone mockup of the tuner.
  - "Set a reminder before your free trial ends", which shows the notification prompt.
  - "How does your free trial work?": a timeline for today, the reminder day and the day billing starts.
  - The plans: a "Free trial enabled" switch picks Weekly ($6.99 a week after a 3-day trial) or Yearly ($29.99, "Best value"). "Due today" updates with the switch.
  - Terms, Privacy and Restore.
  - The X opens the app. Locked content reopens the plans as a sheet.
- **Tuner.**
  - Instrument and tuning header; Pro tunings open the plans.
  - AUTO string detection.
  - A needle dial from −50 to +50 cents with the note name. It turns green within ±4 cents, says "Hold it…" while the string settles, then "In tune"; otherwise it says "Tune up" or "Tune down" with the cents.
  - The instrument's headstock, with one button per string. A tuned string keeps a green ring.
  - "All strings in tune" banner.
  - A haptic when a string reaches tune.
  - It listens only while the tab is on screen.
- **Learn.**
  - A streak flame, the current course as a hero card with progress and Start or Resume, and "Next steps" for the other courses.
  - Courses hold 4 to 8 lessons in chapters (33 in all). A lesson is a series of cards: a note on tab staff or a chord diagram, "Hear it" (synthesized pluck), and a listener that ticks the card when it hears the right pitch ("I played it" works without a mic).
  - The end screen shows 1–3 stars, the success and perfect rates, and the max streak. After it:
    - the streak flow: the day lights up on the week
    - a daily-goal picker
- **Tools.**
  - **Metronome**: 30–260 BPM, ±, slider, tap tempo, time signature and subdivision menus, accent on beat one, volume, beat lights and a haptic per beat.
  - **Chord library**: 84 chords as diagrams. There are 12 roots and 7 qualities, with an optional finger-number view, and each chord can be played.
  - **Chord memory game**: 9 sets of 4 chords, 5 levels each (Learn 1–3, Practice 1–2 with 6 s or 5 s per question). Learn levels show each chord first. Each level gives up to 3 stars. Levels unlock in order. The game also has a pause menu (Continue, Restart, Quit).
- **Settings.**
  - Reference A4 (432–446 Hz), left-hand mode, haptics and microphone access.
  - Daily practice reminder and streak goal.
  - Subscription status, upgrade, restore and manage.
  - Terms, Privacy, Rate, Contact and Version.
  - Delete all data.
  - In debug builds: Load sample data and Reset app.

**Free and Pro.** Free covers:
- the standard tuning of every instrument
- Course 1
- chord set 1
- the metronome and the chord library

Pro adds every alternate tuning, Courses 2–6 and sets 2–9.

## How it hears

`Audio/MicrophoneInput` taps `AVAudioEngine` (play-and-record, measurement mode). `PitchDetector` runs YIN
with vDSP on a rolling window. `TunerEngine` maps the frequency to the nearest string (AUTO) or to the
chosen one, smooths the cents, and counts a string as tuned after it holds within ±4 cents. The
reference pitch in Settings moves every target. Debug builds add a test-tone switch under the headstock:
tapping a string plucks a synthetic note that glides into tune, so the dial can be checked in the
Simulator.

## Dropped or changed for the no-API rule

- **Chords AI / "analyze a song"** (the reference uploads a song and returns its chords): dropped. It
  needs a server and an AI service.
- **Tabs and songs catalogue, sign-in and sync**: dropped. The lessons are bundled with the app (six
  courses written for this template), and progress stays on the phone.
- **Tracking prompt (ATT), analytics and the cross-promoted "app bundle" offer**: dropped.
- **Lesson audio**: the reference streams recordings. Here every note and chord is synthesized on the
  phone (Karplus-Strong), and the lesson listens with the same pitch detector as the tuner.

## Set up in five minutes

1. **Open it.** Double-click `Tonic.xcodeproj` (Xcode 26 or later), pick an iPhone simulator, press Run.
   Xcode fetches RevenueCat the first time. No key is needed: purchases use a built-in mock. The
   Simulator has no instrument, so turn on the debug test tone on the Tuner tab.
2. **Make it yours.** Edit `Config/App.xcconfig` (name, bundle id, team, support email, links, accent), or:
   ```bash
   scripts/rebrand.sh --name "Your App" --bundle com.you.yourapp --accent "#2EE6FF" --email you@yourapp.com
   ```
3. **Connect RevenueCat.** Create the `pro` entitlement and a default offering with `$rc_weekly` (with a
   3-day free trial) and `$rc_annual`. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`
   (git-ignored) and paste your public key.
4. **Change the words and content.**
   - Slides and the instrument step: `Sources/Config/OnboardingConfig.swift`.
   - Paywall copy and plans: `PaywallConfig.swift`.
   - Instruments and tunings: `Sources/Content/InstrumentLibrary.swift`.
   - Courses: `CourseLibrary.swift`.
   - Chords and game sets: `ChordLibrary.swift` and `ChordSet.swift`.

## Design

A stage after hours: a near-black page `#07080C`, dark cards `#12141C`, and a neon cyan accent `#2EE6FF`.
The other colours:
- green `#4DFFA6` for in tune and right
- red `#FF4D6D` for off and wrong
- violet `#9B5CFF` for Learn levels and the chord tools
- ember `#FF8A3D` for Practice levels
- magenta for the downbeat
- gold for stars

Accents glow softly, like the reference. The app is dark only (`.preferredColorScheme(.dark)` and a dark
launch colour).

Type is SF Pro, with rounded heavy digits for the note name, and all of it is Dynamic Type. At
accessibility sizes the tuner header, the tool cards and the Reference A4 row stack instead of
squeezing.

There is one motion family: `.smooth`, with no overshoot, 120–350 ms. Reduce Motion turns movement into
fades and stops the loops. Haptics are tied to state. The motion and haptic inventory is in
`Theme/Motion.swift` and in the notes alongside this template.

## Assets

24 images, all made with Sume (`google/nano-banana-3`, $0.04 each), $1.14 in total:
- the app icon
- the onboarding hero (an acoustic guitar by a rainy window)
- six course covers
- seven headstocks (guitar 6, 7 and 12, bass 4 and 5, ukulele, violin)
- nine glossy 3D icons, cut out with Sume background removal ($0.02 each): microphone (onboarding),
  bell (trial reminder), flame (streak), trophy (lesson result), metronome, chord grid and eye
  (Tools), crown (Settings), pick (the tuner's first-run card)

Each is generic and unbranded. The dial, diagrams, staff and other slide art are drawn in SwiftUI.
Stored in `Sources/Resources/Assets.xcassets` (about 7.9 MB).

## Folder map

```
project.yml               XcodeGen spec
Config/                   App.xcconfig (the one setup file), Secrets.example.xcconfig
Sources/
  TonicApp.swift          app entry, model container, notification presenter
  RootView.swift          onboarding → paywall → app, crossfaded; the plans sheet
  Audio/                  mic input, YIN pitch detector, pitch maths, metronome engine and clock,
                          chord player (Karplus-Strong), debug test tone
  Config/                 onboarding, paywall, plans, notification copy
  Content/                instruments and tunings, courses and lessons, chords, chord sets, levels
  State/                  AppModel (instrument, tuning, A4, streak goal, entitlement)
  Data/                   SwiftData models (LessonCompletion, GameResult), progress, scoring
  Purchases/              PurchaseService protocol, mock, RevenueCat, PurchaseStore
  Theme/                  colours, spacing, type, motion, buttons, cards, glow
  Features/               Onboarding, Paywall, Tuner, Learn, Tools, Game, Settings, Main, Shared
  Resources/              Assets, Info.plist
scripts/check.sh          type-check every Swift file for iOS, no simulator
scripts/rebrand.sh        fills in Config/App.xcconfig from the command line
```

## Checks and notes

- `scripts/check.sh` type-checks the whole app with 0 warnings.
- Pitch detection, the metronome's timing and haptics should be checked on a real iPhone with an
  instrument. The Simulator covers the flow through the debug test tone.
