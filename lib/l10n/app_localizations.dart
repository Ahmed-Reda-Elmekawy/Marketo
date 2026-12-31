import 'dart:ui' show Locale;

import 'package:flutter/widgets.dart'
    show BuildContext, Localizations, LocalizationsDelegate;

import 'app_strings.g.dart';

/// Hand-written localisation layer for Arabic and English.
///
/// The string table is generated from the design copy, so every screen pulls
/// its text from one place and both languages stay in step. No code generation
/// runs at build time, so the app stays offline-friendly.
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
    return instance ?? const AppLocalizations(Locale('ar'));
  }

  bool get isArabic => locale.languageCode == 'ar';

  String get languageCode => locale.languageCode;

  /// Looks up [key] and replaces every `{name}` placeholder with [args].
  String t(String key, {Map<String, String> args = const <String, String>{}}) {
    final String raw = (isArabic ? kStringsAr[key] : kStringsEn[key]) ??
        kStringsEn[key] ??
        key;
    if (args.isEmpty) {
      return raw;
    }
    String value = raw;
    for (final MapEntry<String, String> entry in args.entries) {
      value = value.replaceAll('{${entry.key}}', entry.value);
    }
    return value;
  }

  /// The currency word in Arabic, EGP in English.
  String get currencyWord => t('common.egp');

  /// Formats an amount with Latin digits and thousands separators, no
  /// currency word. Latin numerals are used in both languages.
  String amount(num value) {
    final bool whole = value == value.roundToDouble();
    final String digits = whole
        ? value.round().toString()
        : value.toStringAsFixed(2);
    final List<String> parts = digits.split('.');
    final String integer = _group(parts.first);
    return parts.length > 1 ? '$integer.${parts[1]}' : integer;
  }

  /// Formats money with the Arabic currency word, and as 1,615 EGP in English.
  String money(num value) => '${amount(value)} $currencyWord';

  String _group(String digits) {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int fromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  /// Count label with correct Arabic and English plural forms.
  ///
  /// [one] and [many] are format strings containing `{n}`.
  String count(int n, String one, String many) {
    if (n == 0 && isArabic) {
      return t('common.noItems');
    }
    if (n == 1) {
      return one.replaceAll('{n}', '1');
    }
    if (isArabic && n >= 2 && n <= 10) {
      return many.replaceAll('{n}', amount(n));
    }
    return many.replaceAll('{n}', amount(n));
  }

  String itemsCount(int n) {
    if (isArabic) {
      if (n == 1) {
        return 'منتج واحد';
      }
      if (n == 0) {
        return 'لا توجد منتجات';
      }
      if (n >= 2 && n <= 10) {
        return '${amount(n)} منتجات';
      }
      return '${amount(n)} منتجًا';
    }
    return n == 1 ? '1 item' : '${amount(n)} items';
  }

  String productsCount(int n) {
    if (isArabic) {
      if (n == 1) {
        return 'منتج واحد';
      }
      if (n == 0) {
        return 'لا توجد منتجات';
      }
      if (n >= 2 && n <= 10) {
        return '${amount(n)} منتجات';
      }
      return '${amount(n)} منتجًا';
    }
    return n == 1 ? '1 product' : '${amount(n)} products';
  }

  String categoriesCount(int n) {
    if (isArabic) {
      if (n == 1) {
        return 'قسم واحد';
      }
      if (n >= 2 && n <= 10) {
        return '${amount(n)} أقسام';
      }
      return '${amount(n)} قسمًا';
    }
    return n == 1 ? '1 category' : '${amount(n)} categories';
  }

  String ordersCount(int n) {
    if (isArabic) {
      if (n == 1) {
        return 'طلب واحد';
      }
      if (n >= 2 && n <= 10) {
        return '${amount(n)} طلبات';
      }
      return '${amount(n)} طلبًا';
    }
    return n == 1 ? '1 order' : '${amount(n)} orders';
  }

  String addressesCount(int n) {
    if (isArabic) {
      if (n == 1) {
        return 'عنوان واحد';
      }
      if (n >= 2 && n <= 10) {
        return '${amount(n)} عناوين';
      }
      return '${amount(n)} عنوانًا';
    }
    return n == 1 ? '1 address' : '${amount(n)} addresses';
  }

  String favouritesCount(int n) {
    if (isArabic) {
      if (n == 1) {
        return 'منتج واحد';
      }
      if (n >= 2 && n <= 10) {
        return '${amount(n)} مفضلة';
      }
      return '${amount(n)} مفضلًا';
    }
    return n == 1 ? '1 favourite' : '${amount(n)} favourites';
  }

  String reviewsCount(int n) {
    if (isArabic) {
      if (n >= 3 && n <= 10) {
        return '· ${amount(n)} تقييمات';
      }
      return '· ${amount(n)} تقييم';
    }
    return n == 1 ? '· 1 review' : '· ${amount(n)} reviews';
  }

  String date(DateTime value) {
    final String month = value.month.toString().padLeft(2, '0');
    final String day = value.day.toString().padLeft(2, '0');
    return '${value.year}/$month/$day';
  }

  String relativeTime(DateTime value) {
    final Duration diff = DateTime.now().difference(value);
    if (diff.inMinutes < 1) {
      return t('notifications.05');
    }
    if (diff.inHours < 1) {
      final int n = diff.inMinutes;
      if (isArabic) {
        if (n == 1) {
          return 'قبل دقيقة';
        }
        if (n >= 2 && n <= 10) {
          return 'قبل $n دقائق';
        }
        return 'قبل $n دقيقة';
      }
      return '$n minutes ago';
    }
    if (diff.inDays < 1) {
      final int n = diff.inHours;
      if (isArabic) {
        if (n == 1) {
          return 'قبل ساعة';
        }
        if (n >= 2 && n <= 10) {
          return 'قبل $n ساعات';
        }
        return 'قبل $n ساعة';
      }
      return '$n hours ago';
    }
    if (diff.inDays == 1) {
      return t('notifications.08');
    }
    return date(value);
  }

  // Some frequently used labels as getters.
  String get all => t('common.all');
  String get currency => currencyWord;
  String get free => t('common.free');
  String get retry => t('common.retry');
  String get errorGeneric => t('common.errorBody');
  String get fieldRequired => t('validation.required');
  String get loading => t('common.loading');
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
