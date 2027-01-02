Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the plans page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` and `paywall-dark.jpg` are the page after the first run.
   - `paywall-light-monthly.jpg` is the same page with another plan chosen.
   - `paywall-locked.jpg` is the same page as a sheet, after a tap on a repeat.
   - `lines-light.png` and `lines-dark.png` are the art to upload.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 440 wide and 956 high. Let the page stretch to other widths; keep the side margin of 20.

## Words that the app sends

The page names what the person tapped. The app sends these words each time it opens the page:

| Variable | What it is | When it is empty |
|---|---|---|
| `{{ params.title }}` | The title, for example `Reminded exactly when you want.` | `Hang it once. It comes back by itself.` |
| `{{ params.message }}` | The line under it | `With Pro, the things you do again and again are already on the line.` |
| `{{ params.reason }}` | What was tapped: `start`, `settings`, `repeats`, `alerts` or `signs` | `start` |

If the editor does not list these variables yet, add them as placement parameters (`params`), as text, with the values of the last column as their defaults.

## Products

Add three products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the tile |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `month` | `pro_monthly` | Monthly |
| `lifetime` | `pro_lifetime` | Lifetime |

`year` is the default. Every price on the page is a product variable. Never type a price, a number of free days or a currency. The prices in the pictures are only examples.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| background | `#EAF1F5` | `#14172B` | the whole page |
| surface | `#FFFDF8` | `#21253F` | the tiles and the card |
| sunk | `#E9EBEF` | `#303554` | the circle of the X |
| ink | `#23274A` | `#F1EEF8` | main text |
| secondary | `#555A7A` | `#B4B6D0` | quiet text, the links, the X |
| accent | `#4C5FD5` | `#8C9BF5` | the button, the chosen border, the signs |
| on-accent | `#FFFFFF` | `#14162A` | words on the button |
| hairline | `#23274A` at 10% | `#F1EEF8` at 10% | the thin borders |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.

Two fonts, both from the phone: **rounded** is `ui-rounded, "SF Pro Rounded", -apple-system, sans-serif`, and **system** is `-apple-system, "SF Pro Text", sans-serif`.

## The page, from top to bottom

One screen in background. The X and the button area stay in place. Only the middle scrolls, with no scroll bar, and only when it does not fit.

**1. Close button** (stays). At the top right, 12 from the right edge: an area of 44 to tap, and in its middle a circle of 30 in sunk with an X of 13, bold, in secondary. It closes the paywall. Its label for VoiceOver is "Close".

**2. Picture** (scrolls). `lines-light.png` in light and `lines-dark.png` in dark, over the full width between the margins, 400 wide and 160 high. It has the page's own background, so no edge may show. VoiceOver skips it.

**3. Title and line** (scroll). 20 below the picture, on the left:
- `{{ params.title }}`: rounded, 28, bold, line height 34, ink. One or two lines.
- 8 below it `{{ params.message }}`: system, 17, line height 22, secondary.

**4. Three plan tiles** (scroll). 20 below, side by side in one row, all the same width and the same height, 8 between them: year, month, lifetime. Each is in surface, with 12 on all sides inside and corners of 14. Everything in it is on the left, with 2 between the lines:
- The title from the table: system, 15, semibold, ink.
- The price, `{{ products.year.price }}`, `{{ products.month.price }}` or `{{ products.lifetime.price }}`: rounded, 20, semibold, ink, with figures of one width. It stays on one line and gets smaller when it is long.
- `a year`, `a month` or `once`: system, 13, secondary.
- At the bottom of the tile, system, 13, semibold, ink. On year `{{ products.year.trialPeriodDays }} days free` when the trial is open, or else `{{ products.year.monthlyPrice }} a month`. On month `Month by month`. On lifetime `Never renews`.

Not chosen: a border of 1 in hairline. Chosen: a border of 2.5 in accent, drawn inside the tile so that its size stays, and in its top right corner, 8 from both edges, a full circle of 17 in accent with a check in surface.

**5. What Pro adds** (scrolls). 20 below, one card in surface with 16 inside on all sides, corners of 20 and a border of 1 in hairline. Three rows with 12 between them. Each row has a sign in accent, 17, semibold, in the middle of a space 28 wide; then 12; then two lines: rounded, 17, semibold, ink, and system, 15, secondary.

| Sign | First line | Second line |
|---|---|---|
| two arrows in a loop (`repeat`) | `Repeats` | `Every day, every week, every month.` |
| a bell with a dot (`bell.badge.fill`) | `Your own alerts` | `As many as you like, any time before.` |
| a star on two squares (`star.square.on.square.fill`) | `All 96 signs` | `Free has 24 of them.` |

Leave 16 under the card.

**6. Button area** (stays). Background colour, side margins of 20, 12 above it, 8 between its parts, and the phone's own safe area under it.
- The line for the chosen plan, centred, system, 13, ink:
  - year, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year. Cancel any time in the App Store.`
  - year, no trial: `{{ products.year.price }} a year, until you cancel.`
  - month: `{{ products.month.price }} a month, until you cancel.`
  - lifetime: `{{ products.lifetime.price }}, paid one time. It never renews.`
- The button: full width, 54 high, corners of 14, in accent, with rounded 17, semibold, in on-accent. `Try {{ products.year.trialPeriodDays }} days free` when year is chosen and the trial is open, `Buy once` for lifetime, `Get Pro` in all other cases. It buys the chosen plan.
- `Restore`, `Terms`, `Privacy` in one row in the middle, 20 between them, each at least 44 by 44 to tap, system, 13, semibold, secondary. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## States and motion

- A tap chooses a plan. The border and the check change at once. Give a light selection haptic.
- Everything that can be tapped goes to 97% of its size (the button to 98%) and gets a little paler, over 0.18 seconds, while it is pressed.
- While the store works, a small spinner in on-accent takes the place of the button's words, and the button does nothing.
- In the app the cloths drop on the three ropes one after the other. Here the picture stands still: add no movement of your own.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X lets people into the app.
- Scrolling: on for the middle part only.
- Name: `Dayline Pro`.

## Check before you show me

- Tap each plan: the line above the button and the button's words change.
- With the trial closed there is no "days free" anywhere, and the button says `Get Pro`.
- Set `params.title` to `A sign for each thing you do.` and `params.message` to `All 96 signs are part of Pro.`: both change.
- On a small phone (375 by 667) the X, the three tiles and the whole button area are in view, and the card can be scrolled free of the button area.
- With a long price, for example 1.499,00 kr, nothing in the tiles is cut off.
- With the largest text the tiles stand below each other.
- Dark has the dark picture and no light parts.
