# Arabic UI terminology for the Marketo app, taken from Egyptian e-commerce sites

Source: what noon Egypt, Jumia Egypt, B.TECH and Carrefour Egypt actually display. Read logged out, desktop viewport, Arabic locale, 23 December 2026. Every string in the table was read off the live page; nothing is reconstructed or translated by us. [عامية] marks Egyptian colloquial. "—" means the site did not show that concept to a logged-out visitor on the pages reached.

## What the sites show

| concept | noon (egypt-ar) | Jumia (ar) | B.TECH (ar) | Carrefour (mafegy/ar) |
|---|---|---|---|---|
| cart | عربة التسوق (header icon, cart page) | سلة التسوق (header; page heading "سلة التسوق (1)") | عربة التسوق (cart drawer) | العربة (cart breadcrumb) |
| add to cart | أضف للعربة | اضافة لسلة التسوق | أضف للسلة | — |
| checkout | صفحة الدفع (cart CTA; opens the sign-in modal) | CTA is labelled with the total: الاجمالي (60,000.00 جنيه) → /checkout/summary/ | متابعة الشراء (cart drawer CTA, labelled with the total) | — |
| order (noun) | الطلب ("ملخص الطلب") | طلب ("إذا أكملت طلبك خلال") | — | — |
| my orders | الطلبيات (header) | — | — | — |
| track order | — | — | — | — |
| wishlist / favourites | المفضلة (home header) / قوائمي (product page header) | قائمة الأمنيات ("اضافة لقائمة الأمنيات") | عروض تحبها (header) + English aria-label "Add to favorites" | — |
| search field placeholder | ما الذي تبحث عنه؟ | البحث | بتدور على إيه؟ [عامية] | Search (English on the Arabic site) |
| filter | no "فلاتر" label; panel headings الفئة / الماركة / السعر / تقيم المنتج / نوع التوصيل, button عرض التنائج | no "تصفية" label; الفئة / شحن سريع / السعر (جنيه) / نسبة الخصم, option مرشح للشحن المجاني, actions مسح الكل / حفظ / اعادة تعيين | العلامة التجارية / الفئة / السعر / اللون …, مسح الكل, تطبيق السعر | — |
| sort | ترتيب حسب: الأكثر رواجاً | ترتيب حسب: → مشهور / وصل حديثًا / السعر: الأقل الي الأعلي / السعر: الأعلي الي الأقل / تقييم المنتج | الترتيب والتصنيف → ترتيب تلقائي | — |
| categories | الفئة (filter heading); header lists الإلكترونيات، أزياء النساء، … | الفئة (filter heading); تصفح الأقسام | كل الفئات | جميع الفئات |
| out of stock | — | — (only low stock: كمية محدودة، باقى 4 منتجات، and the English "Few units left") | — | — |
| in stock | — | في المخزون ("19قطعة في المخزون") | — | — |
| free shipping | توصيل مجاني لنقطة نون ومراكز الاستلام; cart shipping row: مجانًا | توصيل مجاني / شحن مجاني / "توصيل مجاني للطلبات الاكتر من 500 جنيه." [عامية] | — (يشحن من بي تك) | — |
| delivery time | احصل عليها الغد / اطلب في غضون ساعتين و27 دقيقة; تفاصيل التوصيل | جاهز للتوصيل من ٢٧ ديسمبر إلى ٢٨ ديسمبر إذا أكملت طلبك خلال …; توصيل للمنزل; محطة الاستلام | معلومات التوصيل / توصيل للمنزل + date | توصيل بموعد / توصيل سريع 120 دقيقة / توصيل فوري 45 دقيقة |
| return or exchange policy | إرجاع سهل خلال 14 يومًا | سياسة الارجاع + "يمكنك إرجاع المنتج مجانًا خلال 14 يوم من الاستلام…" + راجع سياسة الإسترجاع | أسئلة عن الاستبدال والاسترجاع | الاسترجاع و التبديل (footer) |
| cash on delivery | — (checkout needs an account) | — (checkout needs an account) | — | الدفع عند الاستلام (footer link) |
| coupon / promo code | عندك كود؟ [عامية] | — | — | — |
| quantity | "1" with + (no word) | "1"; aria: تقليل كمية المنتجات في عربة التسوق / زيادة كمية المنتجات في عربة التسوق | "1" with + / −; aria in English (Decrease/Increase quantity) | — |
| total | المجموع | الاجمالي | الإجمالي (بالقيمة المضافة) | — |
| subtotal | المجموع الفرعي | — | — | — |
| continue shopping | متابعة التسوق | بدء التسوق (empty-cart CTA) | — (متابعة الشراء is checkout, not browsing) | تسوّق الآن (empty-cart CTA) |
| empty cart | عربة التسوق فاضية! [عامية] + button ابدأ شوبينج دلوقتي [عامية] | عربة التسوق فارغة + تصفح الفئات واكتشف أفضل عروضنا! | — | عربة التسوق فارغة! |
| sign in | تسجيل الدخول | تسجيل الدخول | حسابي (→ login) | تسجيل الدخول |
| sign up | اشترك الآن (tab in the sign-in modal) | إنشاء حساب (inside "لتسجيل الدخول أو إنشاء حساب") | — | — |
| my account | — (only تسجيل الدخول and الطلبيات) | — | حسابي | — |
| address | آخر القاهرة (delivery-city picker in the header); checkout address behind login | اختار العنوان + المنطقة + المدينة (delivery widget on the product page) | تغيير العنوان | — |
| payment method | عروض الدفع (a payment-offers block, not a method label) | — | — | الدفع بأمان عبر الانترنت (footer) |

