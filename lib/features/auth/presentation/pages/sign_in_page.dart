import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_fields.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/account_cubit.dart';

/// Sign in (frame 06, re-rendered to the settled rule): identifier (email or
/// phone) + password, or continue as a guest. A code is never part of sign-in.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _looksLikeEmail =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_identifier.text.trim());

  bool get _identifierValid {
    final String value = _identifier.text.trim();
    if (value.isEmpty) {
      return false;
    }
    if (_looksLikeEmail) {
      return true;
    }
    final String digits = AccountCubit.normalizePhone(value);
    return RegExp(r'^01[0-9]{9}$').hasMatch(digits);
  }

  bool get _canSubmit => _identifierValid && _password.text.isNotEmpty;

  Future<void> _submit() async {
    if (!_canSubmit || _submitting) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final String? failure = await context.read<AccountCubit>().signIn(
          _identifier.text,
          _password.text,
        );
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    if (failure == null) {
      context.go(AppRoutes.catalog);
    } else {
      setState(() => _error = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isEmail = _looksLikeEmail;
    final bool phoneLike = _identifier.text.trim().isNotEmpty && !isEmail;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.onboarding),
              trailing: InkWell(
                onTap: () => context.go(AppRoutes.catalog),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Text(
                    l10n.t('sign-in.01'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  8,
                  AppSpacing.xl,
                  18,
                ),
                children: <Widget>[
                  Text(
                    l10n.t('sign-in.title'),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.t('sign-in.subtitle'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    controller: _identifier,
                    label: l10n.t('sign-in.identifier'),
                    hint: 'name@example.com',
                    prefixIcon: isEmail
                        ? Icons.alternate_email_rounded
                        : Icons.phone_iphone_rounded,
                    prefixText: phoneLike ? '+20 ' : null,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (String value) {
                      setState(() => _error = null);
                    },
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _password,
                    label: l10n.t('sign-in.password'),
                    obscure: _obscure,
                    onChanged: (String value) => setState(() => _error = null),
                    onSubmitted: (_) => _submit(),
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
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.t('sign-in.passwordHelper'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => context.push(AppRoutes.forgotPassword),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            l10n.t('sign-in.forgot'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Banner(
                      message: l10n.t(_error!),
                      tone: BannerTone.error,
                      actionLabel: _error == 'sign-in.locked'
                          ? l10n.t('account.createAccount')
                          : null,
                      onTap: _error == 'sign-in.locked'
                          ? () => context.push(AppRoutes.createAccount)
                          : null,
                    ),
                  ],
                  if (_identifier.text.isNotEmpty && !_identifierValid) ...<Widget>[
                    const SizedBox(height: 10),
                    Banner(
                      message: l10n.t('sign-in.invalidIdentifier'),
                      tone: BannerTone.warn,
                    ),
                  ],
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: l10n.t('sign-in.submit'),
                    loading: _submitting,
                    onPressed: _canSubmit ? _submit : null,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      const Expanded(child: Divider(color: AppColors.border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          l10n.t('sign-in.07'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider(color: AppColors.border)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SecondaryButton(
                    label: l10n.t('sign-in.guest'),
                    onPressed: () => context.go(AppRoutes.catalog),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.t('sign-in.guestLine'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.createAccount),
                      child: Text(
                        l10n.t('sign-in.noAccount'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: InkWell(
                      onTap: () => showAppSheet<void>(
                        context: context,
                        builder: (BuildContext sheetContext) => Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          child: Text(
                            l10n.t('sign-in.10'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSoft,
                              height: 1.8,
                            ),
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Text(
                          l10n.t('sign-in.10'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.subtle,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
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
