# Marketo — UI Spec (values as built)

> **The DELTA is authoritative.** Where this file and `DELTA.md` differ, `DELTA.md` wins:
> spacing scale, radii, margins, frame standard and the screen-level changes. This file
> is being brought in line with it section by section; anything not yet rewritten should
> be read against the DELTA, not on its own.

Source of truth for the mockups in this folder. Everything below is generated from
`products.py` + `screens.py` + `build.py`; regenerate the HTML/PNG with
`python3 build.py && python3 render.py`.

## 1. Brand tokens

| Token | Value |
| --- | --- |
| Primary (ink) | `#0F172A` |
| Accent | `#FF6B35` |
| Background | `#F8FAFC` |
| Border | `#E2E8F0` |
| Muted text | `#64748B` |
| Success | `#16A34A` (tint `#ECFDF5`) |
| Error | `#DC2626` (tint `#FEF2F2`) |
| Font | Cairo (400/500/600/700/800/900), RTL |
| Type scale | H1 30/900 · H2 22/800 · H3 18/700 · Body 15/500 · Small 13/600 · Caption 11/600 |
| Spacing scale | 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 48 (8-pt base, 4-pt half step) |
| Radius | 16 cards · 12 buttons · 12 fields · 999 chips · 24 sheets |
| Shadow | card `0 2px 8px rgba(15,23,42,.06)` · raised `0 8px 24px rgba(15,23,42,.14)` (light mode only; dark mode uses the border instead) |
| Frame | 390 × 844 pt · margins 20 pt · safe area 44 top / 34 bottom (content 390 × 766) · export 3x = 1170 × 2532 px · Android check 360 × 800 |

## 2. Pricing rules (current)

- Launch offer: **10%** (badge text `10%`, always LTR, never `%10`).
- The struck price is always shown next to the final price wherever the badge appears.
- Formula, per product:

```
base  = cost + 80
list  = ceil5(base × 1.25)     # struck / "before discount" price
final = ceil5(list × 0.9)      # price after the 10% offer
```

`ceil5(x)` = round up to the nearest 5 EGP. Applying it to `list` keeps the displayed
pair clean; the effective discount then reads 9.1%–10.0%, which still rounds to the
`10%` badge.

## 3. Products used (real catalogue rows, Taager catalogue, EGP)

| # | Product | SKU | Category | Cost | Base | List (struck) | Final | Where |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | سماعة بلوتوث مغناطيسية | 01MSSS99 | إلكترونيات / صوتيات | 140 | 220 | 275 | **250** | Home card, cart |
| 2 | Smart Watch I7 ProMax | EG010101I7MP06 | إلكترونيات / ساعات ذكية | 345 | 425 | 535 | **485** | Home card, product page (hero), cart |
| 3 | طابعة ملصقات محمولة (Mini Sticker Printer) | EG010106ABKL99 | إلكترونيات / طابعات | 656 | 736 | 920 | **830** | Home card |
| 4 | Nokia 3210 Dual Sim Phone | EG010301N321000 | إلكترونيات / موبايلات | 698 | 778 | 975 | **880** | Cart |
| 5 | جهاز عرض فيديو محمول واي فاي — HD 1080P | EG010303WF00 | إلكترونيات / أجهزة عرض | 1,842 | 1,922 | 2,405 | **2,165** | Home card |

Price bands: 140 (cheap) · 345 (mid) · 656 + 698 (upper) · 1,842 (top).

## 4. Money in the flow

| Screen | Value |
| --- | --- |
| Cart subtotal (250 + 485 + 880, 3 items) | 1,615 EGP |
| Shipping (standard) | 0 EGP — free above the 1,000 EGP threshold |
| Cart total | **1,615 EGP** |
| Checkout total (standard delivery) | **1,615 EGP** |
| Success: total paid | **1,615 EGP** |
| Delivery method | one only: standard, 3 to 5 business days. 25 EGP, free above 1,000 EGP. No express, no same-day, no scheduled slot, no second option at checkout |
| Free-shipping threshold | 1,000 EGP (not yet confirmed by the store, see below) |
| Coupon row | sits above the shipping row on cart, checkout and success (`لا يوجد` until one is applied) |

One rule: there is one delivery method, standard. The cart shows no shipping charge
because the subtotal is above the threshold; checkout shows the single standard line
and the total stays 1,615 on all three screens. No screen offers a faster delivery.

**Not confirmed yet, so no screen promises it:** cash on delivery, the 14-day return
window and the free-shipping threshold are with the store for confirmation. Until it
answers, the app states none of them as a promise.

## 5. Screens (frames 390 × 844, in delivery order)

