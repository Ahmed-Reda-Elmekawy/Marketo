import '../domain/entities/product.dart';

/// Reads the optional gallery and variant fields a catalogue row may carry.
///
/// The worker and the bundled catalogue only send these when the product
/// really has extra images or variants in Odoo, so every reader here
/// tolerates missing or differently shaped values and returns empty lists
/// instead of inventing data.
List<String> parseImageUrls(Map<String, dynamic> row) {
  final List<String> urls = <String>[];
  for (final String key in <String>['image_urls', 'images', 'gallery']) {
    final Object? raw = row[key];
    if (raw is! List) {
      continue;
    }
    for (final Object? entry in raw) {
      String url = '';
      if (entry is String) {
        url = entry.trim();
      } else if (entry is Map) {
        url = '${entry['url'] ?? entry['image_url'] ?? ''}'.trim();
      }
      if (url.isNotEmpty && !urls.contains(url)) {
        urls.add(url);
      }
    }
  }
  return urls;
}

List<String> parseStringList(Object? raw) {
  if (raw is! List) {
    return const <String>[];
  }
  return raw
      .map((Object? entry) => entry is Map
          ? '${entry['name'] ?? entry['name_en'] ?? ''}'.trim()
          : '$entry'.trim())
      .where((String value) => value.isNotEmpty)
      .toList(growable: false);
}

List<ProductVariantGroup> parseVariantGroups(Map<String, dynamic> row) {
  Object? raw;
  for (final String key in <String>['variants', 'variant_groups', 'attributes']) {
    if (row[key] is List) {
      raw = row[key];
      break;
    }
  }
  if (raw is! List) {
    return const <ProductVariantGroup>[];
  }
  final List<ProductVariantGroup> groups = <ProductVariantGroup>[];
  for (final Object? entry in raw) {
    if (entry is! Map) {
      continue;
    }
    final Map<dynamic, dynamic> group = entry;
    final Object? rawValues = group['values'] ?? group['options'];
    final List<String> valuesEn = <String>[];
    final List<String> valuesAr = <String>[];
    if (rawValues is List) {
      for (final Object? value in rawValues) {
        if (value is Map) {
          final String en =
              '${value['name_en'] ?? value['name'] ?? ''}'.trim();
          final String ar =
              '${value['name_ar'] ?? value['name'] ?? ''}'.trim();
          if (en.isNotEmpty || ar.isNotEmpty) {
            valuesEn.add(en.isEmpty ? ar : en);
            valuesAr.add(ar.isEmpty ? en : ar);
          }
        } else {
          final String text = '$value'.trim();
          if (text.isNotEmpty) {
            valuesEn.add(text);
            valuesAr.add(text);
          }
        }
      }
    }
    if (valuesEn.isEmpty) {
      continue;
    }
    final String nameEn =
        '${group['name_en'] ?? group['name'] ?? ''}'.trim();
    final String nameAr =
        '${group['name_ar'] ?? group['name'] ?? ''}'.trim();
    groups.add(
      ProductVariantGroup(
        nameEn: nameEn.isEmpty ? nameAr : nameEn,
        nameAr: nameAr.isEmpty ? nameEn : nameAr,
        valuesEn: valuesEn,
        valuesAr: valuesAr,
      ),
    );
  }
  return groups;
}
