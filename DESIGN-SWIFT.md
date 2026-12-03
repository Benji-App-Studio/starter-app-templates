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

### Lean Hours — fasting timer (`fasting-timer`, target `LeanHours`)
- **World**: the night sky over an observatory; a slow dawn. **Character**: quiet, nocturnal, patient. Dark is the default appearance.
- **Type**: Sora (light for the big timer, semibold for labels); system SF body.
- **Palette**: night `#0B0F1E`, surface `#141A2E`, ink `#EEF1FA`, muted `#8D93AD`, accent dawn blue `#5B86F2`, goal gold `#F2B84B`. Light: pale dawn `#F3F4F8`, accent `#2F5FD0`.
- **Surfaces**: one deep background with a single-hue vertical tone shift; controls in Liquid Glass (`glassEffect`) floating over it, nothing else raised. History and Settings lay rows on the sky with hairlines and a symbol column, titled in Sora Light at display size.
- **Navigation**: no tab bar. One timer screen; History and Settings open as sheets from glass toolbar buttons.
- **Signature**: hold to start (a ring fills under the finger in 0.8 s); hour ticks around the ring; the elapsed arc turns gold at the goal marker; each night is a moon lit by its share of the goal, full and gold only when reached. Phase labels by time only ("Hour 12"), no physiology claims.
- **Onboarding**: the ring stays at the top and answers move it (picking 16:8 sweeps the arc to a 16-hour window); questions change beneath it.
- **Paywall**: the ring in its gold, goal-reached state, personalised ("Your 16:8 plan"); plans as glass capsules.
- **Tempo**: slow, 0.5–0.6 s ease-out.

### Sipwell — water reminder (`water-reminder`, target `Sipwell`)
- **World**: a glass of water on a sunny windowsill. **Character**: fresh, gentle, light.
- **Type**: SF Rounded throughout (semibold numerals).
- **Palette**: `#EEF6FB`, ink `#0F2A3D`, secondary `#5E7A8C`, accent `#1E8FCB`, water `#7FD3F5`. Dark: `#0A1A26` / `#11283A`.
- **Surfaces**: airy, almost no containers, hairline rows on the page; the glass is drawn with `Canvas` (two slow sine layers via `TimelineView`, the one ambient loop) with its measuring scale printed beside it, and the goal stands under it as 250 ml glasses on a sill, the next one a row to pour. History shows the week as seven still glasses on a windowsill; Settings is plain rows with one raised goal panel and a reminder timeline. Empty screens keep that shape with every glass empty.
- **Navigation**: `TabView` — Today, History, Settings — with cup buttons in a `tabViewBottomAccessory` so pouring is one tap from anywhere.
- **Signature**: tapping a cup raises the level over 0.8 s; the wave amplitude rises and decays calmly (damped, no bounce) with a soft haptic.
- **Onboarding**: the glass is the progress indicator, filling a quarter with each step; the daily goal step computes litres and reminder times.
- **Paywall**: the glass full, "2.4 L a day, 8 reminders from 8:00"; plans as two plain rows.
- **Tempo**: gentle, 0.4–0.8 s.

### Setlog — workout log (`workout-log`, target `Setlog`)
- **World**: the gym floor: chalk, steel plates, a scoreboard. **Character**: dense, serious, fast. Dark is the default appearance.
- **Type**: Barlow Condensed (semibold/bold) for numbers and headings, screen titles as a 48 pt condensed masthead; Barlow for body.
- **Palette**: `#0F1012`, surface `#1A1C20`, ink `#F2F2F0`, muted `#8E9096`, accent chalk amber `#F2A93B`, PR red `#E5484D`. Light: concrete `#F1F1EF`, accent `#B9740F`.
- **Surfaces**: tables, not cards: hairline grid, 8 pt corners, sticky section headers, no shadows. Home prints the week as a set table (one numbered row per planned session, each with its set blocks) above a week board (sets, volume and time against their targets, each with a meter); every routine and session carries a row of set blocks (PRs red); dashed add rows; Settings is steel tables.
- **Navigation**: `TabView` — Home, Routines, History, Settings; the active workout is a full-screen cover.
- **Signature**: the live set table: weight and reps steppers you can also drag sideways to scrub, a check that completes the set and starts the rest timer whose bar drains; PR badge fades in when beaten.
- **Onboarding**: rapid chip answers; a small set table at the top previews the plan and updates with each answer.
- **Paywall**: scoreboard numbers ("156 workouts a year"); plans as two rows of the set table.
- **Tempo**: the fastest, 0.15–0.22 s.

