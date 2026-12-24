import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/local_store.dart';
import 'app_colors.dart';

/// Light or dark appearance, saved on the device so the app reopens the way
/// the user left it.
class ThemeCubit extends Cubit<bool> {
  ThemeCubit({LocalStore? store})
      : _store = store ?? LocalStore.instance,
        super((store ?? LocalStore.instance).getBool(StoreKeys.theme) ?? false) {
    AppColors.useDark(state);
  }

  final LocalStore _store;

  bool get isDark => state;

  void toggle() => setDark(!state);

  void setDark(bool value) {
    AppColors.useDark(value);
    _store.setBool(StoreKeys.theme, value);
    emit(value);
  }
}
