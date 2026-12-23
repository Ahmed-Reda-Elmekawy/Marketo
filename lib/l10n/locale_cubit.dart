import 'dart:ui' show Locale;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_constants.dart';
import '../core/data/local_store.dart';

/// Holds the active UI language. Arabic is the default; the choice is saved on
/// the device so it is applied on the next launch too.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({String? initialLanguageCode})
      : super(
          Locale(
            initialLanguageCode ??
                LocalStore.instance.getString(StoreKeys.locale) ??
                AppConstants.defaultLocaleCode,
          ),
        );

  Future<void> setLocale(String languageCode) async {
    if (state.languageCode == languageCode) {
      return;
    }
    await LocalStore.instance.setString(StoreKeys.locale, languageCode);
    emit(Locale(languageCode));
  }

  void toggle() => setLocale(state.languageCode == 'ar' ? 'en' : 'ar');
}