| # | Frame | Contents |
| --- | --- | --- |
| 01 | `سبلاش` | logo mark + wordmark on ink, white-label slot under the logo |
| 02 | `الأونبوردنج` | 3 dots, illustration, headline, «ابدأ التسوق» + «تصفح كضيف» |
| 03 | `تسجيل الدخول` | phone + country code, «متابعة», «الدخول كزائر», terms line |
| 04 | `كود التحقق` | 4 OTP boxes, countdown, resend, change-number link |
| 05 | `إنشاء حساب` | avatar preview (optional), name, mobile, email (optional), consent |
| 06 | `تأكيد الإيميل` | 6-digit code, «غيّر الإيميل», wrong-code banner, resend disabled 0:28 |
| 07 | `تأكيد الموبايل` | 6-digit code, «غيّر الرقم», too-many-attempts warning |
| 08 | `نسيت كلمة السر` | email or phone entry + info line |
| 09 | `تم إرسال الكود` | confirmation, «أدخل الكود», «غيّر الإيميل» |
| 10 | `تأكيد كلمة السر` | two password fields + live «الباسوردين متطابقين» indicator |
| 11 | `كلمة سر جديدة` | password + confirm, 3-step strength meter (weak/medium/strong), hint |
| 12 | `تم تغيير الباسورد` | success, «ادخل على حسابي» |
| 13 | `حالات الرسائل` | board: wrong code · expired · too many attempts · resend disabled · email in use · phone in use, Arabic + English |
| 14 | `الرئيسية` | greeting, search, 10% banner, category chips, 4 product cards |
| 15 | `الأقسام` | 8 category tiles, «عروض تحت 500 جنيه» banner |
| 16 | `الفلاتر` | price range + slider 0–5,000, category, size, colour, best sellers, new arrivals, applied row, count |
| 17 | `المنتج` | hero with the brand lockup, price pair + 10% badge, colours, chips, features, sticky bar 485 |
| 18 | `السلة` | 3 line items, coupon row above shipping, subtotal 1,615, shipping 0, total 1,615 |
| 19 | `إتمام الأوردر` | address, one delivery line (standard, 3 to 5 business days, free above 1,000), payment, coupon, totals 1,615 |
| 20 | `النجاح` | order #MK-10245, delivery line (standard, 3 to 5 business days), coupon/shipping rows, 1,615 paid |
| 21 | `المفضلة` | filter chips, 2-up grid, filled hearts, count in header |
| 22 | `المفضلة فاضية` | empty state + «اتفرج على المنتجات» |
| 23 | `حسابي` | photo avatar + camera badge, stats, menu rows |
| 24 | `صورة الحساب` | bottom sheet: preview, default-icon chip, camera / gallery / remove |
| 25 | `عنوان جديد` | country → governorate → city cascade, building/floor, street, landmark, map row |
| 26 | `الموقع على الخريطة` | OpenStreetMap canvas, search, draggable pin, «تأكيد الموقع» |

## 5b. Auth

- One-tap phone first: country code +EG, 4-digit code screen with a countdown and a resend link.
- Sign-up asks name + mobile (email optional); the avatar is optional and can be added later.
- Guest browsing is offered on onboarding and login.
- White-label: the splash logo slot and the wordmark are the only brand marks, so the same screens reskin per store.

## 5c. Favourites

The heart sits on every product card (top-left of the image, white circle, `#FF6B35`
fill when active) and in the product-page header. The home header carries a shortcut.
The favourites screen reuses the same card grid; the empty state is its own frame.

## 5d. Profile photo

- Filled state: the shopper's photo, circular, `object-fit: cover`, never stretched.
- Empty state: person icon on the soft tint (`#FFF1EA` fill, `#FF6B35` icon, `#FFE0D2` 1px ring).
- Sizes: 56 account header · 62 sheet preview · 40 sign-up preview · 26 sheet chip.
- Camera badge: 22–24 circle, ink `#0F172A`, white 2px ring, bottom-left of the avatar.

## 5e. Address cascade

Three dependent selects: **country → governorate → city**. Egypt ships with all 27
governorates and their cities bundled in the app, so the cascade works offline; the
city list changes when the governorate changes. Street, building number, floor and an
optional landmark sit under it. The map row opens the picker, and the pin fills street +
building back into the form.

## 5f. Map picker

Free OpenStreetMap tiles, no paid provider and no API key. Draggable centre pin with a
shadow, the resolved address in a dark bubble above it, a search field on top and a
recentre button; attribution `© OpenStreetMap` stays visible bottom-left.

## 5g. Filters

Price range (two number fields + slider, 0–5,000), category chips, size chips, colour
swatches, best-sellers and new-arrivals toggles, a removable applied-filters row, a
"مسح الكل" action, and the result count on the primary button.

