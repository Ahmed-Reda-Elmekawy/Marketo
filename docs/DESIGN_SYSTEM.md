# Marketo Design System

The visual system for the Marketo shopping app (Egypt, Egyptian pound
pricing). Arabic Night is the base mode; Arabic Daylight, English Night
and English Daylight share the same layout and tokens — only the color
set and text direction change.

## Where things live

| Concern | File |
| --- | --- |
| All tokens (color, spacing, radius, type, motion, brand assets) | `lib/core/theme/design_tokens.dart` |
| Active palette read by widgets | `lib/core/theme/app_colors.dart` |
| Spacing / sizing names used by screens | `lib/core/theme/app_spacing.dart` |
| Material themes (Daylight / Night) | `lib/core/theme/app_theme.dart` |
| Logo artwork | Designer-exported pieces in `assets/branding/` (`splash_*.svg`, `wordmark_*.png`, `phone_mark.png`) |

Rule: screens and widgets never hard-code hex values or one-off sizes.
They read semantic roles (`AppColors.card`, `AppColors.muted`,
`AppColors.accentInk` for prices) and scale steps (`AppSpacing.lg`).
Re-theming the app is a one-file edit in `design_tokens.dart`.

## Color tokens

| Role | Night | Daylight | Use |
| --- | --- | --- | --- |
| `background` | `#0B1426` | `#F8F5EF` | Page background |
| `surface` | `#141E33` | `#FFFFFF` | Cards, sheets |
| `surfaceRaised` | `#1B2742` | `#FFFFFF` | Menus, snack bars |
| `primaryNavy` | `#16305E` | `#0B1426` | Brand navy, daylight wordmark |
| `actionAmber` | `#FFB44A` | `#F6A528` | Primary actions, always with `onAmber` text |
| `brandGold` | `#F59E0B` | `#B45309` | Golden cart, stars, highlights |
| `onAmber` | `#1A1200` | `#1A1200` | Text/icons on amber |
| `text` | `#F5F7FA` | `#111827` | Primary text |
| `mutedText` | `#9AA3B2` | `#5B6B82` | Secondary text |
| `border` | `#26334F` | `#E5E0D5` | Card and field borders |
| `price` | `#FFB44A` | `#B45309` | Prices (WCAG AA on surface) |
| `discount` | `#FF8A66` | `#C2410C` | Discount badges only |
| `success` | `#2FA866` | `#147A45` | Success states |
| `error` | `#E4574A` | `#D92D20` | Errors |
| `focus` | `#FFB44A` | `#B45309` | Focus rings |

Notes:

- White text on amber fails contrast; amber surfaces always carry dark
  `onAmber` text.
- Gold is a highlight color, not a daylight body-text color; daylight
  prices use the darker `price` token.
- The daylight border on ivory is decorative; do not rely on it alone
  to convey state.

## Typography

- Arabic: **Cairo**. English and numerals: **Inter**.
- Scale: Display 32, Heading 1 24, Heading 2 20, Title 16, Body 16,
  Body small 13, Caption 12 (see `TypographyTokens`).
- Prices keep amount and currency together: the Arabic format with the amount first,
  `EGP 49.00` in English, with a non-breaking space.

## Spacing and radius

- Spacing scale: 4 / 8 / 12 / 16 / 24 / 32 / 48 / 64.
  Screen padding 16, section gap 24, product-grid gutter 12,
  touch targets at least 48 high, primary buttons 56.
- Radius scale: 8 / 12 / 16 / 24 / 999 (pill). Cards 16, fields and
  buttons 12, chips fully rounded.

## Logo rules

- The phone body is always realistic; the cart is always golden.
- The brush wordmark is white at night and navy in daylight
  (`BrandAssets.wordmarkFor(brightness)` picks the right file).
- Use the exported artwork as-is; never redraw or recolor the mark.
- Brush lettering is for large placements (splash, headers). For app
  icons and very small sizes use the phone-and-cart mark alone.
- Keep clear space around the lockup; never recolor, stretch or place
  the white wordmark on a light background.
- Side-aligned placements keep the lockup on the left in both
  Arabic RTL and English LTR; centered placements (splash and
  auth screens) stay centered.

## Splash behavior (Screen 01, approved)

