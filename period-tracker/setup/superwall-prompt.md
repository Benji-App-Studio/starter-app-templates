Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the price page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` and `paywall-dark.jpg` are the page. `paywall-light-scrolled.jpg` is the same page further down. `paywall-light-doctor.jpg` is the page after a tap on the page for the doctor.
   - `page-flower-light.jpg`, `page-poses-light.jpg` and `page-doctor-light.jpg` are three sheets of paper, and `page-flower-dark.jpg`, `page-poses-dark.jpg` and `page-doctor-dark.jpg` the same in dark. This is the art to upload.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Places are measured from the top of the screen. Let the page stretch to other widths; keep the side margin of 20.

## Words that the app sends

The page names what the person tapped. The app sends these words each time it opens the page:

| Variable | What it is | When it is empty |
|---|---|---|
| `{{ params.title }}` | The title, for example `All routines with Posy` | `More with Pro` |
| `{{ params.message }}` | The line under it | `Your flower, the calendar, your herbarium and the reminders are free and stay free.` |
| `{{ params.picture }}` | `flower`, `poses` or `doctor`: which sheet lies under the words | `flower` |
| `{{ params.reason }}` | What was tapped: `general`, `routine` or `report` | `general` |

If the editor does not list these variables yet, add them as placement parameters (`params`), as text, with the values of the last column as their defaults.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the row |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `week` | `pro_weekly` | Weekly |

The year is chosen at the start. Every price on the page is a product variable. Never type a price, a currency or a number of free days. The prices in the pictures are only examples.

"A free trial that this person can still have" means `products.hasIntroductoryOffer` is true. Everywhere below, show the words about free days only then.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| page | `#FBF2F6` | `#160E18` | the ground |
| card | `#FFFFFF` | `#251A29` | cards, rows, the circle of the X |
| ink | `#3A1530` | `#FDEBF3` | main words, the X |
| secondary | `#74536A` | `#CFB4C5` | second words, a circle that is not chosen |
| line | `#F0DFE7` | `#3F2F46` | the line between two links |
| leaf | `#2C7355` | `#8DCFA8` | the check marks |
| accent | rgb(194, 70, 104) | `#F07C9A` | the button |
| chosen | rgb(194, 70, 104) | rgb(244, 157, 179) | the border and the circle of the chosen row, the icons of the links |
| on-accent | `#FFFFFF` | `#2B0A1B` | the words on the button, the check mark in the chosen circle |

The light accent is `ACCENT_LIGHT` of `Config/App.xcconfig`, mixed with `#4A0420` in steps of 5% until white words on it have a contrast of 4.6. The dark accent is `ACCENT_DARK`, and chosen in dark is `ACCENT_DARK` mixed with 25% white.
If I changed these two values, work the colours out again in the same way.

Titles use the iPhone's own serif letters: `font-family: ui-serif, "New York", Georgia, serif`, semibold (600). All other words use `-apple-system, sans-serif`. Do not load a font.

| Style | Size and weight |
|---|---|
| title | serif 28, line height 34 |
| heading | serif 20, line height 25 |
| strong | 17, semibold (600), line height 22 |
| note | 15, regular, line height 20 |
| small | 13, regular, line height 18 |
| button | 17, semibold (600) |

## The page, from top to bottom

The X and the button area stay. All the rest scrolls, with no scroll bar.

**1. The X.** A circle of 40 in card with an X of 15, bold, in ink, and a soft shadow (black 10%, blur 8, 2 down). Its middle is 42 from the right edge of the screen and 26 under the phone's safe area, at 88. Its area to tap is 44 by 44. It closes the paywall. It is there from the first moment and never scrolls away.

**2. Words.** 12 under the phone's safe area, on the left. Leave 52 free on the right for the X.
- `{{ params.title }}`: title, ink. It may take two lines.
- 4 under it: `{{ params.message }}`, note, secondary.

