Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the price page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` and `paywall-dark.jpg` are the page. `paywall-light-lifetime.jpg` has the other plan chosen, `paywall-light-challenge.jpg` has another title.
   - `water-light.jpg` and `water-dark.jpg` are the water without words: the art to upload.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Places are measured from the top of the screen, with a status bar of 62. Let the page stretch to other widths; keep the side margin of 20.

## Words that the app sends

The page names what the person tapped. The app sends these words each time it opens the page:

| Variable | What it is | When it is empty |
|---|---|---|
| `{{ params.title }}` | The title, for example `Ten days, one friend` | `Fill it with more` |
| `{{ params.message }}` | The lines under it | `Water, green tea, coffee and juice are free, and so is the glass. Pro adds the rest.` |
| `{{ params.reason }}` | What was tapped: `general`, `drinks`, `friends`, `challenges`, `letters` or `ownDrinks` | `general` |

If the editor does not list these variables yet, add them as placement parameters (`params`), as text, with the values of the last column as their defaults.
The app also sets one value of the user: `user.trial_reminder`, which is `true` at the start. Add it for the preview if it is missing.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the card |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `lifetime` | `pro_lifetime` | Lifetime access |

`year` is the default. Every price on the page is a product variable. Never type a price, a number of free days or a currency. The prices in the pictures are only examples.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| air | `#EAF5F8` | `#07151E` | the page above the water |
| ink | `#0B2A38` | `#EAF6FA` | the title, the lines under it, the X |
| card | `#FFFFFF` | `#10242F` | the circle of the X |
| on-water | `#FFFFFF` | `#FFFFFF` | all words and lines on the water, the chosen card, the button |
| on-white | `#0B2A38` | `#0B2A38` | words on the chosen card and on the button |

Fonts: everything is the iPhone's own font, `-apple-system, sans-serif`. The title and the names of the plans are wide and heavy: `font-stretch: expanded` (125%). If the preview does not make them wider, keep the weight and leave the width as it is; on the iPhone it can be different, so check it there.

| Style | Size and weight |
|---|---|
| title | 22, heavy (800), expanded, line height 28 |
| plan | 17, bold (700), expanded, line height 22 |
| text | 15, regular, line height 20 |
| strong | 15, semibold (600), line height 20 |
| button | 17, bold (700) |
| link | 13, semibold (600) |

## The page, from top to bottom

One screen. The X, the words above the water and the button area stay in place. Only the middle scrolls, with no scroll bar, and only when it does not fit.

**0. Water.** Behind everything, from the very top of the screen, behind the status bar: `setup/paywall/water-light.jpg` for light and `setup/paywall/water-dark.jpg` for dark, as wide as the screen, from the top edge down, never cut at the sides. Where the screen is longer than the picture, go on with the colour of its last row. VoiceOver skips it. The water starts 298 from the top, and the otter stands on the right.

**1. Close button** (stays). A circle of 40 in card, 14 from the left and 64 from the top, with an X of 15, bold, in ink. Its area to tap is 44. It closes the paywall. Its label for VoiceOver is "Close".

**2. Title and message** (stay). 20 from the left, 110 from the top, 56% of the screen wide, so that they never reach the otter.
- `{{ params.title }}`: title, ink. One or two lines.
- 8 below it `{{ params.message }}`: text, ink. Three or four lines. The last line ends above the water.

**3. Four lines** (scroll). The middle starts on the water, 330 from the top, with the side margin of 20. Each line has a check mark of 13, heavy, then 12, then the words in strong, all in on-water, 27 from one line to the next:
- `16 more drinks`
- `All 20 friends`
- `Four ten-day challenges`
- `Your own drinks, and all 20 letters`

**4. Two plan cards** (scroll). 20 below the lines, over the full width between the margins, 8 between them, first year, then lifetime. Each is at least 64 high, with 16 at the sides, 12 above and below, and corners of 16. From left to right:
- The title from the table, in plan. 2 below it, in text:
  - year, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year`
  - year, no trial: `{{ products.year.price }} a year`
  - lifetime: `{{ products.lifetime.price }} once, no renewal`
- On the right, in the middle of the height, a circle of 20.

Chosen: a card in white, the words in on-white, and a full circle in on-white with a white check mark.
Not chosen: a card in white at 8%, a border of 1.5 in white at 55%, the words in on-water, and an empty circle with a border of 1.7 in on-water.

**5. First payment** (scrolls). Only when year is chosen and the trial is open. 20 below the cards, in on-water:
- `First payment on {{ products.year.trialPeriodEndDate }}. Nothing before.` in text.
- Under it a row, 44 high to tap: a box of 14 with round corners of 3, then 10, then `Remind me two days before` in strong. The box is full white with a check mark in the colour of the water when `user.trial_reminder` is `true`, and only a border when it is not. A tap uses **Set User Attribute** to turn `trial_reminder` to `false` and back to `true`. The app listens to it and plans its own notification when the trial starts. Do not add a trial notification in Superwall: people would get two.

**6. Button area** (stays). It has no background of its own. Side margins of 20.
- The button: 738 from the top, full width, 58 high, a full pill in white, with the words in button and on-white. It buys the chosen plan:
  - year, trial open: `Start {{ products.year.trialPeriodDays }} days free`
  - year, no trial: `Start for {{ products.year.price }} a year`
  - lifetime: `Buy once for {{ products.lifetime.price }}`
- Right under it `Restore`, `Terms`, `Privacy` in one row in the middle, each in link, on-water, with 16 at its sides and 44 high to tap. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.
- Then the phone's own safe area.

What scrolls ends with a soft edge of 12 at its top and at its bottom. Make it with a mask, so that the water stays in view.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## States and motion

- A tap chooses a plan, at once. Give a light selection haptic.
- Everything that can be tapped gets a little smaller while it is pressed, over 0.16 seconds, without a bounce.
- While the store works, a small spinner in on-white takes the place of the button's words, and the button and the links do nothing.
- In the app the water moves. Here it stands still: add no movement of your own.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X lets people into the app.
- Scrolling: on for the middle part only.
- Name: `Sipwell Pro`.

## Check before you show me

- Tap each plan: the card, the button's words and the part "First payment" change.
- With the trial closed there is no "days free" and no "First payment".
- Set `params.title` to `More friends in the water` and `params.message` to `Ten days without sugar, caffeine or alcohol, or with an early glass. Challenges are part of Pro.`: nothing touches the otter or the water.
- On a small phone (375 by 667) move the picture up by 340, so that only water shows, and let the title and the message scroll with the rest, in on-water, 20 below the X. The X and the whole button area stay in view.
- With a long price, for example 1.499,00 kr, nothing in the cards is cut off.
- Dark has the dark picture, and only the chosen card and the button are white.
