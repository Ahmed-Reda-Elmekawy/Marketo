import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/account_cubit.dart';

/// Create account (approved Sign Up — Proposal 1, section 2030:1117,
/// frames 2030:1119/1145/1171/1197): the brush MARKETO wordmark only,
/// then full name, email, Egyptian mobile number, password and confirm
/// password, the amber create button, the sign-in switch line and the
/// terms line pinned at the very bottom.
///
/// Geometry follows the approved 412 x 915 frame in all four modes
/// (Arabic Night RTL is the base; Arabic Daylight, English Night and
/// English Daylight mirror the same layout): 24 dp side padding, a
/// 48 x 48 back button at the start edge with its vector chevron
/// centered inside, the 168 x 68 wordmark (white at night, navy in
/// daylight), centered title and subtitle, start-aligned field labels,
/// 52 dp fields with radius 16 and a uniform 12 dp gap between field
/// blocks, a 56 dp amber primary button with dark label, the
/// already-have-an-account line whose sign-in link is bold underlined
/// amber, and one connected terms link at the bottom. Real system
/// insets are respected through [SafeArea]; large-font layouts scroll
/// instead of overflowing, and the slack above the terms line shrinks
/// first when validation content expands.
///
/// The screen starts clean: the example name, email and phone from the
/// approved frames are hints, with no errors and no password rules
/// visible. The password rules expand (animated, taking no space
/// before that) only while the password field is focused, with live
/// indicators for length, letter, number and symbol; they collapse on
/// blur when every rule passes, and a short error replaces them when
/// they do not. Confirm password checks the match as it is typed and
/// on blur. Name, email and mobile errors appear only after the field
/// is left or a submit is attempted. The create button stays disabled
/// until every field is valid, the rules pass and the passwords match.
///
/// Email, phone and both password fields are LTR inside the RTL
/// screen: their text starts at the left and their status / eye icons
/// sit at the LTR end (the right of the field), reserving their own
/// space so they never overlap the typed text. The eye toggles carry
/// TalkBack labels for show / hide, separately for each password.
///
/// Behavior is the existing local account flow, unchanged:
/// [AccountCubit.createAccount], then a verification code is issued
/// for the email and the verify-email screen replaces this one. The
/// sign-in link pushes the login screen; back pops when possible and
/// otherwise returns to login. The terms link opens the same
/// document sheet the settings screen uses until the document itself
/// is available in the app.
class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitting = false;
  bool _nameTouched = false;
  bool _emailTouched = false;
  bool _phoneTouched = false;
  bool _passwordTouched = false;
  String? _error;

  List<FocusNode> get _focusNodes => <FocusNode>[
    _nameFocus,
    _emailFocus,
    _phoneFocus,
    _passwordFocus,
    _confirmFocus,
  ];

  @override
  void initState() {
    super.initState();
    for (final FocusNode node in _focusNodes) {
      node.addListener(_onFocusChange);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode the brush wordmark immediately so the brand moment is
    // complete on the first visible frame.
    precacheImage(
      AssetImage(
        BrandAssets.wordmarkFor(
          AppColors.isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      context,
    );
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes) {
      node.removeListener(_onFocusChange);
      node.dispose();
    }
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    // A field counts as touched once it has been left with content,
    // so errors never appear on a screen the user has not typed in.
    if (!_nameFocus.hasFocus && _name.text.trim().isNotEmpty) {
      _nameTouched = true;
    }
    if (!_emailFocus.hasFocus && _email.text.trim().isNotEmpty) {
      _emailTouched = true;
    }
    if (!_phoneFocus.hasFocus && _phone.text.trim().isNotEmpty) {
      _phoneTouched = true;
    }
    if (!_passwordFocus.hasFocus && _password.text.isNotEmpty) {
      _passwordTouched = true;
    }
    if (mounted) {
      setState(() {});
    }
  }

  bool get _nameValid => _name.text.trim().length >= 2;

  bool get _emailValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim());

  String get _phoneDigits => _phone.text.replaceAll(RegExp(r'[^0-9]'), '');

  bool get _phoneValid => RegExp(r'^01[0-9]{9}$').hasMatch(_phoneDigits);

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

  bool get _canSubmit =>
      _nameValid &&
      _emailValid &&
      _phoneValid &&
      _passwordValid &&
      _confirmMatches &&
      !_submitting;

  String? _nameError(AppLocalizations l10n) =>
      _nameTouched && !_nameValid ? l10n.t('signup.nameRequired') : null;

  String? _emailError(AppLocalizations l10n) =>
      _emailTouched && !_emailValid ? l10n.t('signup.emailInvalid') : null;

  String? _phoneError(AppLocalizations l10n) =>
      _phoneTouched && !_phoneValid ? l10n.t('signup.phoneInvalid') : null;

  String? _passwordError(AppLocalizations l10n) =>
      _passwordTouched && !_passwordFocus.hasFocus && !_passwordValid
      ? l10n.t('signup.passwordInvalid')
      : null;

  void _changed() {
    setState(() => _error = null);
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    if (!_canSubmit) {
      // A keyboard submit with invalid fields surfaces every error and
      // moves to the first field that needs attention instead of
      // silently doing nothing.
      setState(() {
        _nameTouched = true;
        _emailTouched = true;
        _phoneTouched = true;
        _passwordTouched = true;
      });
      final FocusNode firstInvalid = !_nameValid
          ? _nameFocus
          : !_emailValid
          ? _emailFocus
          : !_phoneValid
          ? _phoneFocus
          : !_passwordValid
          ? _passwordFocus
          : _confirmFocus;
      firstInvalid.requestFocus();
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final AccountCubit account = context.read<AccountCubit>();
    final String email = _email.text.trim();
    final String phone = AccountCubit.normalizePhone(_phone.text);
    try {
      await account.createAccount(
        name: _name.text,
        phone: _phone.text,
        email: email,
        password: _password.text,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = 'signup.error';
      });
      return;
    }
    account.issueVerificationCode(email);
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    context.pushReplacement(
      AppRoutes.verifyEmail,
      extra: <String, String>{'target': email, 'phone': phone},
    );
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.signIn);
    }
  }

  void _showTerms(AppLocalizations l10n) {
    showAppSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SheetTitle(title: l10n.t('signup.termsLink')),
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
    final String family = TypographyTokens.familyFor(l10n.locale);
    final Brightness brightness = AppColors.isDark
        ? Brightness.dark
        : Brightness.light;
    final String? nameError = _nameError(l10n);
    final String? emailError = _emailError(l10n);
    final String? phoneError = _phoneError(l10n);
    final String? passwordError = _passwordError(l10n);
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final double termsFontSize = l10n.locale.languageCode == 'ar' ? 12.5 : 11;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const SizedBox(height: 20),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _BackButton(
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                              onPressed: _submitting ? null : _back,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: Semantics(
                              label: 'Marketo',
                              image: true,
                              child: Image.asset(
                                BrandAssets.wordmarkFor(brightness),
                                width: 168,
                                height: 68,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s12),
                          Text(
                            l10n.t('signup.title'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: family,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              height: 40 / 28,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            l10n.t('signup.subtitle'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: family,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              height: 24 / 15,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s8),
                          _FieldLabel(
                            label: l10n.t('signup.name'),
                            family: family,
                          ),
                          const SizedBox(height: SpacingTokens.s4),
                          _SignUpField(
                            controller: _name,
                            focusNode: _nameFocus,
                            family: family,
                            hint: l10n.t('signup.nameHint'),
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[AutofillHints.name],
                            enabled: !_submitting,
                            hasError: nameError != null,
                            onChanged: (_) => _changed(),
                          ),
                          if (nameError != null) ...<Widget>[
                            const SizedBox(height: 6),
                            _InlineError(message: nameError, family: family),
                          ],
                          const SizedBox(height: SpacingTokens.s12),
                          _FieldLabel(
                            label: l10n.t('signup.email'),
                            family: family,
                          ),
                          const SizedBox(height: SpacingTokens.s4),
                          _SignUpField(
                            controller: _email,
                            focusNode: _emailFocus,
                            family: family,
                            hint: l10n.t('signup.emailHint'),
                            ltr: true,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[AutofillHints.email],
                            enabled: !_submitting,
                            hasError: emailError != null,
                            isSuccess: _emailValid,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.deny(RegExp(r'\s')),
                            ],
                            onChanged: (_) => _changed(),
                            suffix: _emailValid
                                ? const _StatusIcon(ok: true)
                                : emailError != null
                                ? const _StatusIcon(ok: false)
                                : null,
                          ),
                          if (emailError != null) ...<Widget>[
                            const SizedBox(height: 6),
                            _InlineError(message: emailError, family: family),
                          ],
                          const SizedBox(height: SpacingTokens.s12),
                          _FieldLabel(
                            label: l10n.t('signup.phone'),
                            family: family,
                          ),
                          const SizedBox(height: SpacingTokens.s4),
                          _SignUpField(
                            controller: _phone,
                            focusNode: _phoneFocus,
                            family: family,
                            hint: l10n.t('signup.phoneHint'),
                            ltr: true,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[
                              AutofillHints.telephoneNumber,
                            ],
                            enabled: !_submitting,
                            hasError: phoneError != null,
                            inputFormatters: <TextInputFormatter>[
                              _EgyptianPhoneFormatter(),
                            ],
                            onChanged: (_) => _changed(),
                          ),
                          if (phoneError != null) ...<Widget>[
                            const SizedBox(height: 6),
                            _InlineError(message: phoneError, family: family),
                          ],
                          const SizedBox(height: SpacingTokens.s12),
                          _FieldLabel(
                            label: l10n.t('signup.password'),
                            family: family,
                          ),
                          const SizedBox(height: SpacingTokens.s4),
                          _SignUpField(
                            controller: _password,
                            focusNode: _passwordFocus,
                            family: family,
                            ltr: true,
                            obscure: _obscurePassword,
                            keyboardType: TextInputType.visiblePassword,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[
                              AutofillHints.newPassword,
                            ],
                            enabled: !_submitting,
                            hasError: passwordError != null,
                            isSuccess: _passwordValid,
                            onChanged: (_) => _changed(),
                            suffix: _PasswordSuffix(
                              statusOk: _passwordValid
                                  ? true
                                  : passwordError != null
                                  ? false
                                  : null,
                              obscure: _obscurePassword,
                              showLabel: l10n.t('signup.showPassword'),
                              hideLabel: l10n.t('signup.hidePassword'),
                              onToggle: _submitting
                                  ? null
                                  : () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                            ),
                          ),
                          AnimatedSize(
                            duration: reducedMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 240),
                            curve: MotionTokens.easeOut,
                            alignment: Alignment.topCenter,
                            child: _passwordFocus.hasFocus
                                ? _PasswordRules(
                                    family: family,
                                    lengthOk: _ruleLength,
                                    letterOk: _ruleLetter,
                                    numberOk: _ruleNumber,
                                    symbolOk: _ruleSymbol,
                                    lengthLabel: l10n.t('signup.ruleLength'),
                                    letterLabel: l10n.t('signup.ruleLetter'),
                                    numberLabel: l10n.t('signup.ruleNumber'),
                                    symbolLabel: l10n.t('signup.ruleSymbol'),
                                  )
                                : const SizedBox(width: double.infinity),
                          ),
                          if (passwordError != null) ...<Widget>[
                            const SizedBox(height: 6),
                            _InlineError(
                              message: passwordError,
                              family: family,
                            ),
                          ],
                          const SizedBox(height: SpacingTokens.s12),
                          _FieldLabel(
                            label: l10n.t('signup.confirm'),
                            family: family,
                          ),
                          const SizedBox(height: SpacingTokens.s4),
                          _SignUpField(
                            controller: _confirm,
                            focusNode: _confirmFocus,
                            family: family,
                            ltr: true,
                            obscure: _obscureConfirm,
                            keyboardType: TextInputType.visiblePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const <String>[
                              AutofillHints.newPassword,
                            ],
                            enabled: !_submitting,
                            hasError: _confirmMismatch,
                            isSuccess: _confirmMatches,
                            onChanged: (_) => _changed(),
                            onSubmitted: (_) => unawaited(_submit()),
                            suffix: _PasswordSuffix(
                              statusOk: _confirmMatches
                                  ? true
                                  : _confirmMismatch
                                  ? false
                                  : null,
                              obscure: _obscureConfirm,
                              showLabel: l10n.t('signup.showConfirm'),
                              hideLabel: l10n.t('signup.hideConfirm'),
                              onToggle: _submitting
                                  ? null
                                  : () => setState(
                                      () => _obscureConfirm = !_obscureConfirm,
                                    ),
                            ),
                          ),
                          if (_confirmMatches || _confirmMismatch) ...<Widget>[
                            const SizedBox(height: 6),
                            _MatchMessage(
                              matches: _confirmMatches,
                              message: l10n.t(
                                _confirmMatches
                                    ? 'signup.passwordMatch'
                                    : 'signup.passwordMismatch',
                              ),
                              family: family,
                            ),
                          ],
                          if (_error != null) ...<Widget>[
                            const SizedBox(height: SpacingTokens.s12),
                            Banner(
                              message: l10n.t(_error!),
                              tone: BannerTone.error,
                            ),
                          ],
                          const SizedBox(height: SpacingTokens.s16),
                          SizedBox(
                            height: 56,
                            child: FilledButton(
                              onPressed: _canSubmit
                                  ? () => unawaited(_submit())
                                  : null,
                              style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.resolveWith<Color>((
                                      Set<WidgetState> states,
                                    ) {
                                      if (states.contains(
                                        WidgetState.disabled,
                                      )) {
                                        return AppColors.tokens.actionAmber
                                            .withValues(alpha: 0.45);
                                      }
                                      return states.contains(
                                            WidgetState.pressed,
                                          )
                                          ? AppColors.tokens.actionAmberPressed
                                          : AppColors.tokens.actionAmber;
                                    }),
                                foregroundColor: WidgetStateProperty.all<Color>(
                                  AppColors.tokens.onAmber,
                                ),
                                padding:
                                    WidgetStateProperty.all<EdgeInsetsGeometry>(
                                      const EdgeInsets.symmetric(
                                        horizontal: SpacingTokens.s24,
                                      ),
                                    ),
                                shape: WidgetStateProperty.all<OutlinedBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      RadiusTokens.r16,
                                    ),
                                  ),
                                ),
                                textStyle: WidgetStateProperty.all<TextStyle>(
                                  TextStyle(
                                    fontFamily: family,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    height: 32 / 20,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (_submitting) ...<Widget>[
                                    SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.tokens.onAmber,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: SpacingTokens.s12),
                                  ],
                                  Flexible(
                                    child: Text(
                                      l10n.t('signup.submit'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text(
                                  l10n.t('signup.haveAccount'),
                                  style: TextStyle(
                                    fontFamily: family,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    height: 26 / 16,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: _submitting
                                      ? null
                                      : () => context.push(AppRoutes.signIn),
                                  borderRadius: BorderRadius.circular(
                                    RadiusTokens.r8,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      l10n.t('signup.signIn'),
                                      style: TextStyle(
                                        fontFamily: family,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        height: 26 / 16,
                                        color: AppColors.accentInk,
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.accentInk,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: SpacingTokens.s12),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text(
                                  l10n.t('signup.termsPrefix'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: family,
                                    fontSize: termsFontSize,
                                    fontWeight: FontWeight.w400,
                                    height: 18 / termsFontSize,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Semantics(
                                  link: true,
                                  child: InkWell(
                                    onTap: _submitting
                                        ? null
                                        : () => _showTerms(l10n),
                                    borderRadius: BorderRadius.circular(
                                      RadiusTokens.r8,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        l10n.t('signup.termsLink'),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: family,
                                          fontSize: termsFontSize,
                                          fontWeight: FontWeight.w600,
                                          height: 18 / termsFontSize,
                                          color: AppColors.accentInk,
                                          decoration: TextDecoration.underline,
                                          decorationColor: AppColors.accentInk,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 48 x 48 back button at the start edge: surface fill, subtle
/// outline, radius 16, and the directional chevron centered inside
/// the frame (pointing right in RTL, left in LTR).
class _BackButton extends StatelessWidget {
  const _BackButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      width: SpacingTokens.touchTarget,
      height: SpacingTokens.touchTarget,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusTokens.r16),
          side: BorderSide(color: AppColors.subtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Tooltip(
            message: tooltip,
            child: Center(
              // Material chevrons auto-mirror in RTL; pin the icon to
              // LTR so the chosen glyph keeps pointing the approved
              // way (right in RTL, left in LTR), centered in the frame.
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  rtl
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  size: 26,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Start-aligned label above a sign-up field.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.family});

  final String label;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: family,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 20 / 15,
        color: AppColors.ink,
      ),
    );
  }
}

/// Inline validation message under a sign-up field.
class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.family});

  final String message;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: TextStyle(
        fontFamily: family,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 20 / 13,
        color: AppColors.error,
      ),
    );
  }
}

/// Confirm-password match line: a success check with the match copy,
/// or an error mark with the mismatch copy.
class _MatchMessage extends StatelessWidget {
  const _MatchMessage({
    required this.matches,
    required this.message,
    required this.family,
  });

  final bool matches;
  final String message;
  final String family;

  @override
  Widget build(BuildContext context) {
    final Color color = matches ? AppColors.successInk : AppColors.error;
    return Row(
      children: <Widget>[
        Icon(
          matches ? Icons.check_circle_rounded : Icons.error_rounded,
          size: 16,
          color: matches ? AppColors.success : AppColors.error,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              fontFamily: family,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 20 / 13,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

/// Small status mark at the LTR end of a field: a success check when
/// the value is valid, an error mark when it is not.
class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.ok});

  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: Icon(
        ok ? Icons.check_rounded : Icons.error_rounded,
        size: 22,
        color: ok ? AppColors.success : AppColors.error,
      ),
    );
  }
}

/// Password field suffix: the optional status mark, then the eye
/// toggle with its TalkBack show / hide label, both at the LTR end
/// of the field.
class _PasswordSuffix extends StatelessWidget {
  const _PasswordSuffix({
    required this.statusOk,
    required this.obscure,
    required this.showLabel,
    required this.hideLabel,
    required this.onToggle,
  });

  final bool? statusOk;
  final bool obscure;
  final String showLabel;
  final String hideLabel;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (statusOk != null) _StatusIcon(ok: statusOk!),
        IconButton(
          tooltip: obscure ? showLabel : hideLabel,
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 22,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

/// The four live password rules, shown only while the password field
/// is focused. Each rule carries its own indicator: a filled success
/// check once it passes, a muted ring while it does not.
class _PasswordRules extends StatelessWidget {
  const _PasswordRules({
    required this.family,
    required this.lengthOk,
    required this.letterOk,
    required this.numberOk,
    required this.symbolOk,
    required this.lengthLabel,
    required this.letterLabel,
    required this.numberLabel,
    required this.symbolLabel,
  });

  final String family;
  final bool lengthOk;
  final bool letterOk;
  final bool numberOk;
  final bool symbolOk;
  final String lengthLabel;
  final String letterLabel;
  final String numberLabel;
  final String symbolLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: SpacingTokens.s12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(RadiusTokens.r12),
          border: Border.all(color: AppColors.border),
        ),
        child: Wrap(
          spacing: SpacingTokens.s16,
          runSpacing: SpacingTokens.s8,
          children: <Widget>[
            _RuleItem(label: lengthLabel, ok: lengthOk, family: family),
            _RuleItem(label: letterLabel, ok: letterOk, family: family),
            _RuleItem(label: numberLabel, ok: numberOk, family: family),
            _RuleItem(label: symbolLabel, ok: symbolOk, family: family),
          ],
        ),
      ),
    );
  }
}

class _RuleItem extends StatelessWidget {
  const _RuleItem({
    required this.label,
    required this.ok,
    required this.family,
  });

  final String label;
  final bool ok;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          ok ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 18,
          color: ok ? AppColors.success : AppColors.subtle,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontFamily: family,
            fontSize: 13,
            fontWeight: ok ? FontWeight.w600 : FontWeight.w400,
            height: 20 / 13,
            color: ok ? AppColors.successInk : AppColors.muted,
          ),
        ),
      ],
    );
  }
}

