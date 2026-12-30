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
/// The lockup is assembled from the designer's exported pieces at the
/// exact geometry of the approved 412 x 915 frame: a 272 x 334 lockup
/// (218 and 174 halo rings, realistic phone with golden cart, 5 dp amber
/// dot at the top of the outer ring, brush wordmark below) centered in
/// the inset-safe area, with a 24 x 2 amber accent 64 dp above the
/// gesture bar. No welcome, teaser or footer text in any mode.
///
/// Behavior: static by default. The amber dot fades in once over 220 ms
/// (skipped when reduced motion is on). The lockup is held for 2.2 s so
/// the MARKETO wordmark can be read clearly; if real startup work takes
/// longer than that, navigation follows startup immediately and the hold
/// is never added on top. Loading copy appears only if startup work is
/// still blocking navigation after about 700 ms.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _dotVisible = false;
  bool _showLoading = false;

  /// Startup work finished; until then the loading copy may appear.
  bool _startupDone = false;

  /// The 2.2 s brand hold elapsed. Navigation needs both this and
  /// [_startupDone], so total splash time is the longer of the two.
  bool _brandHoldElapsed = false;
  bool _onboardingSeen = false;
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
      if (mounted && !_startupDone) {
        setState(() => _showLoading = true);
      }
    });
    _navigationTimer = Timer(MotionTokens.splashBrandHold, () {
      _brandHoldElapsed = true;
      _maybeNavigate();
    });
    unawaited(_initialize());
  }

  /// Startup work that must finish before leaving the splash. Today this
  /// is only the local onboarding flag; future async initialization
  /// (session restore, remote config) belongs here so the loading copy
  /// and navigation stay correct.
  Future<void> _initialize() async {
    _onboardingSeen =
        LocalStore.instance.getBool(StoreKeys.onboardingSeen) ?? false;
    _startupDone = true;
    _maybeNavigate();
  }

  /// Leaves the splash once startup is done and the brand hold has
  /// elapsed, whichever happens last.
  void _maybeNavigate() {
    if (!mounted || !_startupDone || !_brandHoldElapsed) {
      return;
    }
    context.go(_onboardingSeen ? AppRoutes.catalog : AppRoutes.onboarding);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode the brush wordmark immediately so the lockup is complete
    // on the first visible frame.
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
    _loadingTimer?.cancel();
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = AppColors.isDark
        ? Brightness.dark
        : Brightness.light;
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final double width = MediaQuery.sizeOf(context).width;
    // Approved lockup is 272 dp wide on the 412 dp reference frame; on
    // narrower screens it scales down keeping the 24 dp side padding.
    final double lockupWidth = math.min(272, width - 48);
    final double s = lockupWidth / 272;

    Widget piece(String asset, double x, double y, double w, double h) {
      return Positioned(
        left: x * s,
        top: y * s,
        width: w * s,
        height: h * s,
        child: SvgPicture.asset(asset, fit: BoxFit.fill),
      );
    }

    final Widget lockup = SizedBox(
      width: 272 * s,
      height: 334 * s,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          piece(BrandAssets.splashHaloOuterFor(brightness), 27, 7, 218, 218),
          piece(BrandAssets.splashHaloInnerFor(brightness), 49, 29, 174, 174),
          piece(BrandAssets.splashPhoneHandset, 90.21, 28.19, 91.59, 175.63),
          piece(BrandAssets.splashPhoneDisplay, 98.27, 52.47, 75.46, 121.94),
          piece(BrandAssets.splashPhoneEarpiece, 123.65, 39.05, 24.7, 4.57),
          piece(BrandAssets.splashPhoneCart, 111.43, 93.57, 47, 46.87),
          piece(
            BrandAssets.splashPhoneHomeButton,
            129.69,
            181.25,
            12.62,
            12.63,
          ),
          Positioned(
            left: 133.5 * s,
            top: 5 * s,
            width: 5 * s,
            height: 5 * s,
            child: AnimatedOpacity(
              opacity: reducedMotion || _dotVisible ? 1 : 0,
              duration: reducedMotion
                  ? Duration.zero
                  : MotionTokens.splashDotFade,
              curve: MotionTokens.easeOut,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.tokens.actionAmber,
                ),
              ),
            ),
          ),
          Positioned(
            left: 19 * s,
            top: 240 * s,
            width: 234 * s,
            height: 94 * s,
            child: Image.asset(
              BrandAssets.wordmarkFor(brightness),
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: <Widget>[
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: Semantics(
                      label: 'Marketo',
                      image: true,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          lockup,
                          if (_showLoading)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 334 * s + 24,
                              child: Text(
                                arabic ? 'جارٍ التحميل…' : 'Loading…',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: TypographyTokens.captionSize,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 24,
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppColors.tokens.actionAmber,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(height: 64),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
