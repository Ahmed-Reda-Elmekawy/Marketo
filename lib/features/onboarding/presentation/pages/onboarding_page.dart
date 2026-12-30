import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/local_store.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../catalog/presentation/widgets/product_image.dart';
import '../../../catalog/domain/entities/product.dart';

/// Four first-run slides (frames 02–05) in one PageView shell.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish({bool toSignIn = true}) async {
    await LocalStore.instance.setBool(StoreKeys.onboardingSeen, true);
    if (!mounted) {
      return;
    }
    context.go(toSignIn ? AppRoutes.signIn : AppRoutes.catalog);
  }

  void _next() {
    if (_index == 3) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SizedBox(
              height: AppSpacing.headerHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: InkWell(
                    onTap: () => _finish(),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      child: Text(
                        l10n.t('onboarding-1.01'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int value) => setState(() => _index = value),
                children: <Widget>[
                  _Slide(
                    art: const _ArtOne(),
                    title: l10n.t('onboarding-1.02'),
                    body: l10n.t('onboarding-1.03'),
                    index: _index,
                  ),
                  _Slide(
                    art: const _ArtTwo(),
                    title: l10n.t('onboarding-2.04'),
                    body: l10n.t('onboarding-2.05'),
                    index: _index,
                  ),
                  _Slide(
                    art: _ArtThree(l10n: l10n),
                    title: l10n.t('onboarding-3.07'),
                    body: l10n.t('onboarding-3.08'),
                    index: _index,
                  ),
                  _Slide(
                    art: _ArtFour(l10n: l10n),
                    title: l10n.t('onboarding-4.03'),
                    body: l10n.t('onboarding-4.04'),
                    index: _index,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                8,
                AppSpacing.xl,
                34,
              ),
              child: PrimaryButton(
                label: _index == 3
                    ? l10n.t('onboarding-4.05')
                    : l10n.t('onboarding-1.04'),
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.art,
    required this.title,
    required this.body,
    required this.index,
  });

  final Widget art;
  final String title;
  final String body;
  final int index;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 298,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSheet),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFF173A2E), Color(0xFF15211C)],
                  ),
                ),
                child: Center(child: art),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < 4; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == index ? 22 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == index
                        ? AppColors.accent
                        : const Color(0xFF2C3E35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.55,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              height: 1.9,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtOne extends StatelessWidget {
  const _ArtOne();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.storefront_rounded,
            size: 38,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final IconData icon in <IconData>[
              Icons.devices_rounded,
              Icons.checkroom_rounded,
              Icons.chair_rounded,
            ]) ...<Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x140F172A),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, size: 21, color: AppColors.ink),
              ),
              const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }
}

class _ArtTwo extends StatelessWidget {
  const _ArtTwo();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const Product example = Product(
      id: '01MSSS99',
      categoryId: 'electronics',
      nameEn: 'Magnetic Bluetooth Speaker',
      nameAr: 'سماعة بلوتوث مغناطيسية',
      descriptionEn: '',
      descriptionAr: '',
      price: 250,
      oldPrice: 275,
    );
    return Container(
      width: 230,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x220F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              Container(
                height: 104,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.plate,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: const ProductImage(
                  product: example,
                  fit: BoxFit.contain,
                ),
              ),
              const Positioned(
                top: 8,
                right: 8,
                child: DiscountBadge(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.t('onboarding-2.02'),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            '01MSSS99',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          const PriceTag(price: 250, oldPrice: 275, size: 16),
        ],
      ),
    );
  }
}

class _ArtThree extends StatelessWidget {
  const _ArtThree({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final List<String> governorates = <String>[
      l10n.t('onboarding-3.02'),
      l10n.t('onboarding-3.03'),
      l10n.t('onboarding-3.04'),
      l10n.t('onboarding-3.05'),
      l10n.t('onboarding-3.06'),
    ];
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Stylised map ground.
          Positioned.fill(
            child: CustomPaint(painter: _MapPainter()),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Color(0x400F172A),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final String name in governorates)
                    Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint ground = Paint()..color = const Color(0xFF173A2E);
    canvas.drawRect(Offset.zero & size, ground);
    final Paint road = Paint()
      ..color = AppColors.border
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final double y in <double>[0.25, 0.55, 0.8]) {
      final Path path = Path()
        ..moveTo(0, size.height * y)
        ..quadraticBezierTo(
          size.width * 0.5,
          size.height * (y - 0.08),
          size.width,
          size.height * (y + 0.04),
        );
      canvas.drawPath(path, road);
    }
    for (final double x in <double>[0.2, 0.5, 0.8]) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * (x - 0.06), size.height),
        road,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArtFour extends StatelessWidget {
  const _ArtFour({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(
          Icons.shopping_cart_rounded,
          size: 86,
          color: AppColors.accent,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            l10n.t('onboarding-4.02'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.inkSoft,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
