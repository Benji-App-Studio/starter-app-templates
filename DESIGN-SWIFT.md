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

### Tallyo — expense tracker (`expense-tracker`, target `Tallyo`)
- **World**: a paper ledger and a bank statement; ink, ruled lines, a fountain pen. **Character**: calm, exact, adult.
- **Type**: DM Serif Display for money and screen titles; system SF for everything else.
- **Palette**: paper `#F4F2EC`, ink `#14211D`, secondary `#5E6A64`, accent ledger green `#1F6F5F`, over budget `#B8452E`. Dark: `#101614` / lifted `#18201D`, accent `#6FB59E`.
- **Surfaces**: cardless. Content sits on the paper separated by hairline rules like ledger lines; amounts align right in one tabular column. Every tab opens with a serif masthead over a double rule; totals are written as sums; empty pages keep their ruled lines, with an add line where the first entry goes. The only raised object is the keypad sheet.
- **Navigation**: `TabView` — Today, Budgets, Report, Settings.
- **Signature**: the "left today" serif number over a month runway; adding an expense on a custom keypad (no system keyboard) with a category strip; on save the number counts down with `numericText`. The daily number is written as a sum under the runway; an ink tick on each Budgets arc and meter marks where spending should be by today.
- **Onboarding**: the page is a ledger. Each answered question collapses into one ruled line at the top ("Monthly budget ........ $2,750"), and the next question is written in below it. Last step: "Your daily number" computed from the answers.
- **Paywall**: a printed statement: dotted leaders between plan and price, trial dates as statement lines (Today / Day 5 reminder / Day 7 billed).
- **Tempo**: calm, 0.30–0.40 s smooth.

### Daily Dots — habit tracker (`habit-tracker`, target `DailyDots`)
- **World**: a pegboard of dots; a wall calendar you fill in. **Character**: playful, precise, tactile.
- **Type**: Bricolage Grotesque (display, semibold/bold; screen titles at 40 pt); SF Rounded for body.
- **Palette**: `#F7F6FB`, ink `#17152B`, secondary `#6E6A86`, accent violet `#5B4BDB`, streak amber `#E59A2F`. Dark: `#121120` / `#1C1A2E`, violet `#9C90FF`.
- **Surfaces**: chunky habit tiles that feel like keys set into a board: continuous 22 pt corners, a hairline edge and a short, tight neutral shadow under them (y 2, radius 1) — physical, not floaty. Empty slots are dashed sockets a step below the board and are themselves the action; Settings groups are keys, never a stock grouped form.
- **Navigation**: `TabView` — Today, Progress, Settings.
- **Signature**: press and hold a tile; a ring fills over ~0.6 s with rising haptic ticks and completes with a check symbol replace (no pop). Every key carries this week as pegs; Progress has a two-week pegboard (seated peg = done, open hole = missed, pinhole = not due). Year grid per habit on the detail screen.
- **Onboarding**: four dots at the top are the progress and fill as you go. Questions are answered by choosing tiles in a two-column grid (tiles turn to their selected state). Plan step: your four habits laid out as a small board.
- **Paywall**: a month of dots that fills in once, in sequence, as the one entrance; plans as two tiles side by side.
- **Tempo**: crisp, 0.20–0.28 s.

### BiteCount — calorie counter (`calorie-counter`, target `BiteCount`)
- **World**: the Nutrition Facts label: heavy black rules, bold numerals, grams in a column. **Character**: blunt, confident, clean.
- **Type**: system SF Pro: compressed black for mastheads, the ring numeral and big figures (the label's own type), heavy/black elsewhere, SF Mono for gram values.
- **Palette**: `#FAFAF8`, ink `#0E0E0E`, secondary `#6B6B66`, accent `#E0532F`; protein `#2F6FD6`, carbs `#C98E14`, fat `#2E9A63`. Dark: `#0A0A0A` / `#161616`.
- **Surfaces**: printed and flat: a thick rule under section titles, 1 pt rules between rows, no shadows anywhere. A boxed Nutrition Facts panel under the ring (share of the plan per row), a boxed stat row on History and a boxed plan card in Settings; empty slots are dashed plus squares, and an empty day still prints every meal with its suggested budget.
- **Navigation**: `TabView` — Today, History, Settings; logging in a sheet.
- **Signature**: calories-left ring with three macro rings inside that trim to their new value on every log; week strip with a tiny ring per day.
- **Onboarding**: each question is a new label section with its heavy rule drawing across once. Plan step: your daily targets set as a full nutrition label.
- **Paywall**: "Your plan" as a label table (benefits as rows with values), plans as two label rows.
- **Tempo**: minimal, 0.20 s; rings 0.6 s smooth.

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

### Nightmix — sleep sounds (`sleep-sounds`, target `Nightmix`)
- **World**: a dark bedroom where sound is coloured light. **Character**: soft, slow, enveloping. Dark is the default appearance.
- **Type**: system SF Pro; screen and section titles and the mix name in SF Pro expanded light; ultralight for the big figures; regular for body.
- **Palette**: `#0B0A1A`, surface `#16142B`, ink `#ECEAF7`, muted `#8C88A8`, accent lavender `#8A7CFF`; each sound owns a hue used in the mesh.
- **Surfaces**: almost no containers; sound tiles are soft discs filled at low opacity with their hue; lists and Settings are rows on the page with hairlines; colour lives in content drawn in the sounds' hues (tonight's band, mix tiles, the week on the clock); empty places are dashed slots that are the action.
- **Navigation**: `TabView` — Mix, Saved, Nights, Settings.
- **Signature**: a `MeshGradient` behind the player built from the mixed sounds' hues, its points drifting very slowly (the one ambient loop, static under Reduce Motion); vertical drag on a sound sets its volume arc; a fade-out timer dial. Real audio: loop the bundled `.m4a` files with AVFoundation, background audio mode, fade out at the timer.
- **Onboarding**: full-bleed mesh behind; each answer recolours it; questions fade slowly.
- **Paywall**: the mesh as the hero with tonight's mix named; plans as glass capsules.
- **Tempo**: slow, 0.6–0.8 s.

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

### Deepflow — focus timer (`focus-timer`, target `Deepflow`)
- **World**: a kitchen timer under a warm desk lamp. **Character**: tactile, minimal, warm.
- **Type**: Unbounded for the timer digits, the rim numerals, the figures and the screen titles (History, Settings); system SF for the rest.
- **Palette**: `#FAF6F1`, ink `#1D1712`, secondary `#7A6E64`, accent burnt orange `#C2410C`, break `#2E7D6B`. Dark: `#17120E` / `#211A15`.
- **Surfaces**: nearly none; the dial is the screen, its minutes printed on the rim. During a session the background deepens and every control except pause recedes. Today's plan sits above the dial as one small dial per session, dashed until done; History is the week as stacked session blocks under a dashed goal line; Settings is ruled rows on paper with one raised "Your dial" plan card.
- **Navigation**: `TabView` — Focus, History, Settings — with the tab bar hidden while a session runs.
- **Signature**: drag around the dial to set minutes with a detent tick (haptic) per minute; the dial unwinds as time passes.
- **Onboarding**: the dial stays on screen and turns to the length you pick; the other questions change beneath it.
- **Paywall**: the dial with a day's goal dots filled; plans as two plain rows.
- **Tempo**: damped and physical, 0.3–0.45 s, no overshoot.
