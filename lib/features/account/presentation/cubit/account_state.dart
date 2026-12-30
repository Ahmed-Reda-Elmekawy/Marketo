import '../../domain/entities/address.dart';
import '../../domain/entities/order_record.dart';
import '../../domain/entities/user_profile.dart';

class AccountState {
  const AccountState({
    this.account,
    this.signedIn = false,
    this.addresses = const <Address>[],
    this.orders = const <OrderRecord>[],
    this.selectedAddressId,
    this.notifyOrders = true,
    this.notifyOffers = true,
    this.pendingTarget,
    this.pendingCode,
    this.pendingCodeIssuedAt,
    this.pendingAttempts = 0,
    this.pendingLockedUntil,
  });

  /// The locally stored account credentials/profile, if one exists.
  final UserProfile? account;

  /// True while the shopper is signed in; false for a guest session.
  final bool signedIn;
  final List<Address> addresses;
  final List<OrderRecord> orders;
  final String? selectedAddressId;
  final bool notifyOrders;
  final bool notifyOffers;

  /// Verification target and the 6-digit code issued on this device.
  final String? pendingTarget;
  final String? pendingCode;

  /// When the pending code was issued; codes expire after 10 minutes.
  final DateTime? pendingCodeIssuedAt;

  /// Failed verification attempts against the pending code. The code
  /// locks for 15 minutes after the fifth failure.
  final int pendingAttempts;

  /// Until when the pending code is locked, after too many failures.
  final DateTime? pendingLockedUntil;

  /// Attempts still allowed before the pending code locks.
  int get pendingAttemptsLeft => pendingAttempts >= 5 ? 0 : 5 - pendingAttempts;

  UserProfile? get profile => signedIn ? account : null;

  bool get isSignedIn => signedIn && account != null;

  Address? get selectedAddress {
    if (addresses.isEmpty) {
      return null;
    }
    final String? id = selectedAddressId;
    if (id != null) {
      for (final Address address in addresses) {
        if (address.id == id) {
          return address;
        }
      }
    }
    for (final Address address in addresses) {
      if (address.isDefault) {
        return address;
      }
    }
    return addresses.first;
  }

  AccountState copyWith({
    UserProfile? account,
    bool clearAccount = false,
    bool? signedIn,
    List<Address>? addresses,
    List<OrderRecord>? orders,
    String? selectedAddressId,
    bool clearSelectedAddress = false,
    bool? notifyOrders,
    bool? notifyOffers,
    String? pendingTarget,
    bool clearPending = false,
    String? pendingCode,
    DateTime? pendingCodeIssuedAt,
    int? pendingAttempts,
    DateTime? pendingLockedUntil,
    bool clearPendingLock = false,
  }) {
    return AccountState(
      account: clearAccount ? null : (account ?? this.account),
      signedIn: signedIn ?? this.signedIn,
      addresses: addresses ?? this.addresses,
      orders: orders ?? this.orders,
      selectedAddressId: clearSelectedAddress
          ? null
          : (selectedAddressId ?? this.selectedAddressId),
      notifyOrders: notifyOrders ?? this.notifyOrders,
      notifyOffers: notifyOffers ?? this.notifyOffers,
      pendingTarget: clearPending
          ? null
          : (pendingTarget ?? this.pendingTarget),
      pendingCode: clearPending ? null : (pendingCode ?? this.pendingCode),
      pendingCodeIssuedAt: clearPending
          ? null
          : (pendingCodeIssuedAt ?? this.pendingCodeIssuedAt),
      pendingAttempts: clearPending
          ? 0
          : (pendingAttempts ?? this.pendingAttempts),
      pendingLockedUntil: clearPending || clearPendingLock
          ? null
          : (pendingLockedUntil ?? this.pendingLockedUntil),
    );
  }
}
