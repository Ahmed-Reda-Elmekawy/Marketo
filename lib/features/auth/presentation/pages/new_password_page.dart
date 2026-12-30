import 'dart:async';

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

/// New password (09 — Approved New Password, section 55:1045,
/// frames 55:1049/55:1072/55:1095/55:1118): wordmark only,
/// centered title and subtitle, the new-password and
/// confirm-password labels and 52 dp fields with their eye toggles
/// at the LTR end (the right of the field) in Arabic and English
/// alike, the 56 dp amber save button and the sessions note.
///
/// The resting screen is clean: no password rules, no match
/// message, no error, and the fields start empty — the matching
/// dots in the approved frames are illustrative values, never a
/// prefilled password. The four rules (8+ characters, a letter, a
/// number, a symbol (!@#)) expand with an animated height change
/// only while the new-password field is focused, updating live,
/// and collapse on blur when they all pass, leaving one short
/// summary line when a rule still fails. Confirm feedback appears
/// only after typing or blur: the match check with its success
/// mark, or the mismatch error; editing the new password re-checks
/// the match immediately. Each eye toggles its own field between
/// dots and plain text.
///
/// The save button stays disabled until every rule passes and both
/// fields match. A new password equal to the current one is
/// rejected with the approved error. Saving goes through the
/// existing local flow ([AccountCubit.setPassword], which also
/// signs the account out as the note promises), shows the loading
/// and success labels, then continues to the password-changed
/// confirmation and back to sign-in. Back returns to the reset OTP
/// screen when possible.
class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({super.key});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _saving = false;
  bool _saved = false;
  bool _passwordTouched = false;
  bool _confirmTouched = false;
  bool _sameAsOld = false;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(_onFocusChange);
    _confirmFocus.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _passwordFocus.removeListener(_onFocusChange);
    _confirmFocus.removeListener(_onFocusChange);
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_passwordFocus.hasFocus && _password.text.isNotEmpty) {
      _passwordTouched = true;
    }
    if (!_confirmFocus.hasFocus && _confirm.text.isNotEmpty) {
      _confirmTouched = true;
    }
    if (mounted) {
      setState(() {});
    }
  }

  bool get _ruleLength => _password.text.length >= 8;

  bool get _ruleLetter =>
      RegExp(r'\p{L}', unicode: true).hasMatch(_password.text);

  bool get _ruleNumber => RegExp(r'[0-9٠-٩]').hasMatch(_password.text);

  bool get _ruleSymbol =>
      RegExp(r'[^\p{L}\p{N}\s]', unicode: true).hasMatch(_password.text);

  bool get _passwordValid =>
      _ruleLength && _ruleLetter && _ruleNumber && _ruleSymbol;

  bool get _confirmMatches =>
      _confirm.text.isNotEmpty && _confirm.text == _password.text;

  bool get _confirmMismatch =>
      _confirm.text.isNotEmpty && _confirm.text != _password.text;

  bool get _showMatch =>
      (_confirmTouched || _confirm.text.isNotEmpty) &&
      (_confirmMatches || _confirmMismatch);

  bool get _canSave => _passwordValid && _confirmMatches && !_saving && !_saved;

  void _changed() {
    setState(() => _sameAsOld = false);
  }

  Future<void> _save() async {
    if (_saving || _saved) {
      return;
    }
    if (!_canSave) {
      setState(() {
        _passwordTouched = true;
        _confirmTouched = true;
      });
      (_passwordValid ? _confirmFocus : _passwordFocus).requestFocus();
      return;
    }
    final AccountCubit account = context.read<AccountCubit>();
    if (account.isCurrentPassword(_password.text)) {
      setState(() => _sameAsOld = true);
      _passwordFocus.requestFocus();
      return;
    }
    setState(() => _saving = true);
    if (account.state.account != null) {
      await account.setPassword(_password.text);
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _saved = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) {
      return;
    }
    context.pushReplacement(AppRoutes.passwordChanged);
  }

  void _back() {
    if (_saving || _saved) {
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.resetOtp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String family = TypographyTokens.familyFor(l10n.locale);
    final bool busy = _saving || _saved;
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bool showRulesError =
        _passwordTouched && !_passwordFocus.hasFocus && !_passwordValid;

    return AuthScreenLayout(
      title: l10n.t('newPassword.title'),
      subtitle: l10n.t('newPassword.subtitle'),
      family: family,
      backTooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onBack: busy ? null : _back,
      children: <Widget>[
        const SizedBox(height: 48),
        AuthFieldLabel(label: l10n.t('newPassword.newLabel'), family: family),
        const SizedBox(height: SpacingTokens.s4),
        AuthTextField(
          controller: _password,
          focusNode: _passwordFocus,
          obscure: _obscurePassword,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.next,
          autofillHints: const <String>[AutofillHints.newPassword],
          enabled: !busy,
          hasError: showRulesError || _sameAsOld,
          isSuccess: _passwordValid && !_sameAsOld,
          onChanged: (_) => _changed(),
          suffix: AuthPasswordSuffix(
            statusOk: _passwordValid && !_sameAsOld
                ? true
                : showRulesError || _sameAsOld
                ? false
                : null,
            obscure: _obscurePassword,
            showLabel: l10n.t('newPassword.showPassword'),
            hideLabel: l10n.t('newPassword.hidePassword'),
            onToggle: busy
                ? null
                : () => setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        AnimatedSize(
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: MotionTokens.easeOut,
          alignment: Alignment.topCenter,
          child: _passwordFocus.hasFocus
              ? AuthPasswordRules(
                  family: family,
                  lengthOk: _ruleLength,
                  letterOk: _ruleLetter,
                  numberOk: _ruleNumber,
                  symbolOk: _ruleSymbol,
                  lengthLabel: l10n.t('newPassword.ruleLength'),
                  letterLabel: l10n.t('newPassword.ruleLetter'),
                  numberLabel: l10n.t('newPassword.ruleNumber'),
                  symbolLabel: l10n.t('newPassword.ruleSymbol'),
                )
              : const SizedBox(width: double.infinity),
        ),
        if (_sameAsOld) ...<Widget>[
          const SizedBox(height: 6),
          AuthInlineError(
            message: l10n.t('newPassword.sameAsOld'),
            family: family,
          ),
        ] else if (showRulesError) ...<Widget>[
          const SizedBox(height: 6),
          AuthInlineError(
            message: l10n.t('newPassword.rulesInvalid'),
            family: family,
          ),
        ],
        const SizedBox(height: SpacingTokens.s24),
        AuthFieldLabel(
          label: l10n.t('newPassword.confirmLabel'),
          family: family,
        ),
        const SizedBox(height: SpacingTokens.s4),
        AuthTextField(
          controller: _confirm,
          focusNode: _confirmFocus,
          obscure: _obscureConfirm,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.newPassword],
          enabled: !busy,
          hasError: _showMatch && _confirmMismatch,
          isSuccess: _showMatch && _confirmMatches,
          onChanged: (_) => _changed(),
          onSubmitted: (_) => unawaited(_save()),
          suffix: AuthPasswordSuffix(
            statusOk: _showMatch ? _confirmMatches : null,
            obscure: _obscureConfirm,
            showLabel: l10n.t('newPassword.showConfirm'),
            hideLabel: l10n.t('newPassword.hideConfirm'),
            onToggle: busy
                ? null
                : () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
        ),
        if (_showMatch) ...<Widget>[
          const SizedBox(height: 6),
          AuthMatchMessage(
            matches: _confirmMatches,
            message: l10n.t(
              _confirmMatches ? 'newPassword.match' : 'newPassword.mismatch',
            ),
            family: family,
          ),
        ],
        const SizedBox(height: 28),
        AuthPrimaryButton(
          label: _saved
              ? l10n.t('newPassword.done')
              : _saving
              ? l10n.t('newPassword.loading')
              : l10n.t('newPassword.submit'),
          family: family,
          height: 56,
          surfaceDisabled: true,
          loading: _saving,
          success: _saved,
          onPressed: _canSave ? () => unawaited(_save()) : null,
        ),
        const SizedBox(height: SpacingTokens.s16),
        Text(
          l10n.t('newPassword.note'),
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
