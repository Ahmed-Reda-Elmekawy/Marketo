import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_fields.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/account_cubit.dart';

/// New password (frame 14): the new password with a three-level strength
/// hint and confirmation, following the ≥8 characters + digit/symbol rule.
class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({super.key});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _obscure = true;
  bool _saving = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _hasNumberOrSymbol(String value) =>
      RegExp(r'[0-9!@#$%^&*(),.?":{}|<>\-_+=/\\]').hasMatch(value);

  int get _level {
    final String value = _password.text;
    if (value.length < 8 || !_hasNumberOrSymbol(value)) {
      return value.length >= 8 ? 2 : 1;
    }
    return value.length >= 12 ? 3 : 3;
  }

  bool get _ruleOk =>
      _password.text.length >= 8 && _hasNumberOrSymbol(_password.text);

  bool get _matches =>
      _confirm.text.isNotEmpty && _confirm.text == _password.text;

  bool get _canSave => _ruleOk && _matches && !_saving;

  Future<void> _save() async {
    if (!_canSave) {
      return;
    }
    setState(() => _saving = true);
    final AccountCubit account = context.read<AccountCubit>();
    if (account.state.account != null) {
      await account.setPassword(_password.text);
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    context.pushReplacement(AppRoutes.passwordChanged);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int level = _level;
    final Color levelColor = level <= 1
        ? AppColors.error
        : (level == 2 ? AppColors.warning : AppColors.success);
    final String levelLabel = l10n.t(
      level <= 1
          ? 'new-password.weak'
          : (level == 2 ? 'new-password.medium' : 'new-password.strong'),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const MarketoAppBar(showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  8,
                  AppSpacing.xl,
                  24,
                ),
                children: <Widget>[
                  Text(
                    l10n.t('new-password.01'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.t('new-password.subtitle'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    controller: _password,
                    label: l10n.t('new-password.03'),
                    obscure: _obscure,
                    onChanged: (_) => setState(() {}),
                    suffix: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < 3; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            height: 4,
                            decoration: BoxDecoration(
                              color: _password.text.isEmpty
                                  ? AppColors.border
                                  : (i < level
                                      ? levelColor
                                      : AppColors.border),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    levelLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: _confirm,
                    label: l10n.t('new-password.05'),
                    obscure: _obscure,
                    error: _confirm.text.isNotEmpty && !_matches
                        ? l10n.t('new-password.mismatch')
                        : null,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  Banner(
                    message: l10n.t(
                      _ruleOk ? 'new-password.ruleOk' : 'new-password.ruleFail',
                    ),
                    tone: _ruleOk || _password.text.isEmpty
                        ? BannerTone.mute
                        : BannerTone.error,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: l10n.t('new-password.save'),
                    loading: _saving,
                    onPressed: _canSave ? _save : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
