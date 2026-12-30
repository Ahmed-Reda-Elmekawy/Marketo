import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/local_store.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/order_record.dart';
import '../../domain/entities/user_profile.dart';
import 'account_state.dart';

/// Outcome of checking a verification code, so the OTP screens can
/// show the approved wrong/expired, remaining-attempts and locked
/// feedback instead of a plain yes/no.
enum VerificationCodeResult { success, wrong, expired, locked, none }

/// Local account, addresses, orders and notification preferences.
///
/// There is no auth or account service in this repository, so accounts are
/// kept on the device: the password is stored hashed locally, verification
/// codes are generated on-device and shown on the code screen, and orders are
/// kept as local snapshots. Signing in never sends or asks for a code.
class AccountCubit extends Cubit<AccountState> {
  AccountCubit({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(_load());

  /// Time source for verification-code expiry and locks; injectable
  /// so tests can advance time without waiting.
  final DateTime Function() _clock;

  DateTime now() => _clock();

  static AccountState _load() {
    final LocalStore store = LocalStore.instance;
    final Map<String, dynamic>? accountJson = store.getJson(StoreKeys.profile);
    final List<Address> addresses = store
        .getJsonList(StoreKeys.addresses)
        .whereType<Map<String, dynamic>>()
        .map(Address.fromJson)
        .toList(growable: false);
    final List<OrderRecord> orders = store
        .getJsonList(StoreKeys.orders)
        .whereType<Map<String, dynamic>>()
        .map(OrderRecord.fromJson)
        .toList(growable: false);
    return AccountState(
      account: accountJson == null ? null : UserProfile.fromJson(accountJson),
      signedIn: store.getBool(StoreKeys.signedIn) ?? false,
      addresses: addresses,
      orders: orders,
      selectedAddressId: store.getString(StoreKeys.selectedAddress),
      notifyOrders: store.getBool(StoreKeys.orderNotifications) ?? true,
      notifyOffers: store.getBool(StoreKeys.offerNotifications) ?? true,
    );
  }

  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  static String normalizePhone(String value) {
    final String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('20') && digits.length > 10) {
      return '0${digits.substring(2)}';
    }
    if (digits.length == 10 && digits.startsWith('1')) {
      return '0$digits';
    }
    return digits;
  }

  static bool _looksLikeEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  Future<void> createAccount({
    required String name,
    required String phone,
    required String email,
    required String password,
    String avatarPath = '',
  }) async {
    final UserProfile profile = UserProfile(
      name: name.trim(),
      phone: normalizePhone(phone),
      email: email.trim(),
      passwordHash: hashPassword(password),
      avatarPath: avatarPath,
    );
    await LocalStore.instance.setJson(StoreKeys.profile, profile.toJson());
    await LocalStore.instance.setBool(StoreKeys.signedIn, true);
    emit(state.copyWith(account: profile, signedIn: true));
  }

  Future<String?> signIn(String identifier, String password) async {
    final UserProfile? account = state.account;
    if (account == null) {
      return 'sign-in.locked';
    }
    if (password.isEmpty || hashPassword(password) != account.passwordHash) {
      return 'sign-in.failed';
    }
    final String id = identifier.trim();
    final bool matches = _looksLikeEmail(id)
        ? account.email.toLowerCase() == id.toLowerCase()
        : normalizePhone(id) == normalizePhone(account.phone);
    if (!matches) {
      return 'sign-in.failed';
    }
    await LocalStore.instance.setBool(StoreKeys.signedIn, true);
    emit(state.copyWith(signedIn: true));
    return null;
  }

  Future<void> signOut() async {
    await LocalStore.instance.setBool(StoreKeys.signedIn, false);
    emit(state.copyWith(signedIn: false));
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final UserProfile? account = state.account;
    if (account == null) {
      return;
    }
    final UserProfile updated = account.copyWith(
      name: name.trim(),
      email: email.trim(),
      phone: normalizePhone(phone),
    );
    await LocalStore.instance.setJson(StoreKeys.profile, updated.toJson());
    emit(state.copyWith(account: updated));
  }

  Future<void> setAvatarPath(String? path) async {
    final UserProfile? account = state.account;
    if (account == null) {
      return;
    }
    final UserProfile updated = account.copyWith(avatarPath: path ?? '');
    await LocalStore.instance.setJson(StoreKeys.profile, updated.toJson());
    emit(state.copyWith(account: updated));
  }

  /// Whether [password] is the account's current password, so the
  /// new-password screen can reject reusing it.
  bool isCurrentPassword(String password) {
    final UserProfile? account = state.account;
    return account != null && hashPassword(password) == account.passwordHash;
  }

  Future<void> setPassword(String password) async {
    final UserProfile? account = state.account;
    if (account == null) {
      return;
    }
    final UserProfile updated = account.copyWith(
      passwordHash: hashPassword(password),
    );
    await LocalStore.instance.setJson(StoreKeys.profile, updated.toJson());
    // A password reset signs the account out, as the approved
    // new-password note promises; signing in again is required.
    await LocalStore.instance.setBool(StoreKeys.signedIn, false);
    emit(state.copyWith(account: updated, signedIn: false));
  }

  /// How long an issued code stays valid.
  static const Duration verificationCodeLifetime = Duration(minutes: 10);

  /// Failed attempts allowed before a code locks.
  static const int verificationCodeMaxAttempts = 5;

  /// How long a code stays locked after too many failures.
  static const Duration verificationCodeLockDuration = Duration(minutes: 15);

  /// Issues a local 6-digit verification code for [target]. Issuing a
  /// new code invalidates the previous one and resets its attempt
  /// counter, lock and 10-minute expiry.
  String issueVerificationCode(String target) {
    final int value = Random.secure().nextInt(900000) + 100000;
    final String code = '$value';
    emit(
      state.copyWith(
        pendingTarget: target,
        pendingCode: code,
        pendingCodeIssuedAt: _clock(),
        pendingAttempts: 0,
        clearPendingLock: true,
      ),
    );
    return code;
  }

  String issueNextVerificationCode() {
    final String target = state.pendingTarget ?? '';
    if (target.isEmpty) {
      return issueVerificationCode('local');
    }
    return issueVerificationCode(target);
  }

  /// Checks [input] against the pending code with the approved OTP
  /// counters: a code expires 10 minutes after it was issued, each
  /// wrong try consumes one of 5 attempts, and the fifth failure
  /// locks the code for 15 minutes. An expired or locked code never
  /// consumes an attempt.
  VerificationCodeResult verifyCodeDetailed(
    String input, {
    bool clearOnSuccess = true,
  }) {
    final String? code = state.pendingCode;
    if (code == null) {
      return VerificationCodeResult.none;
    }
    final DateTime now = _clock();
    final DateTime? lockedUntil = state.pendingLockedUntil;
    if (lockedUntil != null && now.isBefore(lockedUntil)) {
      return VerificationCodeResult.locked;
    }
    final DateTime? issuedAt = state.pendingCodeIssuedAt;
    if (issuedAt != null &&
        now.isAfter(issuedAt.add(verificationCodeLifetime))) {
      return VerificationCodeResult.expired;
    }
    if (input.trim() == code) {
      if (clearOnSuccess) {
        emit(state.copyWith(clearPending: true));
      }
      return VerificationCodeResult.success;
    }
    final int attempts = state.pendingAttempts + 1;
    final bool locks = attempts >= verificationCodeMaxAttempts;
    emit(
      state.copyWith(
        pendingAttempts: attempts,
        pendingLockedUntil: locks
            ? now.add(verificationCodeLockDuration)
            : null,
        clearPendingLock: !locks,
      ),
    );
    return locks ? VerificationCodeResult.locked : VerificationCodeResult.wrong;
  }

  bool verifyCode(String input, {bool clearOnSuccess = true}) =>
      verifyCodeDetailed(input, clearOnSuccess: clearOnSuccess) ==
      VerificationCodeResult.success;

  // Addresses ---------------------------------------------------------------

  Future<void> addAddress(Address address) async {
    final List<Address> next = List<Address>.of(state.addresses);
    final bool makeDefault = next.isEmpty || address.isDefault;
    final Address prepared = address.copyWith(isDefault: makeDefault);
    final List<Address> normalized = makeDefault
        ? next.map((Address item) => item.copyWith(isDefault: false)).toList()
        : next;
    normalized.add(prepared);
    await _persistAddresses(normalized);
  }

  Future<void> updateAddress(Address address) async {
    final List<Address> next = state.addresses.map((Address item) {
      if (item.id == address.id) {
        return address;
      }
      if (address.isDefault) {
        return item.copyWith(isDefault: false);
      }
      return item;
    }).toList();
    if (address.isDefault) {
      final int index = next.indexWhere(
        (Address item) => item.id == address.id,
      );
      if (index >= 0) {
        next[index] = address.copyWith(isDefault: true);
      }
    }
    await _persistAddresses(next);
  }

  Future<void> deleteAddress(String id) async {
    final List<Address> next = state.addresses
        .where((Address item) => item.id != id)
        .toList();
    if (next.isNotEmpty && !next.any((Address item) => item.isDefault)) {
      next[0] = next[0].copyWith(isDefault: true);
    }
    await _persistAddresses(next);
    if (state.selectedAddressId == id) {
      await LocalStore.instance.setString(StoreKeys.selectedAddress, '');
      emit(state.copyWith(clearSelectedAddress: true));
    }
  }

  Future<void> selectAddress(String? id) async {
    await LocalStore.instance.setString(StoreKeys.selectedAddress, id ?? '');
    emit(
      state.copyWith(
        selectedAddressId: id,
        clearSelectedAddress: id == null || id.isEmpty,
      ),
    );
  }

  Future<void> _persistAddresses(List<Address> next) async {
    await LocalStore.instance.setJson(
      StoreKeys.addresses,
      next.map((Address item) => item.toJson()).toList(),
    );
    emit(state.copyWith(addresses: List<Address>.unmodifiable(next)));
  }

  // Orders ------------------------------------------------------------------

  Future<void> saveOrder(OrderRecord order) async {
    final List<OrderRecord> next = <OrderRecord>[order, ...state.orders];
    await LocalStore.instance.setJson(
      StoreKeys.orders,
      next.map((OrderRecord item) => item.toJson()).toList(),
    );
    emit(state.copyWith(orders: List<OrderRecord>.unmodifiable(next)));
  }

  OrderRecord? orderById(String id) {
    for (final OrderRecord order in state.orders) {
      if (order.id == id || order.orderNumber == id) {
        return order;
      }
    }
    return null;
  }

  // Preferences -------------------------------------------------------------

  Future<void> setNotifyOrders(bool value) async {
    await LocalStore.instance.setBool(StoreKeys.orderNotifications, value);
    emit(state.copyWith(notifyOrders: value));
  }

  Future<void> setNotifyOffers(bool value) async {
    await LocalStore.instance.setBool(StoreKeys.offerNotifications, value);
    emit(state.copyWith(notifyOffers: value));
  }
}