- Logo only: no welcome, teaser or footer text in any mode.
- Exact approved geometry on the 412 x 915 frame: 272 x 334 lockup
  centered in the inset-safe area (24 dp side padding, 16 dp top),
  218 and 174 halo rings, phone 91.6 x 175.6, wordmark 234 x 94,
  5 dp amber dot at the top of the outer ring, and a 24 x 2 amber
  accent 64 dp above the gesture bar.
- The launcher icon is the phone-and-cart mark alone on
  white #FFFFFF (adaptive and legacy); the Android 12+ system splash
  uses the night navy #0B1426 background with the phone-and-cart mark
  in both system modes, so it blends into the approved splash.
- Static by default. The amber dot may fade in once over 220 ms
  (ease-out) when the brand screen is shown, and reduced-motion
  settings skip the fade.
- The lockup is held for 2.2 s (`MotionTokens.splashBrandHold`) so the
  MARKETO wordmark can be read clearly. Navigation waits for whichever
  finishes last, the hold or real startup work, never the two added
  together, so a slow startup is not delayed further.
- Loading copy (`Loading…`) appears only if startup
  is still blocked after about 700 ms; it is not tied to the brand
  hold.
- On Android 12+ the system splash (app icon on the theme background)
  shows first; the in-app splash follows without a color flash because
  the launch background matches the Night/Daylight tokens.

## Direction and modes

- Arabic is RTL (`ar-EG`), English is LTR (`en-EG`); language and theme
  are independent settings, both saved on the device.
- Layouts mirror with direction; prices, phone numbers and SKUs stay
  LTR inside RTL screens.

## Onboarding behavior (Proposal 6, approved)

- A three-step guide to how Marketo works, not an offers pitch: no
  prices, discounts, shipping fees or other changing terms appear, so
  the copy never goes stale. Step 1 discover (search or departments),
  step 2 product details before ordering, step 3 basket review with
  cash on delivery and nationwide delivery.
- Real catalog photos bundled as assets (`OnboardingAssets` in
  `design_tokens.dart`, files in `assets/onboarding/`): Bazooka Giant
  Bubble Gun (product.template 1838), Astronaut Projector (2723) and
  LED Star Curtain Lights (2000), from
  `marketo.odoo.com/web/image/product.template/<id>/image_1024`.
  Photos are never mirrored in RTL and can be swapped without copy
  changes.
- Exact approved geometry on the 412 x 915 frame, all four modes
  (Arabic Night RTL base): 24 dp side padding; step count at the
  start and Skip at the end of a 48 dp top row (Skip is visible from
  step 1 and keeps a 48 dp touch target); 364 x 372 photo at y=76,
  radius 24; 324 x 56 guidance card (radius 16, surface with a strong
  outline) overlapping the photo bottom by 16 dp, with a 36 dp amber
  icon disc at its start; headline 30/48 bold; subcopy 17/28 muted
  with three lines reserved so the chips keep their position in both
  languages; three 112 x 44 pill chips from the start edge, 8 dp
  gaps, labels only; three 112 x 6 progress segments centered with
  10 dp gaps, filled amber up to the current step; 60 dp primary
  button, radius 16, amber with `onAmber` label at 20/32 semibold
  (Next, then Start shopping).
- Real system insets apply (`SafeArea`). The slack below the button
  (99 dp on the reference frame) shrinks first on shorter viewports;
  large-font layouts scroll instead of overflowing. Step changes use
  one 280 ms ease-out fade/slide (`MotionTokens`), skipped with
  reduced motion.
- Flow: Next advances in the same mode; Skip on any step and Start
  shopping on step 3 store completion locally
  (`marketo.onboarding_seen`) and route to the shopping home, so the
  guide shows once; Android Back returns to the previous step.
- Copy lives in the string table under `onboarding.*` keys
  (`lib/l10n/app_strings.g.dart`), Arabic and English exactly as
  approved; the step counter reads `1 of 3`.

## Login behavior (Proposal 1 alternative, approved)

- Wordmark only: the brush MARKETO wordmark alone (white at night,
  navy in daylight, `BrandAssets.wordmarkFor`), never the full
  phone-and-cart lockup. Frames 2037:1067/1118/1169/1220.
