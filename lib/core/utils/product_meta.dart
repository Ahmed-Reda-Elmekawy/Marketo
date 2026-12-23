/// Small design-data helpers derived from a product id.
///
/// The catalogue has no rating or review source, so the design specifies a
/// stable hash per product: the same product keeps the same rating and count
/// on every screen. Swapping in real review data only changes this helper.
int _seed(String id) {
  int value = 17;
  for (final int unit in id.codeUnits) {
    value = (value * 31 + unit) & 0x7fffffff;
  }
  return value;
}

double ratingFor(String id) {
  final int seed = _seed(id);
  return 4.2 + ((seed % 8) / 10);
}

int reviewCountFor(String id) => 24 + (_seed(id) % 137);
