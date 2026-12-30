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
- Prices keep amount and currency together: `٤٩٫٠٠ ج.م` in Arabic,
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
- Loading copy (`جارٍ التحميل…` / `Loading…`) appears only if startup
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
