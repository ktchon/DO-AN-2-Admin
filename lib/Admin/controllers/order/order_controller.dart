import 'package:kc_admin_panel/data/order/order_repository.dart';
import 'package:kc_admin_panel/Admin/models/order/order_model_dashboard.dart';

class OrderController {
  final OrderRepository repo = OrderRepository();

  /// Theo dõi toàn bộ đơn hàng trong hệ thống.
  Stream<List<OrderModel>> getAllOrders() {
    return repo.getAllOrders();
  }

  /// Lấy đơn hàng theo khách hàng.
  Stream<List<OrderModel>> getOrdersByUser(String userId) {
    return repo.getOrdersByUser(userId);
  }

  /// Chỉ đọc thông tin khách hàng.
  Future<Map<String, dynamic>?> getUserInfo(String userId) {
    return repo.getUserInfo(userId);
  }
}
