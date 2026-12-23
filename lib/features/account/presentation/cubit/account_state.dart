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
      pendingTarget: clearPending ? null : (pendingTarget ?? this.pendingTarget),
      pendingCode: clearPending ? null : (pendingCode ?? this.pendingCode),
    );
  }
}
