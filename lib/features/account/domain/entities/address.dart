/// A saved delivery address on the device.
class Address {
  const Address({
    required this.id,
    required this.labelKey,
    required this.governorateAr,
    required this.governorateEn,
    required this.cityAr,
    required this.cityEn,
    required this.street,
    required this.building,
    required this.floor,
    required this.landmark,
    required this.phone,
    this.isDefault = false,
  });

  final String id;

  /// `addresses.home`, `addresses.work` or `addresses.address`.
  final String labelKey;
  final String governorateAr;
  final String governorateEn;
  final String cityAr;
  final String cityEn;
  final String street;
  final String building;
  final String floor;
  final String landmark;
  final String phone;
  final bool isDefault;

  String governorate(String languageCode) =>
      languageCode == 'ar' ? governorateAr : governorateEn;

  String city(String languageCode) =>
      languageCode == 'ar' ? cityAr : cityEn;

  String get cityAny => cityAr.isNotEmpty ? cityAr : cityEn;

  String lineOne(String languageCode) =>
      '${governorate(languageCode)}${languageCode == 'ar' ? '،' : ','} ${city(languageCode)}';

  String lineTwo(String languageCode) => <String>[
        street,
        if (building.isNotEmpty) '${_buildingLabel(languageCode)} $building',
        if (floor.isNotEmpty) '${_floorLabel(languageCode)} $floor',
        if (landmark.isNotEmpty) landmark,
      ].join(languageCode == 'ar' ? '، ' : ', ');

  String _buildingLabel(String languageCode) =>
      languageCode == 'ar' ? 'مبنى' : 'Building';

  String _floorLabel(String languageCode) =>
      languageCode == 'ar' ? 'الطابق' : 'Floor';

  Address copyWith({
    String? labelKey,
    String? governorateAr,
    String? governorateEn,
    String? cityAr,
    String? cityEn,
    String? street,
    String? building,
    String? floor,
    String? landmark,
    String? phone,
    bool? isDefault,
  }) {
    return Address(
      id: id,
      labelKey: labelKey ?? this.labelKey,
      governorateAr: governorateAr ?? this.governorateAr,
      governorateEn: governorateEn ?? this.governorateEn,
      cityAr: cityAr ?? this.cityAr,
      cityEn: cityEn ?? this.cityEn,
      street: street ?? this.street,
      building: building ?? this.building,
      floor: floor ?? this.floor,
      landmark: landmark ?? this.landmark,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'labelKey': labelKey,
        'governorateAr': governorateAr,
        'governorateEn': governorateEn,
        'cityAr': cityAr,
        'cityEn': cityEn,
        'street': street,
        'building': building,
        'floor': floor,
        'landmark': landmark,
        'phone': phone,
        'isDefault': isDefault,
      };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: '${json['id'] ?? ''}',
        labelKey: '${json['labelKey'] ?? 'addresses.address'}',
        governorateAr: '${json['governorateAr'] ?? ''}',
        governorateEn: '${json['governorateEn'] ?? ''}',
        cityAr: '${json['cityAr'] ?? ''}',
        cityEn: '${json['cityEn'] ?? ''}',
        street: '${json['street'] ?? ''}',
        building: '${json['building'] ?? ''}',
        floor: '${json['floor'] ?? ''}',
        landmark: '${json['landmark'] ?? ''}',
        phone: '${json['phone'] ?? ''}',
        isDefault: json['isDefault'] == true,
      );
}
