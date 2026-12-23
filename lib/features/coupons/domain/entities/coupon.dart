/// How a coupon reduces the order total.
enum CouponKind { percentage, fixedAmount }

/// A discount coupon.
class Coupon {
  const Coupon({
    required this.code,
    required this.kind,
    required this.value,
    this.expiresAt,
    this.minSubtotal = 0,
    this.usedUp = false,
  });

  final String code;
  final CouponKind kind;

  /// Percentage points for [CouponKind.percentage], an amount for
  /// [CouponKind.fixedAmount].
  final double value;

  /// The coupon stops working after this instant.
  final DateTime? expiresAt;

  /// The subtotal the cart has to reach before the coupon applies.
  final double minSubtotal;

  /// The code was already redeemed by this customer.
  final bool usedUp;

  bool isExpiredAt(DateTime now) =>
      expiresAt != null && !expiresAt!.isAfter(now);

  bool meetsMinimum(double subtotal) => subtotal >= minSubtotal;

  /// The discount this coupon gives on [subtotal], never more than the
  /// subtotal itself.
  double discountFor(double subtotal) {
    if (subtotal <= 0 || !meetsMinimum(subtotal)) {
      return 0;
    }
    final double raw = kind == CouponKind.percentage
        ? subtotal * (value / 100)
        : value;
    return raw > subtotal ? subtotal : raw;
  }
}
