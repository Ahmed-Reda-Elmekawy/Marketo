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

/// Verification code (frame 07 / screen 8): six boxes for a code sent when a
/// phone or email is added. The code is generated on the device and shown
/// here because no SMS/email service is connected.
class VerificationCodePage extends StatefulWidget {
  const VerificationCodePage({this.target = '', this.subtitleKey, super.key});

  final String target;
  final String? subtitleKey;

  @override
  State<VerificationCodePage> createState() => _VerificationCodePageState();
}

class _VerificationCodePageState extends State<VerificationCodePage> {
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
      context.go(AppRoutes.catalog);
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
    final String target = widget.target.isNotEmpty
        ? widget.target
        : context.read<AccountCubit>().state.pendingTarget ?? '';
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
                    l10n.t('verification-code.title'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.t(widget.subtitleKey ?? 'verification-code.subtitlePhone'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                      height: 1.7,
                    ),
                  ),
                  if (target.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            target,
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => context.canPop()
                              ? context.pop()
                              : context.go(AppRoutes.catalog),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Text(
                              l10n.t('verification-code.change'),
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
                  ],
                  const SizedBox(height: 24),
                  CodeInput(
                    value: _code,
                    hasError: _error,
                    boxHeight: 64,
                    spacing: 10,
                    onChanged: (String value) => setState(() {
                      _code = value;
                      _error = false;
                    }),
                  ),
                  if (_error) ...<Widget>[
                    const SizedBox(height: 12),
                    Banner(
                      message: l10n.t('verification-code.wrong'),
                      tone: BannerTone.error,
                    ),
                  ],
                  const SizedBox(height: 16),
                  ResendTimer(
                    key: _timerKey,
                    onResend: () async => _resend(),
                    builder: (
                      BuildContext context,
                      int remaining,
                      bool canResend,
                    ) {
                      if (canResend) {
                        return Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: InkWell(
                            onTap: _resend,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                l10n.t('verification-code.resend'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      return Text(
                        '${l10n.t('verification-code.resendIn')} ${formatCountdown(remaining)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: l10n.t('verification-code.confirm'),
                    loading: _submitting,
                    onPressed: _code.length == 6 ? _confirm : null,
                  ),
                  const SizedBox(height: 14),
                  Banner(
                    message: l10n.t('verification-code.info'),
                    tone: BannerTone.info,
                    supporting: localCode == null
                        ? null
                        : l10n.t(
                            'verification-code.localHint',
                            args: <String, String>{'code': localCode},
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
