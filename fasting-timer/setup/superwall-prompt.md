Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the price page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` and `paywall-dark.jpg` are the page. `paywall-light-scrolled.jpg` is the same page further down. `paywall-light-recipes.jpg` is the page after a tap on a locked recipe, for a person with a code.
   - `table-light.jpg` and `table-dark.jpg` are the kitchen at the top, `shelf-light.png` and `shelf-dark.png` the shelf with ten candles, `plate-chicken.png` and `plate-burger.png` two plates. This is the art to upload.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Places are measured from the top of the screen. Let the page stretch to other widths; keep the side margin of 20.

## Words that the app sends

The page names what the person tapped. The app sends these words each time it opens the page:

| Variable | What it is | When it is empty |
|---|---|---|
| `{{ params.title }}` | The title, for example `All the recipes` | `More with Pro` |
| `{{ params.message }}` | The line under it | `Candles up to 18 hours are free and stay free.` |
| `{{ params.picture }}` | `candles` or `plates`: which picture stands under the words | `candles` |
| `{{ params.reason }}` | What was tapped: `general`, `longCandle`, `recipes` or `weight` | `general` |

If the editor does not list these variables yet, add them as placement parameters (`params`), as text, with the values of the last column as their defaults.
The app also sets one value of the user: `user.has_code`, true for a person who used a code. Add it for the preview with `false` if it is missing.

## Products

Add four products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the row |
|---|---|---|
| `year` | `pro_yearly` | 12 months |
| `quarter` | `pro_quarterly` | 3 months |
| `month` | `pro_monthly` | 1 month |
| `code` | `pro_yearly_code` | 12 months with code |

Three rows show. When `user.has_code` is true, the row `code` takes the place of the row `year`. The first row is chosen at the start. Every price on the page is a product variable. Never type a price or a currency. The prices in the pictures are only examples.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| page | `#EEF3F9` | `#1B1426` | the panel |
| card | `#FFFFFF` | `#2A2038` | cards, rows, the circle of the X |
| ink | `#1A2340` | `#FFF3E0` | main words, the X |
| secondary | `#55607C` | `#C9B8CE` | second words, a circle that is not chosen |
| line | `#DAE3EE` | `#43355A` | the line between two links |
| honey-ink | `#8A5200` | `#FFD07A` | the check marks |
| accent | `#2F5FD0` | `#5B86F2` | the button |
| chosen | `#2F5FD0` | rgb(165, 188, 248): the dark accent mixed with 45% white | the border and the circle of the chosen row, the icons of the links |
| on-accent | `#FFFFFF` | `#FFFFFF` | the words on the button |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values for accent. For chosen use the light value, and in dark the dark value mixed with 45% white.

Titles and the button use the font **Sora** SemiBold (600), a free Google font. All other words use the iPhone's own font: `-apple-system, sans-serif`.

| Style | Size and weight |
|---|---|
| title | Sora 24, line height 30 |
| heading | Sora 17, line height 22 |
| strong | 17, semibold (600), line height 22 |
| note | 15, regular, line height 20 |
| small | 13, regular, line height 18 |
| button | Sora 17 |

## The page, from top to bottom

The kitchen, the panel's top and the button area stay. Only the middle of the panel scrolls, with no scroll bar.

**1. Kitchen.** Upload `setup/paywall/table-light.jpg` for light and `setup/paywall/table-dark.jpg` for dark. Full width, from the very top of the screen, behind the status bar, 380 high. It does not move.

**2. Panel.** It starts at 327 and goes to the foot of the screen, over the kitchen. Fill page, upper corners with a radius of 34, a shadow of 24 blur, 6 up, black at 16%.

**3. The X.** A circle of 40 in card with an X of 15, bold, in ink, and a soft shadow (black 10%, blur 8, 2 down). Its area to tap is 44 by 44: 12 under the panel's top edge, 20 from the right edge of the screen. It closes the paywall. It is there from the first moment and never scrolls away.

**4. Words** (scroll). 20 under the panel's top edge, on the left.
- `{{ params.title }}`: title, ink. Leave 44 free on the right for the X. It may take two lines.
- 8 under it: `{{ params.message }}`, note, secondary. Leave 28 free on the right.

