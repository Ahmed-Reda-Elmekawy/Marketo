import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/locale_cubit.dart';

/// Switches the interface between Arabic and English.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final String current = Localizations.localeOf(context).languageCode;
    return TextButton(
      onPressed: () => context.read<LocaleCubit>().toggle(),
      child: Text(
        current == 'ar' ? 'EN' : 'ع',
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }
}
