Build two paywalls in the Superwall editor that you are connected to. They must look and work exactly like the paywall that this iPhone app already has.

- **Grainbox offer**: four pages, one after the other. It opens after the onboarding.
- **Grainbox plans**: the fourth page alone. It opens from everything that is locked in the app.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` is page 1, and `paywall-dark.jpg` is page 1 in dark.
   - `paywall-light-2.jpg` is page 2, and `paywall-light-3.jpg` is page 3.
   - `paywall-light-4.jpg` is page 4 with the free trial on, and `paywall-light-4-no-trial.jpg` is page 4 with it off.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build the first paywall, one page at a time. Take a screenshot after each page and compare it with its picture. Then copy the paywall and make the second one from it, as the last part says.
4. Do not publish. When you are done, show me every page in light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Places are measured from the top of the screen, with a status bar of 62. Use the phone's own safe area, not the number 62: the second paywall opens in a sheet, where the safe area at the top is 0. Let the pages stretch to other widths; keep the side margin of 20.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | What it is |
|---|---|---|
| `week` | `pro_weekly` | a week, with the free trial |
| `year` | `pro_yearly` | a year, without a trial |

`week` is the default. Every price on the pages is a product variable. Never type a price, a percentage, a number of free days or a currency. The prices and days in the pictures are only examples.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| background | `#F4F1EB` | `#121110` | the page, and text on ink |
| ink | `#1B1916` | `#F1EDE6` | main text, the button, the rail on page 3 |
| secondary | `#5E5A53` | `#A8A29A` | second text, links |
| muted | `#8E8980` | `#7A746C` | small print, the bell |
| accent | `#D9482B` | `#FF7A52` | the switch and the badge on the bell |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.
Three colours are the same in light and dark: paper `rgb(250, 245, 235)`, dark brown `rgb(43, 38, 33)` and grey blue `rgb(107, 122, 143)`.

Fonts: titles use the serif system font: `ui-serif, "New York", Georgia, serif`. All other text uses `-apple-system, sans-serif`.

## What never moves: the bottom

All four pages share this area, 20 from both sides. It stays in its place while the pages change above it.

- **Dots**: 12 above the button, centred. Four dots of 6 with 6 between them. The dot of this page is ink; the others are ink at 20%.
- **Button**: full width, 54 high, corner radius 4, in ink, with 17, semibold text in background. On the 874 high screen it starts at 722. Pressed: 97% of its size and 85% opacity, over 0.22 seconds, no bounce.
- **Line under it**: 12 below the button, in a space of 44. On pages 1, 3 and 4: `Cancel anytime in Settings. Payment is charged to your Apple ID.`, 13, line height 18, muted, centred, at most two lines. On page 2 there is a button instead, see there.
- 8 under it, then the phone's own safe area.

The part above scrolls when it does not fit, with no scroll bar.

## Page 1: the offer

- Top right: `Restore`, 16, medium, secondary, 20 from the right, its middle 22 under the safe area, 44 to tap. It restores purchases. There is no X on pages 1 and 2, as in the app.
- 52 under the safe area, centred: `Try the whole darkroom, free`, serif, 28, bold, line height 34, ink. Two lines: `Try the whole` and `darkroom, free`.
- 31 below: a phone, centred, 185 wide and 367 high. A frame of 6 in dark brown, outer corner radius 34. Inside it the picture `setup/paywall/phone-screen.jpg`, which fills the frame, with a corner radius of 28. The picture already has the buttons on it: draw nothing over it. Shadow: black at 20%, 8 down, blur 30.
- 31 below, centred: a check mark and `No payment due now`, 16, semibold, ink, with 10 between them.
- Button: `Try it free`. It goes to page 2.

## Page 2: the reminder

- The same `Restore`.
- 52 under the safe area, centred: `Set a reminder before your free trial ends`, in the style of page 1. Two lines: `Set a reminder before` and `your free trial ends`.
- 52 below: a filled bell, 89 wide and 99 high, centred, muted at 55%. On its top right corner a badge: a circle of 40 in accent with a ring of 3 in background, and a `1` in white, 22, bold. The middle of the badge is 46 to the right of the middle of the bell, and 4 below the top of the bell.
- 52 below the bell, centred: `One notification the day before you would be charged. Cancel any time before then.`, 17, line height 22, secondary.
- 24 below: the check mark and `No payment due now` of page 1.
- Button: `Remind me`. It uses the action **Request Permission** for notifications. If granted: set the variable `reminder` to true and go to page 3. If denied: set it to false and go to page 3. While the iPhone asks, the button shows a small spinner in background instead of its words.
- In the space under the button: `Not now`, 13, secondary, 44 to tap. It sets `reminder` to false and goes to page 3.

The app itself sends the notification when the trial starts. Do not add a trial notification in Superwall: people would get two.
If your editor has no **Request Permission** yet, leave page 2 out, use three dots, set `reminder` to false, and tell me. Do not promise a reminder that nobody sends.

## Page 3: how the trial works

- **Photo**, from the very top of the screen, behind the status bar, full width, 226 high plus the safe area. It is one photo in two looks: `setup/paywall/trial-before.jpg` fills it, and `setup/paywall/trial-after.jpg` lies exactly on top and shows only on the right half. Both: cover, `object-position: 50% 25%`. Between the halves a line of 2 in paper.
  - Over its top 90: from background at 70% down to see-through, so that the clock can be read.
  - Bottom left `Before` on grey blue, bottom right `After` on dark brown: pills with 12, semibold, white text, 12 at the sides and 6 above and below, 16 from the edges.