### Strings outside the list, same screens

- Order summary: noon ملخص الطلب · Jumia ملخص سلة التسوق.
- Result counts: noon اكثر من ٨٠٠ نتائج البحث (Arabic-Indic digits) · Jumia (إجمالى المنتجات 854) · B.TECH 2972 نتيجة بحث.
- Remove: Jumia ازالة, then a dialog "هل تريد ازالة المنتج من سلة التسوق؟" with button ازاله المنتج (the line above it reads "تم ازالة المنتج من سلة التسوق" before you confirm). noon's remove control carries an English aria-label, "Remove item".
- noon added-to-cart confirmation: تمت الإضافة لعربة التسوق, with شوف العربة and متابعة التسوق.
- Jumia uses two words for one thing: page heading سلة التسوق, empty state عربة التسوق فارغة, quantity aria عربة التسوق.
- noon has a typo in a live button: عرض التنائج (for النتائج).
- Carrefour runs English chrome on its Arabic site: search placeholder "Search", store line "Maadi - Cairo", "50,000+ items".

## Decisions

| concept | wording we adopt | why |
|---|---|---|
| cart | سلة التسوق | One family only: the cleaner MSA noun, and the word the largest Egyptian audience already sees (Jumia); عربة is never used. |
| add to cart | أضف إلى السلة | Same family as the cart label, so button and destination read as one thing. |
| checkout (CTA) | إتمام الطلب | Our choice, not a sighting: the phrase Egyptian shoppers meet on the big platforms; noon's and B.TECH's labels are a page name and "continue buying". |
| total | الإجمالي | Two of the four use it (Jumia, B.TECH) against noon's المجموع. |
| subtotal | المجموع الفرعي | The only sighting (noon) and the standard MSA pairing with الإجمالي. |
| sort | ترتيب حسب | noon and Jumia use identical wording; no reason to invent another. |
| free shipping | توصيل مجاني | Jumia's badge form; noon's version is a full policy sentence, too long for a badge. |
| sign in | تسجيل الدخول | Three of the four sites use it verbatim. |
| sign up | إنشاء حساب | Unambiguous account creation; noon's اشترك الآن reads as "subscribe" and collides with a newsletter. |
| cash on delivery | الدفع عند الاستلام | Our choice, not a sighting from a checkout page: it is the fixed Egyptian phrase for the payment method rather than any brand's voice. |
| empty cart | سلة التسوق فارغة | Jumia and Carrefour both use فارغة; it also carries the adopted سلة family. |
| wishlist | المفضلة | Shortest, most recognised label, and noon's actual header word. |
| quantity | الكمية | No site shows a visible word, only steppers; the only Arabic wording in evidence is Jumia's aria text كمية. |
| coupon / promo code | هل لديك كود خصم؟ | Our choice: keeps the word كود that Egyptians use, in MSA instead of noon's colloquial عندك كود؟ |
| remove item | إزالة | Jumia's actual button word, in MSA and short enough for an icon label. |
| added to cart | تمت الإضافة إلى سلة التسوق | Follows noon's confirmation sentence but in our سلة family. |
| post-add actions | عرض السلة / متابعة التسوق | عرض السلة is our word built on the adopted cart term; متابعة التسوق is noon's own string and fits MSA. |
| my orders | طلباتي | The natural MSA possessive for an account menu; noon's الطلبيات is the only sighting and is the site's own compound, not the common form. |
| search placeholder | ابحث عن منتج أو علامة تجارية | Our own string, kept because it says what can be searched; see Not adopted. |