## 6. Components (Design System page)

ProductCard · CategoryChip · PriceTag · PrimaryButton · QuantityStepper · EmptyState ·
LoadingSkeleton · ErrorState. Samples use the same catalogue prices (250 / 275 / 10%,
and the 1,615 cart total) so the system page and the screens agree.

## 7. Known gap

The Figma import holds these as plain frames/divs, not linked components, so a change
here has to be re-imported (this folder is the single source). Fixing that needs the
frames converted to real components inside Figma.

## 9. Auth batch — built (frames 06–13)

All five flows are in the mockups, plus a states board (frame 13):

1. **تأكيد الإيميل** — code entry, resend with countdown, "غيّر الإيميل".
2. **تأكيد الموبايل** — 6-digit code, resend with countdown, "غيّر الرقم".
3. **نسيت كلمة السر** — email or phone entry, then a sent confirmation.
4. **تأكيد كلمة السر** — the same password twice with a live match indicator.
5. **كلمة سر جديدة** — password + confirmation, strength hint, success.

States: wrong code · expired code · too many attempts · resend disabled during the
countdown · email already in use · phone already in use. Copy is one short plain
sentence per message, Arabic with an English line under it, no backend or system wording.

## 10. Brand mark in placeholders

Every empty image placeholder is the brand mark, never a grey icon: the icon on the soft
brand plate (`#FFF1EA`, icon 38 px in product cards, 24 px in cart thumbs) and the
icon + wordmark lockup (238 px wide) on the product-page hero, which sits on the soft
brand gradient `#FFF7F2 → #FFEDE3`. Real product photos are never watermarked.

## 11. Dark mode (requested 11:05, not built yet)

Next batch: dark token palette on the design system page, a dark version of every
screen on its own screens page, a three-way switch (light / dark / follow system) in the
account screen, contrast checks on text over images, the 10% badge, the success and
error banners and the map tiles, and the rule that no screen ships light-only.

## 12. Language rules

- **Arabic is Modern Standard Arabic (Fusha), never Egyptian colloquial** (user rule, 11:08).
  No dialect words: مش، ده، دي، حاجة، خالص، تاني، دلوقتي، عشان، كده، بيك. Short and natural
  for a store: one action per sentence. Examples: «يرجى المحاولة بعد قليل»,
  «نفدت الكمية من هذا المنتج», «لا توجد منتجات في المفضلة».
- **English is a full mirror of every screen**: same layout, same spacing, direction LTR.
  Arabic uses جنيه, English uses EGP; prices come from one source, so 1,615 stays 1,615.
- The language switch lives in the account screen and is remembered.
- **No screen ships Arabic-only.** Every frame exists in both languages.

## 13. Product card (brief, 11:09 — in progress)

Fixed-aspect image frame (square or 4:5), product centred and filling it on a light neutral
plate; discount badge in one top corner, favourite heart on a white circle in the other;
name limited to two lines with ellipsis; rating and count in one compact row; price row
with the selling price prominent and the struck compare-at price beside it; add-to-cart
visible without crowding the price. One card component on home, categories, search and
favourites, proven against three real catalogue names including a long one.

## 14. Delivery status

Built and delivered: 26 Arabic frames, 26 English frames (`en_*.png`), the auth batch,
the brand-mark placeholders, the English screens page (`prev_screens-en.png`).
Pending: the Fusha rewrite, the product card redesign, the bilingual string table,
dark mode (§11).

## 15. Screen list (current, 31 frames)

Onboarding is four frames now (user, 11:12), so the list below is the numbering to use;
§5 was written before the split.

| # | Frame |
| --- | --- |
| 01 | `سبلاش` |
| 02 | `الأونبوردنج ١ — كل حاجة في مكان واحد` |
| 03 | `الأونبوردنج ٢ — عروض حقيقية` |
| 04 | `الأونبوردنج ٣ — توصيل لكل المحافظات` |
| 05 | `الأونبوردنج ٤ — ابدأ التسوق` |
| 06 | `تسجيل الدخول` |
| 07 | `كود التحقق` |
| 08 | `إنشاء حساب` |
| 09 | `تأكيد الإيميل` |
| 10 | `تأكيد الموبايل` |
| 11 | `نسيت كلمة السر` |
| 12 | `تم إرسال الكود` |
| 13 | `تأكيد كلمة السر` |
| 14 | `كلمة سر جديدة` |
| 15 | `تم تغيير الباسورد` |
| 16 | `حالات الرسائل` |
| 17 | `الرئيسية` |
| 18 | `الأقسام` |
| 19 | `الفلاتر` |
| 20 | `المنتج` |
| 21 | `السلة` |
| 22 | `إتمام الأوردر` |
| 23 | `النجاح` |
| 24 | `المفضلة` |
| 25 | `المفضلة فاضية` |
| 26 | `حسابي` |
| 27 | `صورة الحساب` |
| 28 | `عنوان جديد` |
| 29 | `الموقع على الخريطة` |
| 30 | `السلة فاضية` (variant of 21) |
| 31 | `لا نتائج للبحث` (variant of the listing) |

