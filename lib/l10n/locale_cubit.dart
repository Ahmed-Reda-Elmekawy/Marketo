import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_constants.dart';

/// Holds the active UI language. Arabic is the default, English is one tap
/// away from the app bar on every screen.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit()
      : super(const Locale(AppConstants.defaultLocaleCode));

  void setLocale(String languageCode) {
    if (state.languageCode == languageCode) {
      return;
    }
    emit(Locale(languageCode));
  }

  void toggle() {
    emit(state.languageCode == 'ar' ? const Locale('en') : const Locale('ar'));
  }
}