**3. Sheet of paper.** 16 under the words: one picture, full width between the margins, 362 by 232, corners with a radius of 20, no border. Keep its shape on other widths.
- `params.picture` is `flower`: `setup/paywall/page-flower-light.jpg`, in dark `setup/paywall/page-flower-dark.jpg`. For a screen reader: `Your flower. Each cycle gets its own page. That is free.`
- `params.picture` is `poses`: `setup/paywall/page-poses-light.jpg`, in dark `setup/paywall/page-poses-dark.jpg`. For a screen reader: `Ten poses, and Posy shows each one.`
- `params.picture` is `doctor`: `setup/paywall/page-doctor-light.jpg`, in dark `setup/paywall/page-doctor-dark.jpg`. For a screen reader: `An example of the page for your doctor.`

**4. Two rows.** 16 under the picture, 8 between them. Each row is a card with a radius of 20, 16 inside, 72 high:
- On the left a circle of 20. Chosen: filled in chosen, with a check mark in on-accent. Not chosen: a border of 1.5 in secondary.
- 12 to the right of it the title from the table in strong, ink. 2 under it in note, secondary, the price of the row's own product:
  - with a free trial that this person can still have: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year`
  - without one: `{{ products.year.price }} a year`, and on the other row `{{ products.week.price }} a week`
- On the right, on the line of the title, in small, secondary: `{{ products.year.weeklyPrice }} a week`. Only the row `year` has it.
- The chosen row has a border of 2 in chosen. A tap chooses a row; the border and the check mark come in 0.28 seconds. Give a light selection haptic.

**5. What Pro adds.** 16 under the rows: a card, radius 26, 16 inside, 12 between its lines. `Pro adds` in heading, ink. Then, each with a bold check mark in leaf and the words in note, ink:
- `Every routine with Posy`
- `The page for your doctor, ready to send`
- Only when `params.reason` is not `general`, without a check mark, in small, secondary: `Your flower, the calendar, your herbarium and the reminders are free and stay free.`

**6. Links.** 16 under it: a card, radius 26, with three rows of 56, 4 free above and under them. Each has an icon of 17 in chosen in a column of 28, 12, the words in strong, ink, and a small arrow in secondary on the right. Between two rows a line of 1 in line, which starts under the words.
- an arrow in a circle, `Restore purchases`: restores
- a page with lines, `Terms of use`: opens `TERMS_URL` from `Config/App.xcconfig`, with `https://` in front
- a raised hand, `Privacy`: opens `PRIVACY_URL`, in the same way

Leave 28 under the last card.

**7. Button area** (stays). Fill page, with a soft edge of 22 above it, from clear to page, over the scrolling part. Side margins of 20, 8 above.
- The button: full width, 56 high, a full pill in accent, with the button style in on-accent. It buys the chosen product. With a free trial that this person can still have: `Start {{ products.selected.trialPeriodDays }} free days`. Without one: `Get Pro for {{ products.selected.price }}`. While it is pressed it gets a little smaller (97%). Show a small spinner while the store works.
- 4 under it, in the middle, small, secondary: `{{ products.year.price }} a year, until you cancel it in the App Store.`, or `{{ products.week.price }} a week, until you cancel it in the App Store.` With a free trial that this person can still have, put `{{ products.selected.trialPeriodDays }} days free, then ` in front.
- Then the phone's own safe area.

No clock, no countdown, no "most popular", no struck price, no stars and no number of users. Nothing about fertility, pregnancy or health that the app does not say.

## Settings

- Feature gating: **Non gated**. The paywall is soft: closing it lets people into the app.
- The page comes up from the foot of the screen; the app does that movement.
- Name: `Petalday Pro`.

## Check before you show me

- Tap each row: the border moves to it, and the button and the line under it change.
- For a person who had the trial before, no word about free days is on the page.
- With `params.title` `All routines with Posy` and a long message nothing goes under the X.
- With `params.picture` `poses` and `doctor` the right sheet shows, in light and in dark.
- Scroll: nothing shows through under the X. Put a strip of the page colour there with a soft lower edge as soon as the title has left, with `{{ params.title }}` in heading on its left.
- On a small phone (375 by 667) both rows are in view above the button area.
- Dark has the dark pictures and no white parts.
