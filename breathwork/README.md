# Ebbly

A native SwiftUI breathing app. Pick a goal (sleep, stress, mood, energy, health) and Home hands you a
daily breath with one big Start, routines and exercises for that goal. The player is a glowing orb that
grows as you breathe in, holds, and shrinks as you breathe out, with soft audio cues, a spoken cue if you
want one, and haptics on every phase. Explore is the whole library by feeling. Progress keeps your streak,
breaths, minutes, a month calendar and your Breath Score, which comes from a one-breath "lung test" you
take in onboarding and can retake any time. iOS 26, Swift 6, SwiftData, light and dark.

The flow follows a top breathing app screen by screen (14-step onboarding with a breath-hold test, a hard
paywall with a free trial, four tabs). The name, the dusk-gradient palette, the copy and every picture are
Ebbly's own: the art is original Sume illustration (six category paintings, the orb, an unwind scene, twelve
small glass icons cut out with no background, and the app icon).

## Fully offline

- **Exercises** are data in `Sources/Catalog/` (12 exercises, 4 routines). Nothing is streamed.
- **Audio cues** ship in the app. They are synthesized by `scripts/make-audio.py` (Python standard library
  plus `afconvert`): soft inhale and exhale chimes, a hold chime, a finish bell, a tick and two soft soundscape
  loops. The spoken cue ("Breathe in", "Hold", "Breathe out") uses the on-device `AVSpeechSynthesizer`.
- **Reminders** are local notifications, one per reminder, repeating on the weekdays you pick.
- **Apple Health** is optional and off by default. Turning it on in Profile asks for permission then, and
  only then; each finished session is saved as mindful minutes. If access is denied, the switch turns
  back off with a short note. Nothing is read from Health.

There is no account, no sign-in and no backend. RevenueCat is the only network call (the subscription), and
it falls back to a built-in mock purchase when no key is set.

**Left out because they need a server, an account or a third-party service:** the account step (sign up
with Apple, Google or email, which the reference shows right after the paywall) is removed outright and
nothing replaces it. Also left out: instructor-led classes (replaced by four local routines built from the
exercises), named coach voices (replaced by the on-device spoken cue), sharing a session, a profile photo,
the App Tracking Transparency prompt (replaced by a local "How do you feel right now?" check-in at the same
step), live subscriber counts, testimonials and press logos on the paywall (replaced by plain facts about
what is inside).

## Features

- **Onboarding** (14 steps, one screen with a fixed header and button): welcome, four short statements,
  how you feel right now, your goals, an illustrative chart of slower breathing (labelled as not your data),
  the breath test (breathe in for 3 s, then press and hold while you breathe out slowly), your Breath Score
  with confetti and Try again, the time of day you want to breathe (a press-and-hold "high five" to
  commit), a reminder warm-up with a sample notification, "Building your plan" from your own answers, and
  the plan with your first exercise and daily minutes.
- **Paywall** (hard): orb art, three benefits with glass icons, facts about what is inside, yearly with a 7-day free trial
  and monthly as stacked rows, the trial terms, and Restore, Terms and Privacy under the pinned button. No close button.
- **Home**: streak, this week, a dusk panel with the quote of the day and the white Start between the
  haptics switch and the sound sheet, a length picker, routines, four
  exercises for your goals, and a way in by feeling. Bell opens reminders, heart opens favorites.
- **Player**: intro with the pattern and a length picker, then the orb, phase label and countdown, routine
  segment names, time left, pause, stop, and a sheet for background colour, soundscape, breath tone,
  haptics and the spoken cue. A summary shows breaths inside the bloom, streak and sessions. Sessions of 30 s or more count.
- **Explore**: search, filter chips by feeling, every exercise as a painted tile, routines.
- **Progress**: streak, breaths and minutes, the Breath Score inside the bloom with change since your first test and a
  retake, mindful minutes this week, a month calendar, recent sessions, and an empty state that starts a
  1-minute breath.
- **Profile**: goals, breathing time, daily minutes, reminders (add, edit, days, which exercise, swipe to
  delete), favorites, sound and feel, Apple Health, theme, subscription (status, restore, manage), terms,
  privacy, rate, contact, version, delete all data. Debug builds add Load sample data and Reset app.

## Sample data

Open Profile and choose **Load sample data** in a debug build: three weeks of sessions, three Breath
Scores, two reminders and a few favorites.

## Set up

1. Open `Ebbly.xcodeproj` (Xcode 26 or later), pick an iPhone simulator and press Run. No key is needed.
2. Edit `Config/App.xcconfig` for the name, bundle id, team, email, links and accent, or run
   `scripts/rebrand.sh`.
3. In RevenueCat create the `pro` entitlement and an offering with `$rc_monthly` and `$rc_annual`, then
   put your public key in `Config/Secrets.xcconfig` (copy the example file).
4. HealthKit is on in Signing & Capabilities for mindful minutes. Remove the capability and the Apple
   Health section in Profile if you don't want it.
5. Paywall words and plans live in `Sources/Config/PaywallConfig.swift`; exercises and routines in
   `Sources/Catalog/Catalog.swift`. To change the cues, edit and run `scripts/make-audio.py`.

## Folder map

```
Sources/
  Catalog/      exercises, routines, categories, goals, quotes
  Session/      the breathing timeline, the player model and audio
  Config/       paywall, plans, links
  Data/         SwiftData models (sessions, Breath Scores, reminders), stats, sample data
  Services/     local reminders, Apple Health mindful minutes
  Features/     Onboarding, Paywall, Home, Explore, Progress, Profile, Session, Shared
  Purchases/    RevenueCat and the mock purchase
  State/        AppModel (routing), Profile (answers and settings)
  Theme/        colours, gradients, spacing, type, motion and shared controls
scripts/
  check.sh, rebrand.sh, make-audio.py
```
