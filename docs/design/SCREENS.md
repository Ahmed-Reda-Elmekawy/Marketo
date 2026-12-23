# Marketo — screen build spec

Written from the 31 rendered frames (Arabic `ar_01..31.png`, English `en_01..31.png`,
1170 × 2532 px) and from `UI_SPEC.md`, `DELTA.md` and `docs/design/ARABIC_STRINGS.md` in the design
folder.
Build order below is the order the app should be built in, not the frame order; the frame
number is given so a screen can be found in the set. Where a frame and the spec disagree,
the disagreement is listed under that screen's open questions rather than resolved here.

## Exported frames

The exported images are in `docs/design/frames/`: 62 PNGs, Arabic and English for each of the 31
screens, every one 1170 × 2532 px. The file name carries the build order, the screen and the
language, for example `18-categories-ar.png`. `00-manifest.txt` maps every file to its frame name.

## Global rules that apply to every screen

- Master frame 390 × 844 pt. Safe area 44 pt top, 34 pt bottom; content box 390 × 766.
  Android check 360 × 800 (24 pt status, 48 pt navigation, content 360 × 728).
- Side margin 20 pt on every block. Grid gutter 12 pt at 2 columns (card width 169 pt),
  8 pt at 3 columns (card width 111 pt). Spacing scale 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 48.
- Status bar 44 pt. Header row 56 pt. Primary button 56 pt high, radius 12 pt.
  Input field 52 pt high, radius 12 pt (built frames use 48 pt — see open questions).
  Chip 34 pt, radius 999. Card radius 16 pt. Sheet radius 24 pt (built sheets use 22 pt).
- Sticky action bar = 56 pt button + 12 pt top padding + 34 pt bottom safe area.
- Tab bar 92 pt total, 34 pt of it bottom safe area; four tabs: الرئيسية · الأقسام · السلة · حسابي.
  Active tab is the accent colour, inactive `#94A3B8`.
- Type: Cairo. H1 30/900 · H2 22/800 · H3 18/700 · Body 15/500 · Small 13/600 · Caption 11/600.
- Colour roles: ink `#0F172A`, accent `#FF6B35`, background `#F8FAFC`, border `#E2E8F0`,
  muted `#64748B`, success `#16A34A`, error `#DC2626`. Dark values live in `DARK_TOKENS.md`,
  the single source for them, but dark mode is not built; every screen ships light-only today.
- Prices always come from one function: `base = cost + 80`, `list = ceil5(base × 1.25)`,
  `final = ceil5(list × 0.9)`. The badge reads `10%`, always LTR, never `%10`, and the struck
  price is shown beside the final price wherever the badge appears.
- Every screen exists in Arabic (RTL) and English (LTR) from the same layout. Arabic uses
  جنيه, English uses EGP. Prices are identical in both.
- Arabic is Modern Standard Arabic only. The word «كود» is kept as the user's own word.

## Shared components

`ProductCard` (169 pt wide: 169 pt image plate, badge and heart on the plate, two-line name,
rating row, price row with struck price and add control) · `CategoryChip` · `PriceTag`
(final + struck + badge) · `PrimaryButton` / `SecondaryButton` · `QuantityStepper`
(34 pt high, 32 pt per side) · `EmptyState` (96 pt circle, headline, one line, button) ·
`LoadingSkeleton` · `ErrorState` (72 pt circle, headline, one line, retry button) ·
`Banner` (error / warn / ok / mute tones, one short Arabic sentence plus a smaller English line).

---

## 1. سبلاش / Splash — frame 01

**Purpose.** Cover the app launch while the first screen loads, and put the brand in place.

**Entry and exit.** Shown at cold start. Leaves automatically into onboarding on a first run,
into Home afterwards. Back gesture does nothing on this screen.

**Layout, top to bottom.** Status bar 44 pt (light content). Then a full-bleed navy `#0F172A`
field that holds, centred: the lockup at 252 pt wide (icon plus wordmark), the tagline
«كل ما تحتاجه، في مكان واحد» at 12.5/600 in `#94A3B8` 18 pt under the lockup, and a 54 × 4 pt
progress track 26 pt under the tagline with a 22 pt accent fill. Bottom line
«الإصدار 1.0» at 11/600 in `#64748B`, 26 pt above the bottom edge. Two decorative circles:
430 pt at 15% accent top-left, 280 pt hairline bottom-right.

**Interactive elements.** None. It is not tappable and cannot be dismissed.

**Data.** App version string. No catalogue or account data.

**States.** Default only. Loading is the progress bar itself; there is no error state —
if the first screen fails to load, the failure belongs to that screen, not here.

**Arabic and English notes.** The tagline is Arabic-only in the Arabic build and
«Everything you need, in one place» in the English one; both fit one line at 12.5 pt.
The version line is LTR in both.

**Open questions.** `UI_SPEC.md` §16 fixes the animation (1,500 ms, one pass, no bounce) but
the frames are stills, so the four keyframe panels are the reference for motion, not the
frame. Whether the native launch screen uses the mark alone or the lockup is set in §16
(native uses the mark); the frame shows the lockup, which is the in-app state.

**Strings.** `splash.01`, `splash.02`.

---

## 2. الأونبوردنج ١ — كل ما تحتاجه، في مكان واحد / Onboarding 1 — everything in one place — frame 02

**Purpose.** First of four first-run slides: say what the store is.

**Entry and exit.** Opens from Splash on a first run only. «التالي» goes to slide 2,
«تخطي» goes to Sign in. Back gesture goes back to Splash.

**Layout, top to bottom.** Status bar 44. Header row 56 with «تخطي» at the left edge
(12.5/700, `#64748B`); no back button. Art panel 298 pt high, radius 22 pt, gradient
`#FFF1EA → #EEF2F7`, holding a 76 pt box icon with three 44 pt white tiles under it.
Dots row 22 pt under the panel (active dot 22 × 6 pt accent, inactive 6 × 6 pt `#CBD5E1`).
Headline 22/900, line height 1.55, 24 pt under the dots. Sub-line 12.5/600 muted,
line height 1.9, 10 pt under the headline. Bottom block: primary button «التالي» 56 pt,
34 pt bottom padding.

**Interactive elements.** «تخطي» (skips the remaining slides), «التالي» (advances).
The art panel is not interactive.

**Data.** None. Copy is static; slide order is fixed.

**States.** Default only. No loading, empty or error state: the slides are bundled.

**Arabic and English notes.** The Arabic headline is two lines at 22 pt; the English
«Everything you need, in one place» is one line at the same size. The dots stay in the same
place in both directions; only their order mirrors.

**Open questions.** None on this slide beyond the shared ones.

**Strings.** `onboarding-1.01`–`onboarding-1.04`.

---

## 3. الأونبوردنج ٢ — عروض حقيقية / Onboarding 2 — real offers — frame 03

**Purpose.** Slide 2: show the 10% offer and that the struck price sits beside the final one.

**Entry and exit.** From slide 1 by «التالي». «التالي» goes to slide 3, «تخطي» to Sign in.

**Layout, top to bottom.** Same shell as slide 1: status bar, header with «تخطي», art panel
298 pt (here a 186 pt white product card floating on the gradient: 104 pt image plate with a
`10%` badge top-left, «عرض الأسبوع», price 250 with struck 275 beside it), dots with the
second one active, headline 22/900, sub-line 12.5/600, primary button 56 pt.

**Interactive elements.** «تخطي», «التالي». The floating card is illustrative, not tappable.

**Data.** One example product: the 250 / 275 pair, which is catalogue row 01MSSS99 run
through the pricing rule.

**States.** Default only.

**Arabic and English notes.** The `10%` badge and the struck price are LTR in both languages.
The sub-line is the longest of the four slides; at 12.5/600 it stays two lines in Arabic and
three in English, so the shell must not fix the sub-line height.

**Open questions.** The slide states a commercial promise (10% on selected products). If the
offer changes, this slide, the home banner and every card badge change together.

**Strings.** `onboarding-2.01`–`onboarding-2.06`.

---

## 4. الأونبوردنج ٣ — توصيل لكل المحافظات / Onboarding 3 — delivery to every governorate — frame 04

**Purpose.** Slide 3: say that delivery reaches every governorate and that shipping is free
above 1,000 EGP.

**Entry and exit.** From slide 2 by «التالي». «التالي» to slide 4, «تخطي» to Sign in.

**Layout, top to bottom.** Same shell. The art panel is a stylised map: pale green ground,
white roads, a 44 pt accent pin with a shadow, and five governorate chips (القاهرة،
الإسكندرية، الدقهلية، أسيوط، الأقصر) at 24 pt high, radius 999, wrapping to two rows.

**Interactive elements.** «تخطي», «التالي». The governorate chips are decorative.

**Data.** Five governorate names for the illustration. The full list of 27 governorates is
bundled in the app for the address cascade and is not shown here.

**States.** Default only.

**Arabic and English notes.** Arabic governorate names are longer than their English
equivalents (الإسكندرية vs Alexandria); the chip row must wrap, not clip, in both.

**Open questions.** The sub-line promises free shipping above 1,000 EGP while the product
page states a 25 EGP shipping fee — the two must be made consistent in copy before build
(see the Product screen).

**Strings.** `onboarding-3.01`–`onboarding-3.09`.

---

## 5. الأونبوردنج ٤ — ابدأ التسوق / Onboarding 4 — start shopping — frame 05

**Purpose.** Last slide: hand the user into sign-in or guest browsing.

**Entry and exit.** From slide 3 by «التالي». «ابدأ التسوق» goes to Sign in. «تخطي» also
goes to Sign in. There is no back button in the header, so the back gesture returns to
slide 3.

**Layout, top to bottom.** Same shell with the fourth dot active. Art panel holds an 86 pt
cart icon and the line «شحن لكل المحافظات · إرجاع خلال 14 يوم». Headline «ابدأ التسوق الآن»,
sub-line «سجّل دخولك برقمك، أو تصفّح كزائر وأكمل الطلب في أي وقت.», then the primary button
labelled «ابدأ التسوق».

