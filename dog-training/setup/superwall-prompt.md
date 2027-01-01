Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the plans page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg`, `paywall-light-scrolled.jpg` and `paywall-dark.jpg`. They are the target. The numbers below are exact; use the pictures to check yourself.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the page stretch to other widths; keep the side margin of 20.

The app sends the words that change as user attributes. If the editor does not list them yet, add them as text for the preview: `user.dog_name` with the value `Biscuit`.

## Products

Add four products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the tile |
|---|---|---|
| `week` | `pro_weekly` | 1 week |
| `threemonths` | `pro_three_month` | 3 months |
| `sixmonths` | `pro_six_month` | 6 months |
| `year` | `pro_yearly` | 1 year |

`week` is the default. Every price on the page is a product variable. Never type a price, a number of free days or a currency.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| background | `#FBF6EE` | `#17130F` | the page and the sheet |
| surface | `#FFFFFF` | `#231D18` | the chosen tile, the benefits card, the X |
| ink | `#2A211A` | `#F5EEE6` | main text |
| muted | `#6E6258` | `#B2A79C` | second text, links |
| accent | `#C4552B` | `#F08A5D` | button, chosen border, check, icons |
| on-accent | `#FFFFFF` | `#2A1206` | text on the accent |
| caramel | `#D48A36` | `#E9A85E` | the "Best value" badge |
| on-caramel | `#2A1606` | `#2A1606` | text on caramel |
| outline | `#D9CBB9` | `#4A4038` | tiles and circles that are not chosen |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.

Fonts: headings, tile titles, prices, badges and the button use the rounded system font: `ui-rounded, "SF Pro Rounded", -apple-system, sans-serif`. All other text uses `-apple-system, sans-serif`.

## The page, from top to bottom

The page is one screen. The picture stays at the top and the button area stays at the bottom. Only the middle scrolls, with no scroll bar.

**1. Picture.** Full width, 275 high, from the very top of the screen, behind the status bar. Upload `setup/paywall/hero-light.jpg` for light and `setup/paywall/hero-dark.jpg` for dark. Fill the area, and keep the bottom middle in view.

**2. Close button.** On the picture, at the top left: 8 from the left, 62 from the top, a tap area of 44 by 44. Inside it a circle of 36 in surface, with an X of 15, semibold, in ink, and a very soft shadow. It closes the paywall. Its label for VoiceOver is "Close".

**3. Sheet.** It starts at 245 from the top, so it covers the last 30 of the picture. Background colour, the two top corners round with a radius of 30. Everything below is on this sheet.

**4. Heading** (scrolls). 24 below the sheet's top edge, centred, side margins of 20.
- `{{ user.dog_name }}'s training plan is ready`: rounded, 28, bold, line height 34, ink, at most two or three lines. If `user.dog_name` is empty, show `Your pup's training plan is ready`.
- 4 below it: `Choose your plan`: 16, line height 21, muted.

**5. Four tiles** (scroll). 20 below the heading. Two columns and two rows with 12 between them, in the order week, three months, six months, year.
Each tile is at least 132 high, has 16 inside, a corner radius of 16, and its content on the left:
- Top row: a badge on the left, or nothing, and a check circle of 28 on the right.
  - Week, only when the person can have the trial: `Free trial`, accent with on-accent text.
  - Year: `Best value`, caramel with on-caramel text.
  - A badge is a pill with rounded 12 bold text, 8 at the sides, 4 above and below.
- At the bottom, with 8 between the lines:
  - The title from the table: rounded, 20, semibold, ink.
  - Rounded, 17, semibold, ink: the price, `{{ products.threemonths.price }}`. On week, when the trial is open: `{{ products.week.trialPeriodDays }} days free`.
  - 13, muted: `{{ products.threemonths.dailyPrice }}/day`. On week, when the trial is open: `Then {{ products.week.price }} every week`.

Not chosen: no fill, a border of 1 in outline, and an empty circle with a border of 1.5 in outline.
Chosen: surface as the fill, a border of 3 in accent, a soft shadow (0 3 8, `#5A3A1E` at 10%), and a full accent circle with a check mark of 14, bold, in on-accent.
A tap chooses the product. The border, fill and check change over 0.2 seconds. The tile goes to 97% of its size while it is pressed. Give a light selection haptic.

**6. Benefits** (scroll). 20 below the tiles: a card in surface, radius 24, 20 inside, four lines with 12 between them. Each line has an outline icon of about 20 in accent in a column of 24, then 12, then text of 16 with a line height of 21 in ink.
- a folded map: `A step-by-step plan built from your answers`
- an open book: `Every lesson, command and troubleshooting program`
- a timer: `Guided practice for all 18 commands, with a timer`
- a leaf: `Every calming sound and wellbeing article`

**7. Small print** (scrolls). 20 below the card, centred, 12, line height 16, muted: `Renews automatically until you cancel in your App Store settings. Cancel anytime.` Leave 20 under it.

**8. Button area** (stays). Background colour, side margins of 20, 12 above it, 4 between its parts, 8 below it and then the phone's own safe area.
- The line for the chosen plan, centred, 13, muted:
  - week, trial open: `{{ products.week.trialPeriodDays }} days free, then {{ products.week.price }} every week`
  - week, no trial: `{{ products.week.price }} every week`
  - three months: `{{ products.threemonths.price }} every 3 months`
  - six months: `{{ products.sixmonths.price }} every 6 months`
  - year: `{{ products.year.price }} every year`
- The button: full width, 56 high, a full pill in accent, with rounded 17 semibold text in on-accent. `Start free trial` when week is chosen and the trial is open, `Continue` in all other cases. It buys the chosen product. It goes to 97% while it is pressed, and shows a small spinner while the store works.
- One centred line in 13, muted, with at least 44 to tap on each word: `Restore` · `Terms` · `Privacy`. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X lets people into the app.
- Scrolling: on for the middle part only.
- Name: `Goodpup plans`.

## Check before you show me

- Tap each tile: the line above the button and the button's words change.
- With the trial closed there is no "Free trial" badge, no "days free", and the button says `Continue`.
- On a small phone (375 by 667) make the picture 190 high and the sheet start at 160, so that the first row of tiles and the whole button area are in view.
- With a name of 20 letters the heading still fits.
- Dark has the dark picture and no white parts.

## Optional: make the dog move

In the app the dog moves. To have that here, use `setup/paywall/hero-room-light.jpg` and `setup/paywall/hero-room-dark.jpg` as the picture, and put the clip `Sources/Resources/Motion/biscuit-sitPretty.mov` on it: see-through, silent, on a loop, centred, with his paws 231 from the top. Keep the still picture as the fallback, because the clip's see-through video only plays on Apple devices.
