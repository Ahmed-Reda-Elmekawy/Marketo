import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/local_store.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// Onboarding (approved Proposal 6): a three-step guide to how Marketo
/// works — discover, check the details, review the basket.
///
/// The guide explains the app instead of selling offers: no prices,
/// discounts, shipping fees or other changing terms appear here, so the
/// copy never goes stale. Each step shows a real catalog photo
/// ([OnboardingAssets]) with an overlapping guidance card, a headline,
/// one subcopy paragraph and three feature chips.
///
/// Geometry follows the approved 412 x 915 frame in all four modes
/// (Arabic Night RTL is the base; Arabic Daylight, English Night and
/// English Daylight mirror the same layout): 24 dp side padding, the
/// step count at the start and Skip at the end of a 48 dp top row, a
/// 364 x 372 photo at y=76 with a 324 x 56 guidance card overlapping
/// its bottom edge, headline at 30/48, subcopy at 17/28, three
/// 112 x 44 chips, a three-segment progress indicator (segments fill
/// up to the current step), and a 60 dp primary button. Real system
/// insets are respected through [SafeArea]; the slack below the button
/// absorbs shorter viewports first, and large-font layouts scroll
/// instead of overflowing.
///
/// Flow: Next advances in the same mode, Skip is visible from the
/// first step, Android Back returns to the previous step, and both
/// Skip and Start shopping store completion locally
/// ([StoreKeys.onboardingSeen]) and route to the shopping home, so the
/// guide shows once.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const int _stepCount = 3;

  int _index = 0;

  /// Direction of the last step change, so the transition slides the
  /// new step in from the side it conceptually comes from.
  bool _forward = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode all three photos up front so step changes never flash an
    // empty frame on first run.
    for (final String asset in OnboardingAssets.all) {
      precacheImage(AssetImage(asset), context);
    }
  }

  void _next() {
    if (_index >= _stepCount - 1) {
      unawaited(_finish());
      return;
    }
    setState(() {
      _forward = true;
      _index++;
    });
  }

  void _back() {
    if (_index == 0) {
      return;
    }
    setState(() {
      _forward = false;
      _index--;
    });
  }

  /// Stores completion locally and routes to the shopping home. Used by
  /// both Skip (any step) and Start shopping (last step).
  Future<void> _finish() async {
    await LocalStore.instance.setBool(StoreKeys.onboardingSeen, true);
    if (!mounted) {
      return;
    }
    context.go(AppRoutes.catalog);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String family = TypographyTokens.familyFor(l10n.locale);
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final _Step step = _steps[_index];

    return PopScope(
      // Back returns to the previous step; on the first step it keeps
      // the platform default (leaving the app from this root screen).
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _back();
        }
      },
      child: Scaffold(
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const SizedBox(height: SpacingTokens.s16),
                          _TopRow(
                            stepCountLabel: l10n.t(
                              'onboarding.stepCount',
                              args: <String, String>{
                                'current': '${_index + 1}',
                                'total': '$_stepCount',
                              },
                            ),
                            skipLabel: l10n.t('onboarding.skip'),
                            family: family,
                            onSkip: () => unawaited(_finish()),
                          ),
                          const SizedBox(height: SpacingTokens.s12),
                          AnimatedSwitcher(
                            duration: reducedMotion
                                ? Duration.zero
                                : MotionTokens.onboardingStepTransition,
                            switchInCurve: MotionTokens.easeOut,
                            switchOutCurve: MotionTokens.easeOut,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                                  final bool incoming =
                                      child.key == ValueKey<int>(_index);
                                  final double direction =
                                      (_forward ? 1 : -1) *
                                      (Directionality.of(context) ==
                                              TextDirection.rtl
                                          ? -1
                                          : 1);
                                  final Animation<Offset> slide = Tween<Offset>(
                                    begin: Offset(
                                      direction * (incoming ? 0.08 : -0.08),
                                      0,
                                    ),
                                    end: Offset.zero,
                                  ).animate(animation);
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: slide,
                                      child: child,
                                    ),
                                  );
                                },
                            child: _StepContent(
                              key: ValueKey<int>(_index),
                              step: step,
                              l10n: l10n,
                              family: family,
                              contentWidth: constraints.maxWidth - 48,
                            ),
                          ),
                          const SizedBox(height: 36),
                          _ProgressSegments(
                            current: _index,
                            total: _stepCount,
                            contentWidth: constraints.maxWidth - 48,
                          ),
                          const SizedBox(height: 34),
                          SizedBox(
                            height: 60,
                            child: FilledButton(
                              onPressed: _next,
                              style: ButtonStyle(
                                backgroundColor:
                                    WidgetStateProperty.resolveWith<Color>((
                                      Set<WidgetState> states,
                                    ) {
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
                                    fontWeight: FontWeight.w600,
                                    height: 32 / 20,
                                  ),
                                ),
                              ),
                              child: Text(
                                _index >= _stepCount - 1
                                    ? l10n.t('onboarding.startShopping')
                                    : l10n.t('onboarding.next'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          // Slack below the button: 99 dp on the
                          // reference frame, shrinking first on shorter
                          // viewports so the button stays on screen.
                          const Spacer(),
                          const SizedBox(height: SpacingTokens.s24),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One guide step: photo, guidance card, headline, subcopy and chips,
/// all copy resolved from the string table by key prefix.
class _Step {
  const _Step({
    required this.asset,
    required this.icon,
    required this.keyPrefix,
  });

  final String asset;
  final IconData icon;
  final String keyPrefix;
}

const List<_Step> _steps = <_Step>[
  _Step(
    asset: OnboardingAssets.discoverBubbleGun,
    icon: Icons.search_rounded,
    keyPrefix: 'onboarding.discover',
  ),
  _Step(
    asset: OnboardingAssets.detailsAstronautProjector,
    icon: Icons.check_rounded,
    keyPrefix: 'onboarding.details',
  ),
  _Step(
    asset: OnboardingAssets.basketStarCurtain,
    icon: Icons.shopping_basket_outlined,
    keyPrefix: 'onboarding.basket',
  ),
];

/// Step count at the start, Skip at the end. Skip keeps a 48 dp touch
/// target while its label stays flush with the content edge.
class _TopRow extends StatelessWidget {
  const _TopRow({
    required this.stepCountLabel,
    required this.skipLabel,
    required this.family,
    required this.onSkip,
  });

  final String stepCountLabel;
  final String skipLabel;
  final String family;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SpacingTokens.touchTarget,
      child: Row(
        children: <Widget>[
          Text(
            stepCountLabel,
            style: TextStyle(
              fontFamily: family,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 20 / 13,
              color: AppColors.muted,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.muted,
              minimumSize: const Size(
                SpacingTokens.touchTarget,
                SpacingTokens.touchTarget,
              ),
              padding: EdgeInsets.zero,
              alignment: AlignmentDirectional.centerEnd,
              textStyle: TextStyle(
                fontFamily: family,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 28 / 16,
              ),
            ),
            child: Text(skipLabel),
          ),
        ],
      ),
    );
  }
}

/// Photo with guidance card, headline, subcopy and feature chips.
class _StepContent extends StatelessWidget {
  const _StepContent({
    required this.step,
    required this.l10n,
    required this.family,
    required this.contentWidth,
    super.key,
  });

  final _Step step;
  final AppLocalizations l10n;
  final String family;

  /// Width inside the 24 dp side padding, used to size the chips
  /// without a nested [LayoutBuilder] (which cannot report intrinsic
  /// dimensions to the scrolling column).
  final double contentWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 372,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(RadiusTokens.r24),
                  // The photo is decorative next to the headline and is
                  // never mirrored in RTL.
                  child: ExcludeSemantics(
                    child: Image.asset(
                      step.asset,
                      fit: BoxFit.cover,
                      // Keep the subject of the square photo in frame
                      // when the 364 x 372 crop trims the sides.
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 20,
                end: 20,
                bottom: SpacingTokens.s16,
                child: _GuidanceCard(
                  icon: step.icon,
                  label: l10n.t('${step.keyPrefix}.guidance'),
                  family: family,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Text(
              l10n.t('${step.keyPrefix}.headline'),
              style: TextStyle(
                fontFamily: family,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                height: 48 / 30,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: SpacingTokens.s32),
        // Three lines are reserved so the chips keep their approved
        // position in both languages; longer copy grows the column.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 84),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Text(
              l10n.t('${step.keyPrefix}.subcopy'),
              style: TextStyle(
                fontFamily: family,
                fontSize: 17,
                fontWeight: FontWeight.w400,
                height: 28 / 17,
                color: AppColors.muted,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _FeatureChips(
          labels: <String>[
            l10n.t('${step.keyPrefix}.chip1'),
            l10n.t('${step.keyPrefix}.chip2'),
            l10n.t('${step.keyPrefix}.chip3'),
          ],
          family: family,
          contentWidth: contentWidth,
        ),
      ],
    );
  }
}

/// The card overlapping the photo: amber icon disc at the start, one
/// guidance line beside it. Decorative — it does not take input.
class _GuidanceCard extends StatelessWidget {
  const _GuidanceCard({
    required this.icon,
    required this.label,
    required this.family,
  });

  final IconData icon;
  final String label;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.only(start: 14, end: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(RadiusTokens.r16),
        border: Border.all(color: AppColors.subtle),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.tokens.actionAmber,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: AppColors.tokens.onAmber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: family,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 28 / 16,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three 112 x 44 feature chips centered as a group with 8 dp gaps
/// (30 dp margins on the 412 dp frame), shrinking together on
/// narrower screens. Labels only, not actions.
class _FeatureChips extends StatelessWidget {
  const _FeatureChips({
    required this.labels,
    required this.family,
    required this.contentWidth,
  });

  final List<String> labels;
  final String family;
  final double contentWidth;

  @override
  Widget build(BuildContext context) {
    final double chipWidth = math.min(112, (contentWidth - 16) / labels.length);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < labels.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: SpacingTokens.s8),
          Container(
            width: chipWidth,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(RadiusTokens.pill),
              border: Border.all(color: AppColors.subtle),
            ),
            child: Text(
              labels[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: family,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 20 / 12,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Three 112 x 6 progress segments, centered with 10 dp gaps. Segments
/// up to and including the current step are amber; the rest are muted.
class _ProgressSegments extends StatelessWidget {
  const _ProgressSegments({
    required this.current,
    required this.total,
    required this.contentWidth,
  });

  final int current;
  final int total;
  final double contentWidth;

  @override
  Widget build(BuildContext context) {
    final double segmentWidth = math.min(112, (contentWidth - 20) / total);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < total; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 10),
          AnimatedContainer(
            duration: MotionTokens.onboardingStepTransition,
            curve: MotionTokens.easeOut,
            width: segmentWidth,
            height: 6,
            decoration: BoxDecoration(
              color: i <= current
                  ? AppColors.tokens.actionAmber
                  : AppColors.subtle,
              borderRadius: BorderRadius.circular(RadiusTokens.pill),
            ),
          ),
        ],
      ],
    );
  }
}
