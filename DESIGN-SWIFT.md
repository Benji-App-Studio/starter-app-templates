# Native SwiftUI templates: the design bar

The React Native versions failed for one reason: under ten palettes they were one app. Same onboarding
(top bar, illustration, radio rows, Continue), same paywall (benefit rows with tinted circles, two plan
cards, three trial dots, pill CTA), same white rounded cards on off-white, same tab bar. The Swift
versions keep each app's features and change its whole form: composition, surfaces, depth, navigation,
onboarding, paywall and motion are designed per app from the app's own world.

Skills this bar is built from (load them before you write code): `swiftui-pro` (and its
`references/*.md`), `ui-ux-pro-max`, `product-designer`, `ui-design-review`, `frontend-design`, `unslop`.

## 1. Rules for every app (owner's words first)

**Motion is subtle and has intent.**
- No bounce anywhere. Use `.smooth(duration:)`, `.easeOut(duration:)` or `.spring(duration:bounce: 0)`.
  Never `.bouncy`, `.snappy(extraBounce:)` with a value above 0, `interpolatingSpring`, or a damping
  fraction under 0.9. Nothing overshoots, wobbles, pops or flies in.
- Motion answers an action and settles. No looping animation except the single ambient loop an app's
  section allows (water surface, sleep mesh, breathing circle). No staggered entrance of every row, no
  parallax, no shimmer. Numbers that change use `.contentTransition(.numericText(value:))`.
- Each app defines its own tempo in `Theme/Motion.swift` (see section 3). One easing family per app.
- Reduce Motion: every movement falls back to a plain crossfade; ambient loops stop.
- Haptics on commits only (`.sensoryFeedback`): a selection tick, a completed log, a finished timer.

**Onboarding is one screen, not a stack of pushed screens.**
- One `OnboardingView`. The header (back + progress) and the primary button are fixed: same place,
  same size, same height on every step. Only the question area between them changes.
- A new step appears as a new question in place: the old content fades out (no movement), the new
  content fades in rising at most 12 pt. Each app gives this its own form (section 3), but never a
  `NavigationStack` push, never a horizontal page slide, never a `TabView(.page)` swipe.
- The button label may change ("Continue" → "Get started") with a crossfade; its frame never moves.
  Disabled until the question is answered. Back is in the header, never a second bottom button.
