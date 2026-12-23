/// One line of a placed order, kept as a snapshot so a later price change
/// never rewrites history.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.nameAr,
    required this.nameEn,
    required this.imageUrl,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String nameAr;
  final String nameEn;
  final String imageUrl;
  final int quantity;
  final double unitPrice;

  double get lineTotal => unitPrice * quantity;

  String name(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'productId': productId,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'imageUrl': imageUrl,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
        productId: '${json['productId'] ?? ''}',
        nameAr: '${json['nameAr'] ?? ''}',
        nameEn: '${json['nameEn'] ?? ''}',
        imageUrl: '${json['imageUrl'] ?? ''}',
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      );
}

/// A locally saved order placed from this device.
class OrderRecord {
  const OrderRecord({
    required this.id,
    required this.orderNumber,
    required this.createdAt,
    required this.lines,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.addressText,
    required this.addressCity,
    required this.customerName,
    required this.phone,
    this.status = 'confirmed',
  });

  final String id;
  final String orderNumber;
  final DateTime createdAt;
  final List<OrderLine> lines;
  final double subtotal;
  final double shipping;
  final double total;
  final String addressText;
  final String addressCity;
  final String customerName;
  final String phone;

  /// One of confirmed, preparing, on_the_way, delivered, cancelled. Orders
  /// placed from this device start at confirmed; there is no status service
  /// connected yet to move them further.
  final String status;

  int get itemCount =>
      lines.fold<int>(0, (int sum, OrderLine line) => sum + line.quantity);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'orderNumber': orderNumber,
        'createdAt': createdAt.toIso8601String(),
        'lines': lines.map((OrderLine line) => line.toJson()).toList(),
        'subtotal': subtotal,
        'shipping': shipping,
        'total': total,
        'addressText': addressText,
        'addressCity': addressCity,
        'customerName': customerName,
        'phone': phone,
        'status': status,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) => OrderRecord(
        id: '${json['id'] ?? ''}',
        orderNumber: '${json['orderNumber'] ?? ''}',
        createdAt:
            DateTime.tryParse('${json['createdAt'] ?? ''}') ?? DateTime.now(),
        lines: (json['lines'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(OrderLine.fromJson)
            .toList(growable: false),
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
        shipping: (json['shipping'] as num?)?.toDouble() ?? 0,
        total: (json['total'] as num?)?.toDouble() ?? 0,
        addressText: '${json['addressText'] ?? ''}',
        addressCity: '${json['addressCity'] ?? ''}',
        customerName: '${json['customerName'] ?? ''}',
        phone: '${json['phone'] ?? ''}',
        status: '${json['status'] ?? 'confirmed'}',
      );
}
