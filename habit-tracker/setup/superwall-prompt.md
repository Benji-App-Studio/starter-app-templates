Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the price page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg`, `paywall-dark.jpg`, `paywall-light-weekly.jpg` (the other plan is chosen) and `paywall-light-quit.jpg` (another title and picture). They are the target. The numbers below are exact; use the pictures to check yourself.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 440 wide and 956 high. Let the page stretch to other widths; keep the side margin of 20.

## Words that the app sends

The page names what the person tapped. The app sends these words each time it opens the page:

| Variable | What it is | When it is empty |
|---|---|---|
| `{{ params.title }}` | The title, for example `See the whole month` | `Room for every habit` |
| `{{ params.message }}` | The line under it | `Pro takes the limit off and opens the long views.` |
| `{{ params.feature }}` | What was tapped: `everything`, `moreHabits`, `quitHabits`, `monthReport`, `yearReport`, `race` or `moodChart` | `everything` |

If the editor does not list these variables yet, add them as placement parameters (`params`), as text, with the values of the last column as their defaults.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the card |
|---|---|---|
| `year` | `pro_yearly` | Yearly |
| `week` | `pro_weekly` | Weekly |

`year` is the default. Every price on the page is a product variable. Never type a price, a number of free days or a currency.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| background | `#F1EADB` | `#13121D` | the whole page |
| paper | `#FCF9F0` | `#211F31` | the cards, the circle of the X |
| ink | `#20223F` | `#F6EFE0` | main text, the X |
| secondary | `#5F5B6B` | `#B9B3C6` | quiet text, the links |
| accent | `#D63C2C` | `#FF7D68` | the button, the chosen border, the free days |
| on-accent | `#FFFFFF` | `#1B1428` | text on the accent |
| ghost | `#C6B99D` | `#625D80` | the empty circle |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.

Fonts: **Bricolage Grotesque** in the weights 600 and 700, from the editor's Google fonts, where this text says Bricolage. If it is not there, upload `Sources/Resources/Fonts/BricolageGrotesque_600SemiBold.ttf` and `Sources/Resources/Fonts/BricolageGrotesque_700Bold.ttf`. All other text uses `-apple-system, sans-serif`.

## The page, from top to bottom

One screen in background. The X and the button area stay in place. Only the middle scrolls, with no scroll bar, and only when it does not fit.

**1. Close button** (stays). At the top left: a circle of 44 in paper, 20 from the left edge and 4 below the phone's own safe area (66 from the top of this screen). In it an X of 17, bold, in ink. It closes the paywall. Its label for VoiceOver is "Close". The middle starts 8 below it.

**2. Picture** (scrolls). Full width, from edge to edge, without the side margin. Its height follows its width: 440 wide is 190 high. Upload the six pictures and choose by `params.feature`, and by light or dark:

| `params.feature` | Light | Dark |
|---|---|---|
| `quitHabits` | `setup/paywall/hero-quit-light.jpg` | `setup/paywall/hero-quit-dark.jpg` |
| `moodChart` | `setup/paywall/hero-mood-light.jpg` | `setup/paywall/hero-mood-dark.jpg` |
| every other value | `setup/paywall/hero-everything-light.jpg` | `setup/paywall/hero-everything-dark.jpg` |

The pictures have the page's own background, so no edge may show. VoiceOver skips them.

**3. Title and line** (scroll). 16 below the picture, on the left:
- `{{ params.title }}`: Bricolage 29, bold, line height 35, ink. One or two lines.
- 4 below it `{{ params.message }}`: 17, line height 22, secondary.

**4. Two plan cards** (scroll). 20 below, over the full width between the margins, 8 between them, first year, then week. Each is at least 64 high, in paper, with 16 at the sides, 12 above and below, and corners of 18. From left to right:
- A circle of 24 with a border of 2. Then 12.
- The title from the table: Bricolage 17, semibold, ink. On year, only when the trial is open, 1 below it: `{{ products.year.trialPeriodDays }} days free`: 13, semibold, accent.
- On the right, aligned to the right: `{{ products.year.price }} a year` or `{{ products.week.price }} a week`: Bricolage 17, semibold, ink. On year, 1 below it: `{{ products.year.weeklyPrice }} a week`: 13, secondary.

Not chosen: no border on the card, and a circle with its border in ghost.
Chosen: a border of 2.5 in accent, drawn inside the card so that its size stays, and a circle with its border in accent and a full dot of 14 in accent in the middle.

**5. With Pro** (scrolls). 20 below the cards: `With Pro`, Bricolage 19, semibold, ink. Under it five lines with 12 between them, and 12 above the first. Each line has a dot of 12, then 12, then text of 17 with a line height of 22 in ink. The dots have the app's inks, the same in light and dark:
- `#EE483A`: `As many habits as you want`
- `#FFC400`: `Habits to stop, with a number you allow`
- `#009A62`: `Month and year for every habit`
- `#0E7AD1`: `This week against your best week`
- `#8364D0`: `Your moods as a line over time`

Leave 16 under the last line.

**6. Button area** (stays). Background colour, side margins of 20, 12 above it, 8 between its parts, and the phone's own safe area under it.
- The line for the chosen plan, centred, 13, semibold, ink:
  - year, trial open: `{{ products.year.trialPeriodDays }} days free, then {{ products.year.price }} a year. Renews until you cancel.`
  - year, no trial: `{{ products.year.price }} a year. Renews until you cancel.`
  - week: `{{ products.week.price }} a week. Renews until you cancel.`
- The button: full width, 56 high, a full pill in accent, with Bricolage 18, semibold, in on-accent. `Start free trial` when year is chosen and the trial is open, `Subscribe` in all other cases. It buys the chosen plan.
- `Restore`, `Terms`, `Privacy` in one row: three parts of the same width, each 44 high to tap, its word in the middle, 13, secondary. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## States and motion

- A tap chooses a plan. The border and the dot change over 0.2 seconds, smoothly and without a bounce; the dot grows from nothing. Give a light selection haptic.
- Everything that can be tapped goes to 96.5% of its size and gets a little darker, at once, while it is pressed.
- While the store works, a small spinner in on-accent takes the place of the button's words, and the button and the links do nothing.
- In the app the two small prints slide in from the sides when the page opens. Here the picture stands still: add no movement of your own.
- With "Reduce Motion" on, nothing changes its size.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X lets people into the app.
- Scrolling: on for the middle part only.
- Name: `Daily Dots Pro`.

## Check before you show me

- Tap each plan: the line above the button and the button's words change.
- With the trial closed there is no "days free", and the button says `Subscribe`.
- Set `params.title` to `Print the days you go without` and `params.feature` to `quitHabits`: the title takes two lines and the picture shows the two crossed-out things.
- On a small phone (375 by 667) the X and the whole button area are in view, and the last of the five lines can be scrolled free of the button area.
- With a long price, for example 1.499,00 kr, nothing in the cards is cut off.
- Dark has the dark pictures and no light parts.