### Nightmix — sleep sounds (`sleep-sounds`, target `Nightmix`) — replica of BetterSleep
- **World**: a night sky with a sleepy dormouse. **Character**: soft, slow, kind. Dark by default.
- **Type**: SF Pro Rounded bold for the night pages and big titles, rounded semibold for card titles, monospaced digits for times and prices.
- **Palette**: night pages `#0D0B2B` → `#3B2675`, moon `#F2C46B`; tabs night `#0B0A1A`, surface `#16142B`, ink `#ECEAF7`, accent lavender `#8A7CFF` (light `#F4F2FB` / `#5B4BD6`); sound tiles on sand `#EFE6DA` / `#2A2547`.
- **Art**: Dozy the dormouse in five poses, 27 painted sound icons, night skies and scene covers (Sume, Nano Banana Pro). 27 synthesized sound loops, ten free.
- **Navigation**: `TabView` — Home, Sounds, Sleep (centre), Insights, Library, with a mini player as the bottom accessory.
- **Onboarding and paywall**: BetterSleep's 20-step flow and its two-page 7-day-trial paywall.
- **Tempo**: `.smooth` / `.spring(bounce: 0)`; pages rise 12 pt as they fade; curves draw over 2.4 s; Reduce Motion = fades, no drawing.

### Daymood — mood journal (`mood-journal`, target `Daymood`)
- **World**: a paper journal with watercolour washes of the day. **Character**: warm, personal, reflective.
- **Type**: Newsreader (serif) for screen titles (Medium 36), headings (Medium 20), journal text and an italic date line over each title; system SF for controls.
- **Palette**: `#FBF7F2`, ink `#2A2320`, secondary `#6F645D`, accent rose `#B94E6E`; mood scale `#5B6CC8` `#7FA7D9` `#A9A28C` `#E9A54B` `#E2685A`; destructive brick `#A63D2C` (dark `#E8907F`). Dark: `#1A1614` / `#241F1C`.
- **Surfaces**: paper with wide margins, no cards; the moment is the whole screen taking a faint wash of the current mood. Days are watercolour dabs, lists are ruled rows, each month carries a strip of its moods, and Trends draws the mood line over five faint mood bands.
- **Navigation**: `TabView` — Today, Journal, Trends, Settings.
- **Signature**: drag a handle along a curved arc; the drawn face's mouth morphs and the screen's wash crossfades to the mood. Year in pixels on Journal, with today's blank day leading the page as the way to write it.
- **Onboarding**: conversational, like journal prompts: the previous question and answer shrink into one quiet line and the next prompt appears beneath it.
- **Paywall**: a year in pixels that fills once with colour; serif headline.
- **Tempo**: soft, 0.4–0.5 s colour crossfades.

### Clearstreak — quit habit (`quit-habit`, target `Clearstreak`)
- **World**: clean air and a trail with milestone markers. **Character**: steady, encouraging, clear.
- **Type**: Manrope (bold for the counter and 36 pt screen titles, medium for labels); system SF body.
- **Palette**: `#F4F7F5`, ink `#12251D`, secondary `#5D6F67`, accent `#0F8A5F`, milestone gold `#C9922E`. Dark: `#0E1714` / `#16221E`.
- **Surfaces**: the "elevation" app: large 28 pt panels with a two-layer neutral shadow (tight contact + soft ambient), used for the counter and the craving card only; before a run the start card takes that elevation and leads the Counter screen. Settings symbols sit in sunken wells.
- **Navigation**: `TabView` — Counter, Milestones, History, Settings.
- **Signature**: a live time-free counter whose digits roll each second; money kept counting up; milestones on a vertical trail that fills with time, each marker showing what it is worth at your own rates; the route of all ten markers in the counter panel; every run as a strip on History; a craving button opening a full-screen breathing circle (the one ambient loop, while open).
- **Onboarding**: a counter preview at the top waits at 0; each answer adds a line of what you will save beneath it.
- **Paywall**: your first four milestones dated from today on the trail.
- **Tempo**: steady, 0.35 s.

### Deepflow — focus timer (`focus-timer`, target `Deepflow`) — replica of Focus Friend
- **World**: a storybook bakery in the sky, with Pip baking while you focus. **Character**: cosy, playful, rewarding.
- **Type**: Grandstander ExtraBold and SemiBold, always in capitals, Dynamic Type.
- **Palette**: sky peach `#F9DCCB` → lilac `#E6D6F2` (night `#2B1E3D` → `#3E2A4F`), plum ink `#3B2340`, cream `#FBF1DC` cards, coral `#D9604F` accent, sage `#8FAE86` for buy and collect, honey `#E9A84C` badges.
- **Surfaces**: cream cards with a 3 pt plum outline on a solid 6 pt plum edge; buttons are printed slabs that press down onto their edge.
- **Navigation**: one room screen (Pip, the timer, the furniture) with Shop, Settings and the Pro paywall as sheets.
- **Signature**: a focus session bakes cookies that buy furniture and looks for Pip in the Shop.
- **Onboarding**: a 16-beat story; Pip's line types on.
- **Tempo**: zero-bounce springs and `.smooth`, 0.28–0.5 s; cards drop 28 pt and fade; Pip breathes slowly; Reduce Motion = no loops, no typing, fades only.
