# AGENTS.md

Working agreement for every agent that touches this repository. Read it in one
pass before your first commit.

## 1. Ownership

The agent on Ahmed's laptop is the only writer on `feat/app-core`. No other
agent commits to it, rebases it, force-pushes it or merges into it.

## 2. Branch lanes

Other agents work only inside their own lane:

- `design/...` - design and UI specification
- `docs/...` - documents
- `backend/...` - API and data

Nothing merges into `main` without Ahmed's explicit approval.

## 3. Assets are delivered, not edited

Brand and splash files live in `assets/brand/` and `assets/splash/` under fixed
file names. The laptop agent consumes them; it does not edit, rename or
regenerate them. A rename is a breaking change and goes through Ahmed.

## 4. Spec over guesswork

`UI_SPEC.md` carries every measurement in logical points: item heights, gaps
and column counts for every list and grid. `SCREENS.md` carries the per-screen
build spec for the same frames. Where the spec is silent, ask Ahmed instead of
inventing a value.

## 5. One source of product data

The Odoo database is authoritative. The app reads it through the API and never
writes to it.

## 6. Conflict rule

If two lanes touch the same file, work stops on that file and Ahmed decides.
No silent overwrite.

## 7. No AI or agent names

No AI or agent name anywhere: not in code, comments, commits, branch names,
test names or docs.

Self-check before every push:

- [ ] no AI or agent name in code, comments, commit message, branch name or test
- [ ] no secret, key or token in the diff
- [ ] the branch is mine and touches only my lane
- [ ] I did not commit to, rebase or force-push `feat/app-core`

## 8. Copy

- Every Arabic string in the app is Modern Standard Arabic. Egyptian colloquial is not allowed, in any string, label, button, helper line, empty state, error message or notification.
- Loanwords written in Arabic letters are not allowed where an Arabic word exists. The order is "الطلب", never "الأوردر". Cart is "السلة". Account is "الحساب".
- "كود" stays. It is Ahmed's word and the register shoppers expect here; do not replace it with "رمز".
- A loanword that has a normal formal Arabic equivalent is replaced: إيميل becomes البريد الإلكتروني, موبايل becomes الهاتف, باسورد becomes كلمة المرور, فلاتر becomes عوامل التصفية.
- The Arabic source is the source of truth; English is a mirror of it, same numbers, same EGP wording, LTR.
- No string is invented for a screen. The bilingual table `docs/design/ARABIC_STRINGS.md` is the only source, and a missing key is a question, not a guess.
- Numbers and currency follow the screen's language: "جنيه" in Arabic, "EGP" in English.
- No commercial promise appears in the app unless it is confirmed against what the store actually offers. Delivery speed, payment methods and return windows are all in that category. Inventing one is the same class of error as inventing a string.
- The confirmed promises are these four and nothing else: cash on delivery, a 14-day return window, free shipping above 1,000 EGP, and standard delivery in 3 to 5 business days. There is no express delivery.
- Cash on delivery is a configuration flag, not a fixed option. The app reads whether the store offers it and hides the option when the flag is off, so it can be turned off without a rebuild. No payment method is hardcoded.
- Arabic UI wording comes from `docs/design/TERMINOLOGY_AR.md`, and nothing invented outside it goes into the app.

## 9. Pulling

The laptop agent pulls `main` to read `AGENTS.md`, the design documents in
`docs/design/` (`UI_SPEC.md`, `SCREENS.md`, `ARABIC_STRINGS.md`, `TERMINOLOGY_AR.md`,
`DELTA.md`, `DARK_TOKENS.md`) and the assets. That merge is a new-file and new-asset
merge, not a code merge.