**Interactive elements.** «تخطي», «ابدأ التسوق».

**Data.** None.

**States.** Default only. The slide is not shown again once the user has entered the app;
that is a routing rule, not a visual state.

**Arabic and English notes.** The bullet-separated promise line is one line in Arabic and
one line in English at 12 pt; keep it one line and let it wrap to two rather than truncate.

**Open questions.** None.

**Strings.** `onboarding-4.01`–`onboarding-4.05`.

---

## 6. تسجيل الدخول / Sign in — frame 06

**Purpose.** Identify the shopper by email or phone number and a password, or let them continue
as a guest.

**Entry and exit.** Reached from onboarding («تخطي» or «ابدأ التسوق») and from the account
screen's sign-out. «تسجيل الدخول» goes to Home; signing in never passes through a code screen.
«الدخول كزائر» goes to Home without an account. Back gesture returns to onboarding.

**Layout, top to bottom.** Status bar 44. Header 56 with a 40 pt back button and «تخطي» at the
left. Heading «أهلاً بك في Marketo» 25/900. Sub-line 12.5/600 muted, 8 pt under. Label
«البريد الإلكتروني أو رقم الهاتف» 11.5/700, then a 56 pt field with a 1.5 pt accent border
holding either an email address or the country block (+20 with the flag icon), a 1 pt divider
and the number in LTR at 15/700. A password field of the same 56 pt, 12 pt under, with a
show/hide control. A 10.5 pt helper line under it. Primary button «تسجيل الدخول» 56 pt, 18 pt
under.
An «أو» divider, then the secondary button «الدخول كزائر» 56 pt. A guest line with a
13 pt person icon. Footer: terms line 10.5/600 in `#94A3B8`, 18 pt above the bottom.

**Interactive elements.** Back (returns to onboarding), «تخطي» (same as guest), the country
block (opens a country picker — not designed), the identifier field (text keyboard for an email,
numeric with `+20` fixed for a phone), the password field and its show/hide control, «تسجيل
الدخول» (enabled once the identifier is valid and the password is not empty), «الدخول كزائر», the
terms line
(opens the terms sheet — not designed).

**Data.** The email address, or the country dial code and the phone number the user types, plus
the password. No account record is read on this screen; the credentials are only sent to the auth
service when «تسجيل الدخول» is pressed. The auth service is not part of this repo (open question).

**States.** Default. Field focus (1.5 pt accent border, as drawn). Invalid identifier: the field
turns to the error border and a one-line banner appears under it. Signing in: the button shows a
spinner and is disabled. Sign-in failed: error banner with a retry line. No empty state.

**Arabic and English notes.** The identifier field and the `+20` block stay LTR in both
languages; only the label and the helper line mirror. The terms line is the longest string on the
screen and must wrap to two lines in Arabic without pushing the button up.

**Open questions.** Settled: sign-in is an email or a phone number plus a password, and no code
step sits inside it. The frame still draws the older phone-plus-code version, so it needs
re-rendering to this screen. Unresolved: whether a shopper who chose guest is offered sign-in at
checkout (nothing in the frames shows it).

**Strings.** `sign-in.01`–`sign-in.10`.
---

## 7. إنشاء حساب / Create account — frame 08

**Purpose.** Create an account from a name, a phone number and an optional email and photo.

**Entry and exit.** Reached from the sign-in screen's «إنشاء حساب» link (the frame's header
shows «تسجيل الدخول» as the way back). «إنشاء الحساب» goes to email verification (9) when an
email was entered, otherwise to phone verification (10). Back gesture returns to sign-in.

**Layout, top to bottom.** Status bar 44. Header 56: back button plus «تسجيل الدخول» at the
left. Heading «إنشاء حساب جديد» 24/900 with a 12/600 sub-line 6 pt under. Photo row: 40 pt
avatar with a 22 pt camera badge, «صورتك (اختياري)», «تضيفها لاحقًا من حسابي», «تغيير» —
10 pt padding, radius 14 pt card. Three fields, 14 pt apart, each label 11.5/700 and field
48 pt: «الاسم بالكامل», «رقم الهاتف» (LTR, phone icon), «البريد الإلكتروني» (placeholder
«اختياري — للفواتير والعروض»). An info row 11/600 on `#F1F5F9`, radius 12 pt, saying a code
will be sent. A consent row: 18 pt accent checkbox, 11/600 consent sentence. Primary button
«إنشاء الحساب» 56 pt, 18 pt above the bottom.

**Interactive elements.** Back, the photo row (opens the profile-photo sheet, the same sheet as
screen 24, in its "no photo yet" state), the three fields, the consent checkbox (drawn ticked;
the button must be disabled while it is off), «إنشاء الحساب».

**Data.** Name, phone, optional email, optional photo. Consent is a boolean the app must
record. Nothing is read from the server here; the create call is an open question because the
auth backend is not in this repo.

**States.** Default. Field focus. Validation error under a field (name empty, phone not 10
digits, email malformed). Submitting: button spinner, fields disabled. Server error: the
"email already in use" or "phone already in use" banner from the states board, above the
button. Success: navigates on, no visual state of its own.

**Arabic and English notes.** The phone and email fields stay LTR. The consent sentence is the
longest string on the screen: two lines in Arabic and two in English at 11 pt, so the block
sizes to content and never clips.

**Open questions.** The design asks for an email but lets the shopper skip it, and screen 9 then
verifies an email that may not exist — confirm the routing. Whether consent is required to
create an account is a legal question, not a design one.

**Strings.** `create-account.01`–`create-account.14`.

---

## 8. كود التحقق / Verification code — frame 07

**Purpose.** Prove that a phone number or an email address belongs to the shopper. It belongs to
registration and to adding a phone or an email, never to signing in.

**Entry and exit.** Reached from Create account (7) when the phone or the email is added, and from
the account screen when a phone number or an email is added to an existing account. Never reached
from Sign in (6). «تأكيد» goes to Home, or back to the account screen when the code was sent from
there. Back gesture returns to the screen that sent the code, with the number or address kept.
«تغيير» beside it returns to that screen, with the value editable.

**Layout, top to bottom.** Status bar 44. Header 56 with a back button only. Heading
«أدخل كود التحقق» 24/900, sub-line 12.5/600, then the number or the address in LTR 13.5/800
with «تغيير» in accent 11.5/700. Six code boxes 24 pt below: 58 × 64 pt, radius 14 pt, 10 pt
apart, the active box carrying a 1.5 pt accent border. Resend line 16 pt under: «إعادة إرسال
الكود بعد 0:42». Primary button «تأكيد» 56 pt, 24 pt under. Info banner 14 pt under: 28 pt accent tile and
one sentence at 11/600 on `#FFF1EA` with a `#FFD8C7` border.

**Interactive elements.** Back, «تغيير», the six code boxes (auto-advance, paste fills all six,
backspace clears one), the resend line (countdown that becomes a tappable «أعد إرسال الكود» at
zero), «تأكيد» (enabled at six digits).

**Data.** The phone number or the email address from the screen that sent the code, and the code
the user types. The code is issued by the auth service, which is not in this repo (open question).

**States.** Default. Submitting: spinner on «تأكيد». Wrong code: boxes to the error border and
the "wrong code" banner above the button. Expired code: same slot, different sentence. Too many
attempts: warn banner replaces the info banner and the boxes disable. Resend available: the
countdown is replaced by a tappable link. Offline: error state with a retry line.

**Arabic and English notes.** Boxes and digits are LTR and Latin in both languages. Numerals are
Latin everywhere in the app; Arabic-Indic numerals are not used.

**Open questions.** Settled: every verification code is 6 digits, in every channel, so one
component serves sign-up and every later add. The frame still draws four boxes, so it needs
re-rendering to six.

**Strings.** `verification-code.01`–`verification-code.06`.

---

## 9. تأكيد البريد الإلكتروني / Verify email — frame 09

**Purpose.** Prove the address the shopper entered, so receipts and offers can reach it.

**Entry and exit.** Reached from Create account (7) when an email was given. «تأكيد» goes to
phone verification (10), or to Home if the phone is already verified. «متابعة كضيف» skips
verification and goes to Home. Back gesture returns to Create account.

**Layout, top to bottom.** Status bar 44. Header 56 with a back button. Heading
«تأكيد البريد الإلكتروني» 24/900 and sub-line 12.5/600. Six code boxes 26 pt under the heading:
each flexes to about 52 pt wide, 58 pt high, 8 pt apart, radius 12 pt; the frame draws them in
the error state with the last box empty. The address in LTR 12/700 with «غيّر البريد» in accent.
Error banner 14 pt under the boxes. Resend row: countdown «إعادة الإرسال بعد 0:28» and a
disabled «أعد إرسال الكود» pill 34 pt high. Primary button «تأكيد» 56 pt. Secondary button
«متابعة كضيف» 56 pt, 18 pt above the bottom.

**Interactive elements.** Back, «غيّر البريد», the six boxes, the resend pill (disabled during
the countdown, enabled at zero), «تأكيد», «متابعة كضيف».

**Data.** The email from Create account; the code from the auth service.

**States.** Default. Wrong code (drawn): error banner and the error border on the boxes. Expired
code: same slot, different sentence. Resend disabled during the countdown (drawn), enabled
after. Submitting: spinner on «تأكيد». Verified: navigates on.

**Arabic and English notes.** The address is LTR in both languages and can be long: truncate it
rather than wrap, so «غيّر البريد» keeps its place.

**Open questions.** Email is optional at sign-up, so only a shopper who gave one reaches this
screen — confirm the routing. The frame shows a wrong-code banner in what reads as the default
state; treat it as the error state.

**Strings.** `verify-email.01`–`verify-email.08`.

---

## 10. تأكيد الهاتف / Verify phone — frame 10

**Purpose.** Prove the phone number, which is the account's real identifier.

**Entry and exit.** Reached from Create account (7), or from email verification (9) when the
phone is still unverified. «تأكيد» goes to Home. Back gesture returns to Create account.