- Exact approved geometry on the 412 x 915 frame, all four modes
  (Arabic Night RTL base): 24 dp side padding; a 48 x 48 back button
  at the start edge (surface fill, subtle outline, radius 16) with
  its vector chevron centered inside the frame, pointing right in
  RTL and left in LTR; the 234 x 94 wordmark centered above the
  title; centered title (`Welcome back`) and
  subtitle; start-aligned field labels; 56 dp fields, radius 16,
  surface fill; 60 dp amber primary button, radius 16, dark
  `onAmber` label; 60 dp guest button (surface, subtle outline);
  then `or` and the create-account line, whose link is bold
  underlined amber (`accentInk`, so daylight stays readable).
- Field states: a valid email earns a success check at the end of
  its field with a success border; the focused field takes the
  `focus` border; invalid email / password under 8 characters show
  inline errors once the field has been left or a submit was
  attempted; the eye at the end of the password field toggles
  visibility and the helper line under it follows
  (`Tap the eye icon to show
  your password`). Suffix icons reserve their own space and never
  overlap the typed text, in either direction.
- Button and flow states: the primary button is disabled (amber at
  45%) until both fields are valid, shows a spinner with its label
  while signing in, and a failed sign-in shows an error banner
  (with a create-account action when no account is stored on the
  device yet). Success routes to the shopping home.
- Behavior is the existing local account flow, unchanged:
  `AccountCubit.signIn` against the account stored on the device
  (the cubit still accepts a phone identifier; this screen asks for
  email only, as approved), Continue as guest goes to the shopping
  home, and Forgot password / Create new account push their
  existing screens. Back pops when possible and otherwise returns
  to onboarding.
- Copy lives in the string table under `login.*` keys
  (`lib/l10n/app_strings.g.dart`), Arabic and English exactly as
  approved. Large-font layouts scroll instead of overflowing, and
  real system insets apply (`SafeArea`).

## Sign Up behavior (Proposal 1, approved)

- Wordmark only: the brush MARKETO wordmark alone (white at night,
  navy in daylight, `BrandAssets.wordmarkFor`), never the full
  phone-and-cart lockup. Section 2030:1117, frames
  2030:1119/1145/1171/1197.
- Exact approved geometry on the 412 x 915 frame, all four modes
  (Arabic Night RTL base): 24 dp side padding; a 48 x 48 back button
  at the start edge (surface fill, subtle outline, radius 16) with
  its vector chevron centered inside the frame, pointing right in
  RTL and left in LTR; the 168 x 68 wordmark centered above the
  title; centered title (`Create your account`)
  and subtitle (`Track orders and check out faster`); start-aligned field labels;
  52 dp fields, radius 16, surface fill, with a uniform 12 dp gap
  between field blocks; a 56 dp amber primary button, radius 16,
  dark `onAmber` label (`Create account`); then
  `Already have an account?` with the sign-in
  link in bold underlined amber (`accentInk`, so daylight stays
  readable), pushing the login screen; and the consent line pinned
  at the very bottom, whose one connected link is
  `Terms & Privacy Policy`.
- Clean start: the approved examples (`Ahmed Reda El-Mekawy`, `ahmed.reda.elmekawy@gmail.com`,
  `0109 459 7301`) are hints, not values, and no errors or password
  rules are visible before the user types. The mobile field groups
  digits as `0109 459 7301` while typing (a pasted +20 number folds
  back to the local form) and validates as an Egyptian 11-digit
  number starting with 01; name and email validate the same way.
  Errors appear only once a field has been left with content or a
  submit was attempted — the mobile error reads
  `Please enter a valid 11-digit Egyptian mobile number`.
- Password rules expand with a 240 ms ease-out `AnimatedSize` only
  while the password field is focused, taking no space before that
  (skipped with reduced motion): `At least 8 characters`, `A letter`, `A number`,
  `A symbol (!@#)`, each with a live indicator that fills with a
  success check as the rule passes. On blur the rules collapse when
  every rule passes, and a short error
  (`Password does not meet all rules`) replaces them when they do
  not. Confirm password checks the match as it is typed and on
  blur: `Passwords match` in success green, or
  `Passwords do not match` in error red, with matching border
  and status mark.
- Email, phone and both password fields are LTR inside the RTL
  screen: text starts at the left, and the status marks (success
  check / error mark) and password eyes sit at the LTR end — the
  right of the field — reserving their own space so they never
  overlap the typed text. Each eye carries its own TalkBack label
  (`Show password` / `Hide confirm password`). Field borders follow error, then
  success, then focus, then the resting border.
