import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/cubit/catalog_cubit.dart';
import '../../../catalog/presentation/cubit/catalog_state.dart';
import '../../../catalog/presentation/widgets/product_image.dart';

/// Product (frame 20): gallery, name, price, honest optional variant rows,
/// quantity, promises and the sticky add-to-cart bar.
class ProductPage extends StatefulWidget {
  ProductPage({required this.productId, super.key});

  final String productId;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _quantity = 1;
  String _colour = '';
  String _size = '';
  int _attribute = 0;

  /// Full detail from the API (long description, every image, sizes).
  Product? _detail;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDetail());
  }

  Future<void> _loadDetail() async {
    if (!mounted) {
      return;
    }
    final Product? detail =
        await context.read<CatalogCubit>().loadProductDetail(widget.productId);
    if (!mounted || detail == null) {
      return;
    }
    setState(() => _detail = detail);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (BuildContext context, CatalogState state) {
          if (state.status == CatalogStatus.loading ||
              state.status == CatalogStatus.initial) {
            return Center(child: CircularProgressIndicator());
          }
          final Product? listProduct =
              context.read<CatalogCubit>().productById(widget.productId);
          final Product? product = _detail ?? listProduct;
          if (product == null) {
            return SafeArea(
              child: Column(
                children: <Widget>[
                  MarketoAppBar(showBack: true),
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
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (categoryName.isNotEmpty) ...<Widget>[
                            Text(
                              categoryName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                            SizedBox(height: 4),
                          ],
                          Text(
                            product.name(language),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              height: 1.45,
                              color: AppColors.ink,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              if (product.rating != null) ...<Widget>[
                                Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: AppColors.star,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  product.rating!.toStringAsFixed(1),
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                SizedBox(width: 4),
                                if (product.reviews != null)
                                  Text(
                                    '· ${product.reviews}',
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.muted,
                                    ),
                                  ),
                              ],
                              Spacer(),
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
                          SizedBox(height: 14),
                          PriceTag(
                            price: product.price,
                            oldPrice: product.oldPrice,
                            size: 24,
                            showBadge: product.hasDiscount,
                          ),
                          SizedBox(height: 14),
                          Divider(height: 1, color: AppColors.border),
                          SizedBox(height: 14),
                          Text(
                            product.description(language).trim().isEmpty
                                ? l10n.t('product.noDescription')
                                : product.description(language),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                              height: 1.75,
                            ),
                          ),
                          if (_plainText(product.longDescription(language))
                              .isNotEmpty) ...<Widget>[
                            SizedBox(height: 16),
                            Text(
                              l10n.t('product.description'),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              _plainText(product.longDescription(language)),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                                height: 1.75,
                              ),
                            ),
                          ],
                          if (product.colors.isNotEmpty) ...<Widget>[
                            SizedBox(height: 16),
                            Text(
                              l10n.t('product.colour'),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (final String colour in product.colors)
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _colour = colour),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _colour == colour
                                            ? AppColors.accentTint
                                            : AppColors.card,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _colour == colour
                                              ? AppColors.accent
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        colour,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          if (product.sizes.isNotEmpty) ...<Widget>[
                            SizedBox(height: 16),
                            Text(
                              l10n.t('product.size'),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (final String size in product.sizes)
                                  GestureDetector(
                                    onTap: () => setState(() => _size = size),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _size == size
                                            ? AppColors.accentTint
                                            : AppColors.card,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _size == size
                                              ? AppColors.accent
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        size,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          if (product.attributes.isNotEmpty) ...<Widget>[
                            SizedBox(height: 16),
                            Row(
                              children: <Widget>[
                                for (int i = 0;
                                    i < product.attributes.length;
                                    i++) ...<Widget>[
                                  if (i > 0) SizedBox(width: 8),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _attribute = i),
                                      child: Container(
                                        height: 34,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: _attribute == i
                                              ? AppColors.accentTint
                                              : AppColors.card,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: _attribute == i
                                                ? AppColors.accent
                                                : AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          product.attributes[i],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                          SizedBox(height: 16),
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
                              Spacer(),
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
                            SizedBox(height: 16),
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
                                    SizedBox(width: 8),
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
                          SizedBox(height: 16),
                          Divider(height: 1, color: AppColors.border),
                          SizedBox(height: 14),
                          _PromiseLine(
                            icon: Icons.local_shipping_outlined,
                            text: l10n.t('product.shipping'),
                          ),
                          SizedBox(height: 8),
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final List<String> images = product.galleryImages;
    final int count = images.isEmpty ? 1 : images.length;
    final Widget fallback = ProductImage(product: product, fit: BoxFit.contain);

    return Container(
      height: 262,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[AppColors.galleryTop, AppColors.galleryBottom],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            PageView.builder(
              itemCount: count,
              onPageChanged: (int value) => setState(() => _index = value),
              itemBuilder: (BuildContext context, int position) {
                final Widget picture = images.isEmpty
                    ? fallback
                    : Image.network(
                        images[position],
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (BuildContext context, Object error,
                                StackTrace? stack) =>
                            fallback,
                        loadingBuilder: (BuildContext context, Widget child,
                                ImageChunkEvent? progress) =>
                            progress == null ? child : fallback,
                      );
                final Widget padded = Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: SizedBox.expand(child: picture),
                );
                return position == 0
                    ? Hero(tag: 'product-${product.id}', child: padded)
                    : padded;
              },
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
              child: BlocBuilder<CartCubit, CartState>(
                builder: (BuildContext context, CartState cart) {
                  return CircleIconButton(
                    icon: Icons.shopping_cart_outlined,
                    badgeCount: cart.isEmpty ? null : cart.itemCount,
                    onPressed: () => context.go(AppRoutes.cart),
                  );
                },
              ),
            ),
            Positioned(
              bottom: 38,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < count && i < 8; i++) ...<Widget>[
                    if (i > 0) SizedBox(width: 5),
                    Container(
                      width: i == _index ? 18 : 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? AppColors.accent
                            : Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ],
                ],
              ),
            ),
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
        SizedBox(width: 8),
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
  const _StickyBar({required this.product, required this.quantity});

  final Product product;
  final int quantity;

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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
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
              SizedBox(width: 14),
              Expanded(
                child: PrimaryButton(
                  label: l10n.t('product.addToCart'),
                  icon: Icons.add_shopping_cart_rounded,
                  accent: true,
                  onPressed: () {
                    context
                        .read<CartCubit>()
                        .add(product, quantity: quantity);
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

/// Turns Odoo's small HTML description into plain text for the page.
String _plainText(String value) {
  return value
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