Still open, no decision recorded and not enough evidence to settle: order as a noun (noon الطلب, Jumia طلب), track order (not seen anywhere), categories (الفئة / كل الفئات / جميع الفئات), out of stock (not seen anywhere), in stock (Jumia في المخزون only), delivery time (four different sentence shapes), return and exchange policy (four different phrasings), continue shopping (متابعة التسوق / بدء التسوق / تسوّق الآن), my account (B.TECH حسابي only), address (اختار العنوان / تغيير العنوان), payment method (no site shows a method label).

## Not adopted

| string | site and place | why not |
|---|---|---|
| عربة التسوق | noon header and cart page; B.TECH drawer; Carrefour breadcrumb and empty state | Second family for the same object; using it beside سلة is the most visible inconsistency across these four sites. |
| أضف للعربة | noon product page | Belongs to the rejected عربة family. |
| شوف العربة | noon, after add to cart | Colloquial and tied to عربة. |
| صفحة الدفع | noon cart CTA | A page name used as a button; does not say what pressing it does. |
| متابعة الشراء | B.TECH cart CTA | Means "continue buying", not "finish the order". |
| الاجمالي (60,000.00 جنيه) as a button label | Jumia cart CTA | Puts a live amount in the button text instead of a verb; unreadable as an action. |
| المجموع | noon cart summary | Loses to الإجمالي on count, and pairs badly with المجموع الفرعي directly above it. |
| ما الذي تبحث عنه؟ | noon search field | A bare question that does not say what can be searched; we keep our own placeholder instead. |
| البحث | Jumia search field | A bare noun, not a prompt. |
| بتدور على إيه؟ | B.TECH search field | Egyptian colloquial; the app writes in MSA. |
| Search | Carrefour search field | English on an Arabic interface. |
| عندك كود؟ | noon cart | Colloquial; the app keeps the word كود but in MSA. |
| اشترك الآن | noon sign-in modal | Reads as "subscribe now" and is ambiguous with a newsletter. |
| الطلبيات | noon header | The only sighting of "my orders"; the site's own compound rather than the common possessive. |
| قوائمي | noon product page header | Too vague to identify a wishlist; noon itself uses المفضلة elsewhere. |
| عروض تحبها | B.TECH header | Reads as promotions, not saved items. |
| Add to favorites | B.TECH product page | English aria-label on an Arabic interface. |
| قائمة الأمنيات | Jumia product page | Clear but long; المفضلة is shorter and already in use on noon. |
| عربة التسوق فاضية! / ابدأ شوبينج دلوقتي | noon empty cart | Colloquial on both lines (فاضية، شوبينج، دلوقتي). |
| تصفح الفئات واكتشف أفضل عروضنا! | Jumia empty cart | Marketing sentence, not a state label. |
| عرض التنائج | noon filter panel button | Live typo for النتائج; never copy a typo. |
| مرشح للشحن المجاني | Jumia filter option | "مرشح" is a literal rendering of "filter" and reads as a nominated candidate. |
| Few units left | Jumia product page | English stock line on an Arabic interface. |
| توصيل مجاني للطلبات الاكتر من 500 جنيه. | Jumia product page | Colloquial الاكتر, and a threshold sentence where a badge belongs. |
| شحن مجاني | Jumia product page and filter | Third variant of the same idea; توصيل مجاني is the one we keep. |
| الدفع بأمان عبر الانترنت | Carrefour footer | A reassurance line, not a payment-method label. |
| عروض الدفع | noon cart | Payment promotions, not a method name. |

## Coverage and blocks

noon, Jumia and B.TECH were read cleanly; noon and Jumia both stop at a login wall when checkout is pressed (noon opens a sign-in modal, Jumia redirects to its identification page), which is why address, payment method, cash on delivery and coupon are blank for them. Carrefour refused the first browser setup with an Akamai "Access Denied" page and worked on a second, where only the home page and an empty cart were reached: no product page, so add to cart, checkout, filter and sort are blank for Carrefour. Jumia threw a Cloudflare challenge on a later page load, after its strings were already collected. Amazon was not used. Where a row rests on one site or a footer link (my orders, cash on delivery, coupon, subtotal, in stock, payment method), treat it as a lead, not as settled market wording; track order, out of stock and a payment-method label inside checkout were not seen on any of the four.
