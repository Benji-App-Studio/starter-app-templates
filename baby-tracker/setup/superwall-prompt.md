Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the plans page that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg`, `paywall-light-scrolled.jpg` and `paywall-dark.jpg`. They are the target. The numbers below are exact; use the pictures to check yourself.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

The app opens this page in a sheet. The phone draws the sheet, its round top corners and the grey behind it: do not build those. Your page is only the inside of the sheet: 402 wide and 812 high. All sizes below are in points, and all places are measured from the top of the sheet. Let the page stretch to other widths; keep the side margin of 20.

The app sends one value as a user attribute. If the editor does not list it yet, add it for the preview: `user.free_week_started` with the value `false`.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the card |
|---|---|---|
| `week` | `pro_weekly` | Weekly |
| `year` | `pro_yearly` | Yearly |

`year` is the default. Every price on the page is a product variable. Never type a price, a percentage, a number of free days or a currency. The prices in the pictures are only examples.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| background | `#F6F0E6` | `#16131A` | the page and the area at the bottom |
| surface | `#FFFDF9` | `#221E27` | the X, the benefits card, both plan cards |
| ink | `#2B2440` | `#F0EBF5` | main text |
| secondary | `#645D74` | `#B4ADC0` | second text, links |
| accent | `#2E5E5A` | `#8CC5BD` | the ring around the chosen plan |
| apricot | `#D96D40` | `#F09A72` | the button and the "Save" badge |
| on-apricot | `#FFFFFF` | `#2A140A` | text on apricot |

Two more are made from ink: a **hairline** is ink at 10%, an **outline** is ink at 35%.
If I changed the accent in `Config/App.xcconfig` (`ACCENT_LIGHT`, `ACCENT_DARK`), use my two values.

Fonts: the headline and the plan titles use the serif system font: `ui-serif, "New York", Georgia, serif`, weight 400. All other text uses `-apple-system, sans-serif`.

## The page, from top to bottom

The page is one screen. The header stays at the top and the plans, the button and the links stay at the bottom. Only the middle scrolls, with no scroll bar.

**1. Header** (stays). 72 high, in the background colour.
- Left: a circle of 38 in surface, 19 from the left and 19 from the top, with an X of 16, semibold, in ink. The tap area is 44 by 44. It closes the paywall. Its label for VoiceOver is "Close".
- Right: `Restore`, 16, medium, secondary, 16 from the right, on the same middle line as the X, with at least 44 to tap. It restores purchases.
- Under the header lies a soft edge of 12, from the background colour to see-through. What scrolls up sinks into it.

**2. The nest** (scrolls). 148 by 148, centred, right under the header. Upload `setup/paywall/hero-light.png` for light and `setup/paywall/hero-dark.png` for dark. They are see-through around the nest. No shadow.

**3. Words** (scroll). 24 below the nest, centred, side margins of 20.
- `Keep the whole nest in one place`: serif, 34, line height 41, ink. Two lines.
- 8 below it: `Feeds, sleep, diapers and your own recovery, kept privately on this phone.`: 17, line height 24, secondary.

Ask me first if this app sends its entries to Supabase. If it does, that sentence is not true. Use this one: `Feeds, sleep, diapers and your own recovery, together in one calm place.`

**4. Benefits** (scroll). 24 below the words, side margins of 20: one card in surface, corner radius 22, no border, no shadow. Four rows with a hairline of 1 between them; the hairline starts and ends 20 inside the card.
Each row has 20 at the sides and 12 above and below, a picture of 34 by 34, then 12, then text of 17 with a line height of 22 in ink, centred on the picture. Upload the pictures:

| Picture | Text |
|---|---|
| `setup/paywall/icon-bottle.png` | `Unlimited feeds, sleep and diapers` |
| `setup/paywall/icon-baby.png` | `Every child, and a page for you` |
| `setup/paywall/icon-reminder.png` | `Reminders for feeds, naps and pumping` |
| `setup/paywall/icon-trends.png` | `History, trends and growth` |

The same pictures are used in dark. Leave 24 under the card.

**5. Two plans** (stay). They begin the area at the bottom: background colour, 12 above, side margins of 20. Two cards of the same width next to each other with 12 between them, weekly on the left.
Each card has surface as its fill, a corner radius of 14, 16 inside, its content on the left, and 2 between its three lines:
- The title: serif, 20, line height 25, ink.
- 16, semibold, line height 21, ink, digits of equal width: `{{ products.week.price }} / week` and `{{ products.year.price }} / year`.
- 13, line height 18, secondary: `Billed weekly` on weekly, `{{ products.year.weeklyPrice }} a week` on yearly.

No line breaks in a card. If a price is too long, make the text smaller, down to 75%.

Not chosen: a border of 1 in outline.
Chosen: also a ring of 2.5 in accent, just inside the border.
A tap chooses the product. In the app the ring is drawn round the card in 0.42 seconds, and it goes away in 0.18 seconds. If you cannot draw it round, let the ring's colour come in over 0.42 seconds. Nothing moves or jumps when the choice changes. The card goes to 55% see-through while it is pressed. Give a light selection haptic.

The badge on yearly: a pill in apricot with 12, semibold text in on-apricot, 8 at the sides and 3 above and below. Its right end is 12 from the card's right edge, and its middle lies on the card's top edge, so half of it is above the card. It says how much cheaper a year is than 52 weeks:

```
{% assign weeks = products.week.rawPrice | times: 52 %}{% assign share = products.year.rawPrice | times: 100 | divided_by: weeks %}Save {{ 100 | minus: share | round }}%
```

Check the number in the preview with my real prices. If the editor cannot count it, write `Best value` and tell me. Never type a percentage.

**6. Button** (stays). 12 below the cards: full width, 56 high, a full pill in apricot, with 17, medium text in on-apricot. It buys the chosen product.
- `Start my {{ products.year.trialPeriodDays }}-day free trial` when yearly is chosen, `products.hasIntroductoryOffer` is true and `user.free_week_started` is false.
- `Subscribe` in all other cases.

When the words change, the old ones lift away in 0.14 seconds and the new ones come up from 14 below in 0.32 seconds. The button goes to 55% see-through while it is pressed, and shows a small spinner in on-apricot instead of the words while the store works.

**7. Small print** (stays). 8 below the button, centred, 13, line height 18, secondary: `Cancel anytime in Settings. Payment is charged to your Apple ID.`

**8. Links** (stay). 8 below it, centred, with 24 between them, 16, medium, secondary, each at least 44 high: `Terms` and `Privacy`. They open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front. Under them only the phone's own safe area.

## Motion when it opens

In the app the nest is woven round, clockwise from the bottom, in 1.7 seconds, with the chick already in it. A web page cannot draw that from a still picture. The nearest: show the nest at once and turn it by 6 degrees into its place, in 1.7 seconds, with the curve `cubic-bezier(0.45, 0, 0.25, 1)`. No bounce and no loop. If the phone asks for less motion, show it still.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X always closes it, and everything that was logged stays readable.
- Scrolling: on for the middle part only.
- User attribute: `free_week_started`, true or false. The app sets it before the paywall opens. Use false when it is missing.
- Name: `Nestling plans`.

## Check before you show me

- Tap both plans: the ring moves, and the button says `Subscribe` for weekly.
- Set `user.free_week_started` to true: the button says `Subscribe` for yearly too.
- With no free trial in the store it also says `Subscribe`.
- While the prices load, both cards keep their size, with soft grey bars where the text will be.
- On a small phone (375 by 667) the header and the whole area from the plans to the links are in view, and the middle still scrolls to the last benefit.
- Dark has the dark nest and no white parts.
