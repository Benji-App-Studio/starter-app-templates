Build two paywalls in the Superwall editor that you are connected to. They must look and work exactly like the paywall that this iPhone app already has.

- **Setlog offer**: three pages, one after the other. It opens after the onboarding.
- **Setlog plans**: the third page alone. It opens from everything that is locked in the app.

Work in this order:

1. Look at the pictures in `setup/paywall/`. They are the target. The numbers below are exact; use the pictures to check yourself.
   - `paywall-light.jpg` is page 1, and `paywall-light-2.jpg` is page 2.
   - `paywall-light-3.jpg` is the top of page 3, and `paywall-light-3-scrolled.jpg` is page 3 scrolled down.
   - `offer-you.png` is not a screen. It is the art for page 1.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build the first paywall, one page at a time. Take a screenshot after each page and compare it with its picture. Then copy the paywall and make the second one from it, as the last part says.
4. Do not publish. When you are done, show me every page next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Places are measured from the top of the screen, with a status bar of 62. Use the phone's own safe area, not the number 62: the second paywall opens in a sheet, where the safe area at the top is 0. Let the pages stretch to other widths; keep the side margin of 20.

The app sends one value as a user attribute. If the editor does not list it yet, add it for the preview: `user.reminder_days` with the value `2`.

## Products

Add two products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | What it is |
|---|---|---|
| `year` | `pro_yearly` | a year, with the free trial |
| `week` | `pro_weekly` | a week, without a trial |

`year` is the default. Every price on the pages is a product variable. Never type a price, a percentage, a number of free days or a currency. The prices, days and dates in the pictures are only examples.

## Theme

This paywall is **always dark**, also when the phone is in light mode. Give every theme colour the same value for light and dark:

| Name | Colour | Used for |
|---|---|---|
| top | `#3B2A6B` | the page, at the top |
| bottom | `#14121B` | the page, at the bottom, and the button area |
| surface | `#211E2B` | cards |
| hairline | `#363143` | borders |
| ink | `#F7F5FB` | main text |
| muted | `#9D97AB` | second text, the X, Terms, Privacy |
| accent | `#FF7A3D` | the button, Restore |
| lip | `#C4511E` | the lower edge of the button |
| onaccent | `#1C120D` | text and symbols on accent, mint and red |
| mint | `#5FD8BE` | what is chosen, and the highlighted words |
| gold | `#F8C94A` | the bell |
| red | `#F0555A` | the badge on the bell |

If I changed the accent in `Config/App.xcconfig` (`ACCENT_DARK`), use my value for accent, and a darker one for lip.

All text uses the rounded system font: `ui-rounded, "SF Pro Rounded", -apple-system, sans-serif`. These are the styles:

| Style | Size and weight |
|---|---|
| title | 22, heavy (800), line height 28 |
| heading | 17, bold |
| number | 20, bold, digits of equal width |
| body | 17, regular |
| caption | 13, medium |
| badge | 12, heavy (800) |

## What all pages share

- **Background**: a gradient from top to bottom over the whole screen, behind the status bar too. On it 12 soft light rays in white at 6%: wedges from one middle point, each 9 degrees wide with 21 degrees between them, long enough to leave the screen on all sides. The middle point is in the centre, 341 from the top. The rays turn 20 degrees in 40 seconds, at an even speed, without end. With Reduce Motion on they stand still. An SVG with a slow rotation is right for this. If the editor cannot turn it, leave the rays still and tell me.
- **X**: 17, semibold, muted, no circle. Its middle is 34 from the left and 22 under the safe area; the tap area is 44 by 44. It closes the paywall, on every page. It is invisible and cannot be tapped for the first 2 seconds, then it fades in over 0.28 seconds. Once it is there it stays, also on the next pages. Its label for VoiceOver is "Close".
- **Button area**: fixed at the bottom, full width, in the colour bottom. From its top: 12 space, then the line of text if the page has one (caption, muted, centred) and 8 under it, then the button, then 8, then a row 44 high for links, then the phone's own safe area. On pages 1 and 2 that row is empty, so the button never changes its place. It starts at 736 on this screen.
- **Button**: 20 from both sides, 52 high, corner radius 12. The face is 47 high in accent, and under it 5 of lip can be seen, like a key. Text: 17, heavy, in capitals, onaccent. Pressed: the face goes down by 5 and covers the lip, in 0.15 seconds.
- The part above the button area scrolls when it does not fit, with no scroll bar.