## 16. Splash: assets and motion

Background: navy `#0F172A`. Mark: white, from the 1024px master. No text is baked into the native layer.

**Timeline (1,500 ms total, one pass, no bounce, no spin)**

| Time | Element | Motion |
| --- | --- | --- |
| 0–250 ms | Mark | fade 0 → 1, scale 0.96 → 1.0 |
| 200–500 ms | Wordmark | fade 0 → 1, 8px rise |
| 480–780 ms | Tagline | fade 0 → 1, 8px rise |
| 760–1,300 ms | Progress bar | width 0 → 100%, 2px track, brand orange fill |
| 1,300–1,500 ms | Whole plate | fade 1 → 0 into the first screen |

Easing on every step: `cubic-bezier(0.2, 0, 0, 1)` (ease-out, no overshoot). No scale above 1.0, no rotation, no looping indicator.

**Implementation route**

1. Native launch screen from `flutter_native_splash` — static, same navy and centred mark, so there is no flash between the OS window and Flutter. Config keys: `color: "#0F172A"`, `image: assets/splash/splash_logo.png`, `android_12:` block with `image`, `color`, `icon_background_color: "#0F172A"`.
2. An in-app `AnimatedSplash` widget runs the timeline above with `AnimationController(duration: 1500ms)` and `Interval` curves, then hands off to onboarding. Keep the native screen up until the first Flutter frame is painted so the handoff is seamless.

**Exported assets** (`assets/splash/`, zipped as `marketo-splash-assets.zip`)

| File | Size | Use |
| --- | --- | --- |
| `splash_logo.png` | 1152×1152, transparent | `flutter_native_splash` image, mark at 42% |
| `android12_splash_icon.png` | 1152×1152, transparent | Android 12+ splash icon, inside the 768dp safe circle (58%) |
| `android12_splash_background.png` | 1152×1152, navy | Android 12+ `icon_background_color` fallback |
| `drawable-mdpi…xxxhdpi/splash_logo.png` | 288 / 432 / 576 / 864 / 1152 | legacy Android densities |
| `ios_launch_logo.png` | 1152×1152, transparent | iOS LaunchImage |
| `app_icon_1024.png` | 1024×1024, navy, opaque | App Store / Play icon (no alpha) |
| `mark_transparent_1024.png` | 1024×1024, transparent | in-app mark, any size |
| `lockup_transparent_1600.png` | 1600×1600, transparent | in-app wordmark lockup |

All from the same 1024px master, so the mark is sharp at every density.

## 17. Dark palette (values, 23 Dec)

Every role from the light set, with its dark value. Colours only: no component changes,
no new spacing, no new type sizes. Text sizes stay as §1.

| Role | Light | Dark |
| --- | --- | --- |
| Background | `#F8FAFC` | `#0B1220` |
| Surface (cards, sheets, header) | `#FFFFFF` | `#151F2E` |
| Surface raised (nav, bottom bars, sheets) | `#FFFFFF` | `#1C2839` |
| Border / hairline | `#E2E8F0` | `#2A374B` |
| Primary text (ink) | `#0F172A` | `#F2F5F9` |
| Muted text | `#64748B` | `#9AA7B8` |
| Accent | `#FF6B35` | `#FF7B4A` |
| Accent pressed | `#E85A26` | `#E2612F` |
| Accent tint (soft backgrounds) | `#FFF1EA` | `#2A1B14` |
| Success | `#16A34A` | `#3DD68C` |
| Success tint | `#ECFDF5` | `#10261D` |
| Error | `#DC2626` | `#FF6B6B` |
| Error tint | `#FEF2F2` | `#2A1416` |
| Skeleton / placeholder plate | `#E9EEF4` | `#1E2A3C` |
| Scrim behind sheets | `rgba(15,23,42,.45)` | `rgba(0,0,0,.60)` |
| Star rating | `#F59E0B` | `#FBBF24` |

Rules that go with the values:
- Shadows are off in dark mode; a 1 px `#2A374B` border separates a card from the background.
- Product photos are not tinted, inverted or dimmed. Only the plate behind them changes.
- The `10%` badge keeps the accent and white text in both modes.
- Struck prices use the muted colour in both modes, never the accent.