**Layout, top to bottom.** Same shell as screen 9: header 56 with back, heading 24/900,
sub-line, six code boxes (all filled in the frame), the number in LTR 12.5/800 with
«غيّر الرقم», a resend row with the countdown at 0:42, a warn banner, primary button «تأكيد».

**Interactive elements.** Back, «غيّر الرقم», the six boxes, the resend pill, «تأكيد».

**Data.** The phone from Create account; the code from the auth service.

**States.** Default. Wrong code. Expired code. Too many attempts (drawn: «محاولات كثيرة.
انتظر دقيقة ثم أعد المحاولة.»). Resend disabled during the countdown. Verified: navigates on.

**Arabic and English notes.** As screen 9: LTR digits, Latin numerals, the number truncates
rather than wraps.

**Open questions.** There is no guest escape here, unlike email verification, because the phone
is required — that makes the phone mandatory even for a shopper who arrived as a guest. Confirm.

**Strings.** `verify-phone.01`–`verify-phone.07`.

---

## 11. نسيت كلمة المرور / Forgot password — frame 11

**Purpose.** Start a password reset by email or phone.

**Entry and exit.** Should be reached from Sign in (6), but the sign-in frame has no such link
(open question). «أرسل الكود» goes to Code sent (12). Back gesture returns to Sign in.

**Layout, top to bottom.** Status bar 44. Header 56 with a back button. Heading
«نسيت كلمة المرور» 24/900, sub-line 12.5/600 over two lines. One field 24 pt under: label
«البريد الإلكتروني أو رقم الهاتف», 48 pt input, LTR value. A mute banner 10 pt under it saying
a code will go to what was entered. Primary button «أرسل الكود» 56 pt, 16 pt under.

**Interactive elements.** Back, the field (takes an email or a phone number in one box),
«أرسل الكود».

**Data.** The identifier the user types. Whether an account exists for it must not be revealed
by this screen.

**States.** Default. Empty field: button disabled. Sending: spinner. Unknown identifier: the
screen advances anyway so the app does not disclose which addresses have accounts — a security
decision to confirm. Send failed: error banner with a retry line.

**Arabic and English notes.** One field takes two identifier types, so the keyboard cannot be
fixed: default to the email keyboard and allow digits. The label wraps to two lines in Arabic.

**Open questions.** (a) The sign-in frame carries no «نسيت كلمة المرور» link, so this screen has
no drawn entry point. (b) Confirm the non-disclosure behaviour above. (c) Nothing in the design
lets a signed-in shopper change their password later; the account screen has no such row.

**Strings.** `forgot-password.01`–`forgot-password.05`.

---

## 12. تم إرسال الكود / Code sent — frame 12

**Purpose.** Confirm the reset code went out and say where to look.

**Entry and exit.** Reached from Forgot password (11). «أدخل الكود» goes to Confirm password
(13). «غيّر البريد» returns to Forgot password. Back gesture returns to Forgot password.

**Layout, top to bottom.** Status bar 44. Header 56 with a back button. Centred block: 76 pt
success circle (`#ECFDF5`, `#A7F3D0` ring, 34 pt check), heading «أرسلنا الكود» 21/900 18 pt
under, body 12.5/600 with the address in LTR bold, a 10.5/600 English line under it, primary
button «أدخل الكود» 56 pt 22 pt under, then a row with the accent link «غيّر البريد».

**Interactive elements.** Back, «أدخل الكود», «غيّر البريد».

**Data.** The identifier the code was sent to.

**States.** Default only. This is a confirmation; failures belong to the previous screen.

**Arabic and English notes.** The English line under the Arabic body is part of the design's
confirmation pattern and appears in both builds. The address sits inside an Arabic sentence, so
wrap it in an LTR span or the sentence breaks direction.

**Open questions.** The English line is redundant in the English build. Confirm whether it stays.

**Strings.** `code-sent.01`–`code-sent.06`.

---

## 13. تأكيد كلمة المرور / Confirm password — frame 13

**Purpose.** Take the password twice and show, live, that the two entries match.

**Entry and exit.** Reached from Code sent (12) once the code is accepted. «متابعة» goes to
New password (14). Back gesture returns to Code sent.

**Layout, top to bottom.** Status bar 44. Header 56 with a back button. Heading
«أكد كلمة المرور» 24/900, sub-line 12.5/600. Field one 22 pt under: «كلمة السر», 48 pt input,
masked with 3 pt letter spacing and an eye icon at the end. Field two 12 pt under:
«أكد كلمة المرور», same build. Match banner 10 pt under: 18 pt green check, «كلمتا المرور
متطابقتان» 11.5/700 in `#065F46`, «Passwords match» in LTR at the end. Primary button
«متابعة» 56 pt, 20 pt under.

**Interactive elements.** Back, both fields, both eye icons (toggle masking), «متابعة».

**Data.** Two strings the user types; nothing stored here.

**States.** Default (drawn matching). Mismatch: banner to the error tone, button disabled.
Empty: button disabled. Matching but weak: allowed here; the strength rule lives on screen 14.

**Arabic and English notes.** The match banner carries both languages by design. Masked dots are
LTR in both.

**Open questions.** The password is entered twice on this screen and then again on the next.
Either 13 or 14 could go; confirm before build, because it changes the flow and the back stack.

**Strings.** `confirm-password.01`–`confirm-password.05`.

---

## 14. كلمة مرور جديدة / New password — frame 14

**Purpose.** Set the new password, with a strength hint.

**Entry and exit.** Reached from Confirm password (13). «حفظ كلمة المرور» goes to Password
changed (15). Back gesture returns to Confirm password.

**Layout, top to bottom.** Same shell: header 56 with back, heading «كلمة مرور جديدة» 24/900,
sub-line. Field «كلمة المرور الجديدة» 20 pt under, then the strength block 12 pt under: three
4 pt segments 6 pt apart, two filled amber and the third `#E2E8F0` at level 2, with
«قوة كلمة المرور: متوسطة» 10.5/700 under. Field «أكد كلمة المرور» 10 pt under. Mute banner
14 pt under: «8 أحرف على الأقل، تتضمن رقمًا أو رمزًا.» Primary button «حفظ كلمة المرور» 56 pt.

**Interactive elements.** Back, both fields, both eye icons, «حفظ كلمة المرور».

**Data.** The password the user types. Rule: at least 8 characters including a number or a symbol.

**States.** Default. Strength 1/2/3 (ضعيفة / متوسطة / قوية) with the segment colour changing.
Mismatch: second field to the error border. Below the rule: banner to the error tone, button
disabled. Saving: spinner. Saved: navigates on.

**Arabic and English notes.** The strength labels are single words in both languages and must not
shift the segments.

**Open questions.** The meter has three levels but the rule is one threshold; define what makes
level 3 — nothing in the design says.

**Strings.** `new-password.01`–`new-password.07`.

---

## 15. تم تغيير كلمة المرور / Password changed — frame 15

**Purpose.** Confirm the change and hand the shopper back to sign-in.

**Entry and exit.** Reached from New password (14). «ادخل على حسابي» goes to Sign in. Back
gesture also goes to Sign in; there is no route back into the reset flow from here.

**Layout, top to bottom.** Status bar 44. Header 56 with a back button. Centred: 76 pt success
circle with a 34 pt check, heading «تم تغيير كلمة المرور» 21/900, body «يمكنك تسجيل الدخول
بكلمة المرور الجديدة الآن.» 12.5/600, an English line under it, primary button
«ادخل على حسابي» 56 pt 24 pt under.

**Interactive elements.** Back, «ادخل على حسابي».

**Data.** None.

**States.** Default only.

**Arabic and English notes.** Same double-language pattern as screen 12.

**Open questions.** None on this point: sign-in is an email or a phone number plus a password
(screen 6), so the body's promise to sign in with the new password is correct.

**Strings.** `password-changed.01`–`password-changed.03`.
---

## 16. الرئيسية / Home — frame 17

**Purpose.** The shop's front door: what is on offer now, and the way into any category or product.

**Entry and exit.** Reached after sign-in, after onboarding as a guest, and from the tab bar.
Every shopping screen returns here. Back gesture exits the app from here (or asks to confirm).

**Layout, top to bottom.** Status bar 44. Header 56: on the right the address block («التوصيل إلى»
10.5/600 muted over «المنصورة، الدقهلية» 14/800 with a 15 pt chevron); on the left three 40 pt icon
buttons — favourites, notifications, cart — 8 pt apart, each carrying a dot. Search field 48 pt,
20 pt margins, 10 pt under the header: 13.5/500 placeholder «ابحث عن منتج أو علامة تجارية» with a
filter icon at the trailing edge. Promo banner 112 pt high, radius 16 pt, 12 pt under the search,
gradient `#0F172A → #1E293B`: eyebrow «عرض الأسبوع» 10.5/700 accent, headline «خصم 10% على
الإلكترونيات» 16/800 white, sub-line «لفترة محدودة» 11 in `#CBD5E1`, and a 999-radius accent pill
«تسوق الآن» at 11/700. Category chip row 34 pt high, 12 pt under the banner, 8 pt gaps, «الكل»
selected. Section header 12 pt under: «الأكثر مبيعًا» 16/700 and «عرض الكل» 12.5/700 accent.
Product grid 10 pt under: 2 columns, 169 pt cards, 12 pt gutter. Each card: 169 pt image plate
(grey gradient, photo inset with 10 pt padding), `10%` badge top-right, heart top-left on a 28 pt
white circle, then 10 pt body padding with a two-line name 12.5/600 in a fixed 32 pt box, a rating
row (12 pt star, rating 11/800, count in brackets) and a price row with the final price 14/800,
the struck price 10 muted, and a 36 pt add control that becomes a stepper once the item is in the
cart. Tab bar 92 pt, four tabs.

**Interactive elements.** Address block (opens the address picker — not designed); three header
icons; search field and its filter icon; banner pill; category chips (filter the grid in place);
«عرض الكل»; product cards; card heart (toggles favourite); card add control (adds, then becomes a
stepper); tab bar.

