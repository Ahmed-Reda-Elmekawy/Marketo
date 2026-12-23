# Marketo — delta before the re-render

Nothing has been re-rendered. This is the decision list: the device standard, what the six-app study changed, and which screens move.

---

## 1. Export and frame standard

**What is on disk today.** The master is 390 × 844 pt. Exports were made at 2x, so every PNG is 780 × 1688 px (`one_01`, `one_10`, `en_10` all measured 780 × 1688). The copies that reached you measured 728 × 1577, which is 93.3% of the file on disk — a downscale applied on the way out, not by the renderer. The ratio is identical on both axes (728/780 = 0.9333, 1577/1688 = 0.9342), so it is one proportional resize, not a crop.

**The fix, in two parts.**
1. Export at 3x: 390 × 844 pt → **1170 × 2532 px**. One flag in the render step (`scale=3`).
2. Deliver PNGs inside a zip for anything that must arrive at exact pixels, and state the pixel size next to the file name. Inline image attachments are re-encoded in transit; the zip is not.

**Frame rules (all in points).**

| Item | Value |
| --- | --- |
| Master frame | 390 × 844 pt, iPhone 14/15/16 class |
| Export | 3x → 1170 × 2532 px |
| Android check | 360 × 800 pt → 1080 × 2400 px |
| Safe area, iOS | 44 pt top, 34 pt bottom; content box 390 × 766 |
| Safe area, Android | 24 pt status, 48 pt navigation; content box 360 × 728 |
| Spacing scale | 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 48 |
| Side margin | 20 pt |
| Grid gutter | 12 pt (2 columns), 8 pt (3 columns) |
| 2-column card width | 169 pt — (390 − 40 − 12) ÷ 2 |
| 3-column card width | 111 pt — (390 − 40 − 16) ÷ 3 |
| Primary button | 56 pt high, radius 12 pt |
| Input field | 52 pt high, radius 12 pt |
| Chip | 34 pt high, radius 999 |
| Card radius | 16 pt |
| Sheet radius | 24 pt |
| Header row | 56 pt |
| Sticky action bar | 56 pt button + 20 pt padding + 34 pt safe area |

Every frame is named `<number> <Arabic name> / <English name>` so the Flutter agent can match a screen to a frame without guessing.

---

## 2. What the six-app study changed

**How this was observed.** The store listings for Talabat, Breadfast, Jumia, noon and Amazon were fetched and their screenshots read directly; the empty-cart pages of Jumia and Amazon were fetched as live pages. Sources at the end. Two surfaces could not be verified and are therefore not used: InstaShop served no app listing for this region and only a marketing page, and no checkout screen for any of the six was reachable without an account. Nothing below is inferred from memory of these apps.

### Adopted

| # | Pattern | Seen in | Why it serves a Taager-fed store in Egypt |
| --- | --- | --- | --- |
| 1 | Square image plate on a light grey field, product centred, no border | Talabat (Fruit & Veg listing), Breadfast | Taager photos are shot on white; a grey plate keeps the grid calm and stops white products from floating |
| 2 | Heart on the image corner, white circle | Talabat, Breadfast | Same place on every card, so favouriting needs no learning |
| 3 | Quantity stepper replaces the add button in place once the item is in the cart | Breadfast | One tap adds, the same spot adjusts; no second trip to the cart to fix a count |
| 4 | Discount badge on the image, percentage only | Talabat ("Save 40%"), Breadfast (% tag) | Our discount is a fixed 10% on selected products, so a percentage is enough and it stays inside the badge at 2 lines |
| 5 | Rating and review count on one compact row | Amazon (stars + count beside the price) | Saves a line per card against our current separate rating row |
| 6 | Price with the compare-at price beside it | noon (product page: price, then struck price) | Beside, not stacked: a card keeps 14 pt of height that Talabat's stacked layout spends |
| 7 | Filter chip row above the grid (All · Deals · …) | Talabat | One tap narrows the listing; the full sheet stays behind one button |
| 8 | Address line with the short address and a dropdown, above the search field | noon, Talabat | Delivery area decides availability and shipping; it belongs in the first 100 pt of the home screen |
| 9 | Free-shipping progress strip in the cart | Talabat (sticky "Start adding EGP 40.00…") | Our rule is free shipping above 1,000 EGP, so the cart can say exactly how far the shopper is |
| 10 | Empty cart as a headline, one line and a browse button, no illustration | Jumia (live page), Amazon (live page) | A first-order user lands here; the shortest route back to the catalogue wins |
| 11 | Cart icon with a count badge in the header | Breadfast | Standing information in the place the thumb already is |
| 12 | Delivery promise as a line in the cart and checkout | Breadfast (a delivery time on the cart) | Our only promise is standard delivery in 3 to 5 business days; the shopper needs it before paying, not after |

### Rejected

