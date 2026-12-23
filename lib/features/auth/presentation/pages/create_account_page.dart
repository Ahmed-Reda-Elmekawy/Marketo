import 'dart:io';

import 'package:flutter/services.dart';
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
import '../../../account/presentation/widgets/profile_photo_sheet.dart';

/// Create account (frame 08): name, phone, optional email, password, photo
/// and consent. The account is kept locally; adding a phone or email triggers
/// one 6-digit verification code.
class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  String _avatarPath = '';
  bool _consent = false;
  bool _obscure = true;
  bool _submitting = false;
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _consentError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate(AppLocalizations l10n) {
    final String phone = AccountCubit.normalizePhone(_phone.text);
    final String email = _email.text.trim();
    setState(() {
      _nameError = _name.text.trim().isEmpty
          ? l10n.t('create-account.nameRequired')
          : null;
      _phoneError = !RegExp(r'^01[0-9]{9}$').hasMatch(phone)
          ? l10n.t('create-account.phoneInvalid')
          : null;
      _emailError = email.isNotEmpty &&
              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
          ? l10n.t('create-account.emailInvalid')
          : null;
      _passwordError = _password.text.length < 8
          ? l10n.t('sign-in.passwordHelper')
          : null;
      _confirmError = _password.text != _confirm.text
          ? l10n.t('create-account.passwordMismatch')
          : null;
      _consentError =
          _consent ? null : l10n.t('create-account.consentRequired');
    });
    return _nameError == null &&
        _phoneError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmError == null &&
        _consentError == null;
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!_validate(l10n) || _submitting) {
      return;
    }
    setState(() => _submitting = true);
    final AccountCubit account = context.read<AccountCubit>();
    await account.createAccount(
      name: _name.text,
      phone: _phone.text,
      email: _email.text,
      password: _password.text,
      avatarPath: _avatarPath,
    );
    final bool hasEmail = _email.text.trim().isNotEmpty;
    final String target =
        hasEmail ? _email.text.trim() : AccountCubit.normalizePhone(_phone.text);
    account.issueVerificationCode(target);
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    if (hasEmail) {
      context.pushReplacement(
        AppRoutes.verifyEmail,
        extra: <String, String>{
          'target': target,
          'phone': AccountCubit.normalizePhone(_phone.text),
        },
      );
    } else {
      context.pushReplacement(
        AppRoutes.verifyPhone,
        extra: <String, String>{'target': target},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasAvatar =
        _avatarPath.isNotEmpty && File(_avatarPath).existsSync();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.signIn),
              title: l10n.t('create-account.01'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  4,
                  AppSpacing.xl,
                  20,
                ),
                children: <Widget>[
                  Text(
                    l10n.t('create-account.02'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.t('create-account.subtitle'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: const EdgeInsets.all(10),
                    radius: 14,
                    onTap: () async {
                      final String? path =
                          await showProfilePhotoSheet(
                        context,
                        currentPath: _avatarPath,
                      );
                      if (path != null && mounted) {
                        setState(() => _avatarPath = path);
                      }
                    },
                    child: Row(
                      children: <Widget>[
                        Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: AppColors.accentTint,
                                shape: BoxShape.circle,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: hasAvatar
                                  ? Image.file(
                                      File(_avatarPath),
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(
                                      Icons.person_rounded,
                                      size: 22,
                                      color: AppColors.accent,
                                    ),
                            ),
                            PositionedDirectional(
                              bottom: -2,
                              start: -2,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.card,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.t('create-account.04'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                l10n.t('create-account.05'),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          l10n.t('create-account.06'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _name,
                    label: l10n.t('create-account.07'),
                    hint: l10n.t('create-account.08'),
                    error: _nameError,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _phone,
                    label: l10n.t('create-account.09'),
                    ltr: true,
                    prefixIcon: Icons.phone_iphone_rounded,
                    prefixText: '+20 ',
                    keyboardType: TextInputType.phone,
                    error: _phoneError,
                    textInputAction: TextInputAction.next,
                    formatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _email,
                    label: l10n.t('create-account.10'),
                    hint: l10n.t('create-account.11'),
                    ltr: true,
                    keyboardType: TextInputType.emailAddress,
                    error: _emailError,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _password,
                    label: l10n.t('create-account.password'),
                    obscure: _obscure,
                    error: _passwordError,
                    textInputAction: TextInputAction.next,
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
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _confirm,
                    label: l10n.t('create-account.confirmPassword'),
                    obscure: true,
                    error: _confirmError,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.soft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.t('create-account.info'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSoft,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => setState(() {
                      _consent = !_consent;
                      _consentError = null;
                    }),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            width: 18,
                            height: 18,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: _consent
                                  ? AppColors.accent
                                  : AppColors.card,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: _consent
                                    ? AppColors.accent
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            child: _consent
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.t('create-account.13'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkSoft,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_consentError != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Banner(message: _consentError!, tone: BannerTone.warn),
                  ],
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: l10n.t('create-account.14'),
                    loading: _submitting,
                    onPressed: _consent ? _submit : null,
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
