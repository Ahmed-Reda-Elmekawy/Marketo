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
import '../widgets/resend_timer.dart';

/// Verify email (frame 09): six code boxes for the address added at sign-up.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({this.target = '', this.phone = '', super.key});

  final String target;
  final String phone;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  String _code = '';
  bool _error = false;
  bool _submitting = false;
  final GlobalKey<ResendTimerState> _timerKey = GlobalKey<ResendTimerState>();

  Future<void> _confirm() async {
    if (_code.length != 6 || _submitting) {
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

  void _resend() {
    context.read<AccountCubit>().issueNextVerificationCode();
    _timerKey.currentState?.restart();
    setState(() {
      _code = '';
      _error = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? localCode = context.watch<AccountCubit>().state.pendingCode;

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
                    l10n.t('verify-email.01'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.t('verify-email.02'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 26),
                  CodeInput(
                    value: _code,
                    hasError: _error,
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
                          widget.target,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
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
                            l10n.t('verify-email.03'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error) ...<Widget>[
                    const SizedBox(height: 14),
                    Banner(
                      message: l10n.t('verify-email.04'),
                      tone: BannerTone.error,
                    ),
                  ],
                  const SizedBox(height: 14),
                  ResendTimer(
                    key: _timerKey,
                    seconds: 28,
                    onResend: () async => _resend(),
                    builder: (
                      BuildContext context,
                      int remaining,
                      bool canResend,
                    ) {
                      return Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              canResend
                                  ? l10n.t('verify-email.06')
                                  : '${l10n.t('verify-email.05')} ${formatCountdown(remaining)}',
                              style: const TextStyle(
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
                                l10n.t('verify-email.06'),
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
                  if (localCode != null) ...<Widget>[
                    Banner(
                      message: l10n.t('verification-code.info'),
                      tone: BannerTone.info,
                      supporting: l10n.t(
                        'verification-code.localHint',
                        args: <String, String>{'code': localCode},
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  PrimaryButton(
                    label: l10n.t('verify-email.07'),
                    loading: _submitting,
                    onPressed: _code.length == 6 ? _confirm : null,
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: l10n.t('verify-email.08'),
                    onPressed: () => context.go(AppRoutes.catalog),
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
