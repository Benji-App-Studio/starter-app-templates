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


### Wave 2: new templates (Dec 2026)

Each is a new folder built from `base/` as a replica of one market app, fully offline.

### Petalday — period tracker (`period-tracker`, target `Petalday`) — replica of Period Tracker Period Calendar
- **World**: a blush-pink, calm cycle diary with a petal buddy (Posy) who sits beside the countdown. **Character**: soft, reassuring, private ("everything stays on this phone").
- **Type**: New York (system serif, bold) for the countdown, the paywall headline and article titles; SF Rounded for everything else. Calendar cells, rings and the tab plus cap at accessibility1.
- **Palette**: blush page `#FFF7F8`, white cards, ink `#22161C`, muted `#6E5F67`, rose accent `#E0567A` (actions, periods, selection), violet `#6F5CC4` (secondary actions, selected calendar day), indigo `#2E2366` (countdown). Phases: follicular grey `#B3A6AD`, fertile `#F2A65A`, ovulation `#E0762A`, luteal teal `#3FA79C`. Dark: `#140F16` / `#221A25`, rose `#F07C9A`, violet `#A797F2`. Three home themes tint Today's top half: Blossom (pink), Meadow (sky over butter), Dusk (indigo).
- **Surfaces**: white rounded cards (24 pt), 16 pt rows, capsule buttons, soft accent washes behind selected chips and rows; the Today hero sits on the home-theme colour with a carousel of cards below.
- **Navigation**: `Tab` API — Today, Calendar, a centre + (opens the day editor sheet and returns to the previous tab), Self Care, Mine; Settings from a gear on Today and Mine. Routines are pushed; articles (paged, with "Was it helpful?") and the routine player are full-screen covers; the paywall from a locked feature is a sheet with its reason.
- **Signature**: the hero — fertility chance line, "Next period · 10 Days Left" in big serif, the Period starts / Period ends button with Posy beside it; the calendar's outlined predicted days, filled logged days, orange fertile window and deeper ovulation dot; the one-tap period month picker that fills the usual length.
- **Onboarding**: 22 steps in the reference's order — splash, welcome, goal, birth year, regularity, unexpected bleeding, notification warm-up, cramps → pain relief, PMS multi-select, birth control, "We can help", a four-stage loader, ready, home theme, buddy, Today display toggles, the paywall, then period length, cycle length, last period and earlier periods. No sign-in or partner steps.
- **Paywall**: soft (close X) — three reviews, two proof points, "7-DAY FREE TRIAL", "First week free, then $39.99/year", "Let's start" with "No payment now", Restore and Terms. Pro unlocks the other routines and the report export; tracking and predictions stay free.
- **Tempo**: `.smooth` only, 0.15–0.35 s, no bounce; numbers roll, rings and bars fill, steps slide and fade; Reduce Motion gives fades.

### Nestling — baby and postpartum tracker (`baby-tracker`, target `Nestling`)
- **Reference**: a screen-by-screen replica of Nara Baby & Pregnancy Tracker's flow, layouts and soft trial, with our own name, art (Sume, nano-banana-pro), copy and colours. None of its brand, sun logo or art. Accounts, family sharing, sync, Watch, Siri, Live Activities, WHO percentiles and the founder photo are dropped (offline only).
- **World**: a warm oat-paper nursery notebook: a hand-drawn twig nest with one speckled egg as the mark, and ink-and-pastel icons (plum-navy brush outline, butter, coral, sage, sky, lilac, oat fills) for every activity, food, mood and diaper. **Character**: calm, practical, kind at 3 am.
- **Type**: SF Pro serif design (`.serif`, semibold) for titles, card titles, timers and metrics; SF for body, labels and captions; monospaced digits for every timer and amount.
- **Palette**: oat `#F6F0E6` background, `#FFFDF9` cards, ink `#2B2440`, deep teal accent `#2E5E5A` for actions and selection, apricot `#D96D40` for the trial, running timers and the final Start Now; a soft tint per card (feed butter, pump rose, diaper oat, sleep sky, routine lilac, firsts mint, growth sage, health lilac). Dark: `#16131A` / `#221E27`, accent `#8CC5BD`, apricot `#F09A72`.
- **Surfaces**: dashboard cards (22 pt) with a tinted header strip, art icon, serif title and a round + (a lock after the trial); white form groups (14 pt) with hairlines in every log sheet; round choice circles with art; an apricot strip for running timers and the trial banner.
- **Navigation**: `TabView` — Activity, History, Trends, Guides, Account — each with its own stack. Profiles (each baby and You) switch from the Activity header menu; every log is one sheet with a tinted header, its form, notes, photo and delete; reminders from the bell; plans as a closable sheet.
- **Signature**: one `LogEntry` model behind twenty log kinds; breast and pump timers per side that keep running across relaunch with a "timer still running" local notification; a 24-hour × 7-day History grid; Trends with change badges and Calendar/Graph/Entries detail; growth chart and CDC milestones; feed, pump and nap reminders built from the last session.
- **Onboarding**: Nara's order with the account folded into a local profile: welcome, "Is your baby here yet?", about you (name and relationship sheet), tell us about your baby (Add Another Baby), 13 baby activity switches, "Track postpartum health for yourself?" (No skips the next page; Back follows the same path), 7 parent switches, notification warm-up, and the "Welcome to the nest, {name}" letter. Progress bar across the questions.
- **Paywall**: soft: a local 7-day trial starts on the first save ("Your free trial has started"); a days-left banner opens the trial details; after the trial the app is read-only and every locked + opens a closable plans sheet (weekly, or yearly with a trial).
- **Tempo**: `.smooth` 0.18–0.7 s; steps rise 10 pt as they fade; card rows grow down; numbers tick with numeric transitions; charts and grids grow once; only a running timer's dot and the sleep stars loop; fades and no loops under Reduce Motion.

### Stridely — step counter (`step-counter`, target `Stridely`)
- **World**: a sunrise walk. Warm paper, an orange accent and a mint for "done". Pip is a small orange pebble in a mint sweatband who waves you in, walks with you and holds up a trophy. Built screen by screen on a top pedometer app's flow, in our own look and art. **Character**: encouraging, data-first, never preachy.
- **Type**: SF Rounded for titles, figures and labels, with monospaced digits that roll (`.numericText()`). SF for body copy. All Dynamic Type except the 56 pt ring number and the workout countdown and clock.
- **Palette**:
  - Paper `#F6F4F0`, surface `#FFFFFF`, raised `#EFECE6`, ink `#1A1C24`, secondary `#5B5F6C`.
  - Dark: background `#0E1018`, surface `#191C26`, raised `#232735`, ink `#EEF0F5`.
  - Accent orange `#E8622A` light and `#FF8A4C` dark (xcconfig), with a soft orange `#FCE7DB` / `#3A2318`.
  - Mint `#1C9A83` / `#4FD1B5` for goals met and challenges.
  - Metric colours: calories rose `#D8435F`, distance blue `#2D74D6`, floors violet `#7B52D6`, weight green `#2E8C5A`.
  - Award tiers: bronze, silver, gold `#D39A12`, mint.
- **Surfaces**: flat cards with a 20 pt radius and no shadows. Capsule primary buttons, 56 pt tall. Option rows press to 0.97 and take an orange border and check when picked. Award badges are softened hexagons.
- **Navigation**:
  - The root goes onboarding → hard paywall → app, persisted in `AppModel`.
  - `TabView`: Today · Insights · Workouts · Awards.
  - Settings, Goals and Log weight are sheets. Weight, Challenges and workout detail push.
  - Start workout is a setup sheet, then a full-screen live cover.
- **Signature**: the 232 pt step ring on Today, which fills as you walk, plus a week strip of goal bars. Insights covers any metric at D/W/M/Y with average and goal rules, the period before, your average day by hour and all-time records.
- **Onboarding**: 9 steps with dashes:
  1. Welcome on the trail hero.
  2. Name and avatar colour.
  3. Motion permission.
  4. Body (height, weight, sex, birth year).
  5. Main goal.
  6. Step goal, suggested from the goal and recent steps, with a custom stepper.
  7. Daily reminder with a real notification prompt.
  8. Apple Health, read-only.
  9. "You're all set" with confetti.
