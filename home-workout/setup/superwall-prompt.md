Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the paywall that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` and `paywall-dark.jpg`: how the page opens, with Yearly chosen and the trial on
   - `paywall-light-weekly.jpg`: Weekly chosen, the trial off
   - `paywall-light-all-plans.jpg`: the sheet that "See all plans" opens, with Weekly chosen
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the page stretch to other widths; keep the side margins.

The app sends the words that change as user attributes. If the editor does not list them yet, add them as text for the preview: `user.plan_title` with the value `Everyday Fit`, and `user.partner` with the value `juno`.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the card |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `week` | `pro_weekly` | Weekly |

`year` is the default. Only `year` has a free trial.
Every price on the page is a product variable. Never type a price, a number of free days, a percentage or a currency.

"The trial is open" below means `products.hasIntroductoryOffer` is true.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| accent | `#E5262B` | `#F23B35` | the top field, the button, the chosen border, the switch |
| on-accent | `#FFFFFF` | `#FFFFFF` | text on the accent |
| on-accent-soft | `#FFFFFF` at 82% | `#FFFFFF` at 82% | second text on the accent |
| background | `#F7F5F2` | `#0F1224` | the page and the sheet |
| surface | `#FFFFFF` | `#1A1E36` | cards, the trial row, the round picture |
| well | `#EFECE8` | `#242944` | the X |
| ink | `#1B1F3B` | `#EEF0F7` | main text |
| secondary | `#555A72` | `#A9AEC4` | second text, links |
| muted | `#83879B` | `#7A7F98` | small print, empty circles |
| hairline | `#1B1F3B` at 10% | `#EEF0F7` at 10% | thin borders |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.

Font: `-apple-system, sans-serif` for all text.

## The page, from top to bottom

The top field and the cards scroll together, with no scroll bar. The button area stays at the bottom.

**1. Red field.** Full width, in accent, from the very top of the screen, behind the status bar. Its bottom edge is a shallow curve: 397 from the top at the left and right side, and 22 lower in the middle. Everything in parts 2 to 4 is on it, with side margins of 20.

**2. Round picture.** Centred, 70 from the top: a circle of 64 in surface, with the trainer inside, 48 by 48. Use `setup/paywall/remy-cheer.png` when `user.partner` is `remy`, and `setup/paywall/juno-cheer.png` in all other cases.

**3. Heading.** 16 below the circle, centred, 8 between the two texts.
- `Your {{ user.plan_title }} is ready`: 28, bold, on-accent. If `user.plan_title` is empty, show `Your plan is ready`.
- `Rally Pro unlocks your full plan. The Classic Seven stays free either way.`: 16, line height 21, on-accent-soft. The first word is the app's name: use `APP_DISPLAY_NAME` from `Config/App.xcconfig`.

**4. Four lines.** 20 below the heading, on the left, 8 between them. Each has a filled circle of 16 in on-accent with a small check mark in accent, then 10, then text of 16, medium, line height 21, in on-accent. A second line of text starts under the first word, not under the circle. The red field ends about 24 below the last line.
- `Your four-week plan, built from your answers`
- `Every workout: Cardio, Core, Legs, Arms and Quiet`
- `Moves swapped for your wrists, knees or no jumping`
- `More rounds, and all the workouts you make`

**5. Close button.** At the top right, 16 from the right and 70 from the top: a circle of 44 in well, with an X of 17, semibold, in secondary. It stays there when the page scrolls. It closes the paywall. Its label for VoiceOver is "Close and continue free".

