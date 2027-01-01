Build two paywalls in the Superwall editor that you are connected to. They must look and work exactly like the two price pages that this iPhone app already has.

- **BiteCount plans**: the plans. It opens after the quiz and from everything that is locked in the app.
- **BiteCount welcome**: one plan at a welcome price. It opens once, after "Not now" on the first one.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg`, `paywall-light-scrolled.jpg` and `paywall-dark.jpg` are the plans.
   - `welcome-light.jpg` and `welcome-dark.jpg` are the welcome price.
   - `table-light.png`, `table-dark.png`, `table-welcome-light.png` and `table-welcome-dark.png` are the art to upload.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build the first paywall, one part at a time, in the order below. Take a screenshot after each part and compare it with the picture. Then make the second one.
4. Do not publish. When you are done, show me both paywalls in light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the page stretch to other widths; keep the side margin of 20.

The app sends these values. If the editor does not list them yet, add them for the preview:

| Variable | What it is | Value for the preview |
|---|---|---|
| `params.title` | The title. For a locked thing it names it, for example `This recipe is Premium` | `More from Berry` |
| `params.close_title` | The words of the button that closes: `Not now` after the quiz, `Close` in the app | `Not now` |
| `user.has_welcome_price` | True when the person has seen the welcome price | `false` |

## Products

Add four products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the row |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `month` | `pro_monthly` | Monthly |
| `family` | `pro_family_yearly` | Family, yearly |
| `welcome` | `pro_welcome_yearly` | Yearly, welcome price |

Every price on the pages is a product variable. Never type a price, a percentage or a currency. The prices in the pictures are only examples.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| page | `#FBF5F3` | `#181019` | the page |
| card | `#FFFFFF` | `#281C2A` | rows and cards |
| picked | `#FFE9E5` | `#54303A` | the chosen row |
| ink | `#3A1832` | `#FBEFF3` | main text |
| body | `#5D4156` | `#DCC9D6` | second text |
| muted | `#7D6577` | `#B19DAD` | small text, links, the old price |
| hairline | `#EFE3E3` | `#3D2D40` | borders of rows that are not chosen |
| accent | `#F2665A` | `#F47A6E` | the border of the chosen row, icons |
| button | `#3A1832` | `#FBEFF3` | the button |
| on-button | `#FFFFFF` | `#2A1426` | the words on the button |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values for accent.

All text uses the rounded system font: `ui-rounded, "SF Pro Rounded", -apple-system, sans-serif`. These are the styles:

| Style | Size and weight |
|---|---|
| title | 28, heavy (800), line height 34 |
| strong | 17, semibold (600), line height 22 |
| body | 17, regular, line height 22 |
| callout | 16, regular, line height 21 |
| footnote | 13, regular, line height 18 |
| button | 17, bold (700) |

## BiteCount plans, from top to bottom

The table at the top and the button area at the bottom stay. Only the middle scrolls, with no scroll bar.

**1. Table.** Full width, 243 high, from the very top of the screen, behind the status bar. Upload `setup/paywall/table-light.png` for light and `setup/paywall/table-dark.png` for dark. Fill the width and keep the lower edge in view: the waves must touch the page. What scrolls goes under the waves.

**2. Heading** (scrolls). 16 below the table, on the left.
- `{{ params.title }}`: title, ink. It may take two lines.
- 8 below it, body style, in the colour body: `The donut, your meals, water and weight are free. Premium adds the coach.`

**3. Three rows** (scroll). 24 below the heading, 8 between them: the year, the month, the family. When `user.has_welcome_price` is true, the row `welcome` takes the place of the row `year`.
Each row is at least 66 high, has 16 on the left, 36 on the right, 12 above and below, and a corner radius of 16:
- On the left, the title from the table in strong, ink. 2 below it, in callout, colour body:
  - year: `{{ products.year.price }} a year, N% less`. N is how much less a year costs than twelve months of `month`, in whole percent, rounded down. Calculate it from the two price variables. If the editor cannot calculate it, leave `, N% less` out.
  - month: `{{ products.month.price }} a month`
  - family: `{{ products.family.price }} a year, up to 6 people`
  - welcome: like year, with its own price.
- On the right, in the middle of the height and set to the right: the price a month in strong, ink, digits of equal width (`{{ products.year.monthlyPrice }}`). Under it `a month` in footnote, muted.

