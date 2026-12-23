import 'package:equatable/equatable.dart';

/// Wire shape of the delivery address.
class AddressModel extends Equatable {
  const AddressModel({
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    this.notes = '',
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
        name: '${json['name'] ?? ''}'.trim(),
        phone: '${json['phone'] ?? ''}'.trim(),
        address: '${json['address'] ?? ''}'.trim(),
        city: '${json['city'] ?? ''}'.trim(),
        notes: '${json['notes'] ?? ''}'.trim(),
      );

  final String name;
  final String phone;
  final String address;
  final String city;
  final String notes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'phone': phone,
        'address': address,
        'city': city,
        if (notes.isNotEmpty) 'notes': notes,
      };

  @override
  List<Object?> get props => <Object?>[name, phone, address, city, notes];
}
