import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/app_sheet.dart';
import '../core/widgets/primary_button.dart';
import 'app_localizations.dart';
import 'locale_cubit.dart';

/// Opens the language sheet (screen 32). Option labels stay literal in their
/// own language in both builds; choosing a language applies instantly.
Future<void> showLanguageSheet(BuildContext context) {
  return showAppSheet<void>(
    context: context,
    builder: (BuildContext sheetContext) {
      final AppLocalizations l10n = AppLocalizations.of(sheetContext);
      final LocaleCubit cubit = sheetContext.read<LocaleCubit>();
      final String current = sheetContext.watch<LocaleCubit>().state.languageCode;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SheetTitle(title: l10n.t('language.title')),
          _LanguageRow(
            label: 'العربية',
            selected: current == 'ar',
            onTap: () {
              cubit.setLocale('ar');
              Navigator.of(sheetContext).pop();
            },
          ),
          _LanguageRow(
            label: 'English',
            ltr: true,
            selected: current == 'en',
            onTap: () {
              cubit.setLocale('en');
              Navigator.of(sheetContext).pop();
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: SecondaryButton(
              label: l10n.t('language.cancel'),
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        ],
      );
    },
  );
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.ltr = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return SheetRow(
      title: label,
      leading: const SizedBox(width: 0),
      onTap: onTap,
      trailing: selected
          ? const Icon(
              Icons.check_rounded,
              size: 20,
              color: AppColors.accent,
            )
          : null,
    );
  }
}