**Data.** Product feed (name, SKU, thumbnail, category, cost) from the catalogue; price from the
pricing rule; rating and review count are design data, and the catalogue has no source for them
(it carries name, category, photo and cost only).
Address line: the shopper's default address or a prompt to set one. Cart badge count. Catalogue
rows are in `products.py` and `marketo_catalog_full-*.json`; the live feed endpoint is not in this
repo (open question).

**States.** Default (drawn). Loading: skeleton cards, skeleton banner, search and chips still
visible. Empty feed: one line and a retry button in the grid area. Error: `ErrorState` in the grid
area with retry, header and search still usable. Partial: cards fill row by row as data arrives
rather than waiting for all four. Offline: error state; the banner stays if cached.

**Arabic and English notes.** The address block is right-aligned in Arabic and left in English;
the chevron flips. The banner headline is one line at 16 pt in both. Product names are the
catalogue's Arabic names and are long — the two-line clamp with ellipsis is the rule in both
languages.

**Open questions.** (a) `UI_SPEC.md` §5 describes a home with a greeting; `DELTA.md` §3 moves the
greeting to the account screen and adds the address line — the frame follows the DELTA, so the §5
row is stale. (b) All three header icons carry a dot; define what each one counts. (c) Ratings
have no source. (d) Favourites has a header shortcut but no tab; confirm that is intended.

**Strings.** `home.01`–`home.24`.

---

## 17. الأقسام / Categories — frame 18

**Purpose.** Show every category in one grid, with counts, as the way into a listing.

**Entry and exit.** Reached from the tab bar and from «عرض الكل» on Home. A tile opens the
filtered listing (the listing screen itself is not designed). Back gesture returns to Home.

**Layout, top to bottom.** Status bar 44. Header 56: «كل الأقسام» 19/700 and a 40 pt cart icon
with dot. Search field 48 pt, 20 pt margins, «ابحث في الأقسام». Section header 16 pt under:
«تصفّح حسب القسم» 16/700 and «8 أقسام» 12.5/700 accent. Grid 12 pt under: 2 columns, 12 pt
gutter, eight cards each 124 pt high, radius 16 pt, centred inside — 56 pt icon plate (radius
18 pt, `#FFF1EA` fill, 29 pt accent icon), name 13/700 on one line, count «124 منتج» 11/600
muted. Tab bar 92 pt.

**Interactive elements.** Cart icon, search field, the eight tiles, tab bar.

**Data.** Category name, product count, icon per category. Counts are catalogue data; the icon is
a design mapping. Categories come from the catalogue dump; the live endpoint is not in this repo.

**States.** Default (drawn, all eight visible with no clipping). Loading: eight skeleton tiles at
the same 124 pt height so the grid does not jump. Empty: one line and retry. Error: `ErrorState`
in the grid area. Partial: tiles appear as counts arrive, the count hidden until known.

**Arabic and English notes.** Category names are longer in Arabic (أزياء وموضة vs Fashion); the
name is one line at 13 pt, so it scales or ellipsizes rather than wrapping and breaking the equal
card heights the layout depends on.

**Open questions.** (a) The listing a tile opens — grid, sort, filter entry — is not among the 31
frames. (b) `DELTA.md` §3 asks for a filter chip row above this grid; the frame has none. Confirm
whether it belongs here or only on the listing.

**Strings.** `categories.01`–`categories.24`.

---

## 18. عوامل التصفية / Filters — frame 19

**Purpose.** Narrow a listing by price, category, size, colour and two merchandising flags.

**Entry and exit.** Reached from the filter icon on Home or Categories. «اعرض 124 منتج» applies
and returns to the listing. «مسح الكل» clears every filter in place. Back gesture returns without
applying.

**Layout, top to bottom.** Status bar 44. Header 56: back button, «عوامل التصفية» 18/700, and
«مسح الكل» 12/800 accent at the trailing edge. Applied block: «عوامل التصفية المطبقة — 3» 11/700
muted, then removable chips (999 radius, `#FFF1EA` fill, `#FFD8C7` border, 11/700 in `#9A3412`,
× at 11/900 accent). Price card 14 pt padding, radius 16 pt: «نطاق السعر» 13/800, two 44 pt range
fields («من» 500, «لـ» 1,500), a 6 pt track with the span in accent and two 18 pt handles, and a
0 / 5,000 scale at 10 pt. Category block: 13/800 title and four chips (الكل selected، إلكترونيات،
أزياء، منزل). Size block: five 42 × 36 pt boxes S–2XL, M and L selected. Colour block: six 32 pt
swatches, the first ringed in accent. Merchandising card 12 pt padding with two rows («الأكثر
مبيعًا» on, «وصل حديثًا» off), each with a 44 × 25 pt toggle. Sticky bottom: 56 pt primary
«اعرض 124 منتج», 12 pt top padding, 34 pt bottom.

**Interactive elements.** Back, «مسح الكل», each chip's ×, both price fields, both slider handles,
four category chips, five size boxes, six swatches, two toggles, the apply button.

**Data.** Filter facets and values, plus the result count on the button. Facets come from the
catalogue's category data; size and colour have no catalogue source (the catalogue carries name,
category, photo and cost only), so they are design facets until it does. The count comes from the listing query, which is
not in this repo.

**States.** Default (three filters applied, as drawn). None applied: the applied block collapses
and the header count disappears. Count loading: the button shows a spinner and keeps its width.
Zero results: the button reads «لا توجد نتائج» and stays enabled so the shopper can clear. Error:
the button shows a retry line.

**Arabic and English notes.** Size letters stay Latin and LTR inside an RTL row. The price scale
is LTR. The applied chips must wrap, not scroll: three chips at Arabic length already fill the row.

**Open questions.** (a) Size and colour cannot change results without catalogue data — decide
whether they ship as placeholders or wait. (b) The frame draws filters as a full screen;
`UI_SPEC.md` §5g calls it a sheet with a 24 pt radius. A screen is what is drawn.

**Strings.** `filters.01`–`filters.18`.

---

## 19. المنتج / Product — frame 20

**Purpose.** Sell one product: photo, price with the struck price, the variants that exist, and
one clear way to add it to the cart.

**Entry and exit.** Reached from any product card. «أضف إلى السلة» adds and stays. The cart icon
goes to Cart. Back gesture returns to the previous screen with its scroll position kept.

**Layout, top to bottom.** Status bar 44. Gallery 262 pt: gradient `#FFF7F2 → #FFEDE3`, the photo
at 250 pt, back and cart buttons at 40 pt on white, 20 pt from the top, and a three-dot indicator
at the bottom (active dot 18 × 5 pt). White sheet starting 16 pt up over the gallery, 20 pt top
corners, 14 pt top padding, 20 pt side margins: category label 11/700 accent; name 16.5/800 line
height 1.45; rating row 11.5/600 (13 pt star, rating 11/700 ink, «· 67», «تقييم», «متوفر» in
success green pushed to the end); price tag at 24 pt (final, struck, `10%`); a 1 pt divider;
description 11.5/600 muted line height 1.75; the colour row (12.5/700 label, 22 pt swatches) only
when the product has colours; the attribute chip row (each chip flexes, 34 pt high, radius 8 pt)
only when the product has attributes; the quantity row (12.5/700 label and the 34 pt stepper, minus
disabled at 1); feature bullets, each a 5 pt accent dot with 11.5/600 text. Pushed to the bottom of
the sheet, a 1 pt divider and two promise lines at 11.5/600: shipping and returns. Sticky action
bar: 1 pt top border, 12 pt padding, 30 pt bottom; «الإجمالي» 10.5/600 with the price at 18 pt, and
the 56 pt «أضف إلى السلة» button with a cart icon.

**Interactive elements.** Back, cart icon, gallery (swipe, three images), colour swatches, attribute
chips, quantity stepper, «أضف إلى السلة».

**Data.** Name, SKU, category, photo(s), description, bullets, colours, attributes, stock, price
from the rule, rating from the design hash. The catalogue has name, category, photo and cost;
colours, attributes and bullets have no catalogue source (the catalogue carries name, category,
photo and cost only) and appear only when present.

**States.** Default (drawn: a product with colours, chips and bullets). Loading: gallery skeleton
then text skeleton lines. Error: `ErrorState` over the sheet with retry. Out of stock: the sticky
button reads «غير متوفر» and is disabled, the availability line turns to the error tone. No
variants: the colour row and chip row collapse and the gallery block moves up — the steamer state,
and the common case. Added: the button confirms briefly and the cart badge increments.

**Arabic and English notes.** Catalogue names are long: two lines in the sheet, ellipsis after. The
`10%` badge and struck price are LTR. The description is the longest text and is the one block that
scrolls; it must not push the sticky bar off.

**Open questions.** (a) The frame shows colours, attributes and bullets, but the catalogue carries
none of them; frame 20 as shipped is the steamer with all three collapsed. Which is the reference
for build? (b) Shipping is stated here as 25 EGP with free delivery over 1,000, while the cart
shows shipping as free and onboarding promises free delivery above 1,000 — one rule has to win.
(c) Reviews have no source and no screen; the rating row is not tappable in the design.

**Strings.** `product.01`–`product.17`.

---

## 20. السلة / Cart — frame 21

**Purpose.** Review the cart, change quantities, and go to checkout.

**Entry and exit.** Reached from the tab bar, the header cart icon and the product screen.
«إتمام الطلب — 1,615 جنيه» goes to Checkout. Back gesture returns to the previous screen. Removing
the last item switches this screen to its empty state (screen 30, described inside this screen's
states).

