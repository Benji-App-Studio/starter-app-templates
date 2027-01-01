Build one paywall in the Superwall editor that you are connected to. It must look and work exactly like the price page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` and `paywall-dark.jpg` are the page after the first run.
   - `paywall-locked.jpg` is the same page as a sheet, after a tap on a third account.
   - `envelope-light.png` and `envelope-dark.png` are the art to upload.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build the page, one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me the paywall in light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 440 wide and 956 high. Let the page stretch to other widths; keep the side margin of 20.

The app sends these values. If the editor does not list them yet, add them for the preview:

| Variable | What it is | Value for the preview |
|---|---|---|
| `params.title` | The title. It names what was tapped | `Open the rest of Tallyo` |
| `params.message` | The line under it | `Envelopes and entries are free, as many as you like. Premium adds three things.` |
| `params.feature` | The id: `everything`, `accounts`, `repeating` or `csv` | `everything` |

## Product

Add one product with the name `lifetime` and the id `pro_lifetime`. It is one payment, not a subscription. Use the store's own product; if it is missing, stop and tell me.
The price is always the variable `{{ products.lifetime.price }}`. Never type a price or a currency. The price in the pictures is only an example.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| page | `#F6F3EE` | `#2A2324` | the page |
| card | `#FFFDFB` | `#352C2E` | the card with the rows, the round X button |
| ink | `#221C1E` | `#F3ECEC` | titles and rows |
| second | `#675D5F` | `#BCB0B2` | the line under the title, the links |
| accent | `#C8426F` | `#E57FA0` | the button |
| on-accent | `#FFFFFF` | `#2A1720` | the words on the button |
| blue | `#5B86C9` | `#8DACDD` | the first icon |
| green | `#4FA868` | `#80C994` | the second icon |
| orange | `#E8954A` | `#F2B27A` | the third icon |
| on-icon | `#FFFFFF` | `#2A2324` | the signs in the icons |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values for accent.

The title is in **Cormorant Garamond**, italic, semibold (600), from Google Fonts. All other text uses the system font: `-apple-system, "SF Pro Text", sans-serif`. These are the styles:

| Style | Size and weight |
|---|---|
| title | 34, italic, semibold (600), line height 41 |
| body | 17, regular, line height 22 |
| strong | 17, semibold (600), line height 22 |
| terms | 16, semibold (600), line height 21 |
| button | 17, semibold (600) |
| footnote | 13, regular, line height 18 |

## The page, from top to bottom

The X at the top and the button area at the bottom stay. The middle scrolls only when it does not fit, with no scroll bar. Everything in the middle is centred, except the rows.

**1. X.** On the left, 20 from the side, 4 under the safe area (16 when the page is a sheet). A circle of 44 in card, with an `xmark` of 16, semibold, in ink. It closes the paywall.

**2. Envelope.** The picture `setup/paywall/envelope-light.png` in light and `setup/paywall/envelope-dark.png` in dark. 274 wide and 274 high: the picture has 12 clear around it, so the envelope itself is 250 wide. Because of that clear edge it starts 12 higher than the lower end of the X. On a smaller phone it gets smaller, never under 134, so that the words and the button always fit.
When the page opens, the picture comes up 24 and gets clear in 0.5 seconds, once.

**3. Title and line.** 8 under the picture.
- `{{ params.title }}`: title, ink. It may take two lines.
- 8 below it `{{ params.message }}`: body, second.

**4. Three rows.** 20 below: one card, radius 20, colour card, 16 on the left and right, 4 above and below. Each row is 52 high. On the left a circle of 34 with a white sign of 14, semibold, in on-icon; then 12; then the words in body, ink, on the left. Between the rows a line of one pixel (0.33) in ink at 10%, which starts under the words, 46 from the left.

| Circle | Sign | Words | Strong when `params.feature` is |
|---|---|---|---|
| blue | a building with columns | `Accounts without a limit` | `accounts` |
| green | two arrows in a loop (repeat) | `Entries that repeat` | `repeating` |
| orange | a table with cells | `Export to CSV` | `csv` |

"Strong" means: these words use the style strong. With `everything`, no row is strong.

**5. Button area** (stays). Colour page, with a soft edge above it, from clear to page. Side margins of 20, 16 above, 8 between its parts, and then the phone's own safe area.
- `One payment of {{ products.lifetime.price }}. No subscription.`: terms, ink, in the middle.
- The button: full width, 56 high, a full pill in accent, with `Get Premium` in button, on-accent. It buys `lifetime`. While it is pressed it gets a little smaller (97%). Show a small spinner while the store works.
- One line with three links in footnote, second, each a third of the width and 44 high: `Restore`, which restores purchases, `Terms` and `Privacy`. They open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

No clock, no countdown, no crossed-out price, no reviews.

## Settings

- Feature gating: **Non gated**. This paywall is soft: closing it lets people into the app.
- Name: `Tallyo Premium`.

## Check before you show me

- With `params.title` `Take your entries with you`, `params.message` `One file with every entry, for a spreadsheet.` and `params.feature` `csv`, only the third row is strong, and nothing overlaps.
- On a small phone (375 by 667) the X, the title, the line, the three rows and the whole button area are in view.
- Dark uses the dark picture, and the signs in the icons are dark.
- The line above the button has the price of the store, and the button has no price.
