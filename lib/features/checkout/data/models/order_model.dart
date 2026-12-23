import 'package:equatable/equatable.dart';

/// Wire shape of an order response.
class OrderModel extends Equatable {
  const OrderModel({
    required this.orderName,
    this.total = 0,
    this.status = '',
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final Object? total = json['total'];
    return OrderModel(
      orderName: '${json['order_name'] ?? ''}'.trim(),
      total: total is num ? total.toDouble() : 0,
      status: '${json['status'] ?? ''}'.trim(),
    );
  }

  final String orderName;
  final double total;
  final String status;

  bool get isValid => orderName.isNotEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'order_name': orderName,
        'total': total,
        'status': status,
      };

  @override
  List<Object?> get props => <Object?>[orderName, total, status];
}