**Layout, top to bottom.** Status bar 44. Header 56: «سلة التسوق» 19/700 with «3 منتجات» 11/600
muted under it, and a 40 pt trash button. Line items, 20 pt margins, 10 pt apart: each card 10 pt
padding, radius 16 pt, a 64 pt thumbnail (radius 8 pt), name 12.5/700 two lines max, variant line
10.5/600 muted, then a row with the price 13/800 and the 34 pt stepper. Free-shipping strip 10 pt
under the last item: `#ECFDF5` fill, `#BBF7D0` border, radius 12 pt, 10/12 pt padding, 16 pt check,
«توصيل مجاني — طلبك فوق 1,000 جنيه» 11.5/700 in `#166534`, and a 4 pt bar filled to 100%. Coupon
row 48 pt high, radius 16 pt: «هل لديك كود خصم؟» 12.5/600 muted and «تطبيق» 12.5/700 accent.
Summary card 12 pt padding: «المجموع الفرعي» and value at 12.5, «الشحن» with «مجاني» in success
green, a 1 pt divider, «الإجمالي» 13.5/800 with the value at 16/800. Sticky bottom: 1 pt top
border, 12 pt padding, 34 pt bottom; an ETA line («يصل خلال 3 إلى 5 أيام عمل — التوصيل مجاني») at
11.5/700 and the 56 pt primary button «إتمام الطلب — 1,615 جنيه».

**Interactive elements.** Trash (clears the cart; the confirm dialog is not designed), each
stepper (minus disabled at 1, and at 0 the line is removed), the coupon row, «إتمام الطلب».

**Data.** Cart lines (product, variant, quantity, unit price), subtotal, shipping, total, item
count. All money comes from the pricing rule and one cart source so cart, checkout and success
cannot drift. The cart is app state, not catalogue data.

**States.** Default (three items, as drawn). Empty: 96 pt icon circle, «سلة التسوق فارغة» 19/800,
one line of body, a 56 pt «تسوق الآن» button, the free-shipping footnote, and the tab bar with
السلة active. Loading: skeleton rows at 84 pt each plus a skeleton summary. Error: `ErrorState` in
the list area with the sticky bar hidden. Price changed since the item was added: a one-line banner
above the summary stating the new price.

**Arabic and English notes.** Money is «1,615 جنيه» in Arabic and «1,615 EGP» in English from one
formatter; the number is LTR inside an RTL sentence. The ETA line is the longest string in the
sticky area and is one line in both languages at 11.5 pt.

**Open questions.** The strip is drawn full at a 1,615 subtotal; define the partial state for a
smaller cart: copy, bar fill and the amount left.

**Strings.** `cart.01`–`cart.17`, and `cart-empty.01`–`cart-empty.08` for the empty state.

---

## 21. إتمام الطلب / Checkout — frame 22

**Purpose.** Confirm address, delivery, payment and the money, then place the order.

**Entry and exit.** Reached from Cart (20). «تأكيد الطلب — 1,615 جنيه» places the order and goes
to Success (23). «تغيير» opens the address list (not designed). Back gesture returns to Cart with
the cart unchanged.

**Layout, top to bottom.** Status bar 44. Header 56: a 36 pt back button, «إتمام الطلب» 17/700, and
a three-step indicator — an 18 pt success circle with a check, a 24 pt accent connector, an 18 pt
accent circle «2», a 24 pt grey connector, an 18 pt grey circle «3». Body, 20 pt margins, 8 pt
apart: «عنوان التوصيل» 13.5/700; address card 12 pt padding with a 34 pt accent-tinted pin tile,
«المنزل» 12.5/700, the address at 10.5/600 over two lines, «تغيير» 11.5/700 accent;
«طريقة التوصيل» 13.5/700; the delivery card (34 pt truck tile, «توصيل قياسي» 12.5/700, «3–5 أيام
عمل · 25 جنيه، مجاني فوق 1,000 جنيه» 10.5/600, «مجاني» 12/800 success); «الدفع» 13.5/700; two
radio rows 10/12 pt padding — «بطاقة بنكية» with «•••• 4242 — تنتهي 09/28» selected (accent border,
18 pt filled radio with a check) and «الدفع عند الاستلام» with «ادفع للمندوب» unselected; the
summary card 12 pt padding with «المجموع الفرعي» 1,615, «كود خصم» «لا يوجد», «الشحن» «مجاني», a
1 pt divider and «الإجمالي» 1,615 at 15.5/800. Sticky bottom: 1 pt top border, 12 pt padding, 34 pt
bottom, 56 pt primary «تأكيد الطلب — 1,615 جنيه».

**Interactive elements.** Back, «تغيير» (address), the delivery card (only if a second method
exists), both payment rows (exclusive), «تأكيد الطلب».

**Data.** Default address, delivery method and fee, payment method, subtotal, coupon, shipping,
total. Addresses and payment methods are account data; the card is a stored token and the design
shows only last four digits and expiry. Order creation is an open question — no order API is in
this repo.

**States.** Default (card selected, as drawn). No address saved: the card becomes an "add an
address" row and the button disables until one exists. Placing: button spinner, form read-only.
Failure: error banner above the button with a retry line, cart preserved. Success: goes to 23. Cash
on delivery: no fee added, button label unchanged.

**Arabic and English notes.** The card mask and expiry are LTR. The step indicator mirrors its
order in English while the digits stay LTR. The address is the longest text and clamps to two lines.

**Open questions.** The delivery row states «25 جنيه، مجاني فوق 1,000 جنيه» and then «مجاني» in
green; the settled rule is 25 EGP and free above 1,000 EGP in one line, so the frame shows one rule,
never a fee line and a free line at once. Whether a guest can check out without an account is not
shown; no sign-in gate appears anywhere in cart or checkout.

**Strings.** `checkout.01`–`checkout.21`.

---

## 22. النجاح / Success — frame 23

**Purpose.** Confirm the order went through and say what happens next.

**Entry and exit.** Reached from Checkout (21) after a successful order. «تتبع الطلب» goes to order
tracking (screen 28). «متابعة التسوق» goes to Home. Back gesture goes to Home, not back to
checkout, because the cart is now empty.

**Layout, top to bottom.** Status bar 44. No header. Content, 8 pt top and 20 pt side padding,
12 pt gaps: an 88 pt success circle (`#ECFDF5`) holding a 60 pt green circle with a 30 pt check;
«تم تأكيد طلبك!» 21/800; a two-line body 12.5/600 centred; an order-number chip on `#F1F5F9`,
radius 10 pt, «رقم الطلب» 11.5/600 muted with «#MK-10245» 13/800 LTR; an ETA card (36 pt truck
tile, «التوصيل المتوقع» 10.5/600, «خلال 3 إلى 5 أيام عمل» 12.5/700); a summary card 12 pt padding
with «المنتجات» «3 منتجات», «طريقة الدفع» «بطاقة بنكية •••• 4242», «كود خصم» «لا يوجد», «الشحن»
«مجاني», a 1 pt divider and «الإجمالي المدفوع» 1,615 at 15/800. Pushed to the bottom: the 56 pt
primary «تتبع الطلب» with a truck icon and the 56 pt secondary «متابعة التسوق», 10 pt apart,
16 pt above the bottom edge.

**Interactive elements.** «تتبع الطلب», «متابعة التسوق». Nothing else is tappable; the order number
is not copyable in the design.

**Data.** Order number, ETA, item count, payment label, coupon, shipping, total paid — the response
of the order just placed. Nothing is recomputed here.

**States.** Default (drawn). A failure never reaches this screen; it stays on Checkout. Missing ETA:
the ETA card is hidden and the summary moves up. Cash on delivery: the payment row reads «الدفع عند
الاستلام» and «الإجمالي المدفوع» becomes «الإجمالي المستحق».

**Arabic and English notes.** The order number is LTR in both. The body wraps to two lines in
Arabic and fits one in English, so it must not be fixed-height.

**Open questions.** (a) Tracking now has a screen (28) but no status source behind it yet. (b) The
order can be reached again only through My orders (27), which needs the same order service.

**Strings.** `success.01`–`success.18`.
---

## 23. المفضلة / Favourites — frame 24

**Purpose.** Keep the products a shopper saved, in the same card grid as the rest of the shop.

**Entry and exit.** Reached from the heart shortcut in the Home header and from the «المفضلة» row on
the account screen. A card opens the product. Back gesture returns to wherever it was opened from.
Removing the last saved product switches this screen to its empty state (frame 25, below).

**Layout, top to bottom.** Status bar 44. Top bar 56: back button, «المفضلة» 18/700, and «4 منتجات»
11.5/700 muted at the trailing edge. Filter chip row 4 pt under: «الكل» selected, «تحت 500»,
«عليها خصم», 34 pt high, 8 pt gaps. Grid 12 pt under, 20 pt margins: two columns, 169 pt cards,
12 pt gutter, the same `ProductCard` as Home with the heart filled in accent. Tab bar 92 pt.

**Interactive elements.** Back, three filter chips, the cards, each card's filled heart (removes from
favourites), each card's add control.

**Data.** The shopper's saved product list resolved to full catalogue rows plus the pricing rule.
Saved state is account data; the products come from the catalogue.

**States.** Default (four saved, as drawn). Empty: 104 pt accent-tinted heart circle, «لا توجد منتجات
في المفضلة» 19/800, one line of body, a 56 pt «تسوق الآن» button to Home. Loading: skeleton cards.
Error: `ErrorState` in the grid area. Partial: cards render as the saved list resolves, the header
count updates last.

**Arabic and English notes.** «4 منتجات» needs the right plural form per count in both languages;
the chip labels are short in both. Grid, gutter and card are identical to Home, so one component
serves both.

**Open questions.** (a) The frame shows the account tab active on this screen, which is wrong, and
there is no favourites tab; decide how this screen sits in the tab bar. (b) The empty state has no tab
bar while the filled state does — one of the two is wrong. (c) «عليها خصم» filters by discount, but
every product carries 10%, so it is a no-op until discounts vary per product.

**Strings.** `favourites.01`–`favourites.14`, and `favourites-empty.01`–`favourites-empty.04` for the
empty state.

---

## 24. حسابي / My account — frame 26

**Purpose.** The shopper's profile, orders, addresses and settings, and the way out.

**Entry and exit.** Reached from the tab bar. The avatar opens the profile-photo sheet (frame 27,
described below). «عناوين التوصيل» leads to the address list and then New address (25).
«تسجيل الخروج» returns to Sign in. Back gesture returns to Home.

