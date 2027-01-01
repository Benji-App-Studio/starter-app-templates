Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the paywall that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg` and `paywall-dark.jpg`. They are the target. The numbers below are exact; use the pictures to check yourself.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the page stretch to other widths; keep the side margin of 20.

## Products

Add three products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the card |
|---|---|---|
| `month` | `pro_monthly` | Monthly |
| `year` | `pro_yearly` | Yearly |
| `lifetime` | `pro_lifetime` | Lifetime |

`year` is the default. `lifetime` is a one-time purchase, not a subscription. Every price on the page is a product variable. Never type a price, a number of free days, a percentage or a currency. The prices in the pictures are only examples.

## What the app sends

The page opens for different reasons: a full shelf, a locked deck, a locked setting. The app sends three values with the placement:

| Variable | What it is | When it is empty |
|---|---|---|
| `{{ params.headline }}` | The title, for example `Your 5 free decks are full` | `More boxes, more ways to learn` |
| `{{ params.first_benefit }}` | The line that goes first: `starters`, `decks`, `folders`, `speeds`, `looks` or `autoplay` | `starters` |
| `{{ params.deck }}` | The locked deck that was tapped, for example `german` | the picture `hero.png` |

If the editor does not list these variables yet, add them as placement parameters (`params`), as text, with the values of the last column as their defaults. The preview then looks like the pictures.
If the editor cannot use placement parameters at all, build the page with the title `More boxes, more ways to learn`, `starters` first and `hero.png`, and tell me.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| table | `#5B3DE0` | `#3A2A8C` | the top of the page, behind the boxes |
| surface | `#FFFFFF` | `#1C1B24` | the sheet and the button area |
| field | `#F2F1F6` | `#25242F` | the plan cards |
| accent-soft | `#EEEAFE` | `#2A2540` | the chosen plan card |
| ink | `#17161F` | `#EEEDF5` | main text |
| secondary | `#5E5C6B` | `#A9A7B8` | quiet text |
| muted | `#8D8B99` | `#77758A` | the empty circles |
| accent | `#6C4CF1` | `#9B85FF` | the button, the icons, the chosen border |
| on-accent | `#FFFFFF` | `#16112E` | text and check marks on accent |
| savings | `#147A54` | `#147A54` | the "Save" badge, with white text |

The thin line above the plans is ink at 9%.

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values. Then ask me for the table and accent-soft colours too: they are shades of the accent.

Fonts: everything is the iPhone's own font, `-apple-system, sans-serif`. The title and the prices are heavy and narrow: weight 800 with `font-stretch: condensed`. Check this on a real iPhone. If the letters stay wide there, use **Roboto Condensed** 800 from the editor's Google fonts for the title and the prices: it is the nearest. Tell me which one you used.

## The page, from top to bottom

One screen. The top row and the button area stay in place. Only the middle scrolls, with no scroll bar, and only when it does not fit.

**1. Background.** The table colour over the whole screen, behind the status bar too.

**2. Top row** (stays, above everything). 44 high, 4 below the phone's safe area, in the table colour.
- Left: an X of 17, bold, white. It is the middle of a tap area of 44 that starts 8 from the left edge. It closes the paywall. Its label for VoiceOver is "Close".
- Right: `Restore`, 16, semibold, white, 16 from the right edge, 44 high to tap. It restores purchases.

**3. The boxes** (scroll). One picture, 402 wide and 216 high, centred. It starts 20 under the top edge of the top row, so its empty top lies behind that row, and its bottom lies behind the sheet of part 4. No shadow: the picture has its own. On a wider screen it keeps its size. Upload all nine, the same in light and dark:

| `params.deck` | Picture in `setup/paywall/` |
|---|---|
| empty, or `cell` | `hero.png` |
| `german` | `hero-german.png` |
| `italian` | `hero-italian.png` |
| `portuguese` | `hero-portuguese.png` |
| `hiragana` | `hero-hiragana.png` |
| `states` | `hero-states.png` |
| `elements` | `hero-elements.png` |
| `space` | `hero-space.png` |
| `math` | `hero-math.png` |

The box that was tapped lies in front in each one.

**4. Sheet** (scrolls). In surface, over the full width, starting 184 below the bottom of the top row, over the lower edge of the boxes. Its two top corners are round at 28. It goes on in surface down to the button area, also when the page is pulled up.

**5. Title** (in the sheet). 20 below the sheet's top, centred: `{{ params.headline }}`, 28, heavy, narrow, line height 34, ink. It stays on one line; a long title gets smaller, down to 75% of its size. These are all the titles that the app can send:
- `More boxes, more ways to learn`
- `Your 5 free decks are full`
- `Your 2 free folders are full`
- `Unlock` and the name of the deck, for example `Unlock German essentials`
- `Choose your learning speed`
- `Give your cards their own look`
- `Let the cards do the talking`

**6. What you get** (in the sheet). 20 below: six lines, 12 between them. Each has an icon in accent, 16 high, in the middle of a column of 26; then 12; then text of 16, medium, line height 21, ink. All texts start at the same place, 58 from the left edge.

