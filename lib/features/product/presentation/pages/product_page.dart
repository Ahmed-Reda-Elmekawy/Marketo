import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/bidi_text.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../favourites/presentation/cubit/favourites_cubit.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/cubit/catalog_cubit.dart';
import '../../../catalog/presentation/cubit/catalog_state.dart';
import '../../../catalog/presentation/widgets/product_image.dart';

/// Product (frame 20): gallery, name, price, honest optional variant rows,
/// quantity, promises and the sticky add-to-cart bar.
class ProductPage extends StatefulWidget {
  const ProductPage({required this.productId, super.key});

  final String productId;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _quantity = 1;

  /// Selected value index per variant group.
  final Map<int, int> _variantSelection = <int, int>{};

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (BuildContext context, CatalogState state) {
          if (state.status == CatalogStatus.loading ||
              state.status == CatalogStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          final Product? product =
              context.read<CatalogCubit>().productById(widget.productId);
          if (product == null) {
            return SafeArea(
              child: Column(
                children: <Widget>[
                  const MarketoAppBar(showBack: true),
                  Expanded(
                    child: ErrorState(
                      message: l10n.t('common.errorBody'),
                      retryLabel: l10n.t('common.retry'),
                      onRetry: () => context.go(AppRoutes.catalog),
                    ),
                  ),
                ],
              ),
            );
          }
          final String categoryName = context
                  .read<CatalogCubit>()
                  .categoryById(product.categoryId)
                  ?.name(language) ??
              '';
          final List<String> bullets = product.bullets(language);

          return Stack(
            children: <Widget>[
              CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: _Gallery(product: product),
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      transform: Matrix4.translationValues(0, -16, 0),
                      margin: const EdgeInsets.only(bottom: 110),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (categoryName.isNotEmpty) ...<Widget>[
                            BidiText(
                              categoryName,
                              expand: true,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          BidiText(
                            product.name(language),
                            expand: true,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              height: 1.45,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppColors.star,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                product.rating.toStringAsFixed(1),
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '· ${product.reviews}',
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.muted,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                l10n.t('common.inStock'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          PriceTag(
                            price: product.price,
                            oldPrice: product.oldPrice,
                            size: 24,
                            showBadge: product.hasDiscount,
                          ),
                          const SizedBox(height: 16),
                          Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: 16),
                          BidiText(
                            product.description(language).trim().isEmpty
                                ? l10n.t('product.noDescription')
                                : product.description(language),
                            expand: true,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                              height: 1.75,
                            ),
                          ),
                          for (int g = 0;
                              g < product.effectiveVariantGroups.length;
                              g++) ...<Widget>[
                            const SizedBox(height: 16),
                            BidiText(
                              product.effectiveVariantGroups[g].name(language),
                              expand: true,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (int v = 0;
                                    v <
                                        product.effectiveVariantGroups[g]
                                            .values(language)
                                            .length;
                                    v++)
                                  GestureDetector(
                                    onTap: () => setState(
                                      () => _variantSelection[g] = v,
                                    ),
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minWidth: 52,
                                        minHeight: 44,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: (_variantSelection[g] ?? 0) == v
                                            ? AppColors.accentTint
                                            : AppColors.card,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color:
                                              (_variantSelection[g] ?? 0) == v
                                                  ? AppColors.accent
                                                  : AppColors.border,
                                          width:
                                              (_variantSelection[g] ?? 0) == v
                                                  ? 1.6
                                                  : 1,
                                        ),
                                      ),
                                      child: BidiText(
                                        product.effectiveVariantGroups[g]
                                            .values(language)[v],
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              Text(
                                l10n.t('product.qty'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const Spacer(),
                              QuantityStepper(
                                value: _quantity,
                                onIncrement: () =>
                                    setState(() => _quantity++),
                                onDecrement: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                              ),
                            ],
                          ),
                          if (bullets.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 16),
                            for (final String bullet in bullets)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Container(
                                      width: 5,
                                      height: 5,
                                      margin: const EdgeInsets.only(top: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        bullet,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.inkSoft,
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          const SizedBox(height: 16),
                          Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: 16),
                          _PromiseLine(
                            icon: Icons.local_shipping_outlined,
                            text: l10n.t('product.shipping'),
                          ),
                          const SizedBox(height: 8),
                          _PromiseLine(
                            icon: Icons.assignment_return_outlined,
                            text: l10n.t('product.returns'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _StickyBar(
                  product: product,
                  quantity: _quantity,
                  variantLabel: <String>[
                    for (int g = 0;
                        g < product.effectiveVariantGroups.length;
                        g++)
                      '${product.effectiveVariantGroups[g].name(language)}: '
                          '${product.effectiveVariantGroups[g].values(language)[_variantSelection[g] ?? 0]}',
                  ].join(' · '),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Swipeable gallery of every product image, with thumbnails and a
/// position counter when the product has more than one image.
class _Gallery extends StatefulWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final List<String> images = product.galleryImages;
    final bool multi = images.length > 1;
    return Container(
      height: multi ? 318 : 262,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[AppColors.raised, AppColors.plate],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            if (multi)
              PageView.builder(
                controller: _controller,
                itemCount: images.length,
                onPageChanged: (int i) => setState(() => _index = i),
                itemBuilder: (BuildContext context, int i) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 20, 88),
                  child: ProductImage(
                    product: product,
                    fit: BoxFit.contain,
                    imageUrlOverride: images[i],
                  ),
                ),
              )
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 20, 24),
                  child: Hero(
                    tag: 'product-${product.id}',
                    child: ProductImage(product: product, fit: BoxFit.contain),
                  ),
                ),
              ),
            PositionedDirectional(
              top: 8,
              start: 20,
              child: CircleIconButton(
                icon: Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_right
                    : Icons.chevron_left,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.catalog);
                  }
                },
              ),
            ),
            PositionedDirectional(
              top: 8,
              end: 20,
              child: BlocBuilder<FavouritesCubit, List<String>>(
                builder: (BuildContext context, List<String> favourites) {
                  final bool saved = favourites.contains(product.id);
                  final AppLocalizations l10n = AppLocalizations.of(context);
                  final String label = saved
                      ? l10n.t('product.removeFromFavourites')
                      : l10n.t('product.addToFavourites');
                  return CircleIconButton(
                    icon: saved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: saved ? AppColors.accent : AppColors.ink,
                    tooltip: label,
                    semanticLabel: label,
                    toggled: saved,
                    onPressed: () =>
                        context.read<FavouritesCubit>().toggle(product.id),
                  );
                },
              ),
            ),
            if (multi) ...<Widget>[
              PositionedDirectional(
                bottom: 84,
                end: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${_index + 1} / ${images.length}',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: images.length,
                    separatorBuilder: (BuildContext context, int i) =>
                        const SizedBox(width: 8),
                    itemBuilder: (BuildContext context, int i) =>
                        GestureDetector(
                      onTap: () => _controller.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      ),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: i == _index
                                ? AppColors.accent
                                : AppColors.border,
                            width: i == _index ? 2.4 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: ProductImage(
                            product: product,
                            fit: BoxFit.cover,
                            imageUrlOverride: images[i],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PromiseLine extends StatelessWidget {
  const _PromiseLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _StickyBar extends StatelessWidget {
  const _StickyBar({
    required this.product,
    required this.quantity,
    this.variantLabel = '',
  });

  final Product product;
  final int quantity;
  final String variantLabel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
          child: Row(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.t('product.total'),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  MoneyText(
                    value: product.price * quantity,
                    size: 18,
                    weight: FontWeight.w800,
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: PrimaryButton(
                  label: l10n.t('product.addToCart'),
                  icon: Icons.add_shopping_cart_rounded,
                  accent: true,
                  onPressed: () {
                    context
                        .read<CartCubit>()
                        .add(product, quantity: quantity, variantLabel: variantLabel);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l10n.t('product.added'))),
                      );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
