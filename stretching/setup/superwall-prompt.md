Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the paywall that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg` and `paywall-dark.jpg`. They are the target. The numbers below are exact; use the pictures to check yourself.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the page stretch to other widths; keep the side margins of 20.

**Two differences are on purpose.**
- In the app the light in the room follows the time of day. This page always shows the room by day, in light and in dark, as in the pictures.
- In the app the headline can name a program or a class, and Noa takes its pose. Such a name can say something about a person's body, so the app does not send it to Superwall. Here the headline says only what kind of thing it is, and Noa always does the side bend.

The app sends one word as a user attribute. If the editor does not list it yet, add it as text for the preview: `user.paywall_topic` with the value `everything`.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the row |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `month` | `pro_monthly` | Monthly |

`year` is the default. Only `year` has a free trial.
Every price on the page is a product variable. Never type a price, a number of free days, a date, a percentage or a currency.

"The trial is open" below means `products.hasIntroductoryOffer` is true.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| background | `#F7F3EF` | `#140E18` | the paper and the page |
| surface | `#FFFFFF` | `#211926` | the row that is not chosen, the two cards |
| accent | `#7B3F8C` | `#C08AD8` | button, chosen border, check, badge, icons |
| on-accent | `#FFFFFF` | `#1E1224` | text on the accent |
| accent-soft | `#F2E7F4` | `#3A2442` | the chosen row |
| ink | `#2B1B33` | `#F3ECF5` | main text |
| secondary | `#5F5167` | `#BCB0C3` | second text, links |
| muted | `#8A7E90` | `#8C8093` | the empty circle |
| hairline | `#2B1B33` at 10% | `#F3ECF5` at 10% | the border of the row that is not chosen |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.

Fonts: the headline and the badge use the rounded system font: `ui-rounded, "SF Pro Rounded", -apple-system, sans-serif`. All other text uses `-apple-system, sans-serif`.

## The page, from top to bottom

The picture stays at the top and the button area stays at the bottom. Only the middle of the paper scrolls, with no scroll bar.

**1. Picture.** Full width, 310 high, from the very top of the screen, behind the status bar: `setup/paywall/hero-light.jpg` in light and `setup/paywall/hero-dark.jpg` in dark. The two are the same picture, because the room is always by day. Fill the area, and keep the bottom middle in view. The front edge of the mat must be 280 from the top, right where the paper starts.

**2. Close button.** At the top right, 20 from the right and 70 from the top: a circle of 44 in `#FFFFFF` at 55%, with an X of 17, semibold, in `#2B1B33`, in light and in dark. It closes the paywall. Its label for VoiceOver is "Close and continue free".

**3. Paper.** It starts at 280 from the top, so it covers the last 30 of the picture. Background colour, the two top corners round with a radius of 30. Everything below is on it, with side margins of 20.

**4. Headline** (scrolls). 24 below the paper's top edge, on the left, 8 between the two texts.
- Rounded, 22, bold, ink. The words follow `user.paywall_topic`:

| `user.paywall_topic` | Headline |
|---|---|
| `your_program` | Unlock your program |
| `program` | Unlock this program |
| `class` | Unlock this class |
| `everything`, or empty | Unlock every class |

- `Lithe Pro opens every class and program. The free classes stay free either way.`: 16, line height 21, secondary. The first word is the app's name: use `APP_DISPLAY_NAME` from `Config/App.xcconfig`.

**5. Two rows** (scroll). 20 below the headline, 8 between them, in the order of the products. A row is about 71 high, radius 14, 12 inside at the sides and 16 above and below.
- On the left a circle of 24. Then 12, then two lines with 4 between them:
  - the title, 17, semibold, ink
  - 13, secondary: on Yearly `{{ products.year.trialPeriodDays }} days free first` when the trial is open, else `Billed every year`. On Monthly `Billed every month`.
- On the right, lined up at the right:
  - 17, semibold, ink, digits of equal width: `{{ products.year.price }} a year`, `{{ products.month.price }} a month`
  - 13, secondary: `{{ products.year.weeklyPrice }} a week`, `{{ products.month.weeklyPrice }} a week`
- **Badge on Yearly**, 8 to the right of the title, chosen or not: a pill in accent, rounded 12 semibold, on-accent, 8 at the sides, 2 above and below. Its text is worked out from the real prices:

  `{% assign full = products.month.rawPrice | times: 12.0 %}Save {{ full | minus: products.year.rawPrice | times: 100 | divided_by: full | round }}%`

  Show the badge only when twelve months cost more than the year. If the editor cannot do this sum, leave the badge out and tell me.