Not chosen: card as the fill, a border of 1 in hairline.
Chosen: picked as the fill, a border of 2 in accent, and **a bite out of the upper right corner**: three small round teeth, as in the picture. Cut them from the row with a mask of circles, seen from the row's upper right corner: 9.5 radius at 25 to the left and 1 down; 11 radius at 13 left and 9 down; 9.5 radius at 1 left and 22 down; and 15 radius at 0 left and 2 down. The border follows the teeth. If a mask with a border is not possible, lay four circles in the page colour on the corner, each with a border of 2 in accent, and hide what lies outside the row.
The first row is chosen at the start. A tap chooses a row; the bite comes in 0.17 seconds. Give a light selection haptic.

**4. What Premium opens** (scrolls). 24 below the rows: a card, radius 24, 16 inside, four parts with 16 between them. Each part has a filled icon of about 17 in accent in a column of 28, then 12, then a title in strong, ink, and 2 below it a line in callout, colour body:

| Icon | Title | Line |
|---|---|---|
| an open book | `24 short lessons` | `Hunger, habits, sleep: one a day, two minutes each` |
| a fork and a knife | `8 recipes` | `Steps, amounts, and one tap to log a plate` |
| a calendar | `Your week` | `What you ate most, your steady days, what to try next` |
| a drop | `Fibre, sugars, fat and salt` | `For each food and for the whole day` |

Below them, still in the card, in the middle: `Terms of use` and `Privacy policy` in footnote, muted, underlined, each with at least 44 to tap. They open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front. Leave 16 under the card.

**5. Button area** (stays). Colour page, with a soft edge of 22 above it, from clear to page, over the scrolling part. Side margins of 20, 24 above, 8 between its parts, 8 below and then the phone's own safe area.
- The line for the chosen row, in the middle, footnote, colour body:
  - year: `{{ products.year.price }} a year, renews each year until you cancel.` The same for family and welcome, with their own price.
  - month: `{{ products.month.price }} a month, renews each month until you cancel.`
  - When the chosen product has a free trial that this person can still have: put `{{ products.year.trialPeriodDays }} days free, then ` in front.
- The button: full width, 56 high, a full pill in button, with the button style in on-button. `Get Premium`; with an open trial `Start {{ products.year.trialPeriodDays }} free days`. It buys the chosen product. While it is pressed it goes 2 down and to 86%. Show a small spinner while the store works.
- One line with two links in callout, semibold, ink, each at least 44 high: on the left `{{ params.close_title }}`, which closes the paywall, and on the right `Restore`, which restores purchases.

"An open trial" means `products.hasIntroductoryOffer` is true. The app has no trial today; this is for the day that you add one in App Store Connect.

## BiteCount welcome, from top to bottom

It has one product, `welcome`, and uses `year` only to show its price. Nothing scrolls on a normal phone.

**1. Table.** Like before, but 353 high, with `setup/paywall/table-welcome-light.png` and `setup/paywall/table-welcome-dark.png`.

**2. Heading.** 16 below the table: `A welcome from Berry` in title, ink. 8 below it, body style, colour body: `A year of Premium for less. Take your time: this price stays in your plan list.`

**3. Price card.** 16 below the heading: a card, radius 24, 24 inside, on the left.
- `{{ products.welcome.price }}`: 34, black (900), ink. 12 to the right of it, on the same base line: `{{ products.year.price }}` in 20, regular, muted, struck through.
- Under it, in body style, colour body: `a year, that is {{ products.welcome.monthlyPrice }} a month`.

**4. Button area.** At the foot, like before, with these parts:
- `{{ products.welcome.price }} a year, renews each year until you cancel.`
- The button `Get Premium`. It buys `welcome`.
- `No, thank you` in callout, semibold, ink, in the middle, at least 44 high. It closes the paywall.
- `Terms of use` and `Privacy policy`, as in the card of the first paywall.

No clock, no countdown, no "only today". The price stays, and the page says so.

## Settings, for both

- Feature gating: **Non gated**. These paywalls are soft: closing them lets people into the app.
- Names: `BiteCount plans` and `BiteCount welcome`.

## Check before you show me

- Tap each row: the bite moves to it, and the line above the button changes.
- With `user.has_welcome_price` true there are still three rows, and the first one is `Yearly, welcome price`.
- With `params.title` `Fibre, sugars and salt are Premium` the title takes two lines, and nothing overlaps.
- The first paywall also opens as a sheet, where the safe area at the top is 0. Make the table 62 lower there, so that the plate keeps its place.
- On a small phone (375 by 667) make the table 170 high on the first paywall and 230 on the second. Two rows and the whole button area stay in view.
- Dark has the dark pictures and no white parts except the plate.
