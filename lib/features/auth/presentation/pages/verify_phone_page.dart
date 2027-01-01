import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/code_input.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/cubit/account_cubit.dart';
import '../widgets/auth_chrome.dart';
import '../widgets/resend_timer.dart';

/// Verify phone (frame 10): the 168 x 68 MARKETO wordmark centered
/// under the back bar (white at night, navy in daylight, as on the
/// other auth screens), then six code boxes for the account's phone
/// number.
class VerifyPhonePage extends StatefulWidget {
  const VerifyPhonePage({this.target = '', super.key});

  final String target;

  @override
  State<VerifyPhonePage> createState() => _VerifyPhonePageState();
}

class _VerifyPhonePageState extends State<VerifyPhonePage> {
  String _code = '';
  bool _error = false;
  bool _submitting = false;
  int _attempts = 0;
  final GlobalKey<ResendTimerState> _timerKey = GlobalKey<ResendTimerState>();

  bool get _locked => _attempts >= 5;

  Future<void> _confirm() async {
    if (_code.length != 6 || _submitting || _locked) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) {
      return;
    }
    final bool ok = context.read<AccountCubit>().verifyCode(_code);
    setState(() {
      _submitting = false;
      _error = !ok;
      if (!ok) {
        _attempts++;
      }
    });
    if (ok) {
      context.go(AppRoutes.catalog);
    }
  }

  void _resend() {
    context.read<AccountCubit>().issueNextVerificationCode();
    _timerKey.currentState?.restart();
    setState(() {
      _code = '';
      _error = false;
      _attempts = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AccountCubit account = context.watch<AccountCubit>();
    final String target = widget.target.isNotEmpty
        ? widget.target
        : account.state.pendingTarget ?? '';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const MarketoAppBar(showBack: true),
            const AuthWordmark(),
            const SizedBox(height: 4),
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
                    l10n.t('verify-phone.01'),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.t('verify-phone.02'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CodeInput(
                    value: _code,
                    hasError: _error,
                    enabled: !_locked,
                    onChanged: (String value) => setState(() {
                      _code = value;
                      _error = false;
                    }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          target,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.createAccount),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            l10n.t('verify-phone.03'),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_error) ...<Widget>[
                    Banner(
                      message: l10n.t('verify-email.04'),
                      tone: BannerTone.error,
                    ),
                    const SizedBox(height: 12),
                  ],
                  ResendTimer(
                    key: _timerKey,
                    onResend: () async => _resend(),
                    builder: (BuildContext context, int remaining, bool canResend) {
                      return Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              canResend
                                  ? l10n.t('verify-phone.05')
                                  : '${l10n.t('verify-phone.04')} ${formatCountdown(remaining)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: canResend ? _resend : null,
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: canResend
                                    ? AppColors.accent
                                    : AppColors.soft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.t('verify-phone.05'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: canResend
                                      ? Colors.white
                                      : AppColors.subtle,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Banner(
                    message: _locked
                        ? l10n.t('verify-phone.06')
                        : l10n.t('verification-code.info'),
                    tone: _locked ? BannerTone.warn : BannerTone.info,
                    supporting: _locked || account.state.pendingCode == null
                        ? null
                        : l10n.t(
                            'verification-code.localHint',
                            args: <String, String>{
                              'code': account.state.pendingCode!,
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: l10n.t('verify-phone.07'),
                    loading: _submitting,
                    onPressed: _code.length == 6 && !_locked ? _confirm : null,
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
