import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/local_store.dart';

/// Holds the appearance choice (system / light / dark). Dark is the base
/// mode; the choice is saved on the device for the next launch.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode? initial}) : super(initial ?? _fromStore());

  static ThemeMode _fromStore() {
    switch (LocalStore.instance.getString(StoreKeys.themeMode)) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (state == mode) {
      return;
    }
    // Emit first so every screen switches in the same frame; saving the
    // choice must never delay the visible change.
    emit(mode);
    await LocalStore.instance.setString(StoreKeys.themeMode, mode.name);
  }
}
