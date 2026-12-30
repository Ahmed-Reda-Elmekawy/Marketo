import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/local_store.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';

/// Splash (Screen 01, approved): logo only in all four modes.
///
/// The realistic phone, golden cart and brush wordmark sit inside two
/// concentric circles with a 5 dp amber dot at the top of the outer
/// circle and a short amber accent near the bottom. There is no welcome,
/// teaser or footer text. The wordmark is white at night and navy in
/// daylight; layout and behavior are identical in Arabic and English.
///
/// Behavior: static by default. The amber dot fades in once over 220 ms
/// (skipped when reduced motion is on). Loading copy appears only if
/// startup work is still blocking navigation after about 700 ms.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  /// Short brand moment so the approved lockup is actually seen; this is
  /// presentation time, not loading, so no loading copy is tied to it.
  static const Duration _brandHold = Duration(milliseconds: 1200);

  bool _dotVisible = false;
  bool _showLoading = false;
  bool _ready = false;
  Timer? _loadingTimer;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _dotVisible = true);
      }
    });
    _loadingTimer = Timer(MotionTokens.splashLoadingDelay, () {
      if (mounted && !_ready) {
        setState(() => _showLoading = true);
      }
    });
    unawaited(_initialize());
  }

  /// Startup work that must finish before leaving the splash. Today this
  /// is only the local onboarding flag; future async initialization
  /// (session restore, remote config) belongs here so the loading copy
  /// and navigation stay correct.
  Future<void> _initialize() async {
    final bool seen =
        LocalStore.instance.getBool(StoreKeys.onboardingSeen) ?? false;
    _ready = true;
    _navigationTimer = Timer(_brandHold, () {
      if (!mounted) {
        return;
      }
      context.go(seen ? AppRoutes.catalog : AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = AppColors.isDark;
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final double width = MediaQuery.sizeOf(context).width;
    final double logoWidth = math.min(240, width * 0.58);
    final double outerCircle = logoWidth * 1.38;
    final double innerCircle = logoWidth * 1.16;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Semantics(
                      label: 'Marketo',
                      image: true,
                      child: SizedBox(
                        width: outerCircle,
                        height: outerCircle,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            Container(
                              width: outerCircle,
                              height: outerCircle,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.tokens.actionAmber
                                      .withValues(alpha: dark ? 0.35 : 0.55),
                                  width: 1.2,
                                ),
                              ),
                            ),
                            Container(
                              width: innerCircle,
                              height: innerCircle,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                            ),
                            SvgPicture.asset(
                              BrandAssets.logoFor(
                                dark ? Brightness.dark : Brightness.light,
                              ),
                              width: logoWidth,
                            ),
                            Positioned(
                              top: -2.5,
                              child: AnimatedOpacity(
                                opacity: reducedMotion || _dotVisible ? 1 : 0,
                                duration: reducedMotion
                                    ? Duration.zero
                                    : MotionTokens.splashDotFade,
                                curve: MotionTokens.easeOut,
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.tokens.actionAmber,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: SpacingTokens.s24),
                    // Reserved height: loading copy never shifts the lockup.
                    SizedBox(
                      height: 24,
                      child: _showLoading
                          ? Text(
                              arabic ? 'جارٍ التحميل…' : 'Loading…',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: TypographyTokens.captionSize,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: SpacingTokens.s48,
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.tokens.actionAmber,
                      borderRadius: BorderRadius.circular(RadiusTokens.pill),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
