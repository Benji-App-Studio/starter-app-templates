Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the plans page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` and `paywall-dark.jpg` are the page as it opens.
   - `paywall-light-monthly.jpg` is the same page with the other plan chosen.
   - `paywall-light-scrolled.jpg` is the same page, scrolled to its end.
   - `concertina.png` is the art to upload. It has no background, so it fits light and dark.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 440 wide and 956 high. Let the page stretch to other widths; keep the side margin of 20.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the tile |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `month` | `pro_monthly` | Monthly |

`year` is the default. Every price on the page is a product variable. Never type a price, a number of free days or a currency. The prices in the pictures are only examples.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| page | `#E8EEE9` | `#0F1A18` | the whole page |
| surface | `#FBFCF9` | `#1A2926` | the tiles and the card |
| ink | `#15241F` | `#EEF3EC` | main text |
| secondary | `#46584F` | `#B2C2B8` | quiet text, the links |
| accent | `#A63A2B` | `#F08A70` | the button, the chosen border, the signs |
| on-accent | `#FFFFFF` | `#2A0F08` | words on the button |
| hairline | `#15241F` at 10% | `#EEF3EC` at 10% | the thin borders |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values. Then pick on-accent again: white or `#2A0F08`, the one that is easier to read on it.

One font, from the phone: `-apple-system, "SF Pro Text", sans-serif`. The headline uses its **expanded** width (`font-stretch: 125%`). If the editor cannot do that, keep the normal width and tell me.

## The page, from top to bottom

One screen in page colour. **There is no X and no other way to close it**: this app is only for people with a plan. The button area stays in place. Only the part above it scrolls, with no scroll bar.

**1. Picture** (scrolls). 16 below the phone's safe area: `concertina.png`, 400 wide and 168 high, in the middle. VoiceOver skips it.

**2. Headline** (scrolls). 20 below, on the left: `Breathe with your own concertina`, 28, bold, expanded, line height 34, ink.

**3. Two plan tiles** (scroll). 20 below, side by side, the same width and the same height, 8 between them: year, month. Each is in surface, with 12 on all sides inside and corners of 16. Everything in it is on the left, with 2 between the lines:
- The title from the table: 16, semibold, ink.
- The price, `{{ products.year.price }}` or `{{ products.month.price }}`: 22, bold, ink, with figures of one width. It stays on one line and gets smaller when it is long, down to 60%.
- `a year` or `a month`: 13, secondary.
- At the bottom of the tile, 13, semibold, ink. On year `{{ products.year.trialPeriodDays }} days free` when the trial is open, or else `{{ products.year.monthlyPrice }} a month`. On month `Month by month`.

Not chosen: a border of 1 in hairline. Chosen: a border of 2.5 in accent, drawn inside the tile so that its size stays, and in its top right corner, 10 from both edges, a full circle of 17 in accent with a check in surface.

**4. What is inside** (scrolls). 20 below, one card in surface with 16 inside on all sides, corners of 22 and a border of 1 in hairline. Four rows with 16 between them. Each row has a sign in accent, 17, semibold, in the middle of a space 28 wide; then 12; then two lines: 17, semibold, ink, and 16, secondary.

| Sign | First line | Second line |
|---|---|---|
| wind (`wind`) | `12 breathing patterns` | `And 4 sets that play a few of them one after another.` |
| five bars of sound (`waveform`) | `It sounds while you breathe` | `Close your eyes: the reeds tell you when to go in and out.` |
| a list with a note (`music.note.list`) | `A book that plays your week` | `Each session punches a hole. Press play to hear them.` |
| a phone (`iphone`) | `Works without internet` | `No account and no sign-in. Open it and breathe.` |

Leave 16 under the card.

**5. Button area** (stays). Page colour, side margins of 20, 12 above it, 8 between its parts, and the phone's own safe area under it.
- The line for the chosen plan, centred, 13, ink:
  - year, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year. Cancel any time in the App Store.`
  - year, no trial: `{{ products.year.price }} a year, until you cancel in the App Store.`
  - month: `{{ products.month.price }} a month, until you cancel in the App Store.`
- The button: full width, 56 high, corners of 16, in accent, with 17, semibold, in on-accent. `Try {{ products.year.trialPeriodDays }} days free` when year is chosen and the trial is open, `Subscribe` in all other cases. It buys the chosen plan.
- `Restore`, `Terms`, `Privacy` in one row in the middle, 20 between them, each at least 44 by 44 to tap, 13, semibold, secondary. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## States and motion

- A tap chooses a plan. The border and the check change at once. Give a light selection haptic.
- Everything that can be tapped goes to 97% of its size (the button to 98%) while it is pressed.
- While the store works, a small spinner in on-accent takes the place of the button's words, and the button does nothing.
- In the app the concertina flies in from the page before. Here it stands still: add no movement of your own.

## Settings

- Feature gating: **Gated**. This paywall is hard: only a plan or a restore lets people into the app.
- Turn off every gesture that closes the page.
- Scrolling: on for the part above the button area only.
- Name: `Ebbly plans`.

## Check before you show me

- Tap each plan: the line above the button and the button's words change.
- With the trial closed there is no "days free" anywhere, and the button says `Subscribe`.
- On a small phone (375 by 667) the headline, the two tiles and the whole button area are in view, and the card can be scrolled free of the button area.
- With a long price, for example 1.499,00 kr, nothing in the tiles is cut off.
- With the largest text the tiles stand below each other.
- Dark has no light parts, and no edge shows around the picture.
- Nothing on the page closes it.