| `params.first_benefit` | Icon, filled | Text |
|---|---|---|
| `starters` | books on a shelf | `Every starter deck in the library` |
| `decks` | three stacked layers | `As many decks as you like` |
| `folders` | a folder | `As many folders as you like` |
| `speeds` | a round dial | `Speeds for languages and for medicine` |
| `looks` | a paint palette | `All card styles and fonts` |
| `autoplay` | a speaker with two waves | `Cards that read themselves out loud` |

The line in `params.first_benefit` goes first; the others keep this order. Give that line the CSS `order: -1`. If the editor cannot do that, put a second copy of each line at the top, show it only for its own value, and hide the line below it at the same time. No line may ever show twice.

Leave 16 under the last line.

**7. Button area** (stays). In surface at the bottom, full width, with a line of 1 on top (ink at 9%). Side margins of 20, and the phone's own safe area under it. No shadow.

**Plan cards**: 24 below the line, three next to each other, of the same width and height, 8 between them. Each has corners of 18 and 12 of space on all sides. From top to bottom, on the left, with 2 between the lines:
- The title from the product table, 16, semibold, ink. On the same line, at the right, a circle of 20.
- The price, for example `{{ products.year.price }}`, 28, heavy, narrow, ink, with digits of one width. It stays on one line; a long price gets smaller, down to 60%.
- A small line, 13, regular, secondary:
  - month: `each month`
  - year: `{{ products.year.monthlyPrice }} a month`
  - lifetime: `paid once`

Superwall cuts the price for one month off after two digits, and the app rounds it. So 29.99 a year can show 2.49 here and 2.50 in the picture. That is right.

Not chosen: field as the fill, no border, and a circle with a border of 1.5 in muted.
Chosen: accent-soft as the fill, a border of 2 in accent inside the card, and a full accent circle with a check mark of 10, heavy, in on-accent. The card keeps its size.

**The badge**: on the year card, in the middle of its top edge, 12 above it: `Save …%` in 13, bold, white, on savings, with 8 at the sides, 2 above and below, and corners of 7. The number is

`{% assign full = products.month.rawPrice | times: 12.0 %}Save {{ full | minus: products.year.rawPrice | times: 100 | divided_by: full | round }}%`

Check it in the preview with my real prices. Hide the badge when the year saves nothing. If the editor cannot count it, leave the badge out and tell me. Never type a percentage.

**The button**: 12 below the cards. Full width, 52 high, corners of 14, accent, with text of 17, semibold, in on-accent. It buys the chosen plan.
- year, trial open: `Try {{ products.year.trialPeriodDays }} days free`
- all others: `Continue`

**One line under it**: 8 below, centred, 13, medium, secondary:
- month: `{{ products.month.price }} a month. Cancel any time.`
- year, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year. Cancel any time.`
- year, no trial: `{{ products.year.price }} a year. Cancel any time.`
- lifetime: `One payment of {{ products.lifetime.price }}. No subscription.`

**Links**: 4 below, centred, 24 between them, each 44 high to tap: `Terms` and `Privacy`, 13, medium, secondary. They open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## States and motion

- A tap chooses a plan. The fill and the border change over 0.18 seconds, smoothly and without a bounce. The full circle with its check mark is uncovered from left to right in the same time. Give a light selection haptic. The line under the button changes with a short fade.
- Every button goes to 97% of its size while it is pressed, over 0.18 seconds.
- While the store works, a small spinner in on-accent takes the place of the button's words, and the button and Restore do nothing.
- When the page opens, the boxes wait 0.38 seconds behind the sheet, 260 lower. Then they come up to their place in 0.5 seconds, with the curve `cubic-bezier(0.16, 0.84, 0.3, 1)`. In the app the five boxes also fan out on their way, like a hand of cards. One picture cannot do that, so coming up as one is the nearest. Nothing else moves.
- With "Reduce Motion" on, the boxes are there from the start.

## Settings

- Feature gating: **Non gated**. This paywall is soft: people can close it and go on with the free app.
- Scrolling: on for the middle part only.
- Name: `Recallo Premium`.

## Check before you show me

- Tap each plan: the button's words and the line under it change.
- With the trial closed there is no "days free", and year says `Continue`.
- Set `params.headline` to `Unlock Portuguese essentials`, `params.first_benefit` to `starters` and `params.deck` to `portuguese`: the title stays on one line and the teal box lies in front.
- Set `params.first_benefit` to `looks`: "All card styles and fonts" goes first, and there are still six lines.
- On a small phone (375 by 667) the plans and the button are in view, and the middle scrolls behind them until the last line is free.
- The page also opens as a sheet, with no status bar. Then the top row starts 4 below the sheet's own top edge.
- With a long price, for example 1.499,00 kr, all three cards keep the same size and no price is cut off.
- Dark has the dark purple top, the nearly black sheet, and no white parts except the boxes' cards and the words on purple.
