import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/coupon_repository.dart';
import 'coupon_state.dart';

/// Holds the coupon of the current cart.
class CouponCubit extends Cubit<CouponState> {
  CouponCubit(this._repository) : super(const CouponState());

  final CouponRepository _repository;

  /// Checks a code and publishes the outcome.
  Future<void> apply(String code, double subtotal) async {
    final String trimmed = code.trim();
    if (trimmed.isEmpty) {
      emit(const CouponState());
      return;
    }

    emit(state.copyWith(status: state.status, code: trimmed, checking: true));
    final CouponValidation result = await _repository.validate(
      code: trimmed,
      subtotal: subtotal,
    );
    emit(
      CouponState(
        status: result.status,
        code: trimmed,
        coupon: result.coupon,
        discount: result.discount,
      ),
    );
  }

  /// Re-checks the applied code against the final subtotal, right before the
  /// order is submitted. Returns false when the coupon no longer applies.
  Future<bool> revalidate(double subtotal) async {
    if (!state.isApplied) {
      return true;
    }
    final CouponValidation result = await _repository.validate(
      code: state.code,
      subtotal: subtotal,
    );
    emit(
      CouponState(
        status: result.status,
        code: state.code,
        coupon: result.coupon,
        discount: result.discount,
      ),
    );
    return result.isApplied;
  }

  void clear() => emit(const CouponState());
}