- Button and flow states: the primary button is disabled (amber at
  45%) until the name, email and mobile are valid, every password
  rule passes and the passwords match; it shows a spinner with its
  label while creating the account, and a failure shows an error
  banner. A keyboard submit with invalid fields surfaces every
  error and focuses the first field that needs attention. Behavior
  is the existing local account flow, unchanged:
  `AccountCubit.createAccount`, then a verification code is issued
  for the email and the verify-email screen replaces this one. Back
  pops when possible and otherwise returns to login. The terms link
  opens the same document sheet as settings until the document
  itself is available in the app. The slack above the terms line
  shrinks first when rules or errors expand, so the consent line
  stays at the bottom; large-font layouts scroll instead of
  overflowing, and real system insets apply (`SafeArea`).
- Copy lives in the string table under `signup.*` keys
  (`lib/l10n/app_strings.g.dart`), Arabic and English exactly as
  approved.

## Verify Email behavior (approved)

- Wordmark only: the brush MARKETO wordmark alone (white at night,
  navy in daylight, `BrandAssets.wordmarkFor`), never the full
  phone-and-cart lockup. Main section 53:98, frames
  53:102/117/132/147. Change Email is its own approved section
  05A (88:395; draft 88:3 on the Drafts & Experiments page inside
  the same project file), and Email Updated & Code Resent is its
  own approved section 05B (88:545; draft 88:153), each with four
  412 x 915 mode frames, a states board and a developer handoff.
- Exact approved geometry on the 412 x 915 frame, all four modes
  (Arabic Night RTL base): 24 dp side padding; a 48 x 48 back
  button at the start edge (surface fill, subtle outline, radius
  16) with its vector chevron centered inside the frame, pointing
  right in RTL and left in LTR; the 168 x 68 wordmark centered
  above the start-aligned title (`Verify your email`); the 364 x 224 delivery-parcel artwork at
  radius 20 (`VerifyEmailAssets.parcel`, bundled WebP, never
  mirrored in RTL); the body (`We sent a verification code to {email}. Enter the code to activate your account.`) with the address shown in full and kept
  LTR inside the Arabic sentence; a 60 dp amber primary button,
  radius 16, dark `onAmber` label (`Enter
  verification code`); a 60 dp secondary resend button (surface,
  subtle outline); the centered underlined amber change-email
  link (`Change email address`,
  `accentInk` so daylight stays readable); and the 10-minute note
  (`The code is valid for 10 minutes. If it does not arrive, check your spam folder.`).
- Resend starts enabled, as approved. Tapping it issues a new
  code and disables the button behind a live mm:ss countdown
  (`Resend code in 00:45`),
  re-enabling at 00:00. The countdown lives in the page state, so
  it keeps running across the landing, edit and code states.
- Change email (05A) switches in place to Flow A on the same screen —
  never back to sign up, no data lost: title `Change email address`, the explanatory body, the `New email address` label and a 56 dp LTR field prefilled with the current
  address (selected, status mark at the LTR end), the helper
  `Make sure the email address is correct before saving.`, the amber
  `Save and resend code` button, the secondary `Cancel` button
  and the note `No other account details will change.`. Invalid
  format shows `Please enter a valid email address` and an
  already-used address `This email address is already in use`,
  inline under the field; cancel returns unchanged (address,
  typed code and countdown intact). Saving updates only the
  account email, invalidates the old code, issues a new one and
  lands on Flow B (05B): the solid success banner `Email updated and code resent` with a check mark, the new address in the
  body (`We sent a verification code to {email}. Enter the code to activate your account.`) and the 00:45
  resend countdown running.
- Behavior is the existing local verification flow, unchanged:
  codes are issued and checked through `AccountCubit`
  (`issueVerificationCode` / `verifyCode`, shown on the device
  because no email service is connected); Enter code reveals the
  six-box code entry in place on this screen (wrong-code error,
  resend countdown and change-email link included) until the
  separate Email OTP screen lands, and a correct code continues
  to phone verification when a phone was given, otherwise to the
  shopping home. Back returns from edit/code to the landing
  state, then pops when possible and otherwise returns to login.
  Shared auth chrome (back button, wordmark, primary/secondary
  buttons) lives in
  `lib/features/auth/presentation/widgets/auth_chrome.dart` on
  the central tokens. Large-font layouts scroll instead of
  overflowing, and real system insets apply (`SafeArea`).
