Build a paywall in the Superwall editor that you are connected to. It must look and work exactly like the plans card that this iPhone app already has.

Work in this order:

1. Look at the pictures in `setup/paywall/`: `paywall-light.jpg` and `paywall-dark.jpg`. They are the target. The numbers below are exact; use the pictures to check yourself.
2. Ask the editor which tools it has now. Read the page and the products before you change anything.
3. Build one part at a time, in the order below. Take a screenshot after each part and compare it with the picture.
4. Do not publish. When you are done, show me light and dark next to the pictures, and list every difference that is left.

All sizes are in points on a screen 402 wide and 874 high. Let the board stretch to other widths; keep the side margin of 20 and never make it wider than 380.

**One difference is on purpose.** In the app this card lies over the dimmed room, and the room is alive. A web paywall cannot show what is behind it. The nearest is the app's own sky with its clouds, dimmed in the same way. So leave out the pills, the shop cart and the buttons that you see behind the card in the pictures.

## Products

Add three products, in this order, with these names. Use the store's own products; if one is missing, stop and tell me.

| Name | Product id | Title on the tile | Under the price |
|---|---|---|---|
| `month` | `pro_monthly` | MONTHLY | /MONTH |
| `year` | `pro_yearly` | YEARLY | /YEAR |
| `forever` | `pro_lifetime` | FOREVER | ONCE |

`year` is the default. `forever` is a one-time purchase, not a subscription. No plan has a free trial, so there are no words about one.
Every price on the page is a product variable. Never type a price, a percentage or a currency.

## Theme

Make these theme colours, with a light and a dark value:

| Name | Light | Dark | Used for |
|---|---|---|---|
| sky-top | `#F9DCCB` | `#2B1E3D` | top of the background |
| sky-bottom | `#E6D6F2` | `#3E2A4F` | bottom of the background |
| scrim | `#2B1E3D` at 38% | `#000000` at 50% | the layer that dims the background |
| board | `#DDA66C` | `#C7915C` | the wooden board |
| cream | `#FBF1DC` | `#F4E6CC` | the paper sheet |
| cream-deep | `#F1E0BE` | `#E8D4B0` | tiles that are not chosen, the folded corner |
| paper | `#FFFDF7` | `#FFFBF2` | the chosen tile |
| ink | `#3B2340` | `#3B2340` | every outline, main text |
| ink-soft | `#6E5470` | `#6E5470` | second text, links |
| coral | `#E0675F` | `#E0675F` | the button and the X |
| on-color | `#FFFBF2` | `#FFFBF2` | text on coral |
| sage | `#8FAE86` | `#8FAE86` | the ring around the chosen tile |
| honey | `#E9A84C` | `#E9A84C` | the badge |

The card stays cream in dark mode too, with the same ink. If I changed these colours in `Sources/Theme/Theme.swift`, use my values.

Font: Grandstander, for all text. Upload the two files `Sources/Resources/Fonts/Grandstander-SemiBold.ttf` (weight 600) and `Sources/Resources/Fonts/Grandstander-ExtraBold.ttf` (weight 800). All words are in capitals, except the small print at the end.

Outlines are solid and sharp. There is no blur and no soft shadow anywhere: a "drop edge" below is the same shape again in ink, moved down.

## The page, from top to bottom

**1. Background.** The whole screen, behind the status bar too: a gradient from sky-top to sky-bottom. On it `setup/paywall/ui-cloud.png` three times, 280 wide, at 90%:
- top left: 32 from the top of the safe area, with its left third outside the screen
- bottom right: 32 above the bottom, with its right third outside the screen
- bottom left: 196 wide, at the bottom, with its left half outside the screen

Over all of that the scrim. A tap on the background closes the paywall.

**2. Board.** In the middle of the screen, together with the X under it. Side margins of 20, so 362 wide. Radius 24, board colour, a border of 3 in ink, and a drop edge of 6 in ink.

**3. Paper sheet.** On the board: 10 from the left, right and bottom, 18 from the top. Cream, radius 14, a border of 2 in ink.
- Its bottom left corner is folded up, 24 by 24: the triangle below the fold shows the board colour, the flap above it is cream-deep with a border of 2 in ink.

**4. Art on the board's edge.** It lies over the board and takes no taps.
- `setup/paywall/ui-card-pin.png`, a rolling pin: 150 wide, centred on the board, its top 12 above the board's top edge.
- `setup/paywall/ui-card-sprig.png`, an ear of wheat, 54 high: one at the top left corner, mirrored left to right, moved 12 left and 12 up; one at the bottom right corner, turned 90 degrees to the right, moved 12 right and 8 down.

**5. Inside the sheet.** 20 from the sides, 24 from the top and bottom, 16 between the parts, all centred. If it does not fit the screen, only this part scrolls, with no scroll bar. The board and the X stay.

