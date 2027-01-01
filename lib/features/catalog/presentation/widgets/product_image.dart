import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/product.dart';

/// Product picture: the Odoo image when the catalog comes from the API, the
/// bundled asset otherwise, and a neutral placeholder when the product has no
/// usable image (missing or video-only).
class ProductImage extends StatelessWidget {
  const ProductImage({
    required this.product,
    this.fit = BoxFit.cover,
    this.imageUrlOverride = '',
    super.key,
  });

  static const String placeholderAsset =
      'assets/branding/product_placeholder.png';
  static const Key placeholderKey = Key('product-image-placeholder');

  static const Set<String> _videoExtensions = <String>{
    '.mp4',
    '.m4v',
    '.mov',
    '.webm',
    '.avi',
    '.mkv',
    '.ogv',
  };

  final Product product;
  final BoxFit fit;

  /// Gallery image to show instead of the product's main image.
  final String imageUrlOverride;

  bool get _hasVideoOnlyUrl {
    final String url = imageUrlOverride.trim().isNotEmpty
        ? imageUrlOverride.trim()
        : product.imageUrl.trim();
    if (url.isEmpty) {
      return false;
    }
    final Uri? uri = Uri.tryParse(url);
    final String path = (uri?.path ?? url).toLowerCase();
    return _videoExtensions.any(path.endsWith);
  }

  Widget _placeholder() {
    return Image.asset(
      placeholderAsset,
      key: placeholderKey,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          ColoredBox(
            color: AppColors.soft,
            child: Center(
              child: Icon(Icons.image_outlined, color: AppColors.muted),
            ),
          ),
    );
  }

  Widget _assetImage() {
    return Image.asset(
      product.imageAsset,
      fit: fit,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          _placeholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String imageUrl = imageUrlOverride.trim().isNotEmpty
        ? imageUrlOverride.trim()
        : product.imageUrl.trim();
    final bool hasImageUrl = imageUrl.isNotEmpty && !_hasVideoOnlyUrl;
    final bool hasImageAsset = product.imageAsset.trim().isNotEmpty;

    if (!hasImageUrl) {
      return hasImageAsset ? _assetImage() : _placeholder();
    }

    return Image.network(
      imageUrl,
      fit: fit,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          hasImageAsset ? _assetImage() : _placeholder(),
      loadingBuilder:
          (BuildContext context, Widget child, ImageChunkEvent? progress) =>
              progress == null ? child : _placeholder(),
    );
  }
}
