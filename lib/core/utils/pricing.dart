/// Pricing rule shared by every screen.
///
/// `base = cost + 80`, `list = ceil5(base * 1.25)`, `final = ceil5(list * 0.9)`.
/// The badge is always `10%` and the struck price is the list price.
abstract final class Pricing {
  static const double margin = 80;
  static const double listMultiplier = 1.25;
  static const double finalMultiplier = 0.9;

  static double ceil5(double value) => (value / 5).ceil() * 5.0;

  static PricePair fromCost(double cost) {
    final double base = cost + margin;
    final double list = ceil5(base * listMultiplier);
    final double finalPrice = ceil5(list * finalMultiplier);
    return PricePair(
      cost: cost,
      base: base,
      list: list,
      finalPrice: finalPrice,
    );
  }
}

class PricePair {
  const PricePair({
    required this.cost,
    required this.base,
    required this.list,
    required this.finalPrice,
  });

  final double cost;
  final double base;
  final double list;
  final double finalPrice;
}
