import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/features/coupons/data/coupon_repository_impl.dart';
import 'package:marketo/features/coupons/domain/entities/coupon.dart';
import 'package:marketo/features/coupons/domain/coupon_repository.dart';
import 'package:marketo/features/coupons/presentation/cubit/coupon_cubit.dart';

void main() {
  final CouponRepositoryImpl repository = CouponRepositoryImpl();

  group('CouponRepositoryImpl', () {
    test('an empty code is the empty state', () async {
      final CouponValidation result =
          await repository.validate(code: '   ', subtotal: 1000);

      expect(result.status, CouponStatus.empty);
      expect(result.discount, 0);
    });

    test('a known percentage code is applied', () async {
      final CouponValidation result =
          await repository.validate(code: 'marketo10', subtotal: 1000);

      expect(result.status, CouponStatus.applied);
      expect(result.coupon?.code, 'MARKETO10');
      expect(result.discount, 100);
    });

    test('an unknown code is invalid', () async {
      final CouponValidation result =
          await repository.validate(code: 'NOPE', subtotal: 1000);

      expect(result.status, CouponStatus.invalid);
      expect(result.discount, 0);
    });

    test('an expired code is reported as expired', () async {
      final CouponValidation result = await repository.validate(
        code: 'WELCOME20',
        subtotal: 1000,
        now: DateTime.utc(2026, 6, 1),
      );

      expect(result.status, CouponStatus.expired);
      expect(result.discount, 0);
    });

    test('a code already used is reported as used', () async {
      final CouponValidation result =
          await repository.validate(code: 'USEDONCE', subtotal: 1000);

      expect(result.status, CouponStatus.alreadyUsed);
      expect(result.discount, 0);
    });

    test('a fixed code below its minimum does not apply', () async {
      final CouponValidation result =
          await repository.validate(code: 'SAVE100', subtotal: 300);

      expect(result.status, CouponStatus.belowMinimum);
      expect(result.discount, 0);
    });

    test('a fixed code above its minimum applies', () async {
      final CouponValidation result =
          await repository.validate(code: 'SAVE100', subtotal: 600);

      expect(result.status, CouponStatus.applied);
      expect(result.discount, 100);
    });

    test('the discount never exceeds the subtotal', () async {
      final CouponRepositoryImpl small = CouponRepositoryImpl(
        coupons: const <Coupon>[
          Coupon(
            code: 'BIG',
            kind: CouponKind.fixedAmount,
            value: 500,
          ),
        ],
      );

      final CouponValidation result =
          await small.validate(code: 'BIG', subtotal: 120);

      expect(result.status, CouponStatus.applied);
      expect(result.discount, 120);
    });
  });

  group('CouponCubit', () {
    test('goes from checking to applied', () async {
      final CouponCubit cubit = CouponCubit(repository);

      final Future<void> pending = cubit.apply('MARKETO10', 1000);
      expect(cubit.state.checking, isTrue);
      await pending;

      expect(cubit.state.checking, isFalse);
      expect(cubit.state.isApplied, isTrue);
      expect(cubit.state.discountFor(1000), 100);
    });

    test('revalidate drops an expired coupon', () async {
      final CouponCubit cubit = CouponCubit(repository);
      await cubit.apply('MARKETO10', 1000);
      expect(cubit.state.isApplied, isTrue);

      cubit.clear();
      expect(cubit.state.isApplied, isFalse);
      expect(await cubit.revalidate(1000), isTrue);
    });

    test('an invalid code keeps the summary untouched', () async {
      final CouponCubit cubit = CouponCubit(repository);
      await cubit.apply('NOPE', 1000);

      expect(cubit.state.status, CouponStatus.invalid);
      expect(cubit.state.discountFor(1000), 0);
    });
  });
}
