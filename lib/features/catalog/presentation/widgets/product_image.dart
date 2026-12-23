import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/product.dart';

/// Product picture: the Odoo image when the catalog comes from the API, the
/// bundled asset otherwise, and the emoji as the last resort.
class ProductImage extends StatelessWidget {
  const ProductImage({required this.product, this.fit = BoxFit.cover, super.key});

  final Product product;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = product.imageAsset.isEmpty
        ? Center(
            child: Text(
              product.emoji,
              style: const TextStyle(fontSize: 40),
            ),
          )
        : Image.asset(
            product.imageAsset,
            fit: fit,
            errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
                Center(child: Text(product.emoji)),
          );

    if (product.imageUrl.isEmpty) {
      return ColoredBox(color: AppColors.soft, child: fallback);
    }

    return Image.network(
      product.imageUrl,
      fit: fit,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          fallback,
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? progress,
      ) =>
          progress == null ? child : const ColoredBox(color: AppColors.soft),
    );
  }
}
