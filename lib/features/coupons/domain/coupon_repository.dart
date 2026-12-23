import 'entities/coupon.dart';

/// Every state the cart can show for a coupon.
enum CouponStatus {
  /// No code entered yet.
  empty,

  /// The code is valid and the discount applies.
  applied,

  /// The code does not exist.
  invalid,

  /// The code exists but its date has passed.
  expired,

  /// The code exists but the cart is below its minimum.
  belowMinimum,

  /// The code was already redeemed.
  alreadyUsed,
}

/// The outcome of checking one code.
class CouponValidation {
  const CouponValidation({
    required this.status,
    this.coupon,
    this.discount = 0,
  });

  final CouponStatus status;
  final Coupon? coupon;
  final double discount;

  bool get isApplied => status == CouponStatus.applied;
}

/// Contract for checking a coupon against a cart subtotal.
abstract interface class CouponRepository {
  Future<CouponValidation> validate({
    required String code,
    required double subtotal,
    DateTime? now,
  });
}