| # | Pattern | Seen in | Why not |
| --- | --- | --- | --- |
| 1 | Circular add button floating inside the image | Talabat | On a 169 pt image it covers the product; our price row already holds the control at a comfortable 36 pt |
| 2 | Price above the product name | Breadfast | Taager names are long and descriptive; the name must lead so the shopper can scan by product, not by number |
| 3 | Struck price stacked under the price on cards | Talabat | Costs height on every card in a 2-column grid; kept only in the cart summary where rows are tall |
| 4 | Circular category tiles | noon | Crops the corners off product photos; square tiles show the whole item |
| 5 | Left-rail category navigation | Jumia | Spends 96 pt of a 390 pt screen on a list our 10 categories do not need |
| 6 | Search field kept inside the product page header | Jumia | Takes the space the product name needs on a small phone; the back and cart buttons stay |
| 7 | Sticky minimum-order strip on listings | Talabat | Our threshold is a shipping rule, not an order minimum; repeating it on every listing would cover content |
| 8 | Tag pills above the name ("Best seller", "In season") | Talabat | The catalogue carries no such flags today, so the pill would be decoration |

---

## 3. Screen-by-screen delta

Numbering follows UI_SPEC §15 (29 frames).

| # | Screen | Change |
| --- | --- | --- |
| 01 | Splash | Numbers only (frame standard). No structural change. |
| 02–05 | Onboarding 1–4 | Numbers only. |
| 06–16 | Login, OTP, sign-up, verify email, verify phone, forgot, code sent, confirm password, new password, password done, message states | Numbers only. |
| 17 | Home | **Structural.** Address line with dropdown above the search field (adopt 8); greeting moves to the account screen; product cards rebuilt (adopt 1–6); card grid at 169 pt with a 12 pt gutter. |
| 18 | Categories | **Structural.** Filter chip row above the grid (adopt 7); cards rebuilt; tiles at 2 columns, 169 pt. |
| 19 | Filters | **Structural.** Sheet header and applied row re-measured to the 56 pt button and 24 pt sheet radius; content unchanged. |
| 20 | Product | **Structural.** Rating and count on one row (adopt 5); price with compare-at beside it confirmed; sticky bar at 56 pt; header keeps back + cart badge only. |
| 21 | Cart | **Structural.** Free-shipping strip above the coupon row (adopt 9); delivery line, standard 3 to 5 business days (adopt 12); rows re-measured; empty variant added (see below). |
| 22 | Checkout | Numbers only. No verified pattern from the six, so nothing changes on evidence we do not have. |
| 23 | Success | Numbers only. |
| 24 | Favourites | **Structural.** Cards rebuilt with the same component as home. |
| 25 | Favourites empty | Numbers only. |
| 26 | Account | Numbers only. |
| 27 | Profile photo sheet | Numbers only. |
| 28 | New address | Numbers only. |
| 29 | Map | Numbers only. |

**Two additions, for your call rather than mine:**
- **Cart empty** (new variant of 21): headline, one line, browse button, using the same icon plate as favourites empty.
- **Search with no results** (new variant of the listing): one line, the search term, and a reset chip.

Both add a frame each. If you would rather hold the count at 29, they go into the states board instead and the set stays at 29.

---

## 4. What does not change

- Brand identity, colour roles, the Cairo type scale, the RTL/LTR mirroring rules.
- The pricing rule and the money on cart, checkout and success (1,615 EGP total, shipping 0 above 1,000), with one delivery method: standard, 3 to 5 business days.
- The auth flow, its states, and the copy rules for banners.
- The map, address cascade and profile photo behaviour.
- The brand mark as the no-image fallback only.

---

## 5. Carry-overs to decide after the re-render

1. **Fusha pass.** The replacements are written and applied in the source but not rendered: 31 strings across the auth screens, favourites, cart, onboarding and the splash tagline. Whichever screens change will pick them up automatically; the ones that only get the frame standard will still need one pass at the end. This is why the Arabic/English table is not attached yet — it would describe strings that are not on screen.
2. **Dark mode** waits behind the new frames, as agreed.
3. **Product photos and the card** are one job now: the card component is rebuilt in the same pass that drops the catalogue photos in.

---

## Sources

- Talabat, Play Store listing (screenshots read): https://play.google.com/store/apps/details?id=com.talabat&hl=en&gl=EG
- Breadfast, Play Store listing: https://play.google.com/store/apps/details?id=com.breadfast&hl=en&gl=EG
- Jumia, Play Store listing: https://play.google.com/store/apps/details?id=com.jumia.android&hl=en&gl=EG
- Jumia, empty cart (live page): https://www.jumia.com.eg/cart/
- noon, Play Store listing: https://play.google.com/store/apps/details?id=com.noon.buyerapp&hl=en&gl=EG
- Amazon, Play Store listing: https://play.google.com/store/apps/details?id=com.amazon.mShop.android.shopping&hl=en&gl=EG
- Amazon Egypt, empty cart (live page): https://www.amazon.eg/gp/cart/view.html
- InstaShop, marketing page only — no app UI verified: https://www.instashop.com/en-eg