/// 52 dp sign-up field, radius 16, surface fill. LTR fields (email,
/// phone, passwords) keep their text at the left and their suffix at
/// the right even on the RTL screen; the suffix reserves its own
/// space, so it never overlaps the typed text. Border priority:
/// error, then success, then focus, then the resting border.
class _SignUpField extends StatelessWidget {
  const _SignUpField({
    required this.controller,
    required this.focusNode,
    required this.family,
    this.hint,
    this.ltr = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.obscure = false,
    this.enabled = true,
    this.hasError = false,
    this.isSuccess = false,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String family;
  final String? hint;
  final bool ltr;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscure;
  final bool enabled;
  final bool hasError;
  final bool isSuccess;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final bool focused = focusNode.hasFocus;
    final Color resting = hasError
        ? AppColors.error
        : isSuccess
        ? AppColors.success
        : AppColors.border;
    final Color focusedColor = hasError
        ? AppColors.error
        : isSuccess
        ? AppColors.success
        : AppColors.tokens.focus;
    final Color borderColor = focused ? focusedColor : resting;
    final Widget field = Container(
      height: 52,
      decoration: BoxDecoration(
        color: enabled ? AppColors.card : AppColors.soft,
        borderRadius: BorderRadius.circular(RadiusTokens.r16),
        border: Border.all(
          color: borderColor,
          width: hasError || isSuccess || focused ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        obscureText: obscure,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontFamily: family,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 24 / 16,
          color: AppColors.ink,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: family,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.subtle,
          ),
          filled: false,
          contentPadding: EdgeInsetsDirectional.fromSTEB(
            16,
            14,
            suffix == null ? 16 : 8,
            14,
          ),
          suffixIcon: suffix,
          suffixIconConstraints: const BoxConstraints(
            minWidth: SpacingTokens.touchTarget,
            minHeight: SpacingTokens.touchTarget,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
        ),
      ),
    );
    if (!ltr) {
      return field;
    }
    return Directionality(textDirection: TextDirection.ltr, child: field);
  }
}

/// Groups an Egyptian mobile number as it is typed — 0109 459 7301 —
/// keeping digits only, at most the 11 local digits. A pasted +20
/// number is folded back to the local 01 form.
class _EgyptianPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('20') && digits.length > 11) {
      digits = '0${digits.substring(2)}';
    }
    if (digits.length > 11) {
      digits = digits.substring(0, 11);
    }
    final StringBuffer grouped = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 4 || i == 7) {
        grouped.write(' ');
      }
      grouped.write(digits[i]);
    }
    final String text = grouped.toString();
    // Keep the cursor after the same digit it followed before grouping.
    final int cursor = newValue.selection.baseOffset.clamp(
      0,
      newValue.text.length,
    );
    int digitsBeforeCursor = newValue.text
        .substring(0, cursor)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    if (digitsBeforeCursor > digits.length) {
      digitsBeforeCursor = digits.length;
    }
    int offset = 0;
    int seen = 0;
    while (offset < text.length && seen < digitsBeforeCursor) {
      if (text[offset] != ' ') {
        seen++;
      }
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