**Layout, top to bottom.** Status bar 44. Header 56: «حسابي» 19/700 and a 40 pt settings icon.
Profile card 14 pt padding, radius 16 pt: a 56 pt avatar with a 22 pt ink camera badge (white 2 pt
ring) at the bottom-left, name 14/800, email 11/600 muted 2 pt under, and a «تعديل» pill at the
trailing edge (11/700 accent, `#FFF1EA` fill, `#FFD8C7` border, 999 radius). Stats card 12 pt vertical
padding: three equal columns — «12 طلبات», «3 عناوين», «8 مفضلة» — each number 15/800 with a 10.5/600
muted label, 1 pt dividers between. Menu card, radius 16 pt, seven rows at 50 pt each with a 1 pt
`#F1F5F9` divider: طلباتي، عناوين التوصيل، المفضلة، الإشعارات، اللغة (its value «العربية» / «English»
at the trailing edge), الإعدادات، المساعدة والدعم — each with a 30 pt icon tile (radius 9 pt,
`#F1F5F9`), the label 12.5/600 and a 15 pt chevron. Sign-out card 46 pt high, «تسجيل الخروج» 12.5/700 in red with a 17 pt icon. Tab bar 92 pt
with حسابي active.

**Interactive elements.** Settings icon, avatar and camera badge (photo sheet), «تعديل» (profile
editing — not designed), the three stats (not tappable in the design), seven menu rows, sign-out.

**Data.** Name, email, avatar, order count, address count, favourites count — all account data; the
counts come from the same sources as the orders, addresses and favourites screens.

**States.** Default (drawn). Guest: the profile card becomes a sign-in prompt and account-only rows
are hidden; the design does not show this state. Loading: skeleton profile and stats cards, menu rows
usable. Error loading counts: a dash rather than a zero. Photo present or absent: the photo or the
default person icon on `#FFF1EA`, both 56 pt.

**Arabic and English notes.** The email is LTR inside an RTL row. Row labels are short in both
languages. Chevrons mirror. The sign-out row is the only red text on the screen.

**Open questions.** (a) The frame shows a placeholder address «ahmed.mekawy@mail.com» and counts
12 / 3 / 8 with no source; replace with real data before build. (b) «طرق الدفع» was removed from this screen:
with cash on delivery as the only method there is nothing behind it. (c) The rows that open the
screens with no frame now have destinations: طلباتي 27, الإشعارات 29, الإعدادات 31, المساعدة والدعم 30,
and اللغة opens the language sheet 32.

**Strings.** `my-account.01`–`my-account.17`, and `profile-photo.01`–`profile-photo.27` for the photo
sheet described below.

**Profile photo sheet (frame 27), a state of this screen.** A scrim `rgba(15,23,42,.45)` over the
account screen with a white sheet from the bottom, 22 pt top corners (spec says 24 pt), 10 pt top
padding and 20 pt side margins, 34 pt bottom: a 40 × 4 pt grabber, a 62 pt avatar with a 24 pt camera
badge, «صورة الحساب» 13.5/800 with «بدون صورة، نعرض الصورة الافتراضية» 11/600 under it, a 26 pt
default-avatar chip labelled «افتراضي» at the trailing edge, then three 56 pt rows — «الكاميرا» /
«التقط صورة جديدة», «معرض الصور» / «اختر صورة من جهازك», «إزالة الصورة» / «ستعود إلى الصورة
الافتراضية» in red — and a 56 pt secondary «إلغاء». Interactive: each row, «إلغاء», and the scrim
(dismisses). States: with a photo (drawn) and without one, where «إزالة الصورة» disables. Open
question: whether a crop step is needed before saving; the design has none.

---

## 25. عنوان جديد / New address — frame 28

**Purpose.** Add a delivery address, with the map as a shortcut that fills the street fields.

**Entry and exit.** Reached from «عناوين التوصيل» on the account screen (24) and from the address list
behind «تغيير» on checkout. «حفظ العنوان» saves and returns to the list. «افتح» goes to the map picker
(26). Back gesture returns without saving.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button and «عنوان جديد» 18/700. Intro line
11.5/600 muted: «يصل الطلب إلى العنوان بالضبط، فاملأه بدقة.» Three select fields 8 pt apart, each
label 11.5/700 and field 48 pt with a chevron: «الدولة» مصر; «المحافظة» الدقهلية with the hint
«27 محافظة»; «المدينة / المركز» المنصورة with the hint «12 مدينة». A two-column row 10 pt apart:
«رقم المبنى» 12 and «الدور» 3. «الشارع» شارع الجيش. «علامة مميزة» with the hint «اختياري». A map row
10/12 pt padding on `#F1F5F9`, radius 12 pt: a 30 pt ink tile with a map icon, «افتح الخريطة،
وستمتلئ حقول الشارع والمبنى تلقائيًا.», and «افتح» 11.5/800 accent. Sticky bottom: 1 pt top border,
12 pt padding, 34 pt bottom, 56 pt primary «حفظ العنوان».

**Interactive elements.** Back, three dependent selects (country → governorate → city), building
number, floor, street, landmark, the map row, «حفظ العنوان».

**Data.** Country list, the 27 Egyptian governorates and their cities, bundled so the cascade works
offline (`UI_SPEC.md` §5e). Saved addresses are account data.

**States.** Default (drawn, Egypt selected). Cascade loading: the dependent select shows a spinner in
place. Empty city list: the city select is disabled with one line of explanation. Validation: a
missing street or building number marks the field and disables save. Saving: button spinner. Saved:
returns to the list. Map returned an address: street and building fill in and the map row shows the
resolved address instead of the hint.

**Arabic and English notes.** Numeric fields stay LTR. Governorate and city names come from the
bundled list, which must carry both languages; Arabic names are longer and the selects truncate
rather than wrap.

**Open questions.** (a) The map row and the map screen both fill the same fields; define which wins
if the shopper edits by hand afterwards. (b) There is no phone field on the address, though a courier
needs one — confirm it comes from the account. (c) There is no "default address" control anywhere,
yet Home and checkout both assume one.

**Strings.** `new-address.01`–`new-address.20`.

---

## 26. الموقع على الخريطة / Pick on map — frame 29

**Purpose.** Let the shopper drop a pin so the address fills itself.

**Entry and exit.** Reached from the map row on New address (25). «تأكيد الموقع» returns to the form
with the street and building filled. «تعديل» returns to the form to edit the resolved address by
hand. Back gesture returns to the form without changing it.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button and «حدد موقعك على الخريطة»
18/700. Map canvas fills the space down to the bottom card: OpenStreetMap tiles, a 44 pt search field
12 pt from the top with 16 pt side insets, a centre pin (34 pt accent teardrop with a shadow, an
11 pt white centre, a soft ground shadow) with a dark address bubble above it («شارع الجيش —
المنصورة» 11/700, radius 8 pt), a 44 pt recentre button 16 pt from the bottom right, and
«© OpenStreetMap» at 8.5 pt bottom-left. Bottom card: 1 pt top border, 14 pt padding, 20 pt sides,
34 pt bottom: a 34 pt accent-tinted pin tile, the resolved address 12.5/800, a meta line 10.5/600
(«مبنى 12 · الطابق الثالث · أمام صيدلية العزبي»), «تعديل» 11.5/800 accent, then the 56 pt primary
«تأكيد الموقع».

**Interactive elements.** Back, the search field, the map (pan and zoom), the recentre button,
«تعديل», «تأكيد الموقع».

**Data.** Map tiles and geocoding from OpenStreetMap, free and keyless (`UI_SPEC.md` §5f). The
resolved address is a reverse-geocode result. Nothing from the catalogue.

**States.** Default (pin placed, address resolved). Locating: the pin pulses and the bubble reads
«جارٍ تحديد العنوان…». No permission or no fix: the map stays, the pin drops at a default city
centre, one line asks the shopper to move it. Geocode failed: the bubble shows coordinates and the
address card asks for manual entry. Offline: a muted map with the attribution kept and the confirm
button disabled.

**Arabic and English notes.** Street names come from OpenStreetMap and are usually Arabic-only, so
the English build shows Arabic map labels: a data limitation to state, not a translation bug.
Coordinates and attribution stay LTR.

**Open questions.** (a) OpenStreetMap tiles carry no usage guarantee for a commercial app at scale;
`UI_SPEC.md` §5f chose them deliberately, but the tile policy needs a decision before launch.
(b) Reverse geocoding needs a service; neither the design nor the spec names one.

---

## States that are not screens

These frames exist in the set but belong inside another screen; building them as separate routes
would duplicate logic.

- **السلة فاضية / Cart (empty), frame 30** — the empty state of Cart (20): headline, one line, one
  button back to Home, the free-shipping footnote.
- **المفضلة فاضية / Favourites (empty), frame 25** — the empty state of Favourites (23).
- **لا نتائج للبحث / Search (no results), frame 31** — one state of search, entered from Home (16)
  and Categories (17). Search is one screen with four states: results, no results (drawn here),
  loading, error. The drawn state shows the query in the field, the query as a selected chip, a
  headline naming the term, one line of advice and a «امسح البحث» pill.
- **حالات الرسائل / Message states, frame 16** — the shared message set every screen reuses: wrong
  code, expired code, too many attempts, resend countdown, email in use, phone in use. Each is one
  short Arabic sentence with a smaller English line in the error, warn or mute tone. A component
  sheet, not a route.

Two states have no frame of their own and are described inside their screens: the loading skeleton
and the error state. Both exist as components in the design system.

---

## Where the frames and the written spec disagree

Listed once here because each affects more than one screen. Where `main` has settled the rule, the
rule is written below; the rest are open questions, not decisions:

1. **Frame numbering.** `UI_SPEC.md` §5 still lists the first 26-frame batch (3-slide onboarding, a
   phone-only login without the verification screens, different numbering); §15 lists the current 31.
   The frames follow §15 and §5 should be read as superseded.
