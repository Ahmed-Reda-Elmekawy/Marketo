import '../../domain/entities/coupon.dart';
import '../../domain/coupon_repository.dart';

class CouponState {
  const CouponState({
    this.status = CouponStatus.empty,
    this.code = '',
    this.coupon,
    this.discount = 0,
    this.checking = false,
  });

  final CouponStatus status;
  final String code;
  final Coupon? coupon;
  final double discount;
  final bool checking;

  bool get isApplied => status == CouponStatus.applied;

  /// Discount for the current subtotal, so editing the cart keeps the summary
  /// correct without re-checking the code.
  double discountFor(double subtotal) {
    final Coupon? applied = coupon;
    if (!isApplied || applied == null) {
      return 0;
    }
    return applied.discountFor(subtotal);
  }

  CouponState copyWith({
    CouponStatus? status,
    String? code,
    Coupon? coupon,
    double? discount,
    bool? checking,
    bool clearCoupon = false,
  }) {
    return CouponState(
      status: status ?? this.status,
      code: code ?? this.code,
      coupon: clearCoupon ? null : (coupon ?? this.coupon),
      discount: discount ?? this.discount,
      checking: checking ?? this.checking,
    );
  }
}