- Copy lives in the string table under `verify.*` keys
  (`lib/l10n/app_strings.g.dart`), Arabic and English exactly as
  approved.

## Email OTP behavior (06, approved)

- Wordmark only: the brush MARKETO wordmark alone (white at night,
  navy in daylight, `BrandAssets.wordmarkFor`), never the full
  phone-and-cart lockup. Section 55:299, frames
  55:303/55:326/55:349/55:372, states 55:395, handoff 55:483.
- Exact approved geometry on the 412 x 915 frame, all four modes
  (Arabic Night RTL base): 24 dp side padding; a 48 x 48 back
  button at the start edge (surface fill, subtle outline, radius
  16) with its vector chevron centered inside the frame, pointing
  right in RTL and left in LTR; the 168 x 68 wordmark centered
  above the centered title (`Enter
  verification code`) and subtitle; the destination email in full,
  LTR, semibold; six 52 x 64 OTP boxes, gap 10, radius 14 — the
  first box at the right in Arabic, at the left in English, and
  the typed sequence follows the reading direction; the helper
  line; a 56 dp amber primary button, radius 16, dark `onAmber`
  label (`Verify`), disabled as a surface button with a
  subtle outline until all 6 digits are entered; the resend
  countdown; and `Did not receive the code?` with the bold underlined amber
  `Try another email` link
  (`accentInk`, so daylight stays readable).
- Clean resting screen: no digits are prefilled (the partly-typed
  code in the frames is illustrative), no error and no attempts
  warning; the next box carries the 2 dp `focus` border, filled
  boxes the success border. Typing auto-advances, backspace on an
  empty box moves back and clears, pasting the whole code fills
  every box at once (long press pastes from the clipboard), and
  the hidden field carries the one-time-code autofill hint.
- Counters, enforced in `AccountCubit` so leaving and re-entering
  does not reset them: a 60-second resend cooldown shown as a live
  countdown (`Resend code in 1:00`, muted, not tappable)
  becoming the amber bold underlined `Resend code` link at
  0:00; resending issues a new code, invalidates the old one and
  restarts the countdown. At most 5 attempts per code — a wrong
  try shows `This code is incorrect or has expired. Try again or request a new code` with `X attempts left before the code is paused`; the fifth failure locks the boxes for 15 minutes with a
  live countdown. Codes expire after 10 minutes; an expired or
  locked code never consumes an attempt. The button shows the
  loading label (`Verifying...`) and the green success state
  (`Verified`) before continuing to the shopping home. Try
  another email returns to edit the address; back pops when
  possible and otherwise returns to login.
- Behavior is the existing local verification flow: codes are
  issued and checked on the device because no email service is
  connected, so the current code appears in a transient snackbar
  when the screen opens and after each resend instead of a banner
  on the approved screen. The verify-email screen (05) is
  untouched and keeps its in-place code entry. Shared layout and
  counters live in
  `lib/features/auth/presentation/widgets/otp_code_page.dart` on
  the central tokens. Large-font layouts scroll instead of
  overflowing, and real system insets apply (`SafeArea`).
- Copy lives in the string table under `emailOtp.*` and `otp.*`
  keys (`lib/l10n/app_strings.g.dart`), Arabic and English exactly
  as approved.

## Forgot Password behavior (07, approved)

- Wordmark only, as above. Section 56:98, frames
  56:102/56:120/56:138/56:156, states 56:174, handoff 56:241.
- Exact approved geometry on the 412 x 915 frame, all four modes:
  24 dp side padding; the 48 x 48 back button with its centered
  vector chevron; the 168 x 68 wordmark; the centered title
  (`Forgot your password?`) and two-line
  subtitle; the start-aligned `Email` label;
  a 52 dp email field, radius 14, surface fill, value LTR with the
  envelope icon at the LTR end — the right of the field — in
  Arabic and English alike, reserving its own space so it never
  overlaps the text; a 56 dp amber primary button (`Send reset code`); the bold underlined amber
  `Back to sign in` link; and the
  privacy note.
- Clean resting screen: the example address
  `ahmed.reda.elmekawy@gmail.com` is a hint, not a value, so the
  button starts disabled (surface style) and no error shows. An
  invalid address shows `Please enter a valid email address` inline
  with the error mark at the field end once the field is left or a
  send is attempted; a valid one earns the success check there
  instead of the envelope. The focused field takes the 2 dp
  `focus` border.