**5. Picture** (scrolls). 12 under the words: a card with a radius of 26.
- `params.picture` is `candles`: the card is 139 high. In it, in the middle and 342 wide, `setup/paywall/shelf-light.png` or `setup/paywall/shelf-dark.png`. For a screen reader: `Candles of 12 to 18 hours are free. Candles of 20 to 23 hours are part of Pro.`
- `params.picture` is `plates`: the card is 124 high, with 16 inside. In it, side by side, each in the middle of its half and 92 high, `setup/paywall/plate-chicken.png` and `setup/paywall/plate-burger.png`.

**6. Three rows** (scroll). 12 under the picture, 8 between them. Each row is a card with a radius of 22, 16 inside, 72 high:
- On the left a circle of 22. Chosen: filled in chosen, with a white check mark. Not chosen: a border of 2 in secondary.
- 12 to the right of it the title from the table in strong, ink. 2 under it in note, secondary:
  - year and code: `{{ products.year.price }} every year`, with the price of the row's own product
  - quarter: `{{ products.quarter.price }} every 3 months`
  - month: `{{ products.month.price }} every month`
- On the right, in the middle of the height, in note but semibold (600), ink: the price of one month, `{{ products.year.monthlyPrice }} a month`. The row `month` has nothing there.
- The chosen row has a border of 2 in chosen. A tap chooses a row; the border and the check mark come in 0.28 seconds. Give a light selection haptic.

**7. What Pro adds** (scrolls). 12 under the rows: a card, radius 26, 16 inside, 12 between its lines. `Pro adds` in heading, ink. Then, each with a bold check mark in honey-ink and the words in note, ink:
- `Candles of 20, 21, 22 and 23 hours`. Hide this line when `params.picture` is `plates`.
- `Every recipe, now and later`
- `Your weight of every month`

**8. Links** (scroll). 12 under it: a card, radius 26, with three rows of 58. Each has an icon of 20 in chosen in a column of 28, 12, the words in strong, ink, and a small arrow in secondary on the right. Between two rows a line of 1 in line, which starts under the words.
- an arrow in a circle, `Restore purchases`: restores
- a page with lines, `Terms of use`: opens `TERMS_URL` from `Config/App.xcconfig`, with `https://` in front
- a raised hand, `Privacy`: opens `PRIVACY_URL`, in the same way

Leave 28 under the last card. The app's own page also has the row `I have a code`. Leave it out: people find it in the app, under Me.

**9. Button area** (stays). Fill page, with a soft edge of 18 above it, from clear to page, over the scrolling part. Side margins of 20, 8 above.
- The button: full width, 58 high, a full pill in accent, with the button style in on-accent: `Get Pro for {{ products.selected.price }}`. It buys the chosen product. While it is pressed it gets a little smaller (97%). Show a small spinner while the store works.
- 4 under it, in the middle, small, secondary: the price and the time of the chosen row, for example `{{ products.year.price }} every year, until you cancel it in the App Store.` When the chosen product has a free trial that this person can still have, put `{{ products.selected.trialPeriodDays }} days free, then ` in front.
- Then the phone's own safe area.

"A free trial that this person can still have" means `products.hasIntroductoryOffer` is true. The app has no trial today; this is for the day that you add one in App Store Connect.

No clock, no countdown, no "most popular", no struck price, no stars and no number of users.

## Settings

- Feature gating: **Non gated**. The paywall is soft: closing it lets people into the app.
- The page comes up from the foot of the screen; the app does that movement.
- Name: `Lean Hours Pro`.

## Check before you show me

- Tap each row: the border moves to it, and the button and the line under it change.
- With `user.has_code` true there are still three rows, and the first one is `12 months with code`.
- With `params.title` `Your whole weight history` and a long message nothing goes under the X.
- With `params.picture` `plates` no word about candles is on the page, except in the message.
- Scroll: nothing shows through under the X. Put a strip of the page colour behind it, 64 high with a soft lower edge, as soon as the title has left.
- On a small phone (375 by 667) make the kitchen 250 high and let the panel start at 200. The first row and the whole button area stay in view.
- Dark has the dark pictures and no white parts.
