import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/code_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/account_cubit.dart';
import 'auth_chrome.dart';
import 'resend_timer.dart';

/// Which approved OTP screen is shown: 06 email OTP after sign-up /
/// verify email, or 08 reset OTP inside the password-reset flow.
/// The geometry, counters and states are identical; only the copy,
/// the resend-link label and the success destination differ.
enum OtpPurpose { email, reset }

/// The approved OTP screens (06 — Approved Email OTP, section
/// 55:299, frames 55:303/55:326/55:349/55:372; 08 — Approved Reset
/// OTP, section 55:660, frames 55:664/55:687/55:710/55:733):
/// wordmark only, centered title and subtitle, the destination
/// email in full and LTR, six 52 x 64 boxes (the first at the right
/// in Arabic, at the left in English) with auto-advance, paste and
/// one-time-code autofill, the helper line, the 56 dp primary
/// button disabled until all 6 digits are entered, the 60-second
/// resend countdown becoming an amber bold underlined link at 0:00,
/// and the try-another-email link.
///
/// The resting screen is clean: no digits prefilled, no error, no
/// attempts warning. A wrong or expired code shows the approved
/// error with the remaining attempts (5 per code); the fifth
/// failure locks the boxes for 15 minutes with a live countdown,
/// and codes expire after 10 minutes — all enforced through
/// [AccountCubit.verifyCodeDetailed], so leaving and re-entering
/// the screen does not reset the counters. Resending issues a new
/// code, invalidates the old one and restarts the countdown;
/// network-style failures are not simulated locally, so a failed
/// try is always a real wrong/expired/locked result and never
/// consumes an attempt for anything else.
///
/// Behavior is the existing local verification flow: codes are
/// issued and checked on the device because no email service is
/// connected, so the current code is shown in a transient snackbar
/// when the screen opens and after each resend, instead of the
/// banner the old screen carried — the approved resting screen
/// itself stays clean. Email OTP success continues to the shopping
/// home; reset OTP success continues to the new-password screen.
/// Try another email returns to edit the address (forgot password
/// for reset, verify email for email OTP when there is nothing to
/// pop back to); back pops when possible and otherwise returns to
/// login (email) or forgot password (reset).
class OtpCodePage extends StatefulWidget {
  const OtpCodePage({required this.purpose, this.target = '', super.key});

  final OtpPurpose purpose;
  final String target;

  @override
  State<OtpCodePage> createState() => _OtpCodePageState();
}

class _OtpCodePageState extends State<OtpCodePage> {
  /// Approved resend cooldown, in seconds.
  static const int _resendSeconds = 60;

  String _code = '';
  bool _submitting = false;
  bool _succeeded = false;
  bool _showError = false;
  int? _attemptsLeft;
  Timer? _lockTicker;
  final GlobalKey<ResendTimerState> _timerKey = GlobalKey<ResendTimerState>();

  bool get _isReset => widget.purpose == OtpPurpose.reset;

