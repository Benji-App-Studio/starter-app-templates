Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the paywall that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg` and `paywall-dark.jpg`. They are the target. The numbers below are exact; use the pictures to check yourself. Leave out the row of cloud tops at the very top edge, behind the clock: the app draws it.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the page stretch to other widths; keep the side margin of 20.

## Products

Add three products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Words next to the price |
|---|---|---|
| `quarter` | `pro_three_month` | Billed quarterly |
| `year` | `pro_yearly` | Billed annually |
| `lifetime` | `pro_lifetime` | Billed once |

`year` is the default. `lifetime` is a one-time purchase, not a subscription. Every price on the page is a product variable. Never type a price, a number of free days or a currency.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| sky | `#BEE1FA` | `#141C4A` | the top of the page |
| background | `#F2F6FC` | `#0D1226` | the rest of the page |
| surface | `#FFFFFF` | `#182042` | the plan cards, the button area |
| ink | `#1B2444` | `#EEF1FF` | main text |
| secondary | `#56607E` | `#AAB3D6` | quiet text, the X, the links |
| accent | `#2F5BD3` | `#8EA8FF` | the button, ticks, the chosen border |
| on-accent | `#FFFFFF` | `#0B1030` | text and check marks on accent |
| rail | `#CDD7EA` | `#34406F` | the empty circles |

Three more colours come from these:

- accent-ink, for the title and small accent text: in light accent mixed with 25% ink, `rgb(42, 77, 175)`; in dark the same as accent.
- wash, behind the chosen card: surface mixed with 12% accent. Light `rgb(228, 235, 251)`, dark `rgb(37, 46, 87)`.
- hairline, around the other cards: ink, at 9% in light and 14% in dark.

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values, and mix accent-ink and wash again.

Fonts: **Manrope** in the weights 500 and 700, from the editor's Google fonts, where this text says Manrope. If it is not there, upload `Sources/Resources/Fonts/Manrope_500Medium.ttf` and `Sources/Resources/Fonts/Manrope_700Bold.ttf`. All other text uses `-apple-system, sans-serif`.

## The page, from top to bottom

One screen. The X and the button area stay in place. Only the middle scrolls, with no scroll bar, and only when it does not fit.

**1. Background.** Full screen, behind the status bar: a gradient straight down, from sky at the top to background at the middle of the screen, and background from there on.

**2. Close button** (stays). At the top right: a circle of 44, 20 from the right edge and 62 from the top of the screen, white at 82% in light and `rgb(28, 38, 84)` at 82% in dark. In it an X of 17, semibold, in secondary. It closes the paywall. Its label for VoiceOver is "Close".

**3. Picture** (scrolls). 70 from the top of the screen, centred, 104 high, about 120 wide. Upload `setup/paywall/hero.png`: the two friends with the flag, cut out, the same in light and dark. No shadow.

**4. Title** (scrolls). 16 below the picture, on the left: `Unlock Clearstreak`, Manrope 30, bold, line height 41, accent-ink. Put my app's name in, if I changed it. 8 below it a small bar: 88 wide, 3 high, round ends, accent.

**5. One line** (scrolls). 16 below: `Everything you need for every craving, every day.`: Manrope 16, bold, line height 22, ink, on the left.

**6. What you get** (scrolls). 16 below: four lines, 27 from one to the next. Each has a filled accent circle of 16 with a small check mark in on-accent, then 14, then text of 16, regular, ink. All four texts start at the same place, 51 from the left edge.
- `All four breathing exercises`
- `Check-in history and insights`
- `Every Explore article`
- `Unlimited challenges and avatar accessories`

**7. Three plan cards** (scroll). 16 below, over the full width between the margins, 8 between them, in the order quarter, year, lifetime. Each is at least 62 high, with 16 at the sides, 12 above and below, and corners of 12.
- On the left the price, for example `{{ products.quarter.price }}`: Manrope 16, bold, ink. 8 after it, on the same line, the words from the table: 16, regular, secondary.
- 4 below the price, a small line in Manrope 13, bold, accent-ink:
  - quarter: nothing
  - year: `{{ products.year.trialPeriodDays }} days free trial`, only when the trial is open
  - lifetime: `No subscription`
- On the right, in the middle of the card's height, a circle of 26.

Not chosen: surface as the fill, a border of 1 in hairline, and a circle with a border of 2 in rail.
Chosen: wash as the fill, a border of 2 in accent, and a full accent circle with a check mark of 13, bold, in on-accent. The card keeps its size.

**8. Links** (scroll). 16 below the cards, centred, each at least 44 high to tap:
- `Restore purchases`: Manrope 13, bold, accent-ink. It restores purchases.
- Under it, in one line: `Terms of Service` - `Privacy Policy`: 13, regular, secondary, both underlined, with a `-` that is not. They open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

Leave 16 under them.

**9. Button area** (stays). A sheet in surface at the bottom, full width, with its two top corners round at 32. Side margins of 20, 16 above the button, 4 between its parts, and the phone's own safe area under it. No shadow and no line.
- The button: full width, 56 high, a full pill in accent, with Manrope 17, bold, in on-accent. It buys the chosen plan. Its words:
  - year, trial open: `Try free & Subscribe`
  - year without a trial, and quarter: `Subscribe`
  - lifetime: `Buy once`
- One line under it, centred, 13, regular, secondary:
  - quarter: `{{ products.quarter.price }} a quarter. Renews until you cancel.`
  - year, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year. Cancel anytime.`
  - year, no trial: `{{ products.year.price }} a year. Renews until you cancel.`
  - lifetime: `One payment. Yours forever.`
- `Continue with the free version`: Manrope 16, medium, secondary, centred, 44 high. It closes the paywall.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## States and motion

- A tap chooses a plan. The border, the fill and the check change over 0.18 seconds, smoothly and without a bounce; the check mark grows from half its size. Give a light selection haptic.
- Everything that can be tapped goes to 97% of its size and to 85% strength while it is pressed, over 0.18 seconds.
- While the store works, a small spinner in on-accent takes the place of the button's words, and the button, the links and "Continue with the free version" do nothing.
- The app itself brings the whole page up when it opens. Add no entrance of your own: two movements at the same time look wrong.
- With "Reduce Motion" on, nothing changes its size. Colours may still change.

## Settings

- Feature gating: **Non gated**. This paywall is soft: people can go on with the free version.
- Scrolling: on for the middle part only.
- Name: `Clearstreak premium`.

## Check before you show me

- Tap each plan: the button's words and the line under it change.
- With the trial closed there is no "free trial" line, no "days free", and year says `Subscribe`.
- On a small phone (375 by 667) the whole button area is in view, the middle scrolls behind it, and the last link can be scrolled free of it.
- With a long price, for example 1.499,00 kr, the price stays whole and the words after it go to a second line.
- Dark has the night colours and no white parts.