- **Title:** `DEEPFLOW PRO`, 26, extra bold, ink, letter spacing 0.5. The first word is the app's name: use `APP_DISPLAY_NAME` from `Config/App.xcconfig` in capitals.
- **Four lines**, 12 between them, on the left. Each has a picture of 36 by 36 (fit, not stretched), then 12, then a title of 15, extra bold, ink, and right under it a text of 13, semibold, ink-soft.

| Picture | Title | Text |
|---|---|---|
| `setup/paywall/icon-pie.png` | BAKE PIES! | PIES BUY THE FANCIEST FURNITURE |
| `setup/paywall/icon-cookie.png` | 3X COOKIES | EVERY FOCUSED MINUTE BAKES THREE |
| `setup/paywall/icon-decorate.png` | EVERY ROOM PIECE | LANTERNS, A LEMON TREE, THE SWING |
| `setup/paywall/icon-settings.png` | STRICT FOCUS | LEAVE THE APP AND THE BATCH BURNS |

- **Heading:** `PICK A PLAN`, 20, extra bold, ink, with 8 more above it.
- **Three tiles** in one row, in the order of the products, with 8 more above them. Three equal columns with 8 between them.
  - A tile is at least 112 high, radius 16, a border of 2 in ink, 16 above and below its text, 4 between its lines, all centred.
  - Line 1: the title, 13, semibold, ink-soft. Line 2: the price, 15, extra bold, ink, on one line, smaller if it does not fit: `{{ products.month.price }}`, `{{ products.year.price }}`, `{{ products.forever.price }}`. Line 3: the words "Under the price" of the table, 13, semibold, ink-soft.
  - Only YEARLY has a fourth line, 13, semibold, ink-soft: `{{ products.year.monthlyPrice }}/MO`.
  - Not chosen: cream-deep as the fill, and 8 of empty space around the tile inside its column.
  - Chosen: paper as the fill, and that 8 of space becomes a ring in sage with a radius of 24 and an outer border of 3 in ink.
  - All three tiles have the same height in the row's middle; the ring does not move the others.
  - **Badge on YEARLY**, chosen or not: a pill in honey with a border of 2 in ink, 12 at the sides, 2 above and below, 13, semibold, ink. It sits on the top edge of the tile, centred, moved 12 up. Its text is worked out from the real prices, with the raw price of both products:

    `{% assign full = products.month.rawPrice | times: 12.0 %}SAVE {{ full | minus: products.year.rawPrice | times: 100 | divided_by: full | round }}%`

    Show the badge only when twelve months cost more than the year. If the editor cannot do this sum, leave the badge out and tell me. Do not type a number.
  - A tap chooses the product. Fill and ring change over 0.28 seconds, with no bounce. While it is pressed the tile goes to 97% of its size and 90% opacity. Give a light selection haptic.
- **Button:** `CONTINUE`, 20, extra bold, on-color, letter spacing 0.5. Coral, 56 high, 168 wide, centred, radius 16, a border of 3 in ink, a drop edge of 4 in ink. While it is pressed it moves down 4, onto its edge. It buys the chosen product. While the store works it says `ONE MOMENT...`, grows with its words up to 260, goes to 45% opacity and takes no taps.
- **Links**, three equal columns with 8 between them, 44 high, 13, semibold, ink-soft, underlined: `(RESTORE)` `(TERMS)` `(PRIVACY)`. Restore restores purchases. Terms and Privacy open the links `TERMS_URL` and `PRIVACY_URL` from `Config/App.xcconfig`, with `https://` in front.
- **Small print**, 13, semibold, ink-soft, centred, normal letters: `Subscriptions renew until you cancel in your App Store settings. Forever is a one-time purchase.`

**6. Close button.** 16 under the board, centred: a coral circle of 44, a border of 3 in ink, a drop edge of 3 in ink, with an X of 17, very bold, in on-color. It closes the paywall. Its label for VoiceOver is "Close".

## Motion

- When the page opens, the board, its art and the X drop in together from 28 above and from 96% to full size while they fade in, over 0.35 seconds, easing out with no bounce. The background does not move.
- With Reduce Motion they only fade.
- Nothing else moves by itself.

## While the prices load

Show the three tiles in their place, with a soft grey bar instead of each line of text, and no badge. Do not let the card change its height when the prices arrive.

## Settings

- Feature gating: **Non gated**. This paywall is soft: the X goes back to the free app.
- Page background: the sky-bottom colour, so that no white shows while the page loads.
- Scrolling: on for the inside of the sheet only.
- Name: `Deepflow plans`.
- No page after the purchase. The app shows its own thank-you.

## Check before you show me

- Tap each tile: the ring moves to it, and the button buys that product.
- The badge has the right number for the real prices, and there is none when the year saves nothing.
- On a small phone (375 by 667) the whole board and the X are on the screen, and the inside of the sheet scrolls to the small print.
- Dark has the night sky and the darker wood. The card is still cream.