- Privacy: the note is always the same generic confirmation
  (`If this email is registered with us, you will receive a reset code within minutes`) and sending always advances to the reset
  OTP screen, whether or not the email is registered — the flow
  never reveals if an account exists. Requesting another code for
  the same address inside the 60-second cooldown reuses the code
  already issued; the countdown is shown on the reset OTP screen.
  The button shows the loading (`Sending code...`) and success
  (`Code sent`) labels. Back and the sign-in link return to
  login. The code is issued through `AccountCubit` on the device
  because no email service is connected.
- Copy lives in the string table under `forgotPassword.*` keys,
  Arabic and English exactly as approved. Large-font layouts
  scroll instead of overflowing, and real system insets apply
  (`SafeArea`).

## Reset OTP behavior (08, approved)

- Wordmark only, as above. Section 55:660, frames
  55:664/55:687/55:710/55:733, states 55:756, handoff 55:844.
- The same approved geometry, clean resting screen, box states,
  auto-advance, paste, autofill and counters as Email OTP (06),
  with the reset copy: title `Reset code`,
  subtitle `Enter the 6-digit code sent to your email`, button `Verify code`, loading
  `Verifying code...`, success `Code verified`, and the resend
  link reading `Send a new code` once the
  60-second countdown ends. The 5-attempt limit with the
  remaining-attempts message, the 15-minute lock and the
  10-minute expiry are enforced exactly as on 06; a new code
  invalidates the old one.
- Flow: forgot password (07) pushes reset OTP (08) at
  `/reset-otp`; success replaces it with the new-password screen
  (09); try another email and back return to forgot password to
  edit the address, with the typed email kept. The legacy
  code-sent confirmation now also continues here instead of the
  old confirm-password step.
- Copy lives in the string table under `resetOtp.*` and `otp.*`
  keys, Arabic and English exactly as approved.

## New Password behavior (09, approved)

- Wordmark only, as above. Section 55:1045, frames
  55:1049/55:1072/55:1095/55:1118, states 55:1141, handoff
  55:1211.
- Exact approved geometry on the 412 x 915 frame, all four modes:
  24 dp side padding; the 48 x 48 back button with its centered
  vector chevron; the 168 x 68 wordmark; the centered title
  (`New password`) and subtitle; the
  start-aligned `New password` and `Confirm password`
  labels; 52 dp fields, radius 14, surface fill, dots LTR with
  each eye toggle at the LTR end — the right of the field — in
  Arabic and English alike, reserving its own space; a 56 dp
  amber primary button (`Save password`); and
  the sessions note (`After saving, you will be asked to sign in again on all your devices`).
- Clean resting screen: both fields start empty (the matching
  dots in the frames are illustrative, never a prefilled
  password), with no rules, no match message and no error, and the
  button disabled (surface style). The four rules — `At least 8 characters`, `Contains a letter`, `Contains a number`, `A symbol (!@#)` — expand with a 240 ms ease-out `AnimatedSize` only
  while the new-password field is focused (skipped with reduced
  motion), taking no space before that, each with a live
  indicator that fills with a success check as the rule passes.
  On blur they collapse when every rule passes, and one short
  summary (`Password does not meet all rules`) remains when a rule
  still fails. Confirm feedback appears only after typing or
  blur: `Passwords match` in success green with the check
  at the field end, or `Passwords do not match` in error red
  with the error mark; editing the new password re-checks the
  match immediately. Each eye toggles only its own field and
  carries its own TalkBack label.
- The save button stays disabled until every rule passes and both
  fields match. A new password equal to the current one is
  rejected with `The new password must be different from the current password`. Saving goes through the existing local flow
  (`AccountCubit.setPassword`, which also signs the account out as
  the note promises), shows the loading (`Saving password...`)
  and success (`Password saved`) labels, then continues to the
  password-changed confirmation and back to sign-in. Back returns
  to the reset OTP screen when possible.
- Copy lives in the string table under `newPassword.*` keys,
  Arabic and English exactly as approved. Large-font layouts
  scroll instead of overflowing, and real system insets apply
  (`SafeArea`).


## Account confirmation wordmark

