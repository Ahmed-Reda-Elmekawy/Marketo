import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/features/account/presentation/cubit/account_cubit.dart';

void main() {
  group('AccountCubit.normalizePhone', () {
    test('keeps a local 11-digit number as is', () {
      expect(AccountCubit.normalizePhone('01012345678'), '01012345678');
    });

    test('adds the leading 0 to a +20 local number', () {
      expect(AccountCubit.normalizePhone('1012345678'), '01012345678');
    });

    test('normalizes a +20 prefixed number', () {
      expect(AccountCubit.normalizePhone('+20 101 234 5678'), '01012345678');
    });

    test('strips non-digit characters', () {
      expect(AccountCubit.normalizePhone('0101-234-5678'), '01012345678');
    });
  });
}
