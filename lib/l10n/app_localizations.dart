import 'package:material_ui/material_ui.dart';

/// Hand-written localisation layer for Arabic and English.
///
/// Kept dependency-free on purpose: the strings live in this file, so the
/// app has no code-generation step and runs the same offline.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? instance =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(instance != null, 'AppLocalizations is not registered');
    return instance ?? const AppLocalizations(Locale('en'));
  }

  bool get isArabic => locale.languageCode == 'ar';

  String text(String key) {
    final Map<String, String> table =
        _values[locale.languageCode] ?? _values['en']!;
    return table[key] ?? _values['en']![key] ?? key;
  }

  // Common strings used by more than one screen.
  String get appTitle => text('appTitle');
  String get catalog => text('catalog');
  String get cart => text('cart');
  String get checkout => text('checkout');
  String get search => text('search');
  String get all => text('all');
  String get addToCart => text('addToCart');
  String get goToCart => text('goToCart');
  String get emptyCart => text('emptyCart');
  String get emptyCartBody => text('emptyCartBody');
  String get continueShopping => text('continueShopping');
  String get subtotal => text('subtotal');
  String get shipping => text('shipping');
  String get total => text('total');
  String get quantity => text('quantity');
  String get remove => text('remove');
  String get placeOrder => text('placeOrder');
  String get fullName => text('fullName');
  String get phone => text('phone');
  String get address => text('address');
  String get orderPlaced => text('orderPlaced');
  String get orderPlacedBody => text('orderPlacedBody');
  String get backToCatalog => text('backToCatalog');
  String get demoNotice => text('demoNotice');
  String get description => text('description');
  String get relatedProducts => text('relatedProducts');
  String get language => text('language');
  String get fieldRequired => text('fieldRequired');
  String get errorGeneric => text('errorGeneric');
  String get retry => text('retry');
  String get free => text('free');
  String get rating => text('rating');
  String get currency => text('currency');
  String get couponTitle => text('couponTitle');
  String get couponHint => text('couponHint');
  String get couponApply => text('couponApply');
  String get couponChecking => text('couponChecking');
  String get couponApplied => text('couponApplied');
  String get couponInvalid => text('couponInvalid');
  String get couponExpired => text('couponExpired');
  String get couponBelowMinimum => text('couponBelowMinimum');
  String get couponRemove => text('couponRemove');
  String get discount => text('discount');
  String get couponAlreadyUsed => text('couponAlreadyUsed');
  String get errorNetwork => text('errorNetwork');
  String get errorUnavailable => text('errorUnavailable');
  String get errorUnknown => text('errorUnknown');
  String get home => text('home');
  String get categories => text('categories');
  String get account => text('account');
  String get searchEmpty => text('searchEmpty');
  String get searchEmptyBody => text('searchEmptyBody');
  String get orderNumber => text('orderNumber');
  String get orderSuccessTitle => text('orderSuccessTitle');
  String get orderSuccessBody => text('orderSuccessBody');
  String get orderSummary => text('orderSummary');
  String get contactDetails => text('contactDetails');
  String get deliveryDetails => text('deliveryDetails');
  String get invalidPhone => text('invalidPhone');
  String get addedToCart => text('addedToCart');
  String get comingSoon => text('comingSoon');
  String get comingSoonBody => text('comingSoonBody');
  String get freeShippingNote => text('freeShippingNote');
  String get clearCart => text('clearCart');
  String get loading => text('loading');
  String get noProductsTitle => text('noProductsTitle');
  String get noProductsBody => text('noProductsBody');

  static const Map<String, Map<String, String>> _values =
      <String, Map<String, String>>{
    'en': <String, String>{
      'appTitle': 'Marketo',
      'catalog': 'Catalog',
      'cart': 'Cart',
      'checkout': 'Checkout',
      'search': 'Search products',
      'all': 'All',
      'addToCart': 'Add to cart',
      'goToCart': 'Go to cart',
      'emptyCart': 'Your cart is empty',
      'emptyCartBody': 'Browse the catalog and add something you like.',
      'continueShopping': 'Continue shopping',
      'subtotal': 'Subtotal',
      'shipping': 'Shipping',
      'total': 'Total',
      'quantity': 'Quantity',
      'remove': 'Remove',
      'placeOrder': 'Place order',
      'fullName': 'Full name',
      'phone': 'Phone number',
      'address': 'Delivery address',
      'orderPlaced': 'Order received',
      'orderPlacedBody':
          'We saved your order. A team member will call you to confirm the '
              'delivery details.',
      'backToCatalog': 'Back to catalog',
      'demoNotice': 'Demo catalog - sample products, no live connection',
      'description': 'Description',
      'relatedProducts': 'You may also like',
      'language': 'Language',
      'fieldRequired': 'This field is required',
      'loading': 'Loading...',
      'errorGeneric': 'Something went wrong. Please try again.',
      'retry': 'Retry',
      'free': 'Free',
      'rating': 'Rating',
      'currency': 'EGP',
      'couponTitle': 'Coupon code',
      'couponHint': 'Enter your code',
      'couponApply': 'Apply',
      'couponChecking': 'Checking...',
      'couponApplied': 'Coupon applied',
      'couponInvalid': "This code doesn't work. Check it and try again.",
      'couponExpired': 'This code has expired',
      'couponBelowMinimum': 'Add a little more to your cart to use this code',
      'couponRemove': 'Remove coupon',
      'discount': 'Discount',
      'couponAlreadyUsed': 'This code has already been used',
      'errorNetwork': "We can't reach the store right now. Check your connection and try again.",
      'errorUnavailable': 'The store is busy right now. Please try again in a moment.',
      'errorUnknown': 'Something went wrong. Please try again.',
      'home': 'Home',
      'categories': 'Categories',
      'account': 'Account',
      'searchEmpty': 'Nothing matched your search',
      'searchEmptyBody': 'Try another word, or clear the search to see the whole catalog.',
      'orderNumber': 'Order number',
      'orderSuccessTitle': 'Order confirmed',
      'orderSuccessBody': 'We saved your order and will call you to confirm the delivery.',
      'orderSummary': 'Order summary',
      'contactDetails': 'Contact details',
      'deliveryDetails': 'Delivery address',
      'invalidPhone': 'Enter a valid phone number',
      'addedToCart': 'Added to cart',
      'comingSoon': 'Coming soon',
      'comingSoonBody': 'Sign in, saved addresses and order tracking arrive in the next stage.',
      'freeShippingNote': 'Free delivery on orders over 1,500 EGP',
      'clearCart': 'Clear cart',
      'noProductsTitle': 'No products found',
      'noProductsBody': 'Try another category or search term.',
    },
    'ar': <String, String>{
      'appTitle': 'ماركتو',
      'catalog': 'الكتالوج',
      'cart': 'السلة',
      'checkout': 'إتمام الأوردر',
      'search': 'ابحث عن منتج',
      'all': 'الكل',
      'addToCart': 'أضف للسلة',
      'goToCart': 'اذهب للسلة',
      'emptyCart': 'السلة فاضية',
      'emptyCartBody': 'اتفرج على الكتالوج وضيف اللي يعجبك.',
      'continueShopping': 'كمل تسوق',
      'subtotal': 'الإجمالي الفرعي',
      'shipping': 'الشحن',
      'total': 'الإجمالي',
      'quantity': 'الكمية',
      'remove': 'حذف',
      'placeOrder': 'تأكيد الأوردر',
      'fullName': 'الاسم بالكامل',
      'phone': 'رقم الموبايل',
      'address': 'عنوان التوصيل',
      'orderPlaced': 'تم استلام الأوردر',
      'orderPlacedBody':
          'سجلنا الأوردر. حد من الفريق هيتواصل معاك لتأكيد تفاصيل التوصيل.',
      'backToCatalog': 'رجوع للكتالوج',
      'demoNotice': 'كتالوج تجريبي - منتجات نموذجية بدون اتصال مباشر',
      'description': 'الوصف',
      'relatedProducts': 'ممكن يعجبك كمان',
      'language': 'اللغة',
      'fieldRequired': 'الحقل ده مطلوب',
      'loading': 'جاري التحميل...',
      'errorGeneric': 'حصلت مشكلة. جرب تاني.',
      'retry': 'إعادة المحاولة',
      'free': 'مجاني',
      'rating': 'التقييم',
      'currency': 'ج.م',
      'couponTitle': 'كود الخصم',
      'couponHint': 'اكتب الكود',
      'couponApply': 'تطبيق',
      'couponChecking': 'جاري التحقق...',
      'couponApplied': 'تم تطبيق الكوبون',
      'couponInvalid': 'الكود مش شغال. راجعه وجرب تاني.',
      'couponExpired': 'الكود منتهي الصلاحية',
      'couponBelowMinimum': 'ضيف شوية للسلة عشان تستخدم الكود ده',
      'couponRemove': 'إزالة الكوبون',
      'discount': 'الخصم',
      'couponAlreadyUsed': 'الكود ده مستخدم قبل كده',
      'errorNetwork': 'مش قادرين نوصل للمتجر دلوقتي. اتأكد من الإنترنت وجرب تاني.',
      'errorUnavailable': 'المتجر مشغول دلوقتي. جرب تاني بعد لحظة.',
      'errorUnknown': 'حصلت مشكلة. جرب تاني.',
      'home': 'الرئيسية',
      'categories': 'الأقسام',
      'account': 'حسابي',
      'searchEmpty': 'مفيش نتائج للبحث',
      'searchEmptyBody': 'جرب كلمة تانية، أو امسح البحث وشوف الكتالوج كله.',
      'orderNumber': 'رقم الأوردر',
      'orderSuccessTitle': 'تم تأكيد الأوردر',
      'orderSuccessBody': 'سجلنا أوردرك وهنكلمك لتأكيد التوصيل.',
      'orderSummary': 'ملخص الأوردر',
      'contactDetails': 'بيانات التواصل',
      'deliveryDetails': 'عنوان التوصيل',
      'invalidPhone': 'اكتب رقم موبايل صحيح',
      'addedToCart': 'تمت الإضافة للسلة',
      'comingSoon': 'قريبًا',
      'comingSoonBody': 'تسجيل الدخول والعناوين المحفوظة وتتبع الأوردر في المرحلة الجاية.',
      'freeShippingNote': 'توصيل مجاني للأوردرات فوق 1500 جنيه',
      'clearCart': 'تفريغ السلة',
      'noProductsTitle': 'مفيش منتجات مطابقة',
      'noProductsBody': 'جرّب قسم تاني أو كلمة بحث مختلفة.',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales
      .any((Locale item) => item.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
