import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/language_sheet.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';

/// Settings (screen 31): appearance switch (system/light/dark, dark is the
/// base), notification toggles, language row, and about rows.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _showDocument(
    BuildContext context,
    AppLocalizations l10n,
    String title,
  ) {
    showAppSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SheetTitle(title: title),
            const SizedBox(height: 4),
            Text(
              l10n.t('settings.unavailable'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 16),
            SecondaryButton(
              label: l10n.t('common.close'),
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = l10n.languageCode;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.account);
                }
              },
              title: l10n.t('settings.title'),
            ),
            Expanded(
              child: BlocBuilder<AccountCubit, AccountState>(
                builder: (BuildContext context, AccountState state) {
                  final AccountCubit cubit = context.read<AccountCubit>();
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 20, 24),
                    children: <Widget>[
                      _SectionLabel(l10n.t('settings.notifications')),
                      AppCard(
                        radius: 16,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: <Widget>[
                            _ToggleRow(
                              label: l10n.t('settings.orderUpdates'),
                              value: state.notifyOrders,
                              onChanged: cubit.setNotifyOrders,
                            ),
                            Divider(
                              height: 1,
                              indent: 14,
                              endIndent: 14,
                              color: AppColors.border,
                            ),
                            _ToggleRow(
                              label: l10n.t('settings.offers'),
                              value: state.notifyOffers,
                              onChanged: cubit.setNotifyOffers,
                              showDivider: false,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          l10n.t('settings.notificationsOff'),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.subtle,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel(l10n.t('settings.appearance')),
                      AppCard(
                        radius: 16,
                        padding: const EdgeInsets.all(8),
                        child: BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (BuildContext context, ThemeMode mode) {
                            return Row(
                              children: <Widget>[
                                _ModeOption(
                                  label: l10n.t('settings.appearanceSystem'),
                                  icon: Icons.brightness_auto_rounded,
                                  selected: mode == ThemeMode.system,
                                  onTap: () => context
                                      .read<ThemeCubit>()
                                      .setMode(ThemeMode.system),
                                ),
                                _ModeOption(
                                  label: l10n.t('settings.appearanceLight'),
                                  icon: Icons.light_mode_rounded,
                                  selected: mode == ThemeMode.light,
                                  onTap: () => context
                                      .read<ThemeCubit>()
                                      .setMode(ThemeMode.light),
                                ),
                                _ModeOption(
                                  label: l10n.t('settings.appearanceDark'),
                                  icon: Icons.dark_mode_rounded,
                                  selected: mode == ThemeMode.dark,
                                  onTap: () => context
                                      .read<ThemeCubit>()
                                      .setMode(ThemeMode.dark),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel(l10n.t('settings.language')),
                      AppCard(
                        radius: 16,
                        padding: EdgeInsets.zero,
                        child: _LinkRow(
                          label: l10n.t('settings.language'),
                          value: language == 'ar' ? 'العربية' : 'English',
                          onTap: () => showLanguageSheet(context),
                          showDivider: false,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel(l10n.t('settings.about')),
                      AppCard(
                        radius: 16,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: <Widget>[
                            _LinkRow(
                              label: l10n.t('settings.version'),
                              value: '0.1.0',
                              ltrValue: true,
                              onTap: null,
                            ),
                            _LinkRow(
                              label: l10n.t('settings.terms'),
                              onTap: () => _showDocument(
                                context,
                                l10n,
                                l10n.t('settings.terms'),
                              ),
                            ),
                            _LinkRow(
                              label: l10n.t('settings.privacy'),
                              onTap: () => _showDocument(
                                context,
                                l10n,
                                l10n.t('settings.privacy'),
                              ),
                              showDivider: false,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.showDivider = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.emerald,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.border,
                  trackOutlineColor: const WidgetStatePropertyAll<Color>(
                    Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 14,
            endIndent: 14,
            color: AppColors.border,
          ),
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.label,
    this.value,
    this.onTap,
    this.ltrValue = false,
    this.showDivider = true,
  });

  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool ltrValue;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  if (value != null) ...<Widget>[
                    Text(
                      value!,
                      textDirection: ltrValue ? TextDirection.ltr : null,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  if (onTap != null)
                    Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.subtle,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 14,
            endIndent: 14,
            color: AppColors.border,
          ),
      ],
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.tokens.onAmber : AppColors.muted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.tokens.onAmber : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
