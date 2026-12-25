import '../../../core/error/failures.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/utils/formatters.dart';
import '../../cart/domain/entities/cart_item.dart';
import '../domain/order_repository.dart';
import 'api_order_data_source.dart';

/// Submits the order through the API worker, or issues a local reference when
/// the app runs in demo mode with no backend configured.
class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl({this.remote});

  final ApiOrderDataSource? remote;

  @override
  Future<String> submitOrder({
    required String customerName,
    required String phone,
    required String address,
    required String city,
    required List<CartItem> items,
    String paymentMethod = 'cod',
  }) async {
    final ApiOrderDataSource? api = remote;
    if (api == null) {
      return generateOrderNumber();
    }
    try {
      return await api.createOrder(
        customerName: customerName,
        phone: phone,
        address: address,
        city: city,
        paymentMethod: paymentMethod,
        items: items,
      );
    } on ServerException catch (exception) {
      throw Failure(exception.message, code: 'server');
    } on ParsingException catch (exception) {
      throw Failure(exception.message, code: 'parsing');
    }
  }
}