  String get _prefix => _isReset ? 'resetOtp' : 'emailOtp';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showLocalCode();
      }
    });
  }

  @override
  void dispose() {
    _lockTicker?.cancel();
    super.dispose();
  }

  String _email(AccountCubit account) => widget.target.isNotEmpty
      ? widget.target
      : account.state.pendingTarget ?? '';

  bool _isLocked(AccountCubit account) {
    final DateTime? until = account.state.pendingLockedUntil;
    return until != null && account.now().isBefore(until);
  }

  Duration _lockRemaining(AccountCubit account) {
    final DateTime? until = account.state.pendingLockedUntil;
    if (until == null) {
      return Duration.zero;
    }
    final Duration left = until.difference(account.now());
    return left.isNegative ? Duration.zero : left;
  }

  void _ensureLockTicker() {
    _lockTicker ??= Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        _lockTicker = null;
        return;
      }
      final AccountCubit account = context.read<AccountCubit>();
      if (!_isLocked(account)) {
        timer.cancel();
        _lockTicker = null;
        setState(() {
          _showError = false;
          _attemptsLeft = null;
          _code = '';
        });
        return;
      }
      setState(() {});
    });
  }

  /// The on-device code, shown transiently because no email service
  /// is connected yet; the approved screen itself stays clean.
  void _showLocalCode() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? localCode = context.read<AccountCubit>().state.pendingCode;
    if (localCode == null) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.t(
            'verification-code.localHint',
            args: <String, String>{'code': localCode},
          ),
        ),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  Future<void> _confirm() async {
    if (_code.length != 6 || _submitting || _succeeded) {
      return;
    }
    final AccountCubit account = context.read<AccountCubit>();
    if (_isLocked(account)) {
      _ensureLockTicker();
      return;
    }
    setState(() {
      _submitting = true;
      _showError = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) {
      return;
    }
    final VerificationCodeResult result = account.verifyCodeDetailed(_code);
    switch (result) {
      case VerificationCodeResult.success:
        setState(() {
          _submitting = false;
          _succeeded = true;
          _attemptsLeft = null;
        });
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (!mounted) {
          return;
        }
        if (_isReset) {
          context.pushReplacement(AppRoutes.newPassword);
        } else {
          context.go(AppRoutes.catalog);
        }
      case VerificationCodeResult.wrong:
        setState(() {
          _submitting = false;
          _showError = true;
          _attemptsLeft = account.state.pendingAttemptsLeft;
        });
      case VerificationCodeResult.expired:
      case VerificationCodeResult.none:
        setState(() {
          _submitting = false;
          _showError = true;
          _attemptsLeft = null;
        });
      case VerificationCodeResult.locked:
        setState(() {
          _submitting = false;
          _showError = true;
          _attemptsLeft = 0;
        });
        _ensureLockTicker();
    }
  }

  void _resend() {
    final AccountCubit account = context.read<AccountCubit>();
    if (_isLocked(account) || _submitting || _succeeded) {
      return;
    }
    account.issueVerificationCode(_email(account));
    _timerKey.currentState?.restart();
    setState(() {
      _code = '';
      _showError = false;
      _attemptsLeft = null;
    });
    _showLocalCode();
  }

  void _tryAnotherEmail() {
    if (_submitting || _succeeded) {
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else if (_isReset) {
      context.go(AppRoutes.forgotPassword);
    } else {
      context.go(
        AppRoutes.verifyEmail,
        extra: <String, String>{'target': _email(context.read<AccountCubit>())},
      );
    }
  }

  void _back() {
    if (_submitting || _succeeded) {
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_isReset ? AppRoutes.forgotPassword : AppRoutes.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String family = TypographyTokens.familyFor(l10n.locale);
    final AccountCubit account = context.watch<AccountCubit>();
    final String email = _email(account);
    final bool locked = _isLocked(account);
    if (locked) {
      _ensureLockTicker();
    }
    final String buttonLabel = _succeeded
        ? l10n.t('$_prefix.done')
        : _submitting
        ? l10n.t('$_prefix.loading')
        : l10n.t('$_prefix.submit');

    return AuthScreenLayout(
      title: l10n.t('$_prefix.title'),
      subtitle: l10n.t('$_prefix.subtitle'),
      family: family,
      backTooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onBack: _submitting || _succeeded ? null : _back,
      children: <Widget>[
        const SizedBox(height: 6),
        Text(
          email,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: TypographyTokens.englishFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 22 / 15,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: SpacingTokens.s32),
        CodeInput(
          value: _code,
          hasError: _showError && !locked,
          enabled: !locked && !_submitting && !_succeeded,
          boxHeight: 64,
          spacing: 10,
          directionalBoxes: true,
          boxRadius: 14,
          semanticsLabel: l10n.t('otp.codeLabel'),
          onChanged: (String value) => setState(() {
            _code = value;
            _showError = false;
            _attemptsLeft = null;
          }),
        ),
        const SizedBox(height: SpacingTokens.s16),
        // Two lines are reserved so the button keeps its approved
        // position whether the helper wraps or not; the error and
        // remaining-attempts feedback take this space when shown.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Column(
            children: <Widget>[
              Text(
                _showError ? l10n.t('otp.error') : l10n.t('$_prefix.helper'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: family,
                  fontSize: 13,
                  fontWeight: _showError ? FontWeight.w600 : FontWeight.w400,
                  height: 18 / 13,
                  color: _showError ? AppColors.error : AppColors.muted,
                ),
              ),
              if (_attemptsLeft != null && _attemptsLeft! > 0) ...<Widget>[
                const SizedBox(height: SpacingTokens.s4),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.t(
                      'otp.attemptsLeft',
                      args: <String, String>{'count': '${_attemptsLeft!}'},
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: family,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 18 / 13,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        AuthPrimaryButton(
          label: buttonLabel,
          family: family,
          height: 56,
          surfaceDisabled: true,
          loading: _submitting,
          success: _succeeded,
          onPressed: _code.length == 6 && !locked
              ? () => unawaited(_confirm())
              : null,
        ),
        const SizedBox(height: SpacingTokens.s16),
        if (locked)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.t(
                'otp.locked',
                args: <String, String>{
                  'time': formatCountdown(_lockRemaining(account).inSeconds),
                },
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: family,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 22 / 15,
                color: AppColors.error,
              ),
            ),
          )
        else
          ResendTimer(
            key: _timerKey,
            seconds: _resendSeconds,
            builder: (BuildContext context, int remaining, bool canResend) {
              if (canResend) {
                return AuthLinkLine(
                  linkLabel: l10n.t(
                    _isReset ? 'resetOtp.resend' : 'otp.resend',
                  ),
                  family: family,
                  onTap: _submitting || _succeeded ? null : _resend,
                );
              }
              return Container(
                constraints: const BoxConstraints(
                  minHeight: SpacingTokens.touchTarget,
                ),
                alignment: Alignment.center,
                child: Text(
                  l10n.t(
                    'otp.resendIn',
                    args: <String, String>{'time': formatCountdown(remaining)},
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: family,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 22 / 15,
                    color: AppColors.muted,
                  ),
                ),
              );
            },
          ),
        AuthLinkLine(
          prompt: l10n.t('otp.noCode'),
          linkLabel: l10n.t('otp.tryAnotherEmail'),
          family: family,
          onTap: _submitting || _succeeded ? null : _tryAnotherEmail,
        ),
      ],
    );
  }
}