- Verify Phone, Code Sent, Confirm Password and Password Changed
  carry the same wordmark-only brand moment as the other auth
  screens: the brush MARKETO wordmark alone at 168 x 68, centered
  under the back bar, white at night and navy in daylight
  (`AuthWordmark`, which picks the file through
  `BrandAssets.wordmarkFor`), never the full lockup. The back
  button and the screen content keep their existing geometry; the
  content area simply starts below the wordmark and scrolls or
  centers in the remaining space, in Arabic and English alike.
- The order-success confirmation carries the same centered
  168 x 68 wordmark at the top, above the success mark and the
  order summary (and above the empty state when no order is
  found), so every account and order confirmation reads as one
  family.

## Bottom navigation

- The bottom navigation bar carries five tabs in this order:
  Home, Categories, Favourites, Cart and My account. Favourites
  uses the outline heart when inactive and the filled heart when
  active, with the same amber active colour, active dot and
  count badge style as the other tabs; its badge shows how many
  products are saved, and the Cart badge shows the cart count.
- Favourites is a tab, not a pushed page: it opens from the bar
  (and from the My account menu) with the bar visible and the
  Favourites tab active, and its header has no back button.

## Home header

- The home header carries the brand mark and wordmark with the
  notifications action only. Favourites and Cart live in the
  bottom navigation bar and have no header shortcuts, on Home
  or on any other tab header. The header has no
  delivery-address selector: the delivery address is chosen on
  the checkout/order page only, never on Home.
- The brand lockup always sits on the left of the header, even
  in Arabic RTL; the notifications action stays on the right in
  both languages.
- Home is one vertical scroll: the header, search, offers
  banner/carousel, trust strip, category chips and product grid
  all move together, so scrolling down to the products also
  scrolls the offers section away. The offers section is never
  pinned above a separately scrolling grid; only the bottom
  navigation bar stays fixed. Horizontal gestures on the offers
  carousel and category chips stay horizontal, and vertical
  page scroll always wins over them.

## Product card add-to-cart icon

- The card add control is a simple icon with no background. In
  Figma (Home, Favourites and Category Products, all four modes,
  draft and approved) and in the app it is an outline cart with a
  small amber plus inside an invisible 48x48 tap target at the end
  of the price row; the price sits opposite it and long prices step
  down a size instead of wrapping.
- Once the item is in the cart the cart icon is replaced by the
  quantity stepper (minus, quantity, plus) in the design colors:
  surface fill, border outline, amber step icons and ink value,
  72x32 with the minus / value / plus order left-to-right in both
  languages. No green is used for the added state. In the app the
  stepper sits in the same 48 height as the add icon, so the card
  does not jump, and decreasing to zero brings the cart icon back.

## Product details favourite

- Product details carry a favourite heart toggle at the top end
  of the gallery, opposite the back button. It mirrors the saved
  state exactly: an outline heart in ink when the product is not
  saved, and a filled amber heart when it is. Tapping it adds or
  removes the product through the same favourites store the
  Favourites tab reads, so the tab badge and grid update at once.
  No green is used for the saved state.
- The toggle announces its action and state to screen readers in
  both languages (`Add to favourites` / `Remove from favourites`
  and the Arabic equivalents), as a toggled button.

## Product details gallery and variants

- Product details show every product image, not only the main one:
  a swipeable gallery with a thumbnail strip and a `1 / N` counter
  appears whenever the product has more than one image, and tapping
  a thumbnail jumps to that image. With a single image the gallery
  stays a single picture with no counter or thumbnails.
- Variant selectors (size, colour, or any other attribute group)
  appear only when the product really has variant data: one
  labelled chip row per group, exactly one selected value per
  group, and the selection is carried into the cart line and the
  order. A product without variants shows no selector at all;
  variant values are never invented. The current catalogue carries
  extra images in Odoo but no attribute variants yet, so the
  selector stays hidden until variant data exists.

## User photo and default avatar

- Profile and the drawer header show the shopper's uploaded photo
  filling the circular avatar (cover, centered), in Figma (draft
  and approved, all four modes) and in the app through the shared
  `UserAvatar` widget.
- With no uploaded photo — or when the stored file is missing or
  unreadable — the default person icon shows on the tinted circle.
  Initials are never used as a fallback, and guests get the same
  default icon.
- Tapping the Profile avatar (camera badge on its start-bottom
  corner) opens the photo sheet: camera, gallery, or remove.
  Removing the photo returns to the default icon. Display-only
  surfaces such as the drawer header show no camera badge.
