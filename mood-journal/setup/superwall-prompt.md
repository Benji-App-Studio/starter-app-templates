Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the paywall that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg` and `paywall-dark.jpg`. They are the target. The numbers below are exact; use the pictures to check yourself.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the page stretch to other widths; keep the side margin of 20.

The app sends the person's name as a user attribute. If the editor does not list it yet, add it as text for the preview: `user.name` with the value `Maya`.

## Products

Add one product. Use the store's own product; if it is missing, stop and tell me.

| Name | Product id | Length |
|---|---|---|
| `week` | `pro_weekly` | 1 week |

It is always the chosen product: there is nothing to pick on this page. The price and the free days are product variables. Never type a price, a number of free days or a currency.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| paper | `#FBF6F1` | `#17131A` | the page |
| card | `#FFFFFF` | `#241E28` | the clouds |
| ink | `#2B2230` | `#F4EEF2` | main text |
| secondary | `#6B5F70` | `#B6ABB9` | quiet text, Skip, Restore, links |
| plum | `#6B4E9B` | `#BBA5E6` | icons, the two labels |
| plum-tint | `#EEE7F7` | `#352C44` | behind the two labels |
| sun | `#FFF0CC` | `#3A3120` | the glow at the top left |
| accent | `#D9604A` | `#F08A72` | the button |
| on-accent | `#FFFFFF` | `#1E1418` | text on the button |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.

Font: `-apple-system, sans-serif` for everything on this page.

## The page, from top to bottom

One screen. Skip, Restore and the button area stay in place. Only the middle scrolls, with no scroll bar, and only when it does not fit.

**1. Background.** Full screen, behind the status bar: paper, and on it a gradient from the top left corner to the middle of the screen: sun at 70% strength, then plum-tint at 60%, then paper. In CSS: 155 degrees, sun at 0%, plum-tint at 25%, paper at 50%, and paper from there on.

**2. Clouds.** In front of the background and behind everything else, at the very bottom: a band 130 high, over the full width, to the lower edge of the screen. Five circles in card, cut off by the screen's edges. Sizes and places are shares of the screen's width:

| Circle | Middle, from the left | Width and height | Its top, below the top of the band |
|---|---|---|---|
| 1 | 2% | 42% | 40 |
| 2 | 30% | 36% | 22 |
| 3 | 55% | 44% | 48 |
| 4 | 80% | 34% | 18 |
| 5 | 102% | 46% | 36 |

All five share one very soft shadow: plum at 6%, 12 wide, 4 up. They do nothing when tapped.

**3. Top row.** 62 from the top of the screen (right under the status bar), 44 high. On the left `Skip`, on the right `Restore`: 13, regular, secondary. Each has a tap area of at least 44 by 44. The words start 25 from the left edge and end 16 from the right edge. Skip closes the paywall. Restore restores purchases.

**4. Picture** (scrolls). 32 below the top row, centred, 230 high, about 308 wide. Upload `setup/paywall/hero.png`: the two friends, cut out, the same in light and dark. No shadow.

**5. The offer** (scrolls). 20 below the picture, centred, in one line with 8 between the two parts.
- Trial open: a label `Try {{ products.week.trialPeriodDays }} days`: 17, semibold, plum, on plum-tint, 12 at the sides, 6 above and below, corners of 8. Then `then {{ products.week.price }}/week`: 16, medium, ink.
- No trial: only `{{ products.week.price }}/week`: 16, medium, ink.

**6. One line** (scrolls). 20 below: `No commitment. Cancel anytime.`: 15, semibold, secondary, centred.

**7. What you get** (scrolls). 28 below. Three lines with 12 between them, as one block in the middle of the page with its lines on the left. Each line: an icon of about 17 in plum in a column of 24, then 8, then text of 16, regular, ink, with a line height of 21.
- four small filled squares: `All 12 tests and quizzes, with every result`
- an arrow in a circle, turning back: `Take them again whenever you change`
- a filled heart: `Your journal, routine and breathing stay free`

If I changed the number of tests in `TestCatalog.swift`, count them and use that number. Leave 16 under the last line.

**8. Button area** (stays). No background of its own: the clouds show behind it. Side margins of 20, everything centred, 12 between its parts, and the phone's own safe area under it.
- A pill in plum-tint, 16 at the sides, 8 above and below: an Apple logo and `Secured with the App Store`, 15, semibold, plum.
- The button: 56 high, a full pill in accent. Around it, on all sides, a ring of 6 in accent at 16% strength. The ring is as wide as the margins allow, so the button itself is 6 smaller on each side. The text is in two centred lines, 17, semibold, on-accent:
  - first line: `{{ user.name }},` (if `user.name` is empty: `Friend,`)
  - second line: `Accept Free Trial` when the trial is open, `Subscribe` when it is not.
- `Payment is charged to your Apple ID when the trial ends unless you cancel at least a day before.`: 11, regular, secondary, centred, two lines. When the trial is not open, this sentence is not true. Use `Renews every week until you cancel in your App Store settings.` then.
- One centred line, 13, at least 36 high: `Privacy Policy` and `Terms of Use` underlined, with ` & ` between them that is not, all in secondary. They open the links `PRIVACY_URL` and `TERMS_URL` from `Config/App.xcconfig`, with `https://` in front.

"The trial is open" means `products.hasIntroductoryOffer` is true.

## States and motion

- The button buys `week`. While it is pressed it goes to 97% of its size and to 85% strength, over 0.22 seconds, without a bounce. While the store works, a small spinner in on-accent takes the place of the words, and a second tap does nothing.
- When the page opens, the middle parts arrive one after another. Each fades in over 0.62 seconds while it moves 26 up to its place, grows from 96% to 100% and goes from a blur of 10 to sharp. Start times in seconds: picture 0.10, offer 0.24, the line under it 0.31, the three benefits 0.38, 0.45 and 0.52. The curve slows down at the end and never goes past its place. If the editor cannot blur, fade and move only, and tell me.
- With "Reduce Motion" on, the parts only fade.

## Settings

- Feature gating: **Non gated**. This paywall is soft: Skip lets people into the app.
- It shows as a full page after the onboarding and as a sheet in the app. Keep the top row below the phone's safe area in both.
- Scrolling: on for the middle part only.
- Name: `Daymood trial`.

## Check before you show me

- With the trial closed there is no "Try … days", the button says `Subscribe`, and nothing on the page talks about a trial.
- On a small phone (375 by 667) make the picture about 130 high, and never less than 104. The offer and the whole button area are in view, and no text lies under the button area.
- With a name of 20 letters the first line of the button still fits: make the text smaller, down to 70%, before it breaks.
- With an empty name the button says `Friend,`.
- Dark has dark clouds and no white parts.
