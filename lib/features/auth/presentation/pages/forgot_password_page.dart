import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/account_cubit.dart';
import '../widgets/auth_chrome.dart';
import '../widgets/auth_form_fields.dart';

/// Forgot password (07 — Approved Forgot Password, section 56:98,
/// frames 56:102/56:120/56:138/56:156): wordmark only, centered
/// title and subtitle, the email label and 52 dp field with the
/// example address as its hint and the envelope icon at the LTR end
/// (the right of the field) in Arabic and English alike, the 56 dp
/// amber send button, the amber bold underlined back-to-sign-in
/// link and the privacy note.
///
/// The resting screen is clean: no error before the shopper types.
/// An invalid address shows the approved inline error with the
/// error mark at the field end once the field is left or a send is
/// attempted; a valid one earns the success check there instead of
/// the envelope. The button stays disabled until the address is
/// valid, then shows the loading and success labels.
///
/// Privacy: the confirmation is always the same generic note —
/// whether or not the email is registered — and sending always
/// advances to the reset OTP screen, so the flow never reveals if
/// an account exists. Requesting another code for the same address
/// inside the 60-second cooldown reuses the code already issued
/// instead of sending a new one; the countdown itself is shown on
/// the reset OTP screen. Behavior is the existing local flow: the
/// code is issued through [AccountCubit] on the device because no
/// email service is connected. Back and the sign-in link return to
/// login.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  /// Approved resend cooldown, in seconds.
  static const int _resendSeconds = 60;

  final TextEditingController _email = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  bool _sending = false;
  bool _sent = false;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _emailFocus.removeListener(_onFocusChange);
    _emailFocus.dispose();
    _email.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_emailFocus.hasFocus && _email.text.trim().isNotEmpty) {
      _touched = true;
    }
    if (mounted) {
      setState(() {});
    }
  }

  bool get _emailValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim());

  bool get _showError => _touched && !_emailValid;

  Future<void> _send() async {
    if (_sending || _sent) {
      return;
    }
    if (!_emailValid) {
      setState(() => _touched = true);
      _emailFocus.requestFocus();
      return;
    }
    final String email = _email.text.trim();
    final AccountCubit account = context.read<AccountCubit>();
    setState(() => _sending = true);
    // Rate limit: inside the 60-second cooldown for the same
    // address, keep the code already issued instead of a new one.
    final DateTime? issuedAt = account.state.pendingCodeIssuedAt;
    final bool coolingDown =
        account.state.pendingTarget == email &&
        account.state.pendingCode != null &&
        issuedAt != null &&
        account.now().difference(issuedAt).inSeconds < _resendSeconds;
    if (!coolingDown) {
      account.issueVerificationCode(email);
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) {
      return;
    }
    setState(() {
      _sending = false;
      _sent = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) {
      return;
    }
    setState(() => _sent = false);
    await context.push(AppRoutes.resetOtp, extra: email);
  }

  void _backToSignIn() {
    if (_sending || _sent) {
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String family = TypographyTokens.familyFor(l10n.locale);
    final bool busy = _sending || _sent;

    return AuthScreenLayout(
      title: l10n.t('forgotPassword.title'),
      subtitle: l10n.t('forgotPassword.subtitle'),
      family: family,
      backTooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onBack: busy ? null : _backToSignIn,
      children: <Widget>[
        const SizedBox(height: 26),
        AuthFieldLabel(label: l10n.t('forgotPassword.email'), family: family),
        const SizedBox(height: SpacingTokens.s4),
        AuthTextField(
          controller: _email,
          focusNode: _emailFocus,
          hint: l10n.t('forgotPassword.emailHint'),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.email],
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
          ],
          enabled: !busy,
          hasError: _showError,
          isSuccess: _emailValid,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => unawaited(_send()),
          suffix: _showError
              ? const AuthStatusIcon(ok: false)
              : _emailValid
              ? const AuthStatusIcon(ok: true)
              : Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: Icon(
                    Icons.mail_outline_rounded,
                    size: 22,
                    color: AppColors.muted,
                  ),
                ),
        ),
        if (_showError) ...<Widget>[
          const SizedBox(height: 6),
          AuthInlineError(
            message: l10n.t('forgotPassword.emailInvalid'),
            family: family,
          ),
        ],
        const SizedBox(height: 28),
        AuthPrimaryButton(
          label: _sent
              ? l10n.t('forgotPassword.done')
              : _sending
              ? l10n.t('forgotPassword.loading')
              : l10n.t('forgotPassword.submit'),
          family: family,
          height: 56,
          surfaceDisabled: true,
          loading: _sending,
          success: _sent,
          onPressed: _emailValid && !busy ? () => unawaited(_send()) : null,
        ),
        const SizedBox(height: SpacingTokens.s4),
        AuthLinkLine(
          linkLabel: l10n.t('forgotPassword.backToSignIn'),
          family: family,
          onTap: busy ? null : _backToSignIn,
        ),
        const SizedBox(height: SpacingTokens.s8),
        Text(
          l10n.t('forgotPassword.note'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: family,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 19 / 13,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}