- Not chosen: surface, a border of 1 in hairline, and an empty circle with a border of 2 in muted at 60%.
- Chosen: accent-soft, a border of 2 in accent, and a full circle in accent with a check mark of 12, bold, in on-accent.

A tap chooses the product. Fill, border and check change over about 0.2 seconds, with no bounce. The row goes to 98% of its size and 85% opacity while it is pressed. Give a light selection haptic.

**6. The free days** (scrolls), only when Yearly is chosen and the trial is open. 20 below the rows: a card in surface, radius 22, 16 inside. Three equal columns with 8 between them. In each column, from the top, 4 between them, all on the left:
- a dot of 14. The first is full in accent. The other two are surface with a border of 2 in accent. A line of 2 in accent at 35% goes from each dot to the next one. There is none after the last.
- a title, 16, semibold, ink
- a text, 13, secondary

| Column | Title | Text |
|---|---|---|
| 1 | `Today` | `Everything opens.` |
| 2 | `In {{ products.year.trialPeriodDays | minus: 2 }} days` | `Still time to cancel.` |
| 3 | `{{ products.year.trialPeriodEndDate }}` | `{{ products.year.price }} for the year starts.` |

Column 3 is a date that the phone writes in its own language. Show it as it is, on one line, and make it smaller if it does not fit. Do not count with it: that breaks in other languages. The app shows a date in column 2 as well; "In 5 days" is the nearest here. Leave column 2 out when the trial has 3 days or less.
When Monthly is chosen, the card fades out and the next card moves up, over about 0.3 seconds.

**7. What you get** (scrolls). 20 below: a card in surface, radius 22, 16 inside, four lines with 12 between them. Each line has an outline icon of about 18 in accent in a column of 24, then 12, then text of 16, line height 21, ink.
- a calendar: `Every program, day by day, at your level`
- a person who stretches: `All 28 classes, not only the free ones`. 28 is the number of classes in `Sources/Data/Catalog/Catalog+Classes.swift`: count them again if I changed that file.
- a flame: `The 30 Days of Splits challenge`
- a moon with stars: `Programs for your back, your posture and better sleep`

Leave 20 under this card. In the pictures it is below the edge, and you see it when you scroll.

**8. Button area** (stays). Background colour, side margins of 20, 12 above it, 8 between its parts.
- **Button**: full width, 54 high, radius 14, accent, 17, semibold, on-accent. `Start my {{ products.year.trialPeriodDays }} free days` when Yearly is chosen and the trial is open, `Continue` in all other cases. It buys the chosen product. 98% and 85% opacity while it is pressed. A small spinner in on-accent takes the place of the words while the store works.
- **Price line**, centred, 13, medium, ink:
  - Yearly, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year. Cancel anytime.`
  - Yearly, no trial: `{{ products.year.price }} a year. Cancel anytime.`
  - Monthly: `{{ products.month.price }} a month. Cancel anytime.`
- **Small print**, centred, 13, secondary: `Renews by itself until you cancel in your App Store settings.`
- **Links** right under it, in one centred row, 44 high, 36 between the words, 13, medium, secondary: `Restore`, `Terms`, `Privacy`. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

## Motion

- When the page opens, the headline fades in first. Then the text under it, the rows, the card of free days and the last card come up 36 from below while they fade in, one after the other, 0.09 seconds apart, each over 0.55 seconds, easing out with no bounce. In the app the headline writes itself letter by letter: a fade of 0.5 seconds is the nearest here.
- The picture, the paper and the button area do not move.
- With Reduce Motion everything only fades.

## While the prices load

Show the two rows in their place with soft grey bars instead of text, no badge and no card of free days. The button is at 40% and takes no taps.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X lets people into the app with the free classes.
- Page background: the background colour.
- Scrolling: on for the middle of the paper only.
- Name: `Lithe plans`.

## Check before you show me

- Tap each row: the button, the price line and the card of free days change.
- With the trial closed there is no card of free days and no "days free", and the button says `Continue`.
- The date in column 3 is right for today, and the badge is right for the real prices.
- Set `user.paywall_topic` to each of the four values and read the headline.
- On a small phone (375 by 667) make the picture 190 high and start the paper at 160, with the mat still on the paper's edge, so that both rows and the whole button area are in view.
- Dark has the same picture and no white parts on the paper.

## Optional: make Noa move

In the app Noa breathes. To have that here, use `setup/paywall/hero-room.jpg` as the picture: it is the same room without her. Put the clip `Sources/Resources/Motion/noa-side-bend.mov` on it: see-through, silent, on a loop, 178 by 178, centred, so that the front edge of her mat is 280 from the top. Keep `hero-light.jpg` as the fallback, because the clip's see-through video only plays on Apple devices.