- A welcome, two or three questions (only as many as the app's maths needs) and a closing step; where
  the app has one, the closing step is a computed "your plan" step shown before the paywall with a 1–1.5 s build moment that shows real
  numbers from the answers (no fake progress theatre).

**Root and paywall.** `RootView` crossfades onboarding → paywall → app; nothing is pushed. The paywall is
hard (no close, no skip). Its primary button is pinned at the bottom (`safeAreaInset`) in the same place
the onboarding button was, so the hand never hunts for it. Restore, Terms, Privacy small beneath it.

**Layout (the owner's top complaint last time).** 8-pt grid; 20 pt screen gutter; nothing touches
another element or an edge; containers 16–20 pt inside; tap targets ≥ 44 pt; one alignment per screen
(leading by default, centered only for a hero number and its caption); numbers `monospacedDigit()`,
`lineLimit(1)` and `minimumScaleFactor`; long user text truncates; scroll content clears the tab bar.
Dynamic Type up to accessibility sizes without overlap. VoiceOver labels on every icon-only control and
on custom drawings (`accessibilityElement` + label + value).

**Unslop.** One bright element per screen (the hero) carries the color and craft; chrome stays quiet
(tinted neutrals, one accent used rarely). No gradient washes, glows, coloured shadows, glass for its own
sake, emoji, uppercase tracked labels, middle-dot meta strings, exclamation marks, "Unlock", "Supercharge".
Copy is short, plain, specific to the niche, sentence case. Empty states: one drawn object in the
palette, one sentence, one action.

**SwiftUI.** iOS 26, Swift 6, MainActor default isolation, `@Observable`, SwiftData for feature data,
`NavigationStack`, `Tab` API, `foregroundStyle`, `clipShape(.rect(cornerRadius:))`, Swift Charts or
hand-drawn `Path`/`Canvas` for charts (no third-party UI libraries). One type per file, folders by
feature. No `AnyView`, no `GeometryReader` where `containerRelativeFrame`/`visualEffect` will do, no
`Binding(get:set:)` in bodies, no `DispatchQueue`. SF Symbols for icons.

**Contract (unchanged from the RN templates).** Entitlement `pro`, default offering, packages
`$rc_weekly`/`$rc_annual`, plan ids `weekly`/`yearly`; mock purchase when no key; Settings rows Theme,
Status, Restore purchases, Manage subscription, Terms, Privacy, Rate the app, Contact us, Version, and
Reset app in DEBUG; editable copy in `Sources/Config/`. The purchases layer, `AppModel`, `RootView`
routing and `scripts/` come from `base/` unchanged except for names and the app's own fields.

## 2. Project shape (every template)

```
<slug>/
  project.yml                 XcodeGen spec (target = AppName without spaces)
  <AppName>.xcodeproj         generated and committed: buyers just open it
  Config/App.xcconfig         display name + RevenueCat key include
  Config/Secrets.example.xcconfig
  Sources/
    <AppName>App.swift, RootView.swift, MainView.swift
    Config/ State/ Purchases/ Theme/ Data/ Features/<feature>/ Resources/(Assets, Fonts, Info.plist)
  scripts/check.sh            swiftc type-check, no simulator
  scripts/rebrand.sh
  README.md                   screens, design decisions, run, RevenueCat, rebrand, ship, folder map, checks
```

Bundle id `com.example.<slug without dashes>`. Fonts: copy only the weights you use from
`~/Boulevard/benji-starter-templates/<slug>/node_modules/@expo-google-fonts/<family>/` into
`Sources/Resources/Fonts/`, list them under `UIAppFonts` in `project.yml`, and use the PostScript name
printed by:

```bash
xcrun swift -e 'import CoreText; import Foundation; for p in CommandLine.arguments.dropFirst() { let d = CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: p) as CFURL) as! [CTFontDescriptor]; print(p, CTFontDescriptorCopyAttribute(d[0], kCTFontNameAttribute)!) }' Sources/Resources/Fonts/*.ttf
```

Use custom fonts through `Font.custom(name, size:, relativeTo:)` so they scale with Dynamic Type.

## 3. The ten directions

Each row is a direction, not a layout to copy. Keep the app's RN features and data; change its form.
Since Dec 3 2026 each template is being rebuilt as a replica of one market app (named on its row); rebuilt rows describe the replica.

### Tallyo — expense tracker (`expense-tracker`, target `Tallyo`) — replica of Fleur
- **World**: a planner notebook: watercolour on cold-press paper, script headings, dashed rules. **Character**: soft, feminine, calm.
- **Type**: Mrs Saint Delafield (script headings, weekdays); Cormorant Garamond Italic (amounts, questions); SF for the rest. Both custom fonts scale with Dynamic Type.
- **Palette**: paper `#F6F3EE` (dark `#2A2324`), ink `#221C1E`, accent raspberry `#D4537E` (dark `#E57FA0`), positive `#3F9E5E`, over `#D0473C`; eight watercolour category tints.
- **Surfaces**: paper texture on every screen; dashed-outline cards or a raised paper card; no shadows; solid or outlined raspberry capsules; system Liquid Glass tab bar.
- **Navigation**: `TabView` — Home, Transactions, Insights, Accounts, Tutorial.
- **Signature**: `TickBar` (a row of drawn ticks for budget, goals and debts), a hatched donut on Insights, watercolour day blots.
- **Onboarding and paywall**: follow Fleur's recorded flow, ending on a reviews wall and a lifetime launch-offer paywall.
- **Tempo**: `.smooth` 0.3–0.45 s, no bounce; numbers count with `numericText`; Reduce Motion = plain fades.

### Daily Dots — habit tracker (`habit-tracker`, target `DailyDots`) — replica of Habit Tracker (Davetech)
- **World**: a soft pastel planner with a round "dot" companion; every habit is a coloured card you fill in. **Character**: gentle, cheerful, encouraging.
- **Type**: Bricolage Grotesque (titles and numbers, semibold/bold); SF Rounded for body, labels and captions.
- **Palette**: cream `#FFF8F5`, ink `#2B2024`, secondary `#76666C`, rose-coral accent `#D9475A`, pink wash `#FFE4E4`, streak orange `#E8873A`. Dark: plum `#16121A` / `#221C26`, accent `#FF8A92` with ink text on it. Eight habit pastels (coral, butter, mint, sky, lavender, peach, rose, teal), each a tint (not met), a fill (met) and a solid (rings, calendars, grids).
- **Surfaces**: full-width pastel habit rows with 20 pt corners; white rounded cards with a faint warm shadow for stats and Me; capsule buttons; a pink wash gradient behind onboarding, the paywall, the Me header and habit pages (tinted by the habit's colour).
- **Navigation**: custom five-icon tab bar without labels — Home, Stats, Group, Report, Me; the selected Home icon becomes a pink + that adds a habit. A floating smiley above the bar (bottom right) logs a mood. Habit pages are pushed; New Habit is a full-screen cover; mood logging and the Pro paywall are sheets.
- **Signature**: the habit page's big ring with the habit icon, today's value and −/+ steppers; the Home week strip of dashed day circles (pink ring when every habit was met, sparkle on today); Group races each habit against its own last and best week.
- **Onboarding**: fifteen steps — welcome with laurels, four feature steps with live mockups, a five-question quiz with a five-part bar and Skip, the habit curve drawn once, three yes-steps with the dot character, and a five-line promise that checks in turn.
- **Paywall**: soft (close X) — hero art, three neutral proof lines, two plan cards side by side (Yearly with Popular, trial and per-week price), a Premium Features card, pinned "Start Free Trial".
- **Tempo**: soft, smooth 0.2–0.45 s, no bounce; the curve draws over 1.2 s and feature mockups change every 2.2 s.

### BiteCount — calorie counter (`calorie-counter`, target `BiteCount`) — replica of Foodvisor
- **World**: a friendly food coach. **Character**: warm, encouraging, clear.
- **Type**: serif display for titles and the numbers people feel; SF Rounded for everything else; all Dynamic Type.
- **Palette**: accent coral `#F2665A` (dark `#F47A6E`), ink plum `#2B2340`, cards `#F6F4FA`; header tints blush, sky, peach, mint, lemon, lilac; carbs blue, protein pink, fat amber, fibre green; over target red, always with words.
- **Art**: Berry (a strawberry mascot) in 12 poses, 16 spot illustrations, plant stages, meal icons; charts, the wheel and confetti are drawn in SwiftUI.
- **Navigation**: `TabView` — Coach, Journal, Profile.
- **Onboarding and paywall**: Foodvisor's long quiz (about 90 steps, with prediction updates and plan sheets), a plan page, the paywall with an all-plans sheet, and a spin-the-wheel offer.
- **Tempo**: `.smooth`, no overshoot; the wheel decelerates over about 4 s (0.6 s under Reduce Motion, confetti off).

### Lean Hours — fasting timer (`fasting-timer`, target `LeanHours`) — replica of Fastic
- **World**: a friendly fasting and weight coach with an otter mascot, Pip (blue scarf). A full quiz funnel in the Fastic flow, with our own look and art. **Character**: bright, steady, encouraging.
- **Type**: Sora SemiBold for titles, timers and big numbers; SF Rounded headlines; SF body. All Dynamic Type; side-by-side cards stack at accessibility sizes, and only chrome inside fixed shapes (ring centre, stats pill, charts) and pinned bottom bars are capped (`Theme.denseTypeLimit`), drawn illustrations (onboarding visuals, projection, wheel) at `Theme.illustrationTypeLimit`.
- **Palette**: page `#F5F6FA`, surface `#FFFFFF`, ink `#141A2E`, accent blue `#2F5FD0` (xcconfig), accent soft `#E6EDFB`, apricot `#F59A52` for rewards, the wheel and the offer, success `#1F8A5B`, water `#2B8FD6`, star `#D99A0B`, danger `#C2413D`. Dark: `#0E1220` / `#181D2E`, ink `#EEF1FA`, accent `#5B86F2`.
- **Surfaces**: white 24 pt cards on a soft grey page, no shadows; 60 pt option rows with a ring or square check; 56 pt capsule primary button; floating tab bar; sheets with a title row and a round close button.
- **Navigation**: root routes onboarding → paywall flow (plan ready → invite code → you're in / plans → wheel → offer) → app; `TabView` Today / Fast / Meals / Score / {name}; Fast plan, Statistics and Settings push from the profile tab; logging, weight, water, steps and summaries are sheets.
- **Signature**: the stage ring (time left, stage icons around it) on Fast and a small one on Today; the discount wheel that always lands on the offer, its prize slice showing the offer's real saving; the two-hour one-time offer whose deadline drives both the offer screen and Today's "YOUR REWARD" card.
- **Onboarding**: 67 data-driven steps: goals, body wheels with a live BMI band, goal weight, name, activity, work, experience, health notes, meals, water, eating window, drawn info pages, section heroes, a notification warm-up, the goal date and a four-line loader. Answers feed the plan, the calorie, water and step goals and the fast start time.
- **Paywall**: soft. Plan ready with a projected curve, invite code (wrong codes said under the field), three plans with per-week prices and computed "% off", then the wheel and the offer. PRO: Expert plans, all recipes, Month and All weight ranges; locked taps open the plans with a warning haptic.
- **Art**: Sume Nano Banana Pro cutouts (Pip in ten poses, four food plates) and the app icon; rings, gauge, wheel, charts and visuals drawn in SwiftUI.
- **Tempo**: `.smooth` 0.15–0.35 s, the loader 1.6 s a line, the wheel a 3.2 s ease-out; no overshoot. Reduce Motion lands the wheel at once and turns slides into fades.

### Sipwell — water reminder (`water-reminder`, target `Sipwell`) — replica of Waterllama
- **Reference**: a screen-by-screen replica of Waterllama's flow, layouts and paywall, with our own art (Sume), characters, names, copy and colours. None of its brand, llama mascot or art.
- **World**: a bright pool-side morning with a cast of round, soft 3D animal friends (Pip the otter first) who fill up with what you drink. **Character**: cheerful, bouncy in spirit, never noisy.
- **Type**: SF Rounded throughout; heavy uppercase labels on capsule buttons (GET STARTED, DONE, + WATER); big rounded numerals for amounts.
- **Palette**: white page `#FFFFFF`, navy ink `#13253F`, secondary `#5D6B80`, sky accent `#2F8FF2` (accent ink for small text), coral `#F2675A` streaks, mint `#1FAE8C` goals met; every drink has its own colour. The goal quiz page is deep water `#2D7FE0` with pale drifting shapes. Dark: `#0D1522`, surface `#172234`, accent `#5AA9FF`. Navy capsule buttons (pale in dark).
- **Surfaces**: the page carries the character and the carousel with no cards; sheets with 32 pt corners for adding a drink, the collection, challenges and tips; Settings and History are rounded grouped cards on the page.
- **Navigation**: no tab bar. One Home screen in a `NavigationStack`: streak badge → History, slider button → Settings; everything else is a sheet (add drink, collection, challenge, tip story, paywall, celebrate).
- **Signature**: the character is the progress bar — its silhouette fills from the bottom with the day's drinks as stacked colour bands (by hydration), with one gentle ripple; at the goal it turns full colour with confetti and a SHARE MY WIN card. A new character is collected each day the goal is met; ten-day challenges win four more.
- **Onboarding**: intro carousel, units card, a real first sip that fills the character, smart reminders warm-up with a sample notification, the goal quiz on the blue page (sex, weight wheel, activity, weather in one walking sheet, then a summary of cards, Custom goal, DONE), and a plan loader with a chasing dot ring.
- **Paywall**: soft, X to close: trophy art, a rotating check line, "Unlock every sip!", Lifetime and yearly cards (struck price, SAVE 40%), a 7-day free-trial switch, "Free until …" and a trial-end reminder. Pro features bring it back.
- **Tempo**: `.smooth` 0.18–0.9 s, no overshoot; steps fade and rise 12 pt; drinks rise over 0.9 s; ambient loops stop with Animations off or Reduce Motion.

### Setlog — workout log (`workout-log`, target `Setlog`) — replica of Liftoff
- **World**: an evening gym that plays like a friendly game. Every lift earns a rank from Stone to Legend, quests pay out coins and XP, and Kip, a red panda in a sweatband, guides you through a long, personal onboarding. Built screen by screen on a top ranked-gym-workout app's flow, in our own look and art. **Character**: cheerful, competitive, never preachy.
- **Type**: SF Rounded throughout, heavy for titles, masthead and every number (monospaced digits, `.numericText()` rolls), so figures read like a scoreboard. All Dynamic Type; the tab header caps at xxxLarge and big hero numbers cap at xxxLarge.
- **Palette**: dark by default. Background `#14121B`, surface `#211E2B`, raised `#2C2838`, hairline `#363143`, ink `#F7F5FB`, muted `#9D97AB`; light: paper `#F6F3EE`, surface `#FFFFFF`, raised `#ECE8E1`, ink `#1C1923`. Accent orange `#FF7A3D` dark / `#E0571F` light (xcconfig) with a darker lip `#C4511E` / `#A83C10` and near-black text on it. Mint `#5FD8BE` / `#13957D` for selected answers and progress, gold `#F8C94A` / `#C98A00` for Pro, coins and rewards, green `#45C871` for done, red `#F0555A` for records and deletes. Hero purple `#3B2A6B` → background on celebrations and the plan card. Macros: protein `#F0708E`, carbs `#5FB4EE`, fat gold. Tier colours live only in the crest art.
- **Surfaces**: rounded cards (16 pt, hero cards 22 pt, tables 12 pt), no shadows; chunky raised buttons (56 pt, 14 pt radius) on a 4 pt darker lip that the face sinks onto when pressed; option cards that scale to 0.97 and turn mint with a 2 pt border when picked; a shared header (avatar, level and XP bar, streak flame, coins, bell) on four tabs.
- **Navigation**: root stages onboarding → soft paywall → welcome → app, persisted in `AppModel`. `TabView` Workout · Home · Ranks · Nutrition · Profile; segment bars inside tabs (Tracker / My Plan, Your rank / Bodygraph / Calculator); the live logger is a full-screen cover; paywall, reminders, add meal and pickers are sheets; Profile pushes Quests, Medals, Weight, Exercises, Settings.
- **Signature**: the rank system on every surface (crests on exercises, a ranked bodygraph, placements, a calculator) and the Recovery Zone body map drawn in Canvas (fresh, recovering, sore); the finish summary on turning rays with XP, rank-ups and quest progress.
- **Onboarding**: about 60 data-driven pages in chapters, each chapter with its own progress bar. Kip speaks in a bubble on every question; a press-and-hold commitment on Kip; height, weight and target rulers with a live BMI card and the change highlighted on the ticks; target weight starts from the goal; avatar showcase and pick; equipment, last-trained muscles on the body map, session length, days a week, a real notification prompt; a three-bar loader and a plan page with rings, a weight curve and the routines it wrote, then three nutrition intro pages.
- **Paywall**: soft. Offer page, trial reminder page (2 or 1 day before the trial ends, schedules a real local notification), then plans with a trial timeline, the 7-day trial on yearly and a SAVE badge computed from store prices. The X opens the app on the free plan; locked features open the same paywall as a sheet. Purchase leads to a Pro splash, a four-page Pro tour with a gold avatar-ring toggle, "trial started" and a first-30-days plan.
- **Art**: original Sume illustration (Nano Banana Pro + background removal): Kip in nine poses, eight rank crests (Stone, Bronze, Silver, Gold, Platinum, Diamond, Elite, Legend), six avatars, coin and flame. Body maps, rays, rings, charts and the rank path are drawn in SwiftUI.
- **Tempo**: `.smooth` 0.15–0.3 s for presses, selection and steps, 0.45 s for bars and rings filling, charts draw once in 1.2 s. The only loops are Kip's 2.4 s breath and rays turning 20° every 40 s, both off under Reduce Motion (steps crossfade instead of rising). Haptics: selection on every pick, increase/decrease on rulers and wheels, light taps on add set, hold start and each loader bar, success on commit, records, claims, meals and purchase, warning before deletes.

### Nightmix — sleep sounds (`sleep-sounds`, target `Nightmix`) — replica of BetterSleep
- **World**: a night sky with a sleepy dormouse. **Character**: soft, slow, kind. Dark by default.
- **Type**: SF Pro Rounded bold for the night pages and big titles, rounded semibold for card titles, monospaced digits for times and prices.
- **Palette**: night pages `#0D0B2B` → `#3B2675`, moon `#F2C46B`; tabs night `#0B0A1A`, surface `#16142B`, ink `#ECEAF7`, accent lavender `#8A7CFF` (light `#F4F2FB` / `#5B4BD6`); sound tiles on sand `#EFE6DA` / `#2A2547`.
- **Art**: Dozy the dormouse in five poses, 27 painted sound icons, night skies and scene covers (Sume, Nano Banana Pro). 27 synthesized sound loops, ten free.
- **Navigation**: `TabView` — Home, Sounds, Sleep (centre), Insights, Library, with a mini player as the bottom accessory.
- **Onboarding and paywall**: BetterSleep's 20-step flow and its two-page 7-day-trial paywall.
- **Tempo**: `.smooth` / `.spring(bounce: 0)`; pages rise 12 pt as they fade; curves draw over 2.4 s; Reduce Motion = fades, no drawing.

### Daymood — self-discovery journal (`mood-journal`, target `Daymood`) — replica of Breeze
- **Reference**: a screen-by-screen replica of Breeze: Self-Discovery Journey's flow, layouts and paywall, with our own art (Sume), copy, tests and colours. None of its brand, cloud mascot or art.
- **World**: a warm paper journal looked after by Pip, a peach-coral seed bean with a sage two-leaf sprout, in matte clay. **Character**: gentle, curious, encouraging.
- **Type**: Newsreader (bundled serif) for titles, test statements and quotes (`Typeface.title`, `statement`, `quote`); SF for body, labels and captions; monospaced digits for counts.
- **Palette**: paper `#FBF6F1`, white cards, ink `#2B2230`, coral accent `#D9604A` for main actions, plum `#6B4E9B` for selection (chips, answers, tab bar) on `#EEE7F7`; category tints sun (mood), rose (gratitude), sky (anxiety), sage (worry); flame `#E0662F` and gold `#E8A53A` for the streak. Dark: `#17131A` / `#241E28`, coral `#F08A72`, plum `#BBA5E6`. Five mood colours clay red → green.
- **Surfaces**: white rounded cards (20 pt) with a faint shadow; coloured prompt cards in a carousel; test cards with cover art, two lines and time/length pills; the routine on a soft fill with a week strip of day circles.
- **Navigation**: `TabView` — Home, Journal, Tests, Growth, Profile — each with its own stack. Mood cards, guided journals, breathing and test runs are full-screen covers; Settings from the Profile gear; a passcode lock over the app.
- **Signature**: one data-driven test engine (Likert circles or radio cards, resume, report, shareable result card) behind twelve tests and quizzes; a routine whose journaling, mood and test tasks tick themselves; a golden streak screen on the first activity of each day.
- **Onboarding**: Breeze's order with the account folded into a local profile: Create your space, Create profile (photo, name), age (tap to advance), four swipeable test cards with thumbs, a sample true/false card, a notification warm-up with Pip pointing at Allow, the free trial guide, and the reminder date. Eight progress dots.
- **Paywall**: soft, one page: Skip and Restore, two Pips, "Try 7 days, then $X/week", no-commitment and App Store lines, "{Name}, Accept Free Trial". After purchase, a trial-reminder question schedules a real notification. Locked tests bring the paywall back.
- **Tempo**: `.smooth` 0.22–0.6 s; pages and questions rise 12 pt as they fade in; swipe cards tilt and fly off; toasts drop from the top; chart bars grow once; fades only under Reduce Motion. Only the breathing circle loops.

### Clearstreak — quit smoking (`quit-habit`, target `Clearstreak`) — replica of Kwit
- **Reference**: a screen-by-screen replica of Kwit's onboarding, paywall and main app (dashboard, + sheet flows, goals, trophies, diary, community, explore, avatar), with our own art (Sume), copy and colours. None of its brand, mascot or art.
- **World**: a bright morning sky over soft hills, guided by Nimbus (a round cloud in glasses and a scarf) and Pip (a small yellow star). **Character**: cheerful, warm, never preachy.
- **Type**: Manrope Bold for titles, figures and buttons, Manrope Medium for labels, SF for body; all Dynamic Type; monospaced digits on the live counter and prices.
- **Palette**: page `#F2F6FC` / `#0D1226`, surface `#FFFFFF` / `#182042`, ink `#1B2444` / `#EEF1FF`, accent sky blue `#2F5BD3` / `#8EA8FF`. Sun `#FFC93C` for the check-in (titles in `sunInk` `#8A5A00` / `#FFD25E`), coral `#E8624C` for challenges, mint `#1E9E74` for cravings and breathing, lilac `#7B5CD6`. Trophy and goal moments on a deep blue `#2A3F9E` → `#16205A`. Light by default; dark is designed, not inverted.
- **Surfaces**: white 22 pt cards on the sky-tinted page with a soft two-layer shadow; answer rows with a radio and chips with a check; selected gets a 2 pt accent outline and a wash; locks are a small badge; painted emotion faces and weather states in tiles.
- **Navigation**: a custom bottom bar (a layout row, not a safe-area inset): Progress · Diary · (+) · Circle · Explore. The + opens a full-screen action sheet ("I feel like smoking", overcame, smoked, memory, breathe, motivated, substitutes). Every flow is one `fullScreenCover` driven by a Router; profile and avatar from the avatar, settings from the gear.
- **Signature**: a live smoke-free counter (d h m s) over money, cigarettes and time tiles, then a "Next goal" bar and nine goal categories (+50 points each, levels every 250). Twelve trophies and the goal moments queue up and show only after the current flow closes. "I smoked" can restart the counter, with an Undo bar.
- **Onboarding**: Kwit's order on the sky: welcome, three Nimbus chat pages and a duo chat, then name, identity, birth year, reason, fears (multi), one reassurance card per fear, quit timing with its date and "Stay a non-smoker" branches, started age, tries (the last-challenge question is skipped for "Never"), "A space that's yours", per day, per pack, pack cost and currency, theme, "Keep your progress on this iPhone", the one-year value, the fresh-start trophy, a 2.4 s loader. Back pops the visited path.
- **Paywall**: soft, with an X: Nimbus and Pip on the hill, four mint-check benefits, radio plans (quarterly; annual with a 3-day trial, selected; lifetime), "Try free & Subscribe", "Continue with the free version". A purchase shows "Congratulations!" and then the winning-trial trophy. Locked breathing, articles, history, challenges and accessories reopen it.
- **Tempo**: `.smooth` 0.18–0.35 s, no bounce; pages slide and fade (fade only under Reduce Motion); bars fill over 0.35 s; the loader takes 2.4 s and the breathing circle eases over each phase. Haptics follow state changes: selection, success, and a warning when the counter restarts.

### Deepflow — focus timer (`focus-timer`, target `Deepflow`) — replica of Focus Friend
- **World**: a storybook bakery in the sky, with Pip baking while you focus. **Character**: cosy, playful, rewarding.
- **Type**: Grandstander ExtraBold and SemiBold, always in capitals, Dynamic Type.
- **Palette**: sky peach `#F9DCCB` → lilac `#E6D6F2` (night `#2B1E3D` → `#3E2A4F`), plum ink `#3B2340`, cream `#FBF1DC` cards, coral `#D9604F` accent, sage `#8FAE86` for buy and collect, honey `#E9A84C` badges.
- **Surfaces**: cream cards with a 3 pt plum outline on a solid 6 pt plum edge; buttons are printed slabs that press down onto their edge.
- **Navigation**: one room screen (Pip, the timer, the furniture) with Shop, Settings and the Pro paywall as sheets.
- **Signature**: a focus session bakes cookies that buy furniture and looks for Pip in the Shop.
- **Onboarding**: a 16-beat story; Pip's line types on.
- **Tempo**: zero-bounce springs and `.smooth`, 0.28–0.5 s; cards drop 28 pt and fade; Pip breathes slowly; Reduce Motion = no loops, no typing, fades only.
