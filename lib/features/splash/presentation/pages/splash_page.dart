import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/local_store.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Splash (frame 01): a calm, premium brand moment — rich deep-green
/// gradient in dark mode (warm cream in light), soft emerald decorative
/// shapes, the Marketo logo large on a soft cream card, a clear tagline,
/// and an elegant three-dot loader. Spacing follows the 4/8/16/24 scale.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 2000);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  )..repeat();

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_duration, () {
      if (!mounted) {
        return;
      }
      final bool seen =
          LocalStore.instance.getBool(StoreKeys.onboardingSeen) ?? false;
      context.go(seen ? AppRoutes.catalog : AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool dark = AppColors.isDark;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? const <Color>[
                      Color(0xFF173A2E),
                      Color(0xFF0F2019),
                      Color(0xFF0C1512),
                    ]
                  : const <Color>[
                      Color(0xFFFDFBF7),
                      Color(0xFFFAF7F2),
                      Color(0xFFF3EDE2),
                    ],
              stops: const <double>[0, 0.55, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Soft decorative shapes from the Figma identity.
              Positioned(
                top: -160,
                left: -140,
                child: Container(
                  width: 420,
                  height: 420,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.emerald.withValues(
                      alpha: dark ? 0.16 : 0.10,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 96,
                right: -90,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.emerald.withValues(alpha: 0.28),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -130,
                right: -80,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(
                      alpha: dark ? 0.20 : 0.08,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 150,
                left: 32,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.85),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: <Widget>[
                    const Spacer(flex: 3),
                    // Logo card with a soft emerald glow.
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF7F2),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: dark
                              ? AppColors.emerald.withValues(alpha: 0.45)
                              : AppColors.border,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: AppColors.emerald.withValues(
                              alpha: dark ? 0.35 : 0.18,
                            ),
                            blurRadius: 48,
                            spreadRadius: 4,
                            offset: const Offset(0, 16),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: dark ? 0.35 : 0.08,
                            ),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/branding/marketo_logo.png',
                          width: 168,
                          height: 168,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        l10n.t('splash.01'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 18,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (BuildContext context, Widget? child) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List<Widget>.generate(3, (int i) {
                            final double phase =
                                (_controller.value * 2 - i * 0.35) % 1.0;
                            final double t =
                                0.5 + 0.5 * math.sin(phase * math.pi * 2);
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Container(
                                width: 8 + 3 * t,
                                height: 8 + 3 * t,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.emerald.withValues(
                                    alpha: 0.35 + 0.65 * t,
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                    const Spacer(flex: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text(
                        l10n.t('splash.02'),
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