## Page 1: the offer

Everything is centred, and the group stands in the middle between the X and the button area. 24 between the parts.

1. Title style, ink, 20 from the sides: `We give you {{ products.year.trialPeriodDays }} days free so you can get ranked`. The words `{{ products.year.trialPeriodDays }} days free` are in mint.
2. The picture, 362 wide and 352 high (full width less 20 on each side, keep its shape). It is the front and the back of a body over a card with a name, a rank and a badge. It has its own colours and a see-through background: put nothing behind it and nothing over it.

**The picture comes from the phone.** The app draws it with the person's own body, name and avatar, and gives it to the paywall as the local resource `offer-you`. So none of these goes to Superwall.

- Upload `setup/paywall/offer-you.png` and use it as the image. It is the fallback, and it is what the editor shows.
- Then choose the local resource `offer-you` for the same image, and keep the uploaded file as the fallback. The editor only lists the id after the connected app has run once on a phone and opened a paywall. If it is not in the list yet, leave the fallback and tell me to come back to this.
- Do not build the card with text, and do not ask for a name or a body as a user attribute.
- Its label for VoiceOver is "Your body map and your rank card".

Button: `TRY FOR FREE`. It goes to page 2.

## Page 2: the reminder

Centred in the same way.

1. Title style, ink: `We'll remind you before your trial ends`.
2. 40 below: a filled bell, 112 high, in gold. On its top right corner a red circle of 40 with a `1` in it, heading style, onaccent.
3. 40 below, on the left: `When works best?`, title style, ink.
4. 12 below: two cards, one under the other, full width, 12 between them: `2 days before` and `3 days before`. Each is 56 high with a corner radius of 12. The text is in heading style, on the left, 16 inside. The lowest 3 is a lip, like on the button.
   - Chosen: text, a border of 2 and the lip in mint; the face is surface with mint at 18% over it.
   - Not chosen: text in ink, a border of 1 and the lip in hairline; the face is surface.

Make a number variable `reminder`. Its first value is 2. A tap on a card does two things, one after the other:

- **Update Variable**: `reminder` is 2 or 3. The card and page 3 follow it. If your editor gives its own variables a longer name, use that name on page 3, and test the line in the preview.
- **Set User Attribute**: `reminder_days` is 2 or 3. The app listens to it, and plans its own notification when the trial starts.

Button: `SAVE REMINDER`. It goes to page 3.

Do not add a trial notification in Superwall: people would get two. This page asks for no permission. The iPhone asks for it after the purchase.

## Page 3: the plans

This page scrolls under the X and over the button area. 20 from the sides, 24 between the three parts.

**1. Title**, centred, title style, ink: `Start getting stronger today with your free {{ products.year.trialPeriodDays }}-day trial`. It starts 44 under the safe area.

**2. The trial, step by step.** Three rows. On the left of each a circle of 40 with a symbol in onaccent. From each circle a rail 6 wide, in the colour of its circle at 40%, runs down to the next one; the last rail fades out to nothing. 16 to the right of the circle is the text: 8 from the top of the row the heading, ink; 4 under it the text, body style, muted; then 24 space.

| Circle | Symbol | Heading | Text |
|---|---|---|---|
| mint | open lock | `Today` | `Unlock the bodygraph and your next workout on Home, and see what changes.` |
| mint | filled bell | `In {{ products.year.trialPeriodDays \| minus: reminder }} days: reminder` | `We'll send you a heads-up that your trial is about to end.` |
| muted | filled star | `In {{ products.year.trialPeriodDays }} days: billing starts` | `You'll be charged on {{ products.year.trialPeriodEndDate }}. Cancel any time before.` |

