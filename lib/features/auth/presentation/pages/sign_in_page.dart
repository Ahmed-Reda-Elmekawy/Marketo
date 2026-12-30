import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/account_cubit.dart';

/// Sign in (approved Login — Proposal 1 alternative, frames
/// 2037:1067/1118/1169/1220): the brush MARKETO wordmark only — no
/// phone-and-cart lockup — centered above the welcome copy, then
/// email + password, or continue as a guest.
///
/// Geometry follows the approved 412 x 915 frame in all four modes
/// (Arabic Night RTL is the base; Arabic Daylight, English Night and
/// English Daylight mirror the same layout): 24 dp side padding, a
/// 48 x 48 back button at the start edge with its vector chevron
/// centered inside, the 234 x 94 wordmark (white at night, navy in
/// daylight), centered title and subtitle, start-aligned field labels,
/// 56 dp fields with radius 16, a 60 dp amber primary button with dark
/// label, a 60 dp guest button, then the create-account link in bold
/// underlined amber. Real system insets are respected through
/// [SafeArea]; large-font layouts scroll instead of overflowing.
///
/// States: a valid email earns a success check at the end of its field
/// with a success border; the focused field takes the focus border;
/// invalid email / short password show inline errors once the field
/// has been left or a submit was attempted; the primary button is
/// disabled until both fields are valid and shows a spinner while
/// signing in; a failed sign-in shows an error banner. The account
/// behavior is unchanged: [AccountCubit.signIn] against the locally
/// stored account, guest goes to the shopping home, and forgot
/// password / create account push their existing screens.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  bool _obscure = true;
  bool _submitting = false;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onEmailFocusChange);
    _passwordFocus.addListener(_onPasswordFocusChange);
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
    _emailFocus.removeListener(_onEmailFocusChange);
    _passwordFocus.removeListener(_onPasswordFocusChange);
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onEmailFocusChange() {
    if (!_emailFocus.hasFocus && _email.text.trim().isNotEmpty) {
      _emailTouched = true;
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocus.hasFocus && _password.text.isNotEmpty) {
      _passwordTouched = true;
    }
    if (mounted) {
      setState(() {});
    }
  }

  bool get _emailValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim());

  bool get _passwordValid => _password.text.length >= 8;

  bool get _canSubmit => _emailValid && _passwordValid && !_submitting;

  String? _emailError(AppLocalizations l10n) =>
      _emailTouched && !_emailValid ? l10n.t('login.emailInvalid') : null;

  String? _passwordError(AppLocalizations l10n) =>
      _passwordTouched && !_passwordValid
      ? l10n.t('login.passwordShort')
      : null;

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    if (!_canSubmit) {
      // A keyboard submit with invalid fields surfaces both errors
      // instead of silently doing nothing.
      setState(() {
        _emailTouched = true;
        _passwordTouched = true;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final String? failure = await context.read<AccountCubit>().signIn(
      _email.text,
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

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String family = TypographyTokens.familyFor(l10n.locale);
    final Brightness brightness = AppColors.isDark
        ? Brightness.dark
        : Brightness.light;
    final String? emailError = _emailError(l10n);
    final String? passwordError = _passwordError(l10n);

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
                          const SizedBox(height: SpacingTokens.s16),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _BackButton(
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                              onPressed: _submitting ? null : _back,
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s16),
                          Center(
                            child: Semantics(
                              label: 'Marketo',
                              image: true,
                              child: Image.asset(
                                BrandAssets.wordmarkFor(brightness),
                                width: 234,
                                height: 94,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s16),
                          Text(
                            l10n.t('login.title'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: family,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              height: 44 / 28,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s4),
                          Text(
                            l10n.t('login.subtitle'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: family,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              height: 26 / 16,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s24),
                          _FieldLabel(
                            label: l10n.t('login.email'),
                            family: family,
                          ),
                          const SizedBox(height: SpacingTokens.s8),
                          _LoginField(
                            controller: _email,
                            focusNode: _emailFocus,
                            family: family,
                            hint: 'name@example.com',
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[AutofillHints.email],
                            enabled: !_submitting,
                            hasError: emailError != null,
                            isSuccess: _emailValid,
                            onChanged: (_) => setState(() => _error = null),
                            suffix: _emailValid
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 22,
                                    color: AppColors.success,
                                  )
                                : null,
                          ),
                          if (emailError != null) ...<Widget>[
                            const SizedBox(height: 6),
                            _InlineError(message: emailError, family: family),
                          ],
                          const SizedBox(height: SpacingTokens.s16),
                          _FieldLabel(
                            label: l10n.t('login.password'),
                            family: family,
                          ),
                          const SizedBox(height: SpacingTokens.s8),
                          _LoginField(
                            controller: _password,
                            focusNode: _passwordFocus,
                            family: family,
                            obscure: _obscure,
                            textInputAction: TextInputAction.done,
                            autofillHints: const <String>[
                              AutofillHints.password,
                            ],
                            enabled: !_submitting,
                            hasError: passwordError != null,
                            onChanged: (_) => setState(() => _error = null),
                            onSubmitted: (_) => unawaited(_submit()),
                            suffix: IconButton(
                              tooltip: l10n.t(
                                _obscure
                                    ? 'login.showPassword'
                                    : 'login.hidePassword',
                              ),
                              onPressed: _submitting
                                  ? null
                                  : () => setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 22,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (passwordError != null)
                            _InlineError(message: passwordError, family: family)
                          else
                            Text(
                              l10n.t(
                                _obscure
                                    ? 'login.showPasswordHelper'
                                    : 'login.hidePasswordHelper',
                              ),
                              style: TextStyle(
                                fontFamily: family,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                height: 20 / 13,
                                color: AppColors.muted,
                              ),
                            ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              onPressed: _submitting
                                  ? null
                                  : () =>
                                        context.push(AppRoutes.forgotPassword),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.accentInk,
                                minimumSize: const Size(
                                  SpacingTokens.touchTarget,
                                  SpacingTokens.touchTarget,
                                ),
                                padding: EdgeInsets.zero,
                                alignment: AlignmentDirectional.centerStart,
                                textStyle: TextStyle(
                                  fontFamily: family,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 24 / 15,
                                ),
                              ),
                              child: Text(l10n.t('login.forgot')),
                            ),
                          ),
                          if (_error != null) ...<Widget>[
                            Banner(
                              message: l10n.t(_error!),
                              tone: BannerTone.error,
                              actionLabel: _error == 'sign-in.locked'
                                  ? l10n.t('login.createAccount')
                                  : null,
                              onTap: _error == 'sign-in.locked'
                                  ? () => context.push(AppRoutes.createAccount)
                                  : null,
                            ),
                            const SizedBox(height: SpacingTokens.s16),
                          ],
                          SizedBox(
                            height: 60,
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
                                      l10n.t('login.submit'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s12),
                          SizedBox(
                            height: 60,
                            child: OutlinedButton(
                              onPressed: _submitting
                                  ? null
                                  : () => context.go(AppRoutes.catalog),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.ink,
                                backgroundColor: AppColors.card,
                                disabledForegroundColor: AppColors.subtle,
                                side: BorderSide(color: AppColors.subtle),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: SpacingTokens.s24,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    RadiusTokens.r16,
                                  ),
                                ),
                                textStyle: TextStyle(
                                  fontFamily: family,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  height: 28 / 18,
                                ),
                              ),
                              child: Text(
                                l10n.t('login.guest'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.t('login.or'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: family,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 22 / 14,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: SpacingTokens.s8),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text(
                                  l10n.t('login.noAccount'),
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
                                      : () => context.push(
                                          AppRoutes.createAccount,
                                        ),
                                  borderRadius: BorderRadius.circular(
                                    RadiusTokens.r8,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                      vertical: 10,
                                    ),
                                    child: Text(
                                      l10n.t('login.createAccount'),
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
                          const SizedBox(height: SpacingTokens.s24),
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

/// Start-aligned label above a login field.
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
        height: 24 / 15,
        color: AppColors.ink,
      ),
    );
  }
}

/// Inline validation message under a login field.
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

/// 56 dp login field, radius 16, surface fill. The suffix (success
/// check or password eye) sits at the end of the field and reserves
/// its own space, so it never overlaps the typed text. Border
/// priority: error, then success, then focus, then the resting
/// border.
class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.controller,
    required this.focusNode,
    required this.family,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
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
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<String>? autofillHints;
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
    return Container(
      height: 56,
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
          contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 16),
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
  }
}