- **Paywall**: hard. Hero, six real benefits, yearly with a 7-day trial and a "Save x%" badge computed from prices, monthly, a privacy promise card with Pip, and restore, terms and privacy.
- **Art**: original Sume illustration (Nano Banana Pro plus background removal): a character sheet, Pip waving, walking, with a trophy, resting and with a flag, a clay sunrise trail hero, and the icon. Rings, charts, hexagons, BMI scale and confetti are drawn in SwiftUI.
- **Tempo**:
  - `.smooth` at 0.15 s for presses and selection, 0.3 s for steps and 0.35 s for the root and charts. Fills (ring, meters) take 0.45 s.
  - Pip breathes over 2.4 s on waiting screens.
  - Under Reduce Motion everything crossfades or shows complete.
  - Haptics: selection on every pick and period change, light taps per onboarding step, medium on workout start, pause and resume. Success on goal reached, workout saved, challenge joined, earned award and purchase. Warning before deletes.

### Goodpup — dog training (`dog-training`, target `Goodpup`) — replica of Woofz
- **World**: a sunny living room with a new puppy. A short quiz about your dog builds a daily path of written lessons; a clicker, a command trainer, walks, a care calendar and calming sounds cover the rest of the day. Biscuit, a cream puppy in a mint bandana, appears in a fitting pose on every screen. Built screen by screen on a top dog-training app's flow, in our own look, words and art. **Character**: warm, encouraging, practical.
- **Type**: SF Rounded, bold for titles and every number (monospaced digits, `.numericText()` rolls on counts, clocks and walk totals). All Dynamic Type; dense cards (level card, stat tiles, plan grid, clicker) cap at `Theme.denseTypeLimit`.
- **Palette**: light cream page `#FBF6EE`, white cards, well `#F3ECE1`, ink `#2A211A`, muted `#6E6258`; dark warm brown `#17130F` / `#231D18`. Accent coral-rust `#C4552B` light / `#F08A5D` dark (xcconfig) for actions and progress, white text on it in light, near-black in dark. Mint `#2E8A66` / `#6FD3AE` (Biscuit's bandana) for done and calm states, caramel `#D48A36` / `#E9A85E` for rewards, levels and Pro, sky for info, red for deletes. Onboarding sections each keep one colour on the three-part progress bar.
- **Surfaces**: white cards with 24 pt corners, rows 16 pt, no shadows; one full-width primary capsule pinned at the same height on every onboarding, paywall and lesson page; option rows that fill and show a mint check when picked; every tappable surface dims and scales to 0.97 when pressed (dim only under Reduce Motion).
- **Navigation**: root stages onboarding → soft paywall → app, persisted in `AppModel`. `TabView` My plan · Explore · Wellbeing · Walks (Walks replaces the reference's chat tab). The dog's profile (info, passport, moments, settings) is a full-screen cover from the avatar on every tab; the clicker, command trainer, calendar and lesson reader are full-screen covers; the in-app paywall and editors are sheets.
- **Signature**: today's plan as a winding path of lesson nodes under a level card; a full-screen clicker with its own click sound and a heavy haptic per click; live walks drawn on a MapKit map with a route that only grows on real movement.
- **Onboarding**: 14 pages in the reference's order: welcome; Dog's personality (girl or boy cards, age, searchable breed list, name, shelter); "in good company"; Command skills (two chip pages of commands the dog knows, which start as mastered); "learn a little every day" curve; Training goals (behaviours, minutes a day that set plan steps a day); "almost ready"; a four-line loader that stops once for the dog's role in a sheet. `{name}` fills in from the name step on.
- **Paywall**: soft. Before/after art, "{name}'s training plan is ready", four plans in a two-by-two grid with a per-day price (1 week with a 3-day trial and FREE TRIAL tag, 3 months BEST VALUE, 6 months, 1 year), then a trial reminder setup page. The X opens the app on the free plan; locked lessons open the plans as a sheet.
- **Art**: original Sume illustration (Nano Banana Pro from one character sheet, then background removal): Biscuit in 33 poses (one per command, problem behaviour, care moment and celebration) and the app icon. Path, curve, rings and maps are drawn in SwiftUI and MapKit.
- **Tempo**: `.smooth` 0.12–0.35 s for presses, picks, steps and page turns; bars, page dots and the trainer ring fill in 0.25–0.35 s; the loader fills each line over 1.5 s; confetti falls once in 2.6 s on a finished lesson or commitment. Biscuit breathes slowly on the welcome page and the playing-sound symbol pulses; both stop under Reduce Motion, where steps crossfade and fills snap. Haptics: selection on every pick, tab and page turn; light on Continue, reps and deletes; medium on walk start and each pledge; heavy on each click; success on lesson done, goal reached, walk saved, purchase; warning on locked nodes and reset.

### Dayline — daily planner (`daily-planner`, target `Dayline`)
- **World**: a calm, colourful day on one line. Tasks sit on a dashed timeline as round icons in their own colour. The free time between them is named ("A window: 2h 15m of potential"). A "now" marker counts down to what's next. To-dos without a time wait in the Inbox. Lumi, a small sun creature with a periwinkle scarf, appears in onboarding and empty states. Built screen by screen on a top visual daily-planner app's flow, in our own look and art. **Character**: gentle, tidy, encouraging, never busy.
- **Type**: SF Rounded bold for titles and the month header, with the year or one key word in the app colour (`HighlightTitle`). Body text uses SF. The time column and countdowns use monospaced digits with `.numericText()`. All text supports Dynamic Type. Dense rows (week strip, time column, chips) cap at `Theme.denseTypeLimit`.
- **Palette**:
  - Light: background `#F7F6FB`, surface `#FFFFFF`, sunk `#EFEEF6`, ink `#1D1E33`, secondary `#5D5F7A`, muted `#8E90A8`.
  - Dark: background `#121320`, surface `#1C1D2C`, sunk `#262739`, ink `#EDEDF7`.
  - Accent: indigo `#4C5FD5` light / `#8C9BF5` dark (xcconfig).
  - Task colours, light/dark: coral `#EE7768`/`#F4907F`, apricot `#F29A4E`/`#F6AE6D`, butter `#DDAA1F`/`#EDC24A`, sage `#5DAE73`/`#7CC490`, indigo (the accent), teal `#23938F`/`#4CB8B2`, plum `#9A56B5`/`#B57ECB`.
  - App colour: the user picks one of the task colours, and it tints the whole app.
  - Night steps: gradient `#23285E` → `#5B66B8`, button `#3A438F`. Dawn steps: `#FFF7EC` → `#FFD9B8`.
- **Surfaces**:
  - Cards: 20 pt radius, no shadows. The one exception is the floating + button, which has a soft shadow.
  - Task rows: a 48 pt icon disc with a dashed connector, the time range above the title, a checklist count, and a completion ring in the task colour. Done tasks fade and strike through.
  - Sheets: grabber, title in the app colour, one primary button.
  - Settings rows: rounded icon tiles in the task colours.
- **Navigation**:
  - Root stages onboarding → soft paywall → app, persisted in `AppModel`.
  - Tabs: Inbox · Timeline · Settings, with the + button floating over Inbox and Timeline.
  - The task card, task sheet, paywall, all-plans, icon picker and duration picker are sheets.
  - Settings pushes Notifications & Alerts, Customization, Advanced and Subscription.
- **Signature**: the timeline itself. Gaps are named and offer Add Task, the "now" row counts down, and a quarter-hour time wheel shows the chosen row as a pill in the task colour ("7:45–8:00 AM").
- **Onboarding**: 11 steps in one shell with a progress bar.
  - Welcome desk art, then "A Timeline of your day" (a drawn mini timeline), then "Dayline helps you…" with three sticky notes, then "Let's plan your first day".
  - Wake time on a dawn gradient and bedtime on a night sky. Both use time wheels, with ⁺¹ marking times past midnight.
  - The first task: suggestions that guess an icon, then time, duration and colour. The colour step offers "Set as default" for the app colour.
  - A summary, then a notification pre-prompt before the system prompt.
  - The answers become a real first plan.
- **Paywall**: soft.
  - The screen shows a Free vs Pro feature table and a three-step trial timeline, with the 3-day yearly trial selected by default. "All plans" adds monthly and lifetime.
  - The X opens the app on the free plan.
  - Locked items (repeat, custom alerts, icons after the first 24) open the paywall as a sheet.
  - A purchase leads to a Pro welcome with Lumi cheering and an optional trial-ending reminder.
- **Art**: original Sume illustration in soft gouache and coloured pencil (Nano Banana Pro + background removal):
  - Lumi in five poses: plan, wake, sleep, cheer, wave.
  - The welcome desk, three sticky notes, the Pro rosette, and the app icon (a cream timeline with sun, mint and moon nodes on indigo).
  - The timeline, rings, connectors and the intro mini timeline are drawn in SwiftUI.
- **Tempo**:
  - Durations: `.smooth` only. 0.18 s for presses and selection, 0.3 s for steps, days and checks, 0.35 s for bars, 0.4 s for root changes.
  - Movement: days and weeks slide in from the side they lie on, timeline rows fade and rise 8 pt, trial steps stagger by 80 ms, and countdowns roll.
  - Loops: the only one is Lumi's 2.6 s breathe. Under Reduce Motion everything becomes a fade.
  - Haptics: selection on every pick, wheel row, tab and day. Light impact on add. Success on complete, save, plan and purchase. Warning before deletes and on locked icons.

### Recallo — flashcards (`flashcards`, target `Recallo`)
- **World**: a calm study desk in violet and peach. Soft clay objects (a fanned card pair with a loop arrow, a flame, a trophy, food and science deck covers) sit on a cool violet-tinted paper. Built screen by screen on a top flashcards app's flow (Noji), without its AI decks, community decks or account. **Character**: encouraging and quiet; numbers and progress do the talking.
- **Type**: SF Rounded bold for display and titles, heavy rounded for big numbers (cards for today, streak, stats) with `.numericText()` rolls; system body. Card text uses the deck's chosen design (system, rounded, serif, mono) at 18–44 pt. All Dynamic Type.
- **Palette**: background `#F6F5FB` / `#111017`, surface `#FFFFFF` / `#1C1B24`, raised `#F0EEF8` / `#262531`, ink `#17161F` / `#EEEDF5`, secondary `#5E5C6B` / `#A9A7B8`. Accent violet `#6C4CF1` / `#9B85FF` (xcconfig), accent soft `#EEEAFE` / `#2A2540` for selected rows. Got it / mastered green `#1C9A6B` / `#3CCB93`, Not quite / learning amber `#D98A12` / `#F5B44A`, danger `#D64545`, peach `#FFB38A` for streak days. An inverse capsule (`#1E1C2A` / `#F1F0F7`) for "Add cards" and toasts.
- **Surfaces**: 12 pt controls, 20 pt cards, 28 pt flashcards with a soft shadow; selected rows get the soft accent fill and a 2 pt accent border; grade buttons are tinted panels in amber and green.
- **Navigation**: root stages onboarding → soft paywall (once) → app in `AppModel`. `TabView` Home · Library · Settings. Home pushes folders, decks, the archive and Activity through a `Router` path; study is a full-screen cover; add cards, deck settings, sort, filter, algorithm, move and the paywall are sheets.
- **Signature**: the study card (front, then the answer below a divider) with "Not quite N | Got it N" showing the real next gap from the SM-2 scheduler; the repetition curve in onboarding is computed by that same scheduler (1d, 6d, 15d, 38d, 94d).
- **Onboarding**: 19 steps on the languages branch, 16 otherwise: splash, welcome with honest badges (offline, spaced repetition, private), goal, languages, level, focus, "here to help", make a first card from a word (saved to My first deck, flips, speaks), starter deck checklist (really added), pace arithmetic, three yes/no memory habits, repetition curve, Ebbinghaus 1885 forgetting curve, "0 sign-ups" privacy, notification warm-up then the real prompt, three-bar loader.
- **Paywall**: soft. X and Restore on top, the mark, "Recallo Premium", five one-line benefits, Monthly / Annual with a 3-day trial (preselected, savings computed) / Lifetime, "Cancel anytime". The X opens the free app; every Pro lock opens it as a sheet.
- **Art**: original Sume clay illustration (Nano Banana Pro, background removed with RMBG): app icon, brand mark, welcome globe with orbiting cards, help scene, painterly rainbow, suitcase, nine UI objects (flame, trophy, archive, badge, cap, bell, card stack, bulb, lock) and nine deck covers (paella, croissant, pretzel, espresso, onigiri, pastel de nata, globe, flask, brain).
- **Tempo**: `.smooth` 0.18 s for selection, 0.3 s for steps and reveals, 0.35 s for the root crossfade and fills; `spring(0.35, bounce 0)` for the 3D card flip and the next study card sliding in. No loops. Reduce Motion turns flips and slides into crossfades. Haptics: selection on picks and flips, light impact on reveal, success on Got it / warning on Not quite, success on completion, the streak and saved cards.

### Marigold — daily affirmations (`affirmations`, target `Marigold`) — replica of I am - Daily Affirmations
- **Reference**: a screen-by-screen replica of I am's flow (onboarding order, trial-timeline paywall, one-card feed, sheets), with our own name, words, palette and Sume art. None of its brand, line art, hands-and-moon motif or copy.
- **World**: a sunlit table with a jug of marigolds: gouache botanicals on warm paper. **Character**: kind, steady, unhurried.
- **Type**: New York (system serif, semibold) for titles and big numbers; SF Rounded for body, labels and captions. Card text uses the theme's own face, one of twelve that ship with iOS (New York, Didot, Futura, Baskerville, Snell Roundhand, American Typewriter, Copperplate, Avenir Next UltraLight, SF, SF Rounded, SF Mono), scaled with Dynamic Type up to 1.6×.
- **Palette**: ivory paper `#FBF6EA`, surface `#FFFFFF`, forest ink `#1D2B22`, secondary `#56655B`, marigold accent `#C97F0A` (xcconfig), forest action `#1F3A2B` for the primary button and every selected mark, petal wash `#FBE3B0`, sage wash `#D5E0CC`, success `#2E7D55`. Dark: `#101812` / `#1A251D`, ink `#F1EEE2`, accent and action `#F2B441` with dark text on it.
- **Surfaces**: onboarding, paywall and quiet sheets sit on the ivory Backdrop with a marigold wash top right and sage bottom left; 56 pt option rows with a ring that fills to a forest disc; 56 pt forest capsule button; white 20 pt cards; painted square topic tiles with a small paper label; portrait theme tiles that show "I can" in the theme's face. The feed's chrome is Liquid Glass tinted to the card behind it.
- **Navigation**: no tab bar. Root routes onboarding → soft paywall → two widget pages → feed. The feed is one full-screen card per line, paged vertically; topic pill bottom left, themes and profile bottom right. Topics, Themes, Profile, Streak and the share nudge are sheets; Share and Practice are full-screen covers; Profile pushes General settings, App icon, Reminders, widgets, Favorites, Collections, Your own, Search and History.
- **Signature**: the card itself (a photo or gradient, one line in the theme's typeface, share and heart beneath); the "favorite 5" goal chip that sets up the feed; General, a mix weighted by the onboarding answers; theme mixes that change the theme on every card; six alternate icons, one blossom on six grounds.
- **Onboarding**: 24 data-driven steps in the reference order: welcome (library size and lines from the library instead of a user count and reviews), nine single-answer questions that move on by themselves, benefits, time a day, the reminder schedule with a sample notification and the system prompt, icon grid, theme grid, a library page, mood, four multi-answer questions and goals in free text. Skip where the reference has it. Answers set the name in the lines, the General mix, the reminder count and the practice length.
- **Paywall**: soft. "How your free trial works" as a four-moment timeline on a marigold bar, a "remind me before the trial ends" switch (a real local notification), one button, the price with its monthly equivalent, Restore / Terms / Privacy, and a close X that fades in after 3 s. Premium: 18 topics, 16 themes, theme mixes, the theme editor, your own mix, more than five own lines, more than one collection; a locked tap opens the paywall as a sheet.
- **Art**: Sume. 12 photo backgrounds (Seedream 5.5); 29 gouache topic tiles, six cutout illustrations (bouquet, journal, stem, bell, books, pen) and the icon blossom (Nano Banana 2.1, Sume background removal). Timeline, widget diagrams, mood glyphs and rings are drawn in SwiftUI.
- **Widget**: WidgetKit extension, small / medium / large and two Lock Screen sizes, a new line every hour, topic and color picked in Edit Widget. Reads the bundled library; no app group.
- **Tempo**: `.smooth` 0.15–0.35 s, no overshoot. Timeline moments and library tiles arrive 90 ms apart, the sample notification drops in once, the bell swings once, the bouquet breathes over 3.4 s, a heart opens over a favorited card. Reduce Motion turns movement into fades and stops idle loops.

### Supple — face yoga (`face-yoga`, target `Supple`) — replica of FaceYogi
- **Reference**: a screen-by-screen replica of FaceYogi's flow, layouts and paywall, with our own name, coach, copy, colours and Sume art. None of its brand, faces, photos or videos. The reference's login, promo and invitation codes, face analysis, tracking prompt, videos, named experts, citations and user counts are dropped or replaced by local versions (see the README).
- **World**: a quiet morning at the mirror with Mira, a coach painted in soft gouache who shows every move with her own hands. **Character**: calm, warm, unhurried, never clinical.
- **Type**: the system serif (New York, semibold) for titles and big numbers; SF Rounded for headlines and figures; SF for body. All Dynamic Type.
- **Palette**: ivory page `#FAF6F1` (dark `#171210`), white cards (dark `#221B18`), espresso ink `#2A1F1E`, terracotta accent `#B5533C` (dark `#E8927A` with dark ink on it), sage `#4F7A5B` for done, gold `#B27A10` for points; five washes behind cards and thumbnails (peach, sage, butter, blush, sky), each with a darker ink.
- **Surfaces**: rounded white cards (24 pt) on the ivory page, tinted content cards, capsule buttons, a terracotta-to-ivory wash behind the top of Exercise and Today; system Liquid Glass tab bar; pushed pages hide it.
- **Navigation**: `TabView` — Exercise, Today, Statistics, Me. Routine, course, article and recipe pages are pushed; the player and the camera are full-screen covers; the skin diary and the in-app paywall are sheets.
- **Signature**: the exercise player — Mira's picture breathes in time with each repetition over a 3-2-1 get-ready count, one segment per move; and the face with seven area bubbles around it, where each picked area lights up on the face (onboarding and Me › Training Goals).
- **Onboarding**: 22 steps in FaceYogi's order — welcome, yes/no, the area face, goal cards, four tap-to-advance questions and one multi-select, name, age wheel, gender, the page before the camera, an optional Day 1 photo, a confetti high five, two fact cards, three profiles (Today, Day 7, Day 21), a three-story carousel, three full-screen yes/no scenes and a four-line "Generating" page.
- **Paywall**: soft (X to close) — sample portraits, "Unlock All Features" between laurels, three benefits, two plans side by side (1 Week; 3 Months with its per-week price and a computed SAVE %), "No payment now", "Try It Free" with a "3 days free trial" tag; then "Subscribed Successfully", a notification warm-up and a privacy page.
- **Camera**: progress photos with the front camera (AVFoundation) or the photo library, stored as files in the app's own folder; clear states for no camera, access off and a failed start.
- **Tempo**: `.smooth` 0.15–0.35 s, no overshoot; steps rise 12 pt and fade; answers light up for 320 ms before the quiz moves on; the chart and rings draw once in 0.8 s; one confetti burst for a finished routine; Reduce Motion = fades, no loops.

### Shelfmark — reading log (`reading-log`, target `Shelfmark`) — replica of Bookly: Book Tracker
- **Reference**: a screen-by-screen replica of Bookly's flow, layouts and paywall, with our own name, art (Sume), mascot, copy and colours. None of its brand, blue mascot or art. No API: book search, ISBN scan, the AI assistant and email sign-up are dropped (books are added by hand; the assistant tab is Quill's page, worked out on the phone).
- **World**: a reading nook: warm paper, cloth-bound covers, and Quill, a round hedgehog in gold-rimmed glasses and a green scarf, who asks the questions and keeps the reader company. **Character**: cosy, bookish, quietly encouraging.
- **Type**: New York (system serif) bold for titles and big numbers; SF Rounded for labels, buttons and stats; SF body. Dynamic Type up to Accessibility 1 (`Theme.typeLimit`, set in `RootView`); chrome inside fixed shapes (rings, the timer, plan cards, charts, segmented bars) and pinned bottom bars stop at `Theme.denseTypeLimit` (xxxLarge), drawn illustrations at `Theme.illustrationTypeLimit`.
- **Palette**: paper `#FAF5EC`, surface `#FFFFFF`, well `#F2EBDD`, ink `#2B2118`, muted `#6F6254`, terracotta accent `#B9472A` (xcconfig), accent wash `#FBE7DF`, gold `#E3A02C` for streaks, stars and the offer, forest `#2F6E52` for goals met and leaves, danger `#B3372F`, a dark "night" card `#2B2118`. Dark: `#16120E` / `#231D17`, ink `#F3EADC`, accent `#F08A63`. Four more looks (Forest, Harbour, Plum, Graphite) swap the accent family through `ThemeColor`, a `ShapeStyle` that resolves against `\.palette`.
- **Surfaces**: white 24 pt cards on paper, no shadows except under covers and share cards; 58 pt answer cards with an accent border and a corner check when chosen; 56 pt primary button with 14 pt corners; sheets with a serif title and a round close button.
- **Navigation**: root routes onboarding → app; the soft paywall and the one-time offer are two steps inside onboarding (after the plan), and a sheet inside the app. `TabView` My Books / Goals / Stats / Quill / Store. A book's page, search, shelves, notes and sessions push inside My Books; More and Settings push from the gear on Stats and Store; adding or editing a book, finishing, manual sessions, options and reminders are sheets; the session timer and its wrap-up are a full-screen cover.
- **Signature**: the library as one large book per page over a blur of its own cover; the full-screen session timer with four "jot it down" buttons and the page-reached sheet, followed by a wrap-up (confetti summary, share card, badge, level, daily ring, streak); leaves (one a minute read) that buy colour looks and streak freezes.
- **Onboarding**: sixteen steps: welcome, five questions in a speech bubble from Quill (the first multi-select), books a year and minutes a day on steppers, reading days and time with the notification prompt, add a first book by hand, name, a three-line loader, a plan built from the answers (curve, daily time, schedule, level, "will help you overcome", recommendation), then after the paywall: source, age, invite.
- **Paywall**: soft, no trial. Feature carousel, two laurel badges with facts about the app, Quill's notes in place of testimonials, a Free / PRO table, three plans (1 month, 12 months with computed "SAVE %", lifetime), "Buy". Closing it once shows the one-time offer (yearly at a lower price, saving computed). PRO: unlimited books and shelves, month / year / all-time stats, session pace details, the PDF book summary, every look; locked taps open the plans with a warning haptic.
- **Art**: Sume Nano Banana Pro: Quill in twelve cut-out poses, eight invented sample book covers, the app icon. Rings, charts, confetti, share cards and cloth covers for books without a photo are drawn in SwiftUI.
- **Tempo**: `.smooth` 0.15–0.35 s; the plan curve and charts draw once over 0.9 s; the carousel holds 3.2 s; Quill breathes over 3.2 s; confetti falls once for 2.4 s. No overshoot. Reduce Motion turns movement into fades and stops the loops.

### Inkbloom — coloring book (`coloring-book`, target `Inkbloom`) — replica of Pigment
- **World**: a sheet of white paper on a warm desk. **Character**: quiet, tactile, unhurried. The art is the only bright thing on a screen; chrome is paper and ink.
- **Type**: SF Pro Rounded bold for titles, rounded semibold for labels and kickers, SF Pro for body, monospaced digits for prices and counts.
- **Palette**: paper `#FAF6EF`, surface white, well `#EFE9DF`, ink `#1F1A17`, accent persimmon `#E4572E` (dark `#15130F` / `#211E19` / `#F1ECE4` / `#FF7F57`); the page itself stays white in both themes.
- **Art**: 32 line-art pages in eight collections (Mandalas, Animals, Flowers, Easy, Ocean, Fantasy, Patterns, Portraits), eight painted covers and the icon (Sume, Nano Banana 2.1; one page Seedream 5.5). Every page is processed and leak-checked before bundling; pages ship as plain PNGs.
- **Navigation**: `TabView` — Home, Library, My Work. The canvas and the paywall are full-screen covers; palettes, brushes, options, import and settings are sheets.
- **Onboarding and paywall**: Pigment's five steps (welcome, three multi-select quizzes for artwork, palettes and brushes, a preparing page) and its soft "Design your trial" paywall with two trial cards, then the trial timeline with a local reminder.
- **Core**: a coloring engine in Core Graphics: scanline tap-to-fill under the line work, eight brushes, inside-the-lines mode, undo and redo, pinch zoom, palettes, eyedropper, outline color, Photos import through Core Image.
- **Tempo**: `.smooth` / `.spring(bounce: 0)`; steps rise 12 pt as they fade; a ring opens where a fill lands (the one canvas motion); counts roll; Reduce Motion = fades, no ring.

### Holdfast — Kegel trainer for men (`kegel`, target `Holdfast`) — replica of Kegel Men: Men's Health
- **Reference**: a screen-by-screen replica of Kegel Men's flow, layouts and paywall, with our own name, copy, colours and Sume art. None of its brand or pictures. No API: the Community feed, the "Ask" chat, sign-in and tracking are dropped; Ask becomes a bundled FAQ and the blog is eight articles written for the app. Health copy stays modest and general, with "not medical advice" notes.
- **World**: a forge at night: bronze statues lit by ember light. **Character**: steady, private, matter-of-fact; a coach, not a hype man.
- **Type**: SF condensed heavy for titles and big numbers, SF for body, monospaced digits for every timer. All Dynamic Type; dense rows (progress bar, countdown, week strip, player header) are capped where they would break, and plan cards stack at accessibility sizes.
- **Palette**: starts dark: near-black page `#0B0D10`, charcoal cards, ember accent `#FF6A2B` (light theme: warm stone `#F4F1EC`, white cards, ember `#C8441B`); steel blue for release, green for done and "after", red for "before", gold for premium and the offer badge. Art always sits on a fixed dark plinth so the bronze reads the same in both themes.
- **Surfaces**: rounded cards (20 pt), solid ember slabs for picked answers, ember rounded-rect buttons, system Liquid Glass tab bar; the player and the offer are always dark.
- **Navigation**: `TabView` — Plan, Learn, Progress, Settings. The player is a full-screen cover; the guide, muscle check, quiz and the in-app paywall or offer are sheets; articles push.
- **Signature**: the player — an ember pulse that closes to 62% for each squeeze and opens for each release over up to 1.2 s, a ring that fills through every phase, set and rep line, cue and "up next", with a firm tap on squeeze and a light one on release; and the Plan tab's six-step timeline (guide, muscle check, quiz, sessions 1·2·3, core, breathing) under a week strip and level ring.
- **Onboarding**: 15 steps in the reference's order — goal with emblem, age busts, body types, a value page, heard-of-Kegels tiles, erection, a reminder warm-up with the real prompt, finishing sooner, sleep, habits (multi), stress, bladder and digestion (multi), four lessons, a "Building your plan" ring and checklist, and before/after strength bars.
- **Paywall**: soft (X after 1.5 s), no trial: 1 Month and 6 Months priced per day, an illustrative 12-week journey chart, what's in the plan with art, Free vs Premium, why it works, Terms / Privacy / Restore. Closing it opens a 15-minute 60%-off Yearly offer with min:sec boxes; the clock persists, a gold badge on the Plan tab reopens it, and it goes dead at 00:00.
- **Tempo**: `.smooth` 0.15–0.35 s, no overshoot; steps rise 12 pt and fade; answers hold 320 ms before moving on; chart and bars draw once in 0.8 s; Reduce Motion = fades, no loops, the pulse keeps its size and only changes colour.

### Rally — home workouts (`home-workout`, target `Rally`) — replica of Seven: 7 Minute Workout
- **Reference**: a replica of Seven's flow (14-step onboarding with a soft trial paywall mid-flow, Today, Plans, Progress, Settings), with our own name, words, palette and Sume art. None of its brand, logo, trainers or copy. Dropped for the no-API rule: the community (friends, clubs, challenges), the account, sign-up and email check, and bundle activation. The sign-up, email and profile steps become one local name step; bundle activation becomes the "You're all set" plan summary.
- **World**: a bright home gym poster: signal red on warm white by day, on deep navy at night. **Character**: upbeat, direct, coach-like.
- **Type**: SF throughout; large-title semibold for questions and workout names; SF Rounded bold for the countdown, streak and stats; monospaced digits for times and counts.
- **Palette**: accent red `#E5262B` (dark `#F23B35`, xcconfig), red wash `#FCE4E3` / `#3A1D27`, page `#F7F5F2` / `#0F1224`, surface `#FFFFFF` / `#1A1E36`, well `#EFECE8` / `#242944`, ink navy `#1B1F3B` / `#EEF0F7` (matches the art's outlines), secondary `#555A72` / `#A9AEC4`, rest blue `#2D6CDF` / `#6F9BF0`, done green `#1F9D6B` / `#4CC99A`.
- **Surfaces**: white 20 pt cards with a hairline edge and no shadow (navy at night); 12 pt option rows that take the red wash, a red border and a filled check when picked; the art sits on a soft round "well" stage; one red 54 pt primary button pinned at the bottom.
- **Navigation**: root routes onboarding questions → soft paywall (X continues free) → name, plan building, Health, plan summary → `TabView` with Today, Plans, Progress, Settings. The player is a full-screen cover; the paywall is a sheet behind every lock.
- **Signature**: Juno and Remy, two flat-vector partners in 24 poses each (22 exercises plus ready and cheer), who demonstrate every move and talk you through it with on-device speech (3-2-1, halfway, next move, form tip). Limitations from onboarding swap moves (no jumping → step jacks and marching; wrists → floor moves; knees → no squats, lunges or step-ups) and every swap is named. Streak hearts: three a month, a missed workout day costs one, the streak survives until they run out.
- **Onboarding**: 14 steps in the reference order: a four-page welcome (seven minutes, a plan built for you, streak hearts in place of the community page, a talking partner), goal, partner, fitness level slider with the partner changing pose, limitations, workout days, reminder time, notification warm-up, the paywall (9) and All plans (10), then name (11), "Building your plan" listing the user's own answers (12), optional Apple Health (13) and the plan summary (14).
- **Paywall**: soft, with an X that opens the app on the free Classic Seven. Partner art, "Your {plan} is ready", yearly (7-day trial, per-week price, Save %) and weekly rows above the fold, a "Free trial enabled" switch that flips between them, "See all plans" opening an All plans sheet, then four benefits; pinned trial button with Restore · Terms · Privacy. Pro unlocks the plan rotation, five more workouts, plan switching and two or three rounds.
- **Art**: Sume, Nano Banana Pro: one character sheet, 48 poses plus two push-up redraws, and the app icon (a white heart with motion strokes on red). Cut out locally to transparent 640 px PNGs. Rings, bars, hearts, calendar and confetti are drawn in SwiftUI.
- **Tempo**: `.smooth` 0.18–0.45 s, no overshoot. Steps rise 12 pt as they fade; the countdown digits roll each second and the ring fills through each phase; the move art crossfades between moves. Reduce Motion turns rises into fades, stops the ring's animation and skips the confetti.

### Grainbox — retro camera (`retro-camera`, target `Grainbox`) — replica of ism: Retro Camera & Vintage

- **Reference**: follows "ism: Retro Camera & Vintage" (ScreensDesign app 1757, 79 recorded screens) screen by screen: its flow, its layouts and its paywall chain. Name, cameras, films, copy and colours are our own, and the art is from Sume.
  - Nothing of its brand appears, and there are no real camera brand or model names.
  - Dropped: AI Edits, Remove BG, video import and trim, promo codes, the Instagram link, the tracking prompt and custom fonts. The README lists these.
- **World**: a small photo lab. Daylight is print paper; the camera, editor and collage maker are the darkroom.
  - **Character**: patient, tactile, a little nostalgic, never twee.
- **Type**: New York (the system serif, semibold) for titles; SF for everything else; all Dynamic Type.
- **Palette**:
  - Paper `#F4F1EB` (dark `#121110`); white cards (dark `#1C1A18`); raised `#E9E5DC` (dark `#282522`); ink `#1B1916` (dark `#F1EDE6`).
  - One tomato accent `#D9482B` (dark `#FF7A52`).
  - Gold `#B7862A` for the Pro lock.
  - Darkroom: near-black `#0E0D0C`, panels `#1C1A18`, controls `#2E2B29`, warm-white ink, a coral accent.
- **Surfaces**:
  - Prints have nearly square corners (4 pt), like paper. Cards are 20 pt; chips are 8–12 pt.
  - The system tab bar.
  - The camera, editor and collage maker are full-screen darkroom covers; the in-app paywall is a sheet.
- **Navigation**: `TabView` with Roll, Collage, Camera (centre), Mixes and Films. Settings opens from the menu button on Roll. Print detail is pushed.
- **Signature**:
  - The camera tab's row of four drawn cameras: Pocket, Ranger, Instant and Twin. Each loads a film, a crop and a border, and reshapes the viewfinder.
  - Every new print develops in from blank paper over 0.6 s.
- **Engine**:
  - 12 films as 33³ colour cubes from per-channel tone curves, split toning and saturation, each with its own grain and vignette.
  - Strength, ten adjustments, light leaks, flare, dust and scratches (drawn in code), three borders and six crops.
  - All of it lives in `Sources/Film`, with a macOS contact-sheet tool.
- **Onboarding**: 7 steps in the reference's order. Four show-me pages, then three try steps where the real engine applies Honey 200, the instant border and Pocket Flash to our photo. Fixed header (dashes) and fixed button.
- **Paywall**: soft. The chain runs offer → trial reminder (local notification permission) → trial timeline (Today / In 2 days / In 3 days, from the plan) → plans. The plans step has before and after, three benefits, weekly with a 3-day trial or yearly, a free-trial switch and an X.
- **Camera fallback**: when there is no camera, access is denied or access is not asked, the viewfinder says why and offers a photo picker. The shutter then develops the picked photo.
- **Tempo**:
  - `.smooth` 180–350 ms with no overshoot; the develop fade is 0.6 s.
  - The shutter blinks for 0.25 s.
  - Steps rise 10 pt and fade.
  - Under Reduce Motion: crossfades, no blink, prints appear at once.

### Brightwit — brain training (`brain-training`, target `Brightwit`) — replica of Clever: Brain Training Games
- **Reference**: a screen-by-screen replica of Clever's flow, layouts and paywall, with our own name, mascot, games, copy, colours and Sume art. None of its brand, characters or art. Its Game Center sign-in and achievements, tracking prompt and ads, web sign-in, peer percentages, social links, language switcher and game music are dropped or replaced by local versions (see the README).
- **World**: an evening study nook with Pip, an orange fox cub in a soft clay-toy render: ink-navy pages in dark, warm cream in light, and bright jewel-tone game tiles that look the same in both. **Character**: playful, encouraging, quick; never clinical, and self-check reports say they are not a diagnosis.
- **Type**: SF Pro Rounded throughout, heavy for scores, timers and titles; monospaced digits for every number that ticks. All Dynamic Type; the game boards cap at xxxLarge, everything else scrolls at the largest sizes.
- **Palette**: orange accent `#FF7A2F` (dark `#FF9550`) with near-black text on it; ink `#1E1B2E` (dark `#F4F2FF`); one colour per skill, each with a deep tile shade that carries white text in both modes (memory violet `#5B43D6`, speed red `#C8323F`, attention teal `#0B7A6D`, maths blue `#2563D0`, words pink `#C22B78`, logic amber `#A65800`); green `#16834F` / red `#C62F3B` answer fills; gold for bests and stages (Iron → Bronze → Silver → Gold → Diamond); game boards on a fixed navy `#1D2042`.
- **Surfaces**: rounded cards (24 pt) on the page; gradient game tiles with Sume art, a lock or "today" badge; a navy board panel behind every game; capsule primary buttons; system Liquid Glass tab bar.
- **Navigation**: `TabView` — Games, Workout, Tests, Brain. Game and self-check pages are pushed; a round, a workout and a self-check run as full-screen covers; Settings is pushed from the Brain gear; the in-app paywall is a sheet.
- **Signature**: the one-minute round — how-to card, target score, 3-2-1, a HUD with timer, score and level, a green/red flash and "+N" pop on every answer, then an end card with the score ring and a confetti burst for a new best; and the Brain tab's six-axis skill radar fed by saved scores.
- **Onboarding**: 8 steps in Clever's order — welcome with Pip and three facts, main goal, what to uncover about yourself (multi, picks the recommended self-check), areas to improve (multi, puts those games first), gender, age wheel, daily goal (5/10/20 min → 3/4/5 workout games), how you found the app.
- **Paywall**: soft (X to close), three pages — "Try Pro for free!" with Pip holding a trophy; a trial-reminder timeline that asks for notification permission and schedules a reminder a day before the trial ends; the offer with four benefits, Weekly + 3-day free trial ($7.99) and, one tap away, Yearly ($39.99, honest saving vs weekly). Locked games and self-checks open the same offer as a sheet.
- **Games**: six real mini-games, one per skill — Flash Grid (memory), Swift Match (speed), Ink Clash (attention), Number Rush (maths), Unscramble (words), Next in Line (logic); four free, two Pro, plus the game of the day free for all.
- **Tempo**: `.smooth` 0.15–0.35 s, no overshoot; answer flash 0.18 s; digits roll with `numericText`; one confetti burst for a new best or a finished workout; achievement banner holds 2.6 s; Reduce Motion = fades and colour only, no loops.

### Ebbly — breathing exercises (`breathwork`, target `Ebbly`) — replica of Breathwrk: Breathing Exercises
- **Reference**: a screen-by-screen replica of Breathwrk's flow (14-step onboarding with the breath test, hard trial paywall, Home / Explore / Progress / Profile), with our own name, words, palette and Sume art. None of its brand, logo, coach photos, voices or copy. The account step after the paywall is removed; the ATT step becomes a local "How do you feel right now?" check-in.
- **World**: dusk over water, warm coral light fading into violet. **Character**: calm, warm, plain-spoken.
- **Type**: SF Rounded throughout (hero, display, title, headline, body, caption, label), monospaced digits for counts and clocks; one italic serif line for the welcome emphasis and the quote of the day.
- **Palette**: accent coral `#C8452D` (dark `#FF8A6B`, xcconfig), violet `#6A45D9` / `#B59CFF`, page gradient `#FFF1E8` → `#EEE6FF` (dark `#150E33` → `#2B1450`), surface `#FFFFFF` / `#251A4A`, ink `#1E1638` / `#F5F0FF`, secondary `#5D5579` / `#BDB3DB`. Dusk (onboarding, paywall, player, breath test): `#160F3D` → `#3B1D6E` → `#7C2C74` with coral `#FF7A59`, peach `#FFB38A`, lilac `#CDB8FF`, white ink. Breath gradient `#FF8A5C` → `#E0457B` → `#7B4BE0` on the Start orb, streak dots, trial badge and calendar days.
- **Surfaces**: onboarding, paywall and the player always sit on the dusk gradient in dark; the four tabs use the light page gradient with white 24 pt cards (dark: deep violet). 56 pt white capsule button on dusk, coral capsule in the tabs. Dusk option rows are translucent white 16 pt rows that turn solid white when picked; multi-answer rows also carry a ring that becomes a coral check. Painted category tiles with a dark scrim and a heart.
- **Navigation**: root routes onboarding → hard paywall → four tabs (Home, Explore, Progress, Profile). The player is a full-screen cover from any exercise, routine or the daily Start. Reminders and Favorites open as sheets from Home and push from Profile; categories push from Home; the breath retest is a sheet from Progress.
- **Signature**: the orb, a coral-to-violet glow that grows on the in-breath, holds still, and shrinks on the out-breath, driven by one clock that also fires the cues, haptics and spoken words. The Breath Score: one slow out-breath timed with press-and-hold, scored 0–100 on a ring, retaken from Progress. The big gradient Start circle on Home.
- **Onboarding**: 14 steps in the reference order: welcome, "breathing is essential", "most of us breathe shallowly", "a few minutes help", "longer breaths out help you settle" (with art), check-in, goals (multi), an illustrative slow-breathing chart labelled as not data, the breath test, the Breath Score with confetti and Try again, time of day with a press-and-hold high five, reminders warm-up with a sample notification and the system prompt, "Building your plan" listing the user's own answers, and the plan. Back sits only in the header.
- **Paywall**: hard. Orb art, headline, three benefits, plain facts (12 exercises, 4 routines, 100% offline) in place of reviews, yearly with a 7-day trial badge and monthly side by side (stacked at accessibility sizes), the trial line, footnote, a pinned "Start my 7-day free trial" button ("Subscribe for $9.99 a month" on monthly) with Restore · Terms · Privacy beneath. No close.
- **Art**: Sume, Nano Banana Pro: six category paintings (calm, sleep, energize, focus, relief, balance), the orb, an unwind scene and the app icon. Rings, charts, waves and the orb glow are drawn in SwiftUI.
- **Audio**: bundled cues synthesized by `scripts/make-audio.py` (glide in and out, hold chime, finish bell, tick, two soundscape loops) plus the on-device speech voice for spoken cues.
- **Tempo**: `.smooth` 0.18–0.6 s, no overshoot. The orb is the only loop and follows the breath pattern exactly (cosine ease between phases). Reduce Motion keeps the orb at a fixed size and breathes its glow and label instead; confetti is skipped; steps crossfade.

### Tonic — tuner, lessons and chord tools (`tuner`, target `Tonic`) — replica of Tuner Pro: Guitar Tuner & Tab
- **Reference**: a screen-by-screen replica of Tuner Pro's flow, layouts and soft trial paywall, with our own name, copy, colours and Sume art. It uses none of the reference's brand or pictures. No API: the Chords AI "analyze a song" feature, the tabs catalogue, accounts, tracking and the cross-promo bundle are dropped. Lesson audio is synthesized on the phone, and pitch detection (YIN) runs on device.
- **World**: a stage after hours: instruments under neon strip light. **Character**: focused, encouraging, quick; a practice buddy.
- **Type**: SF Pro, with rounded heavy for the note name and monospaced digits for cents, BPM and timers. All of it is Dynamic Type. Dense rows (lesson buttons, game results) are capped where they would break. The tuner header, the tool cards and the Reference A4 row stack at accessibility sizes.
- **Palette**: dark only.
  - Page `#07080C`, cards `#12141C`, neon cyan accent `#2EE6FF`.
  - Green `#4DFFA6` for in tune and right answers, red `#FF4D6D` for off and wrong, amber for close.
  - Violet `#9B5CFF` for Learn levels and the chord tools, ember `#FF8A3D` for Practice levels.
  - Magenta for the downbeat, gold for stars.
  - Accents carry a soft neon glow. The launch colour matches the page.
- **Surfaces**: rounded cards (20 pt), pill buttons in the accent, glowing selection borders, chord diagrams and tab staff drawn in SwiftUI, and the system Liquid Glass tab bar. The game levels sit on a turning sunburst.
- **Navigation**: `TabView` with Tuner, Learn, Tools and Settings.
  - The lesson player and the chord game are full-screen covers.
  - The instrument picker, the streak flow and the in-app plans are sheets.
  - The metronome, chord library and game sets push.
- **Signature**: the tuner. A −50…+50 cent needle dial follows the pitch, with the note name in a pill. The instrument's headstock has one glowing button per string; each turns green with a ring once tuned. There is a success tap on each in-tune string and a heavy tap and banner when all are in tune. AUTO picks the string.
- **Onboarding**: four feature slides (tune anywhere, tunings and instruments, lessons, chord memory), then the instrument grid with 7 headstocks, then the microphone prompt, then the paywall.
- **Paywall**: soft, with a trial.
  1. An intro page with a phone mockup.
  2. A reminder before the trial ends, using the real notification prompt.
  3. The trial timeline (today, reminder day, billing day).
  4. The plans: a "Free trial enabled" switch toggles Weekly $6.99 with a 3-day trial or Yearly $29.99, and "Due today" updates with it.
  The X opens the app. Locked tunings, courses and sets reopen the plans.
- **Tempo**: `.smooth` 0.12–0.35 s with no overshoot.
  - The needle uses 0.22 s and beat lights 0.12 s.
  - Pages slide 24 pt and fade.
  - An answer holds for 0.9 s.
  - Rings and stars draw once over 0.8 s.
  - The onboarding art breathes and the sunburst turns slowly.
  - Reduce Motion gives fades and stops the loops; the needle jumps.

### Hushday — migraine and headache diary (`migraine-diary`, target `Hushday`) — replica of Migraine Buddy
- **Reference**: a screen-by-screen replica of Migraine Buddy's onboarding, paywall type, tabs, quick-step attack log, records calendar and list, reports and doctor export, with our own name, copy, colours and Sume art. None of its brand or pictures. No API: the weather and barometer feed, community chats and percentages, the account, research sharing and any AI are dropped; the doctor report is a PDF made on the phone; articles and programs are written for the app and bundled. Medical wording throughout: a diary, not a diagnosis; generic medicine names, no doses suggested, charts are plain counts.
- **World**: a quiet room at dusk: deep teal, a soft lamp of apricot. **Character**: gentle, steady, low-effort; someone in pain should be able to log with one hand in a dim room.
- **Type**: SF Rounded for everything, rounded digits for timers, pain numbers and stats. All Dynamic Type; dense rows (calendar, step header, tab bar, stat tiles, footer buttons) are capped where they would break.
- **Palette**: starts dark: deep teal page `#0E1B1A`, teal cards `#172826`, teal accent `#6FCDB9` (light theme: warm paper `#F6F1EA`, white cards, teal `#22766A`); apricot `#F2A07B` for an attack in progress and for Plus. Pain is a single green → red ramp (0–10), always paired with its number. The PDF is always light.
- **Surfaces**: rounded cards (22 pt), solid teal fills for picked tiles and chips, teal rounded-rect buttons, a floating Liquid Glass capsule tab bar with a raised round bolt button in the middle; the log flow is a full-screen cover; sheets for dose, add/arrange items, export and upgrade.
- **Navigation**: Home · Discover · (log) · Records · Reports. Profile is the menu button on Home, Reminders the bell. Discover programs, articles and lessons push.
- **Signature**: the attack log — one calm step per screen (time · pain · a drawn head with 14 tappable areas front and back · symptoms · possible triggers · medication with amount and time · what helped with ratings · notes), a pain column with a face that morphs between levels, then a summary card per step; and the Records calendar, each day filled with its highest-pain colour.
- **Onboarding**: 5 steps in the reference's order — welcome (no sign-up), a notifications warm-up with the real prompt, region with consents (it only renames medicines), goals (up to two) and a privacy page with the not-a-diagnosis note.
- **Paywall**: soft (X after 1.5 s), Free Trial: hero art, a turning feature carousel, Monthly / Annual "Save 60%" / Annual with 7 days free, trial wording on the button, Terms / Privacy / Restore; a "Welcome to Plus" moment after buying. Plus unlocks the pattern charts in Reports and two Discover programs; logging, records, the calendar, basic charts and the doctor PDF stay free.
- **Tempo**: `.smooth` 0.15–0.35 s, no overshoot; onboarding steps rise 12 pt and fade; log steps slide in the direction asked; bars grow in once over 0.8 s; Reduce Motion = fades, charts drawn at once, carousel still.

Addendum (Dec 11): neutral `painUnlogged` / `onPainUnlogged` tokens mark attack days with no pain logged (calendar, legend, Home dots). Large-text layouts: `StatGrid` one column at accessibility sizes, `TimeStep` rows use ViewThatFits.

### Quire — sketchbook (`sketchbook`, target `Quire`) — replica of Paper: Sketch, Draw & Create
- **World**: a moss-green desk with hardback journals on it; open one and you are in a dark studio with one warm sheet of paper. **Character**: calm, crafted, a little bookish. The covers are the bright thing on the desk; the page is the bright thing in the studio.
- **Type**: New York (serif) bold for titles and onboarding headlines, SF Pro for labels and body, monospaced digits for counts.
- **Palette**: desk `#3F6B5A` (dark `#1C2622`), paper `#F7F4EE` (the page, both themes), studio `#161518`, ink `#1C1A17`, accent marigold `#E8A030` (dark `#F2B54A`) with ink-dark text on it.
- **Art**: eight journal covers, six workbook covers, three onboarding illustrations, the paywall's sketchbook stack and the icon, all one paper-cut gouache collage style (Sume, Nano Banana 2.1; 19 images plus one background removal, $0.78).
- **Navigation**: no tab bar. Home is a snapping shelf; journal, workbooks and How to Use push from it (zoom transition from the cover); the canvas and paywall are full-screen covers; everything else is a sheet.
- **Onboarding and paywall**: the reference's three illustrated slides plus a local closing slide (in place of its account sign-up), then its soft paywall: "Free access enabled" switch, Due today $0.00, Weekly "Most popular" and Yearly cards, Other plans, X to close.
- **Core**: PencilKit on a fixed 768×1024 page with a paper/ruling/photo layer under the ink; pencil, fountain pen, marker, felt pen, watercolour, crayon, eraser, cut; three sizes each; palettes and a colour mixer; edge-swipe page turns; image, PDF and Photos export; Start Here lessons, daily prompts, six workbooks, private journals behind a Keychain code.
- **Tempo**: `.smooth` / `.spring(bounce: 0)`; side journals scale and dim off-centre; a turned page slides in from its edge; the picked tool rises from the tray; Reduce Motion = fades.
- **Large text**: Dynamic Type is capped at `Theme.typeLimit` (accessibility1) on the root and on each sheet and cover; at accessibility sizes the Home card stacks and New journal shows only its icon (labelled for VoiceOver).
- **Private journals**: any action on a locked journal (share, customise, delete, make public) and the Private journals settings screen ask for the code first. Private journals need a signed build for the Keychain.

### Thankly — gratitude journal (`gratitude`, target `Thankly`) — replica of Gratitude: Self-Care Journal
- **Reference**: a screen-by-screen replica of Gratitude: Self-Care Journal's onboarding, soft trial paywall, four tabs and avatar profile sheet, with our own name, copy, colours and Sume art. None of its brand or pictures. No API: the stock photo library, sign-in, backup, ambient music, courses, podcast and newsletter are dropped; vision boards use the person's own photos, "Existing User" restores purchases, read-aloud is the on-device voice and recordings stay on the phone. All quotes are public domain; no testimonials or user counts.
- **World**: a soft paper notebook at dawn: pastel pages, a little seed-sprout mascot (Pip) drawn from one character sheet. **Character**: warm, unhurried, kind; a friend who reminds you, never a guilt trip.
- **Type**: SF Rounded bold for titles and big numbers, New York serif for prompts, entries and quotes (the notebook voice), SF for body and labels, monospaced digits for streaks and prices. All Dynamic Type; dense rows (paywall actions, player controls, floating buttons) are capped at accessibility 2.
- **Palette**: light first: warm ivory page `#FBF7F2`, white cards, violet accent `#6A4FC9` (dark: late-evening plum `#16121D`, plum cards, lilac `#B7A6FF`); six pastel papers (butter, mint, blush, sky, lilac, peach) with deep twins for dark mode; green for progress and done ticks, flame orange for the streak, eight strong card colours for affirmations. Painted Zen landscapes and the player stay full colour in both themes.
- **Surfaces**: 20 pt rounded cards on pastel paper, raised option rows that take an accent wash, outline and tick when picked, capsule buttons, a floating "Write Entry" / "New section" pill, system Liquid Glass tab bar; the player and the vision reel are always dark.
- **Navigation**: `TabView` — Journal, Affirmations, Daily Zen, Vision Board. The avatar on every tab opens Profile & Settings as a sheet; the flame and trophy push My Streaks and Challenges; the entry editor, card editor, vision setup and paywall are sheets; the player and reel are full-screen covers.
- **Signature**: the journal page — today's prompt on butter paper, an editor whose whole page takes the chosen paper colour, New Prompt / Show All, up to six photos, and a "Splendid!" celebration with streak tiles; and the affirmation player, one card at a time with segment progress, loop, read-aloud and the person's own 15-second recording.
- **Onboarding**: launch quote, then 9 steps in the reference's order — welcome (Get Started / I already have a subscription), four privacy promises, name, new to journaling (auto-advance), why journal (multi), grateful for what (multi, with icons), three benefits, two daily reminders with the real prompt, and "You're all set" with the real bundled counts.
- **Paywall**: soft (X after 2.5 s): "How your free trial works" as a four-node timeline (set up ✓ struck through, today, day 5 reminder, day 7 with the real date), price line, "Start my 7-day free trial", "View all plans" (Yearly with trial, Monthly), Restore / Terms / Privacy. A trial opens a confetti "Your 7-day free trial has started" page and schedules a real reminder two days before it ends. Locked decks, challenges and a second board reopen it as a sheet.
- **Tempo**: `.smooth` 0.15–0.35 s, no overshoot; steps rise 12 pt and fade; single answers hold 320 ms before moving on; benefits, timeline and Zen cards rise in once, 80 ms apart; player slides crossfade over 0.6 s; reel photos push in over 4 s; Reduce Motion = fades, no loops, confetti still.

### Lithe — stretching and mobility (`stretching`, target `Lithe`) — replica of Stretching Mobility: STRETCHIT
- **Reference**: a replica of STRETCHIT's flow (a coach-hosted 15-step chat onboarding, a soft trial paywall, a calories step and a program offer, then Home, Classes, Programs, Activity and Search), with our own name, words, palette, coach and Sume art. None of its brand, logo, trainers, videos or copy. Dropped for the no-API rule: log in and the account, Apple Music, streamed video, downloads and casting, and compete-with-friends and community challenges. The month-long community challenge becomes a local program (30 Days of Splits). The Trainers filter becomes Focus, the notification prompt moves from launch to the first reminder switch, and the yoga wheel prop becomes Wall.
- **World**: a quiet studio at dusk: plum on warm oat by day, an aubergine room at night; the player is always the dark room. **Character**: calm, encouraging, unhurried.
- **Type**: SF throughout; SF Rounded bold for titles, the hold timer, points and stats; monospaced digits for times and counts.
- **Palette**: accent plum `#7B3F8C` (dark `#C08AD8`, xcconfig), plum wash `#F2E7F4` / `#3A2442`, page oat `#F7F3EF` / `#140E18`, surface `#FFFFFF` / `#211926`, well `#EEE7E8` / `#2E2434`, ink aubergine `#2B1B33` / `#F3ECF5` (matches the art's outlines), secondary `#5F5167` / `#BCB0C3`, bolts amber `#C77A12` / `#F2B54A`, done green `#2E8B62` / `#5FCB96`, chat bubble `#ECE5EE` / `#2A2130`. Player: background `#1B1220`, stage `#2B1E33`, accent lilac `#D9A6EC`.
- **Surfaces**: white 22 pt cards with no shadow; 20 pt chat bubbles (Noa's on the left with her avatar, yours on the right); answer pills outlined in plum that fill with a check when picked; art on a soft plum stage; one plum 54 pt primary button pinned at the bottom.
- **Navigation**: root routes chat → soft paywall (X continues free) → calories and program offer → `TabView` with Home, Classes, Programs, Activity and Search (search role). The avatar in every header opens Profile, the gear opens Settings. Class and program pages present their own paywall sheet and player cover; the player is full screen.
- **Signature**: Noa, a flat-vector coach in 25 poses and moods, hosts the chat and every class. In the player she breathes in the pose (a slow 3 % scale), reads each cue aloud and calls "switch sides" halfway through sided poses. Your level scales every hold. Help me choose picks a class in three taps. Progress photos (camera or library) and self-reported milestones (splits, touching your toes) stay on the phone.
- **Onboarding**: 15 steps in the reference order: welcome, a chat intro, then main goal, where to start, stretching familiarity, flexibility, your day, exercise frequency, birth date, activities (multi), sleep, water and sex, each as a Noa bubble with pill answers; "Building your program" (a ring to 100 % with your answers ticked off and the program named); the trial timeline (Today, Day 5, Day 7). Back on every chat step, an "n/15" bar, resume on relaunch.
- **Paywall**: soft, with an X that opens the app on seven free classes and the Full Body Health program. Noa in the program's pose, "Unlock your {program} program", yearly (7-day trial, per-week price, Save % against monthly) and monthly rows, four benefits, pinned button with Restore · Terms · Privacy. Pro unlocks the other 21 classes, the other programs and the 30-day challenge.
- **Art**: Sume, Nano Banana Pro: one character sheet, three style tests, 24 poses in a batch, two redraws, and the app icon (a white silhouette in a standing side bend on plum). 30 generations, $3.90; 27 assets shipped (25 poses and moods, the avatar crop, the icon). Cut out locally to transparent 640 px PNGs. Rings, bars, bolts, day circles and confetti are drawn in SwiftUI.
- **Tempo**: `.smooth` 0.18–0.35 s, no overshoot. Chat lines type for 650 ms, then rise 10 pt; pills fill; digits roll; the hold ring fills each second and the pose crossfades while Noa keeps breathing. Reduce Motion turns rises into fades, stills the typing dots and the breathing, stops the ring's animation and skips the confetti.