The `\` in the table is only there for the table: leave it out. The number of days before the reminder is never under 1. With 1 write `day`, not `days`. The app's own page writes the date without the year, "Jan 8"; the store variable has the year, and that is fine.

**3. Two cards**, 16 between them, `year` first. Each: full width, corner radius 16, 16 inside, three lines on the left with 4 between them, and a check on the right.

| Card | First line (heading style) | Second line (number style, ink) | Third line (caption, muted) |
|---|---|---|---|
| `year` | `Free {{ products.year.trialPeriodDays }}-day trial` | `{{ products.year.trialPeriodPrice }}` | `Then {{ products.year.price }} a year, {{ products.year.weeklyPrice }} a week` |
| `week` | `Weekly` | `{{ products.week.price }}` | `{{ products.week.price }} a week` |

- Chosen: mint at 18% straight on the background, so the rays shine through; a border of 2 in mint, the first line in mint, and on the right a filled mint circle of 20 with a check mark.
- Not chosen: surface, a border of 1 in hairline, the first line in ink, and an empty circle of 20 in hairline.
- In the `year` card, 16 from its right: a mint pill with the saving, badge style, onaccent, 12 at the sides and 4 above and below. The top of the pill lies on the top edge of the card.
- A tap chooses the plan. Nothing above the cards changes.

The saving is how much cheaper a year is than 52 weeks:

```
{% assign weeks = products.week.rawPrice | times: 52 %}{% assign share = products.year.rawPrice | times: 100 | divided_by: weeks %}SAVE {{ 100 | minus: share | round }}%
```

Check the number in the preview with my real prices. If the editor cannot count it, or the year is not cheaper, leave the pill out and tell me. Never type a percentage.

**The button area on this page**

| Chosen | Line above the button | Button |
|---|---|---|
| `year`, with a trial | `✓ No payment now` and on a second line `Free for {{ products.year.trialPeriodDays }} days, then {{ products.year.price }} a year. Cancel anytime.` | `START MY FREE WEEK` when the trial has 7 days, if not `START MY {{ products.year.trialPeriodDays }}-DAY TRIAL` |
| `week` | `{{ products.week.price }} a week. Renews automatically, cancel anytime.` | `CONTINUE` |

- The button buys the chosen product. While the store works it shows a small spinner in onaccent instead of its words, and nothing else can be tapped.
- The row under the button: `Restore` in accent, `Terms` and `Privacy` in muted, caption style, centred, 24 between them, each 44 high. They restore purchases, open `TERMS_URL` and open `PRIVACY_URL`. The two links are in `Config/App.xcconfig`; put `https://` in front.

## Without a free trial

`products.hasIntroductoryOffer` is false when this person had the trial before, or when the store has none. Then:

- Page 1: the title is `Unlock every rank with Setlog Pro`, all in ink. The button is `SEE PLANS` and goes straight to page 3. Page 2 is left out.
- Page 3: the title is `Start getting stronger today with Setlog Pro`. The three rows are gone. The `year` card says `Yearly`, `{{ products.year.price }}` and `{{ products.year.price }} a year, {{ products.year.weeklyPrice }} a week`. For `year` the line above the button is `{{ products.year.price }} a year. Renews automatically, cancel anytime.`, and the button is `CONTINUE`.

## Motion

- **From page to page**: in the app the parts leave to the left one after the other in 0.19 seconds, and the new ones come in from the right, each 0.035 seconds after the one before, in 0.44 seconds, slowing down softly. Use the transition **Push**. If you can set its time, use 0.55 seconds. The background, the X and the button area do not travel.
- **Choosing a card**: border, tint and check change in 0.15 seconds. A card that is pressed is 97% of its size.
- **The line above the button** changes in 0.28 seconds, and the button stays in its place.
- **The body on page 1**: in the app the colour climbs from the feet to the head once, in 1.3 seconds. A picture cannot do that. The nearest is a mask over the picture that opens from the bottom to the top in 1.3 seconds. If you cannot make it, show the picture at once.
- A light selection haptic on each card. Nothing bounces, and only the rays go on.

## The second paywall: Setlog plans

Copy the first paywall. Keep only page 3. It opens in a sheet: the phone draws the round top corners, and the safe area at the top is 0. The X is there 4 lower: its middle is 26 from the top. The title starts 48 from the top.

There is no page 2 here, so the variable `reminder` is not set. In the second row use the user attribute instead: `{{ products.year.trialPeriodDays | minus: user.reminder_days }}`. The app sets `reminder_days` before the paywall opens. In the editor, give it the test value 2.

## Settings, for both

- Feature gating: **Non gated**. This paywall is soft: the X always closes it, and the free part of the app keeps working.
- Names: `Setlog offer` and `Setlog plans`.

## Check before you show me

- Choose `3 days before` on page 2. On page 3 the reminder comes one day earlier than with `2 days before`.
- Choose `week` and then `year` again: the card, the line and the button change, and nothing jumps.
- While the prices load, soft bars in hairline stand where the text will be. Nothing shows an empty price.
- On a small phone (375 by 667) the button area is in view on all pages, and the rest scrolls.
- With the phone in light mode everything looks the same.