**6. Two cards.** They start 14 below the red field, side margins of 16, 16 between them, in the order of the products. A card is surface, radius 20, 16 inside at the sides and 18 above and below, about 73 high.
- On the left, 2 between the lines: the title, 17, semibold, ink. Under it 13, secondary:
  - Yearly, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }}`
  - Yearly, no trial: `{{ products.year.price }} a year`
  - Weekly: `{{ products.week.price }} a week`
- On Yearly, in front of that line and struck through, what a year costs when it is paid by the week: `{{ products.week.currencySymbol }}{{ products.week.rawPrice | times: 52 | round: 2 }}`, then a space. Show it only when `products.week.price` starts with the currency symbol, and with two decimals. If the editor cannot do this sum, leave it out and tell me.
- On the right, lined up at the right: `{{ products.year.weeklyPrice }}` or `{{ products.week.price }}`, 17, semibold, ink, digits of equal width. Under it `per week`, 13, secondary.
- 12 to the right of that a circle of 22.
- Not chosen: a border of 1 in hairline, and an empty circle with a thin border in muted at 50%.
- Chosen: a border of 2 in accent, and a full circle in accent with a check mark in the card's own colour.
- **Badge on Yearly**, chosen or not: a pill in accent, 12, semibold, on-accent, 10 at the sides, 3 above and below. It sits on the card's top edge: 16 from the card's left, moved 11 up. Its text is worked out from the real prices:

  `{% assign full = products.week.rawPrice | times: 52.0 %}Save {{ full | minus: products.year.rawPrice | times: 100 | divided_by: full | round }}%`

  Show the badge only when 52 weeks cost more than the year. If the editor cannot do this sum, leave the badge out and tell me.

A tap chooses the product. Border and circle change over 0.18 seconds. The card goes to 98% of its size and 85% opacity while it is pressed. Give a light selection haptic.

**7. Button area** (stays at the bottom). Background colour, side margins of 16, 12 above it, 12 between its parts.
- **Trial row**, only when the trial is open: surface, radius 14, a border of 1 in hairline, 56 high, 16 inside. On the left 17, semibold, ink: `{{ products.year.trialPeriodDays }}-day free trial on` when Yearly is chosen, `Not sure yet? Try it free` when Weekly is chosen. On the right an iPhone switch in accent, on when Yearly is chosen. Switching it on chooses Yearly. Switching it off chooses Weekly. Choosing a card moves the switch too. The words fade from one to the other.
- **Button**: full width, 52 high, a full pill in accent, 17, semibold, on-accent. `Start my {{ products.year.trialPeriodDays }}-day free trial` when Yearly is chosen and the trial is open, `Continue` in all other cases. It buys the chosen product. 98% and 85% opacity while it is pressed. A small white spinner takes the place of the words while the store works.
- **Small print**, centred, 13, muted: `Renews automatically until you cancel in your App Store settings. Cancel anytime.`
- **Four links** in one centred row with 20 between them, 44 high, 13, medium, secondary: `See all plans`, `Restore`, `Terms`, `Privacy`. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front. "See all plans" opens the sheet below.

## The sheet "See all plans"

It slides up over the page. Use the editor's drawer. If it has none, make a second page that slides up, and tell me. It starts 62 from the top of the screen, in background, with the two top corners round like an iPhone sheet (about 38). The page behind it gets darker. A pull down closes it.

- **X** at the top left, 16 from both edges: a white round button of 44 with a thin border, and an X of 17 in accent. In dark the button is surface. It closes the sheet only, not the paywall.
- **Title**, 24 below the X, on the left, side margins of 16: `Choose how you pay for Pro`, 34, bold, line height 41, ink.
- 8 below it: `Every plan includes all of Rally Pro. Only the billing changes.`, 16, line height 21, secondary. The app's name again.
- **The same two cards**, 28 below, 22 between them, with the same badge. Here the chosen card is different: it is filled with accent and has no thick border. Its title and price are on-accent, its second texts on-accent-soft, its circle is white with a check mark in accent. If Yearly is the chosen one, its badge is white with accent text. The card that is not chosen looks as on the page.
- **At the bottom**, 16 at the sides: the same button, here with `Continue with Weekly` or `Continue with Yearly`, or `Start my {{ products.year.trialPeriodDays }}-day free trial` when Yearly is chosen and the trial is open. It closes the sheet and buys the chosen product.
- 8 below the button, centred, 13, secondary, for the chosen plan:
  - Yearly, trial open: `Free for {{ products.year.trialPeriodDays }} days, then {{ products.year.price }} a year. Cancel any time.`
  - Yearly, no trial: `{{ products.year.price }} a year. Cancel any time.`
  - Weekly: `{{ products.week.price }} a week. Cancel any time.`

The choice is shared: what is chosen in the sheet is also chosen on the page.

## While the prices load

Show the two cards in their place with soft grey bars instead of text, and no badge, no struck price and no trial row. The button is at 40% and takes no taps.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X lets people into the app with the free workout.
- Page background: the background colour. A pull down at the top must show accent, not a gap.
- Scrolling: on for the field and the cards, off for the button area.
- Name: `Rally plans`.

## Check before you show me

- Tap each card: the switch, its words and the button change with it. Then use the switch: the card follows.
- With the trial closed there is no trial row, no "days free", and the button says `Continue`.
- The badge and the struck price are right for the real prices.
- Open the sheet, choose the other plan, close it: the page shows the same plan.
- On a small phone (375 by 667) the trial row moves up, to 16 below the cards, and scrolls with them. So a card with a price is always in view above the button.
- With `user.plan_title` set to `Burn Plan`, `Strength Plan` and `Everyday Fit` the heading is right, and with `user.partner` set to `remy` the picture changes.