2. **Input height.** `DELTA.md` §1 says 52 pt; every built field is 48 pt, and the sign-in phone field
   is 56 pt. Pick one and apply it everywhere.
3. **Sheet radius.** `DELTA.md` §1 says 24 pt; the profile-photo sheet and the onboarding art panels
   are built at 22 pt.
4. **Delivery money.** Settled: standard delivery is 25 EGP and free above 1,000 EGP, stated in one
   line on the screen. The product page's fee sentence and the «مجاني» beside it on checkout are that
   same rule, so a screen shows one line and never a fee line and a free line at the same time.
5. **Verification codes.** Settled: every verification code is 6 digits. Sign-in is an email or a
   phone number plus a password; a code is sent once, when a phone number or an email is added, to
   prove it belongs to that person, and it is never part of signing in.
6. **Error copy.** The `ErrorState` component's line is Egyptian colloquial («اتأكد من اتصالك
   بالإنترنت وأعد المحاولة.»), which breaks the Fusha rule in `UI_SPEC.md` §12 and needs a rewrite
   before the component ships.
7. **Dark mode.** `DARK_TOKENS.md` is the single source for the palette, no screen is built in dark,
   and `UI_SPEC.md` §11 says no screen may ship light-only — the two statements cannot both stand.
8. **Figma status.** The Figma file holds the seven-screen import from 10:11 today and none of the
    corrections since. This document describes the PNG set, not that file.

## String keys

Every screen's strings are in `docs/design/ARABIC_STRINGS.md`, keyed by screen slug and numbered in
reading order; the key range for each screen is given under that screen above. The table holds
Arabic and English side by side, with a `promise` flag on the commercial promises that must stay
visible on the screen that makes them: the 10% offer, free shipping above 1,000 EGP, a 14-day return
window, and cash on delivery. Numerals are Latin throughout, in both languages.

---

# Screens with no frame — specified in words only

The seven screens below have no frame in the 31-frame set and no PNG. They are written down so the
local agent can build them, and they are drawn from the components that already exist: the card, the
row, the chip, the banner, the empty state, the primary and secondary buttons, the top bar and the tab
bar. **These seven are the screens built from words alone: where a comparable screen has a frame, the
look must follow the closest framed screen named at the end of each section, and where the app has no
data for something, that is an open question, not an invented source.** Their string keys are proposed
here and are not yet in `docs/design/ARABIC_STRINGS.md`.

## 27. طلباتي / My orders — no frame

**Purpose.** List the shopper's orders newest first, with the status and the total, and open one.

**Entry and exit.** Reached from the account screen's «طلباتي» row (24). A card opens Order tracking
(28). Back gesture returns to the account screen. After a successful order the shopper reaches this
screen only by going back to the account first; the design does not push them here.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button and «طلباتي» 18/700. List, 20 pt
margins, 12 pt gaps: each order card radius 16 pt, 12 pt padding — first row the order number in LTR
12/800 and, at the trailing edge, a status pill 24 pt high, radius 999, 10.5/800 in the tone that
matches the status (success tint for delivered, accent tint for in transit, muted for cancelled);
second row the date 10.5/600 muted; third row up to three 40 pt item thumbnails 6 pt apart with a
«+2» chip when there are more; fourth row the total 13/800 with a 15 pt chevron. No tab bar; this is a
pushed screen. Empty state: the shared empty pattern — 104 pt circle on `#FFF1EA` with a box icon,
«لا توجد طلبات بعد» 19/800, one line of body, a 56 pt «تسوق الآن» button to Home.

**Interactive elements.** Back, each order card, the empty-state button, pull to refresh.

**Data.** Order number, date, status, total, item count and item thumbnails. Thumbnails and totals
resolve from the same catalogue and pricing source as the cart. The order list itself needs an order
service, and this repo has none (open question).

**States.** Default. Loading: three skeleton cards at 132 pt each. Empty (above). Error: `ErrorState`
in the list area with a retry button. Partial: cards render as pages arrive, newest first, with a
spinner row at the bottom while more load.

**Arabic and English notes.** Order numbers stay LTR. Status names are short in both languages
(«قيد التحضير» / "Preparing", «في الطريق» / "On the way", «تم التسليم» / "Delivered", «ملغي» /
"Cancelled"). Dates follow the locale. The status pill must not push the order number off the row when
the English status word is long.

**Closest existing screen.** Favourites (23): the same card list, the same header and the same empty
state.

**Open questions.** (a) No order service is named anywhere in this repo, so the list, its statuses and
its paging are unspecified. (b) The status vocabulary is undefined; the four words above are a
proposal. (c) Whether a cancelled or returned order stays in the list is undecided.

**Proposed strings.** `my-orders.01`–`my-orders.14`.

---

## 28. تتبع الطلب / Order tracking — no frame

**Purpose.** Show one order's progress and what is in it, so the shopper does not have to ask.

**Entry and exit.** Reached from an order card in My orders (27) and from «تتبع الطلب» on Success (23).
Back gesture returns to where it was opened from. Nothing here closes the order; cancelling is not
designed.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button, «تتبع الطلب» 18/700, and the order
number in LTR 11.5/700 muted at the trailing edge. Body, 20 pt margins, 12 pt gaps: a status card,
radius 16 pt, 14 pt padding, holding a four-step vertical timeline — each step a 20 pt circle (accent
filled for done, `#E2E8F0` outlined for pending, 1 pt connector between), the step name 12.5/700 and a
timestamp 10.5/600 muted under it: تم تأكيد الطلب · قيد التحضير · في الطريق · تم التسليم; an ETA card
(36 pt truck tile, «التوصيل المتوقع» 10.5/600, the date 12.5/700), the same component as Success; an
items card listing the order's lines as the cart shows them (64 pt thumbnail, name 12.5/700 two lines,
variant 10.5/600 muted, «× 1» and the line price 13/800) with no stepper and no trash; an address card
built like checkout's; a money card with the four rows and the total from the order, not recomputed;
and a support row «تحتاج مساعدة في الطلب؟» 12/700 with «المساعدة والدعم» 11.5/800 accent opening
screen 30.

**Interactive elements.** Back, the support row. Nothing else is tappable: the timeline is read-only
and the items are not links in the design.

**Data.** Status history, ETA, lines, address, payment method and totals. All of it is the order
record; the totals must come from the order and never be recalculated, or a later price change would
rewrite history. Courier-level tracking needs a courier integration (open question).

**Status values, and where they come from.** Five values, and only five, appear on this screen:
`confirmed` («تم تأكيد الطلب» / Order confirmed), `preparing` («قيد التحضير» / Preparing), `on_the_way`
(«في الطريق» / On the way), `delivered` («تم التسليم» / Delivered), and `cancelled` («ملغي» /
Cancelled), which replaces the timeline instead of sitting on it. Each carries the timestamp at which
the order entered it, and the timeline fills every step up to the current one. **The app has no source
for order status today.** These five values are the design's proposal for the backend contract, not a
reading of an existing service: the order service that would return them is not in this repo, so the
vocabulary, the transition order, and whether a courier adds finer steps are all open questions until
that service exists.

**States.** Default. Loading: skeleton status card and skeleton item rows. Error: `ErrorState` in place
of the timeline with a retry, the items still shown if cached. Delivered: last step filled, the ETA
card replaced by «تم التسليم في» with the date. Cancelled: the timeline replaced by a single cancelled
banner in the error tone, the money card kept.

**Arabic and English notes.** Order numbers, quantities and prices stay LTR. The timeline connectors
mirror in English while the step order does not. Step names fit one line at 12.5 pt in both languages;
«قيد التحضير» is the longest in Arabic.

**Closest existing screen.** Checkout (21) for the cards and the money block, Success (23) for the ETA
card, Cart (20) for the item rows.

**Open questions.** (a) The order service is missing, so the five status values above are a proposal to
be confirmed with the backend, not a description of it. (b) Whether the shopper can cancel or return
from here is undecided and there is no control for it. (c) Courier tracking is not in the design; it
needs a courier integration first.

**Proposed strings.** `order-tracking.01`–`order-tracking.16`.

---

## 29. الإشعارات / Notifications — no frame

**Purpose.** Show order updates and offers in one list, with what is unread marked.

**Entry and exit.** Reached from the bell icon in the Home header (16), which carries a dot while
anything is unread, and from the account screen's «الإشعارات» row (24). Tapping an item opens what it is
about: an order goes to 28, an offer to the product or listing. Back gesture returns to where it was
opened from.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button, «الإشعارات» 18/700, and «تعليم الكل
كمقروء» 11.5/800 accent at the trailing edge. List, 20 pt margins, 10 pt gaps: each row a card at
72 pt minimum, radius 16 pt, 12 pt padding — a 34 pt icon tile (accent tint for orders, ink tint for
account, accent for offers), the title 12.5/700 on one line, the body 11/600 muted clamped to two
lines, the time 10/600 in `#94A3B8`, and an 8 pt accent dot at the trailing edge when unread. Unread
rows are white cards; read rows drop to the background colour with a 1 pt border. Empty state: 104 pt
circle with a bell icon, «لا توجد إشعارات» 19/800, one line, no button.

**Interactive elements.** Back, «تعليم الكل كمقروء», each row, and swipe-to-delete if the platform
supports it (not in the design).

**Data.** Notification list: type, title, body, timestamp, read state and the target it opens. Needs a
notification service, and nothing in this repo provides one (open question). The bell dot on Home reads
the unread count from the same source.

**States.** Default. Loading: skeleton rows. Empty (above). Error: `ErrorState` with retry. Partial:
rows render as pages arrive. Unread versus read is a row state, not a separate screen.

**Arabic and English notes.** Times are relative («قبل 5 دقائق» / "5 minutes ago") up to a day, then a
date; both need the locale. Bodies come from the service and may be long: two lines, ellipsis.

**Relative times.** «قبل {n} دقائق» and «قبل {n} ساعات» are Arabic plural categories, not one string: the
table carries the 3 to 10 form, and the code selects the right form for every count, including 1, 2 and
11 and above.

