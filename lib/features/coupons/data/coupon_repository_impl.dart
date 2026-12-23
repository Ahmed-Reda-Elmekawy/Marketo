import '../domain/entities/coupon.dart';
import '../domain/coupon_repository.dart';

/// Coupon repository backed by the codes the app knows about.
///
/// The list is local on purpose: coupons arrive with the app for now, and the
/// same contract can be served by the API worker later without touching the
/// cart or the checkout.
class CouponRepositoryImpl implements CouponRepository {
  CouponRepositoryImpl({List<Coupon>? coupons})
      : _coupons = coupons ?? defaultCoupons;

  final List<Coupon> _coupons;

  /// Codes shipped with this version.
  static final List<Coupon> defaultCoupons = <Coupon>[
    const Coupon(
      code: 'MARKETO10',
      kind: CouponKind.percentage,
      value: 10,
    ),
    const Coupon(
      code: 'SAVE100',
      kind: CouponKind.fixedAmount,
      value: 100,
      minSubtotal: 500,
    ),
    const Coupon(
      code: 'USEDONCE',
      kind: CouponKind.percentage,
      value: 15,
      usedUp: true,
    ),
    Coupon(
      code: 'WELCOME20',
      kind: CouponKind.percentage,
      value: 20,
      expiresAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  @override
  Future<CouponValidation> validate({
    required String code,
    required double subtotal,
    DateTime? now,
  }) async {
    final String normalised = code.trim().toUpperCase();
    if (normalised.isEmpty) {
      return const CouponValidation(status: CouponStatus.empty);
    }

    Coupon? match;
    for (final Coupon coupon in _coupons) {
      if (coupon.code.toUpperCase() == normalised) {
        match = coupon;
        break;
      }
    }
    if (match == null) {
      return const CouponValidation(status: CouponStatus.invalid);
    }

    final DateTime moment = now ?? DateTime.now();
    if (match.usedUp) {
      return CouponValidation(status: CouponStatus.alreadyUsed, coupon: match);
    }
    if (match.isExpiredAt(moment)) {
      return CouponValidation(status: CouponStatus.expired, coupon: match);
    }
    if (!match.meetsMinimum(subtotal)) {
      return CouponValidation(status: CouponStatus.belowMinimum, coupon: match);
    }

    return CouponValidation(
      status: CouponStatus.applied,
      coupon: match,
      discount: match.discountFor(subtotal),
    );
  }
}