- 24 below, on the left: `How your free trial works`, serif, 22, semibold, line height 28, ink.
- 20 below: three rows, each about 95 high. On the left one **rail** runs down through all three: 40 wide, corner radius 20, in ink. In each row, 22 under its top, a symbol of 16 in background: an open lock, a bell, a check mark. 16 to the right of the rail is the text: 10 from the top of the row a title, 17, semibold, ink, 4 under it a text, 16, line height 21, secondary, and 20 under that.

| Title | Text |
|---|---|
| `Today` | `Every film and camera, light leak, border and mix opens up. Save your own looks.` |
| `In {{ products.week.trialPeriodDays \| minus: 1 }} days` | `reminder` is true: `Still free. We send a reminder that the trial is ending.` If not: `Still free. Cancel now if it is not for you.` |
| `In {{ products.week.trialPeriodDays }} days` | `The trial ends and {{ products.week.price }} a week begins, unless you cancelled before.` |

The `\` in the table is only there for the table: leave it out. With one day write `day`, not `days`.

- Button: `Continue`. It goes to page 4. There is no X and no Restore on this page.

## Page 4: the plans

- **Photo**: as on page 3, with `setup/paywall/plans-before.jpg` and `setup/paywall/plans-after.jpg`.
- **X**: on the photo, a circle of 36 in black at 35%, 20 from the left and 4 under the safe area, with an X of 17, semibold, white. The tap area is 44 by 44. It closes the paywall. Its label for VoiceOver is "Close".
- 24 below the photo, on the left:
  - The title, serif, 22, semibold, line height 28, ink: `Try free for {{ products.week.trialPeriodDays }} days` when `week` is chosen, `Develop everything` when `year` is chosen.
  - 8 below: `Every film and camera, light leak, border and mix, and your own saved looks.`, 17, line height 22, secondary.
  - 8 below: `Cancel anytime.`, 17, semibold, ink.
- 20 below, centred, three lines with 4 between them. The first is 16, secondary. The second is serif, 22, bold, ink, with digits of equal width. The third is 13, muted.

| Chosen | First line | Second line | Third line |
|---|---|---|---|
| `week` | `{{ products.week.trialPeriodDays }} days free, then` | `{{ products.week.price }} a week` | `Renews automatically.` |
| `year` | `Save …% against weekly`, see below | `{{ products.year.price }} a year` | `{{ products.year.weeklyPrice }} a week, billed yearly.` |

- 20 below: a box, full width, 56 high, square corners, no fill, with a border of 1 in ink at 85%. On the left, 16 inside: `{{ products.week.trialPeriodDays }}-day free trial`, 17, semibold, ink. On the right, 14 inside: a switch like the one of the iPhone, 63 by 28, with a white knob of 37 by 24. On: accent. Off: ink at 25%.
  - On means `week`, off means `year`. The whole box can be tapped. It starts on.
- 20 below, centred, with 24 between them, each 44 high: `Terms of Use`, `Restore`, `Privacy`, 13, medium, underlined, secondary. They open `TERMS_URL`, restore purchases, and open `PRIVACY_URL`. The two links are in `Config/App.xcconfig`; put `https://` in front.
- Button: `Start my free trial` for `week`, `Subscribe for {{ products.year.price }} a year` for `year`. It buys the chosen product. While the store works it shows a small spinner in background instead of its words.

The saving is how much cheaper a year is than 52 weeks:

```
{% assign weeks = products.week.rawPrice | times: 52 %}{% assign share = products.year.rawPrice | times: 100 | divided_by: weeks %}Save {{ 100 | minus: share | round }}% against weekly
```

Check the number in the preview with my real prices. If the editor cannot count it, write `Billed every year` and tell me. Never type a percentage.

**Without a free trial** (`products.hasIntroductoryOffer` is false: this person had it before, or the store has none). Pages 1 to 3 make no sense then: open on page 4 and hide the dots, but keep their space. On page 4 a control with two parts, `Weekly` and `Yearly`, takes the place of the box. The title is `Develop everything`, the first line for `week` is `Billed every week`, and the button for `week` is `Subscribe for {{ products.week.price }} a week`.

## Motion

- **From page to page**: in the app the next page is wound on like film. It comes in from the right while the old one leaves to the left, both over 0.55 seconds, with the curve `cubic-bezier(0.45, 0.05, 0.15, 1)`, and a black bar of 36 between them. Use the transition **Push**. If you can set its time and curve, use these. The black bar is not needed. The dots, the button and the line under it do not travel.
- **The photos on pages 3 and 4**: the whole photo is in the "before" look at first. 0.4 seconds after the page is there, the "after" look slides in from the right edge to the middle with its line, in 0.7 seconds, slowing down softly. If you cannot move it, show the two halves at once.
- **When the switch changes**: the old words leave in 0.12 seconds, and the new ones are uncovered from left to right in 0.3 seconds. The price rolls to its new number. Nothing else moves.
- A light selection haptic on each new page and on the switch. Nothing bounces and nothing loops.

## The second paywall: Grainbox plans

Copy the first paywall. Keep only page 4, and take out the dots but keep their space, so that the button stays in its place. Everything else is the same. It opens in a sheet: the phone draws the round top corners, and the safe area at the top is 0, so the photo is 226 high and the X is 4 from the top.

## Settings, for both

- Feature gating: **Non gated**. This paywall is soft: the X always closes it, and the free films keep working.
- Names: `Grainbox offer` and `Grainbox plans`.

## Check before you show me

- Go through the first paywall twice: once with `Remind me`, once with `Not now`. The text of the second row on page 3 is different.
- On page 4 switch the trial off and on: the title, the three price lines and the button all change, and the page does not jump.
- While the prices load, nothing shows an empty price: soft grey bars stand where the text will be.
- On a small phone (375 by 667) the button area is in view on all pages, and the rest scrolls.
- In dark the button is light with dark text, and the photos are the same.