**Closest existing screen.** The account screen's menu card (24) for the row rhythm, and the message
states sheet (16) for the icon-tile plus text pattern.

**Open questions.** (a) No notification service exists in this repo. (b) Whether notifications are
in-app only or also push, and what each type may send, is undecided. (c) How long a notification stays
in the list is undecided.

**Proposed strings.** `notifications.01`–`notifications.10`.

---

## 30. المساعدة والدعم / Help and support — no frame

**Purpose.** Answer the questions a shopper has before they need a person.

**Entry and exit.** Reached from the account screen's «المساعدة والدعم» row (24) and from the support
row on Order tracking (28). A contact row opens the dialler, WhatsApp or the mail composer. Back
gesture returns to where it was opened from.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button and «المساعدة والدعم» 18/700. Search
field 48 pt, 20 pt margins, «ابحث في الأسئلة الشائعة». Section header «الأسئلة الشائعة» 16/700 16 pt
under. Question list, 20 pt margins, radius 16 pt card, rows 52 pt with a 1 pt divider: the question
12.5/700 and a chevron that rotates when the answer opens; the answer 11.5/600 muted, line height 1.9,
10 pt under the question on a `#F8FAFC` strip. Then «تواصل معنا» 16/700 and three rows in one card:
«واتساب» / «اتصل بنا» / «البريد الإلكتروني», each 52 pt with a 34 pt icon tile, the label 12.5/700 and
the destination in LTR 11/600 muted. Last, the working hours 10.5/600 muted.

**Interactive elements.** Back, search field, each question row (expands in place, one open at a time),
each contact row.

**Data.** The FAQ is static content bundled in the app, so no service is needed. Contact details (phone,
WhatsApp number, support email) belong to the store's settings, not to the app (open question).

**States.** Default. Search with no match: one line and a «امسح البحث» pill, the same pattern as the
search no-results frame (31). Loading and error do not apply while the content is bundled; if the FAQ is
served remotely later, a skeleton list and `ErrorState` are needed.

**Arabic and English notes.** Each language carries its own FAQ text; the questions answer the same
thing but are not word-for-word translations. Phone numbers, the email and the WhatsApp number stay
LTR. Answers are the longest strings in the app: they wrap freely and the row grows, with no fixed
height.

**Closest existing screen.** Filters (19) for the sectioned card layout, and the message states sheet
(16) for the one-sentence answer tone.

**Open questions.** (a) Which phone number, WhatsApp number and email the store publishes, and whether
WhatsApp is a chat link or a number. (b) Who writes the FAQ content; nothing exists yet and it must not
be invented in the build. (c) Whether a contact form is needed instead of, or as well as, the three
contact rows.

**Proposed strings.** `help.01`–`help.20`, plus one key pair per FAQ entry as the content is written.

---

## 31. الإعدادات / Settings — no frame

**Purpose.** Hold the switches the app actually has, and nothing else.

**Entry and exit.** Reached from the account screen's «الإعدادات» row (24). Back gesture returns to the
account screen. Every change applies immediately; there is no save button.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button and «الإعدادات» 18/700. Body, 20 pt
margins, 12 pt gaps, sectioned cards at radius 16 pt: first card under a «الإشعارات» 11/700 muted
label — two 56 pt rows with a 1 pt divider, «تحديثات الطلبات» and «العروض والتخفيضات», each with a
44 × 25 pt toggle, both on by default; second card under a «اللغة» label — one 56 pt row «اللغة» with
the current language as its value and a chevron, opening the language sheet (32), duplicating the
account row on purpose so the setting is reachable from both places; third card under a «حول التطبيق»
label — «الإصدار» with the version number as its value and no chevron, «شروط الاستخدام» and «سياسة
الخصوصية», each with a chevron opening the document. No dark-mode row: the palette exists but no
screen is built in dark, so a switch would do nothing (see open questions).

**Interactive elements.** Back, both notification toggles, the language row, the two document rows.

**Data.** Two local booleans, the app locale, the version string and two URLs. All local, no service.

**States.** Default. The toggles are the only stateful element: on (accent) and off (`#CBD5E1`). If the
device refuses notifications at OS level, the order-updates row shows a muted one-line note and its
toggle stays off. Loading and error do not apply to local settings.

**Arabic and English notes.** Row labels are short in both languages. The version number and any URL
stay LTR. Toggles keep their side of the row in both directions; only the text mirrors.

**Closest existing screen.** Filters (19): the same sectioned cards with toggles.

**Open questions.** (a) Dark mode: `DARK_TOKENS.md` is the single source for the palette and §11 says
every screen must ship in both modes, but no screen is built in dark. Either the mode is built and gets a third toggle here,
or §11 is dropped. (b) Whether the OS notification permission is requested here or on the first order is
undecided. (c) The two legal documents do not exist yet; the rows need URLs before build.

**Proposed strings.** `settings.01`–`settings.12`.

---

## 32. اللغة / Language sheet — no frame

**Purpose.** Switch the app between Arabic and English, from the account row or from Settings.

**Entry and exit.** Reached from the «اللغة» row on the account screen (24) and from the «اللغة» row in
Settings (31). Choosing a language closes the sheet and re-renders the app in it. «إلغاء» and the scrim
close it without changing anything. Back gesture closes the sheet.

**Layout, top to bottom.** The screen behind is dimmed with `rgba(15,23,42,.45)`. Sheet from the bottom,
white, 24 pt top corners, 10 pt top padding, 20 pt side margins, 34 pt bottom: a 40 × 4 pt grabber
centred; the title «اللغة» 15/800; two option rows 56 pt each with a 1 pt divider — «العربية» and
"English", each 13/700, with a 20 pt accent check at the trailing edge on the current one; then a 56 pt
secondary «إلغاء».

**Interactive elements.** «العربية», "English", «إلغاء», the scrim.

**Data.** The app locale, stored locally and applied on the next launch as well as immediately. No
service.

**States.** The selected row carries the check and the other does not; one row is always selected, so
there is no empty state and nothing loads.

**Arabic and English notes.** This is the one sheet where both languages appear side by side in every
build: each option label is written in its own language and never translated, so the Arabic build shows
«العربية» and "English" and the English build shows the same two. The check moves to the trailing edge
in both directions. Switching to English flips the whole app to LTR, including the tab bar order.

**Closest existing screen.** The profile-photo sheet (frame 27): same scrim, same grabber, same row
rhythm, same «إلغاء» button.

**Open questions.** (a) Whether the language changes instantly or after a restart; instant is better and
needs the app to rebuild its strings. (b) Whether the choice follows the account across devices or stays
on the phone. (c) Whether Arabic stays the default for a device set to any other language.

**Proposed strings.** `language.01`–`language.05`; the two option labels are literal text, not keys.

---

## 33. العناوين / Saved addresses — no frame

**Purpose.** List the shopper's saved delivery addresses, choose the one an order goes to, and get to
adding or editing one.

**Entry and exit.** Reached from the account screen's «عناوين التوصيل» row (24) and from «تغيير» on
Checkout (21). «عنوان جديد» and a row's «تعديل» open New address (25). Choosing a row when the screen
was opened from checkout returns to Checkout with that address selected; opened from the account, a row
only opens its edit. Back gesture returns to whichever screen opened it.

**Layout, top to bottom.** Status bar 44. Top bar 56: back button, «عناوين التوصيل» 18/700, and
«إضافة» 11.5/800 accent at the trailing edge. List, 20 pt margins, 12 pt gaps: each address card radius
16 pt, 12 pt padding — first row the label «المنزل» / «العمل» 12.5/700, a «افتراضي» pill 24 pt high
(radius 999, accent tint, 10.5/800) beside it when the address is the default, and at the trailing edge
either an 18 pt radio (select mode) or nothing (manage mode); then the address over two lines at
10.5/600 muted (governorate and city, then street, building and floor); then the phone in LTR at 11/600;
then an actions row with «تعديل» 11.5/800 accent and «حذف» 11.5/800 in the error colour. The selected
card carries a 1.5 pt accent border instead of the 1 pt `#E2E8F0` one. Sticky bottom: 1 pt top border,
12 pt padding, 34 pt bottom, 56 pt primary «عنوان جديد». Empty state: the shared empty pattern — 104 pt
circle on `#FFF1EA` with a pin icon, «لا توجد عناوين محفوظة» 19/800, one line of body, and a 56 pt
«أضف عنوانك الأول» button that opens New address (25).

**Interactive elements.** Back, «إضافة», each card (selects in select mode, opens the edit in manage
mode), each radio, «تعديل», «حذف», the sticky «عنوان جديد», the empty-state button.

**Data.** Saved addresses: label, governorate, city, street, building, floor, landmark, phone and the
default flag. This is account data; the governorate and city lists come from the bundle described in
`UI_SPEC.md` §5e, so the screen works offline. The save, edit and delete calls need the account service,
which is not in this repo (open question).

**States.** Default (two or three addresses, one marked default). Select mode opened from checkout, with
radios and the accent border on the current address. Manage mode opened from the account, without
radios. Loading: skeleton cards at 140 pt each. Empty (above). Error: `ErrorState` in the list area with
a retry button, the sticky button still usable. Deleting: the row shows a spinner in place of its
actions. Last address deleted: falls back to the empty state.

**Arabic and English notes.** The phone stays LTR, and so do building and floor numbers inside an RTL
line. Address lines wrap to two lines and truncate after that; Arabic addresses are longer than English
ones at the same content. The «افتراضي» pill must not push the label onto a second line in English.

**Closest existing screen.** Favourites (23) for the card list and the empty state, and the address card
inside Checkout (21) for the row itself, so an address reads identically in both places.

**Open questions.** (a) Deleting an address has no confirmation dialog in the design. (b) Whether one
address must always be the default, and what happens when the default is deleted, is undecided. (c) The
phone number on an address duplicates the account's, and New address (25) has no phone field at all —
one of the two has to give. (d) Whether there is a maximum number of saved addresses is undecided.

**Proposed strings.** `addresses.01`–`addresses.16`.
