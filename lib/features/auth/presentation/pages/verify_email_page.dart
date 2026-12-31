import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/code_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/user_profile.dart';
import '../../../account/presentation/cubit/account_cubit.dart';
import '../widgets/auth_chrome.dart';
import '../widgets/resend_timer.dart';

/// The three in-place states of the verify-email screen. Switching
/// between them never leaves the screen and never loses data: the
/// typed code, the countdown and the account details all survive an
/// edit round-trip, and only saving a new email clears the code
/// (the old code is invalidated with it).
enum _VerifyMode { landing, editing, code }

/// Verify email (approved section 53:98, frames
/// 53:102/117/132/147; Change Email 05A section 88:395 and
/// Email Updated & Code Resent 05B section 88:545): the brush
/// MARKETO wordmark only, the start-aligned
/// title, the delivery-parcel artwork, the "we sent a code to
/// {email}" body with the address shown in full and LTR, the amber
/// enter-code button, the resend button, the underlined amber
/// change-email link and the 10-minute note.
///
/// Geometry follows the approved 412 x 915 frame in all four modes
/// (Arabic Night RTL is the base; Arabic Daylight, English Night
/// and English Daylight mirror the same layout): 24 dp side
/// padding, a 48 x 48 back button at the start edge with its vector
/// chevron centered inside, the 168 x 68 wordmark, the 364 x 224
/// parcel artwork at radius 20 (never mirrored in RTL), 60 dp
/// buttons at radius 16. Real system insets are respected through
/// [SafeArea]; large-font layouts scroll instead of overflowing.
///
/// Resend starts enabled, as approved: tapping it issues a new code
/// and disables the button behind a live mm:ss countdown
/// (`Resend code in 00:45`), re-enabling at 00:00.
///
/// Change email switches in place to Flow A — the new-email field
/// prefilled with the current address, save-and-resend and cancel —
/// never returning to sign up. Invalid format and already-used
/// addresses show their approved inline errors; cancel returns
/// unchanged. Saving updates the account email, invalidates the
/// old code, issues a new one and lands on Flow B: the success
/// banner (`Email updated and code resent`), the new address
/// in the body and the 00:45 resend countdown running.
///
/// Behavior is the existing local verification flow, unchanged:
/// the code is issued and checked through [AccountCubit]
/// (`issueVerificationCode` / `verifyCode`, shown on the device
/// because no email service is connected), a correct code continues
/// to phone verification when a phone was given and otherwise to
/// the shopping home. Enter code reveals the six-box code entry in
/// place on this screen until the separate Email OTP screen lands.
/// Back returns from edit/code to the landing state, then pops
/// when possible and otherwise returns to login.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({this.target = '', this.phone = '', super.key});

  final String target;
  final String phone;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  /// Approved resend countdown, in seconds.
  static const int _resendSeconds = 45;

  _VerifyMode _mode = _VerifyMode.landing;
  String _email = '';
  String _code = '';
  bool _codeError = false;
  bool _submitting = false;
  bool _saving = false;
  bool _updated = false;
  bool _resent = false;
  String? _emailErrorKey;

  final TextEditingController _emailController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();

  /// Resend countdown kept in the page state, so it keeps running
  /// across the landing / edit / code states instead of resetting
  /// whenever one of them leaves the tree. Zero means resend is
  /// enabled, which is also the approved starting state.
  Timer? _countdown;
  int _remaining = 0;

  @override
  void initState() {
    super.initState();
    _email = widget.target.trim();
    _emailFocus.addListener(_onEmailFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode the wordmark and artwork immediately so the approved
    // frame is complete on the first visible frame.
    precacheImage(
      AssetImage(
        BrandAssets.wordmarkFor(
          AppColors.isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      context,
    );
    precacheImage(const AssetImage(VerifyEmailAssets.parcel), context);
    if (_email.isEmpty) {
      final AccountCubit account = context.read<AccountCubit>();
      _email =
          account.state.pendingTarget ?? account.state.account?.email ?? '';
    }
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _emailFocus.removeListener(_onEmailFocusChange);
    _emailFocus.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onEmailFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  bool get _emailFormatValid => RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
  ).hasMatch(_emailController.text.trim());

  void _openEdit() {
    setState(() {
      _mode = _VerifyMode.editing;
      _emailErrorKey = null;
      _emailController.text = _email;
      _emailController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _email.length,
      );
    });
    _emailFocus.requestFocus();
  }

  void _cancelEdit() {
    // Cancel returns unchanged: address, typed code, countdown and
    // any success banner all stay exactly as they were.
    setState(() {
      _mode = _VerifyMode.landing;
      _emailErrorKey = null;
      _emailController.text = _email;
    });
    _emailFocus.unfocus();
  }

  Future<void> _saveEmail() async {
    if (_saving) {
      return;
    }
    final String next = _emailController.text.trim();
    if (!_emailFormatValid) {
      setState(() => _emailErrorKey = 'verify.emailInvalid');
      _emailFocus.requestFocus();
      return;
    }
    final AccountCubit account = context.read<AccountCubit>();
    final String? accountEmail = account.state.account?.email;
    final bool alreadyUsed =
        next.toLowerCase() == _email.toLowerCase() ||
        (accountEmail != null &&
            next.toLowerCase() == accountEmail.toLowerCase());
    if (alreadyUsed) {
      setState(() => _emailErrorKey = 'verify.emailUsed');
      _emailFocus.requestFocus();
      return;
    }
    setState(() {
      _saving = true;
      _emailErrorKey = null;
    });
    final UserProfile? profile = account.state.account;
    if (profile != null) {
      // Only the email changes; name and phone are kept as stored.
      await account.updateProfile(
        name: profile.name,
        email: next,
        phone: profile.phone,
      );
    }
    // Issuing the new code invalidates the previous one.
    account.issueVerificationCode(next);
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _email = next;
      _mode = _VerifyMode.landing;
      _updated = true;
      _resent = true;
      _code = '';
      _codeError = false;
    });
    _emailFocus.unfocus();
    _startCountdown();
  }

  void _startCountdown() {
    _countdown?.cancel();
    setState(() => _remaining = _resendSeconds);
    _countdown = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_remaining > 0) {
          _remaining--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  void _resend() {
    context.read<AccountCubit>().issueVerificationCode(_email);
    _startCountdown();
    setState(() {
      _resent = true;
      _code = '';
      _codeError = false;
    });
  }

  Future<void> _confirm() async {
    if (_code.length != 6 || _submitting) {
      return;
    }
    setState(() {
      _submitting = true;
      _codeError = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) {
      return;
    }
    final bool ok = context.read<AccountCubit>().verifyCode(_code);
    setState(() {
      _submitting = false;
      _codeError = !ok;
    });
    if (ok) {
      if (widget.phone.isNotEmpty) {
        context.pushReplacement(
          AppRoutes.verifyPhone,
          extra: <String, String>{'target': widget.phone},
        );
      } else {
        context.go(AppRoutes.catalog);
      }
    }
  }

  void _back() {
    switch (_mode) {
      case _VerifyMode.editing:
        if (!_saving) {
          _cancelEdit();
        }
      case _VerifyMode.code:
        setState(() => _mode = _VerifyMode.landing);
      case _VerifyMode.landing:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.signIn);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String family = TypographyTokens.familyFor(l10n.locale);
    final String? localCode = context.watch<AccountCubit>().state.pendingCode;
    final bool busy = _saving || _submitting;

    return PopScope(
      canPop: _mode == _VerifyMode.landing,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _back();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SpacingTokens.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: SpacingTokens.s16),
                  Stack(
                    children: <Widget>[
                      const AuthWordmark(),
                      PositionedDirectional(
                        start: 0,
                        top: 4,
                        child: AuthBackButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).backButtonTooltip,
                          onPressed: busy ? null : _back,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SpacingTokens.s16),
                  ...switch (_mode) {
                    _VerifyMode.landing => _landing(l10n, family),
                    _VerifyMode.editing => _editing(l10n, family),
                    _VerifyMode.code => _codeEntry(l10n, family, localCode),
                  },
                  const SizedBox(height: SpacingTokens.s24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Landing state, and Flow B when [_updated] shows the success
  /// banner in place of the artwork.
  List<Widget> _landing(AppLocalizations l10n, String family) {
    return <Widget>[
      _Title(
        text: l10n.t('verify.title'),
        family: family,
        size: _updated ? 26 : 24,
      ),
      if (_updated) ...<Widget>[
        const SizedBox(height: 13),
        _SuccessBanner(message: l10n.t('verify.updated'), family: family),
        const SizedBox(height: SpacingTokens.s24),
      ] else ...<Widget>[
        const SizedBox(height: 21),
        ClipRRect(
          borderRadius: BorderRadius.circular(RadiusTokens.r20),
          child: ExcludeSemantics(
            child: Image.asset(
              VerifyEmailAssets.parcel,
              height: 224,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
      _BodyWithEmail(
        template: l10n.t(_resent ? 'verify.resentBody' : 'verify.body'),
        email: _email,
        family: family,
        size: _updated ? 16 : 17,
      ),
      SizedBox(height: _updated ? 26 : 50),
      AuthPrimaryButton(
        label: l10n.t('verify.enterCode'),
        family: family,
        onPressed: () => setState(() => _mode = _VerifyMode.code),
      ),
      const SizedBox(height: SpacingTokens.s16),
      _resendButton(l10n, family),
      const SizedBox(height: SpacingTokens.s24),
      _ChangeEmailLink(
        label: l10n.t('verify.changeEmail'),
        family: family,
        onTap: _openEdit,
      ),
      const SizedBox(height: 14),
      _Note(text: l10n.t('verify.note'), family: family),
    ];
  }

  /// Flow A: edit the email in place, without losing any data.
  List<Widget> _editing(AppLocalizations l10n, String family) {
    final String? error = _emailErrorKey == null
        ? null
        : l10n.t(_emailErrorKey!);
    final bool showSuccess =
        error == null &&
        _emailFormatValid &&
        _emailController.text.trim().toLowerCase() != _email.toLowerCase();
    return <Widget>[
      _Title(text: l10n.t('verify.editTitle'), family: family, size: 26),
      const SizedBox(height: 13),
      Text(
        l10n.t('verify.editBody'),
        style: TextStyle(
          fontFamily: family,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 27 / 16,
          color: AppColors.ink,
        ),
      ),
      const SizedBox(height: 18),
      Text(
        l10n.t('verify.newEmail'),
        style: TextStyle(
          fontFamily: family,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 20 / 15,
          color: AppColors.ink,
        ),
      ),
      const SizedBox(height: SpacingTokens.s8),
      _EmailField(
        controller: _emailController,
        focusNode: _emailFocus,
        family: family,
        enabled: !_saving,
        hasError: error != null,
        isSuccess: showSuccess,
        onChanged: (_) => setState(() => _emailErrorKey = null),
        onSubmitted: (_) => unawaited(_saveEmail()),
      ),
      const SizedBox(height: 10),
      if (error != null)
        Semantics(
          liveRegion: true,
          child: Text(
            error,
            style: TextStyle(
              fontFamily: family,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 20 / 13,
              color: AppColors.error,
            ),
          ),
        )
      else
        Text(
          l10n.t('verify.editHelper'),
          style: TextStyle(
            fontFamily: family,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 20 / 13,
            color: AppColors.muted,
          ),
        ),
      const SizedBox(height: 25),
      AuthPrimaryButton(
        label: l10n.t('verify.saveResend'),
        family: family,
        loading: _saving,
        onPressed: () => unawaited(_saveEmail()),
      ),
      const SizedBox(height: SpacingTokens.s16),
      AuthSecondaryButton(
        label: l10n.t('verify.cancel'),
        family: family,
        onPressed: _saving ? null : _cancelEdit,
      ),
      const SizedBox(height: 20),
      _Note(text: l10n.t('verify.editNote'), family: family),
    ];
  }

  /// In-place code entry, wired to the existing verification flow.
  List<Widget> _codeEntry(
    AppLocalizations l10n,
    String family,
    String? localCode,
  ) {
    return <Widget>[
      _Title(text: l10n.t('verify.title'), family: family, size: 24),
      const SizedBox(height: 13),
      _BodyWithEmail(
        template: l10n.t(_resent ? 'verify.resentBody' : 'verify.body'),
        email: _email,
        family: family,
        size: 16,
      ),
      const SizedBox(height: SpacingTokens.s24),
      CodeInput(
        value: _code,
        hasError: _codeError,
        enabled: !_submitting,
        boxHeight: 60,
        spacing: SpacingTokens.s8,
        onChanged: (String value) => setState(() {
          _code = value;
          _codeError = false;
        }),
      ),
      if (_codeError) ...<Widget>[
        const SizedBox(height: SpacingTokens.s12),
        Banner(message: l10n.t('verify.wrongCode'), tone: BannerTone.error),
      ],
      const SizedBox(height: SpacingTokens.s24),
      AuthPrimaryButton(
        label: l10n.t('verify.confirm'),
        family: family,
        loading: _submitting,
        onPressed: _code.length == 6 ? () => unawaited(_confirm()) : null,
      ),
      const SizedBox(height: SpacingTokens.s16),
      _resendButton(l10n, family),
      const SizedBox(height: SpacingTokens.s24),
      _ChangeEmailLink(
        label: l10n.t('verify.changeEmail'),
        family: family,
        onTap: _submitting ? null : _openEdit,
      ),
      if (localCode != null) ...<Widget>[
        const SizedBox(height: SpacingTokens.s24),
        Banner(
          message: l10n.t('verification-code.info'),
          tone: BannerTone.info,
          supporting: l10n.t(
            'verification-code.localHint',
            args: <String, String>{'code': localCode},
          ),
        ),
      ],
      const SizedBox(height: 14),
      _Note(text: l10n.t('verify.note'), family: family),
    ];
  }

  /// The resend button with its live mm:ss countdown, disabled
  /// until the countdown reaches 00:00.
  Widget _resendButton(AppLocalizations l10n, String family) {
    final bool canResend = _remaining <= 0;
    return AuthSecondaryButton(
      label: canResend
          ? l10n.t('verify.resend')
          : l10n.t(
              'verify.resendIn',
              args: <String, String>{'time': formatCountdownMmSs(_remaining)},
            ),
      family: family,
      onPressed: canResend && !_submitting && !_saving ? _resend : null,
    );
  }
}

/// Start-aligned screen title.
class _Title extends StatelessWidget {
  const _Title({required this.text, required this.family, required this.size});

  final String text;
  final String family;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 35 / size,
        color: AppColors.ink,
      ),
    );
  }
}

/// Body copy with the email address shown in full and kept LTR
/// inside the RTL sentence.
class _BodyWithEmail extends StatelessWidget {
  const _BodyWithEmail({
    required this.template,
    required this.email,
    required this.family,
    required this.size,
  });

  final String template;
  final String email;
  final String family;
  final double size;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: FontWeight.w400,
      height: 27 / size,
      color: AppColors.ink,
    );
    final List<String> parts = template.split('{email}');
    return Text.rich(
      TextSpan(
        style: style,
        children: <InlineSpan>[
          TextSpan(text: parts.first),
          if (parts.length > 1) ...<InlineSpan>[
            TextSpan(
              // Bidi isolates keep the address LTR and in full,
              // wherever it sits inside the Arabic sentence.
              text: '\u2066$email\u2069',
              style: style.copyWith(fontFamily: TypographyTokens.englishFamily),
            ),
            TextSpan(text: parts.sublist(1).join('{email}')),
          ],
        ],
      ),
    );
  }
}

/// Solid success banner from Flow B: check mark plus the approved
/// copy, announced to TalkBack as a live region.
class _SuccessBanner extends StatelessWidget {
  const _SuccessBanner({required this.message, required this.family});

  final String message;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.s16),
        decoration: BoxDecoration(
          color: AppColors.success,
          borderRadius: BorderRadius.circular(RadiusTokens.r16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.check_rounded, size: 22, color: Colors.white),
            const SizedBox(width: SpacingTokens.s8),
            Flexible(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: family,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 24 / 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centered underlined amber change-email link, with a full
/// touch target around the text.
class _ChangeEmailLink extends StatelessWidget {
  const _ChangeEmailLink({
    required this.label,
    required this.family,
    required this.onTap,
  });

  final String label;
  final String family;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        link: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(RadiusTokens.r8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: family,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 22 / 15,
                color: AppColors.accentInk,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.accentInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centered muted note under the actions.
class _Note extends StatelessWidget {
  const _Note({required this.text, required this.family});

  final String text;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: family,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 19 / 13,
        color: AppColors.muted,
      ),
    );
  }
}

/// 56 dp new-email field, radius 16, surface fill. The address is
/// LTR inside the RTL screen: text starts at the left and the
/// status mark sits at the LTR end, reserving its own space.
/// Border priority: error, then success, then focus, then resting.
class _EmailField extends StatelessWidget {
  const _EmailField({
    required this.controller,
    required this.focusNode,
    required this.family,
    required this.enabled,
    required this.hasError,
    required this.isSuccess,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String family;
  final bool enabled;
  final bool hasError;
  final bool isSuccess;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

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
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: enabled ? AppColors.card : AppColors.soft,
          borderRadius: BorderRadius.circular(RadiusTokens.r16),
          border: Border.all(
            color: focused ? focusedColor : resting,
            width: hasError || isSuccess || focused ? 1.5 : 1,
          ),
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.email],
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
          ],
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontFamily: TypographyTokens.englishFamily,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 24 / 16,
            color: AppColors.ink,
          ),
          decoration: InputDecoration(
            filled: false,
            contentPadding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
            suffixIcon: hasError
                ? Icon(Icons.error_rounded, size: 22, color: AppColors.error)
                : isSuccess
                ? Icon(Icons.check_rounded, size: 22, color: AppColors.success)
                : null,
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
      ),
    );
  }
}
