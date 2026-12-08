import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kc_admin_panel/Admin/models/order/order_model_dashboard.dart';

class OrderRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Theo dõi tất cả đơn hàng từ:
  /// 1. Orders/{orderId}
  /// 2. ShopOrders/{orderId}
  /// 3. Users/{userId}/Orders/{orderId}
  ///
  /// Tránh hiển thị trùng đơn cha QR khi đã có đơn con ShopOrders.
  Stream<List<OrderModel>> getAllOrders() {
    return Stream<List<OrderModel>>.multi((controller) {
      QuerySnapshot<Map<String, dynamic>>? ordersSnapshot;
      QuerySnapshot<Map<String, dynamic>>? shopOrdersSnapshot;

      final subscriptions = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];

      void emitOrders() {
        if (ordersSnapshot == null || shopOrdersSnapshot == null) {
          return;
        }

        try {
          final rootOrders = <OrderModel>[];
          final legacyOrders = <OrderModel>[];

          // CollectionGroup Orders bao gồm:
          // - Orders/{orderId}
          // - Users/{userId}/Orders/{orderId}
          for (final doc in ordersSnapshot!.docs) {
            final segments = doc.reference.path.split('/');

            final order = OrderModel.fromDocument(doc);

            if (segments.length == 2 && segments[0] == 'Orders') {
              rootOrders.add(order);
            } else if (segments.length == 4 && segments[0] == 'Users' && segments[2] == 'Orders') {
              legacyOrders.add(order);
            }
          }

          final shopOrders =
              shopOrdersSnapshot!.docs.map((doc) => OrderModel.fromDocument(doc)).toList();

          // Xác định những đơn cha đã được tách thành ShopOrders.
          final splitParentIds = <String>{};

          for (final doc in shopOrdersSnapshot!.docs) {
            final data = doc.data();

            final parentOrderId = data['parentOrderId']?.toString().trim() ?? '';

            if (parentOrderId.isNotEmpty) {
              splitParentIds.add(parentOrderId);
            }

            // Hỗ trợ dữ liệu cũ có ID dạng:
            // {parentOrderId}_{shopId}
            for (final parent in legacyOrders) {
              if (doc.id.startsWith('${parent.id}_')) {
                splitParentIds.add(parent.id);
              }
            }
          }

          // Giữ lại đơn cha nếu chưa có đơn con.
          final visibleLegacyOrders =
              legacyOrders.where((order) => !splitParentIds.contains(order.id)).toList();

          final allOrders = <OrderModel>[
            ...rootOrders,
            ...shopOrders,
            ...visibleLegacyOrders,
          ];

          // Sắp xếp mới nhất trước.
          allOrders.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
          );

          controller.add(allOrders);
        } catch (e, stackTrace) {
          controller.addError(e, stackTrace);
        }
      }

      // Đọc các collection có tên Orders.
      subscriptions.add(
        _db.collectionGroup('Orders').snapshots().listen(
          (snapshot) {
            ordersSnapshot = snapshot;
            emitOrders();
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(error, stackTrace);
          },
        ),
      );

      // Đọc đơn hàng đã tách theo Shop.
      subscriptions.add(
        _db.collection('ShopOrders').snapshots().listen(
          (snapshot) {
            shopOrdersSnapshot = snapshot;
            emitOrders();
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(error, stackTrace);
          },
        ),
      );

      controller.onCancel = () async {
        await Future.wait(
          subscriptions.map((subscription) => subscription.cancel()),
        );
      };
    });
  }

  /// Lấy tất cả đơn hàng của một user.
  ///
  /// Bao gồm:
  /// 1. Orders/{orderId}: Đơn hàng COD đã tách theo Shop.
  /// 2. ShopOrders/{orderId}: Đơn hàng đã tách theo Shop.
  /// 3. Users/{userId}/Orders/{orderId}: Đơn hàng cũ.
  ///
  /// Loại bỏ đơn hàng cha nếu đã được tách thành đơn con.
  Stream<List<OrderModel>> getOrdersByUser(String userId) {
    return Stream<List<OrderModel>>.multi((controller) {
      QuerySnapshot<Map<String, dynamic>>? rootOrdersSnapshot;
      QuerySnapshot<Map<String, dynamic>>? shopOrdersSnapshot;
      QuerySnapshot<Map<String, dynamic>>? legacyOrdersSnapshot;

      final subscriptions = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];

      void emitOrders() {
        if (rootOrdersSnapshot == null ||
            shopOrdersSnapshot == null ||
            legacyOrdersSnapshot == null) {
          return;
        }

        try {
          // 1. Đơn hàng trong collection Orders.
          final rootOrders =
              rootOrdersSnapshot!.docs.map((doc) => OrderModel.fromDocument(doc)).toList();

          // 2. Đơn hàng trong collection ShopOrders.
          final shopOrders =
              shopOrdersSnapshot!.docs.map((doc) => OrderModel.fromDocument(doc)).toList();

          // 3. Đơn hàng cũ trong Users/{userId}/Orders.
          final legacyOrders =
              legacyOrdersSnapshot!.docs.map((doc) => OrderModel.fromDocument(doc)).toList();

          // Xác định các đơn hàng cha đã được tách thành đơn con.
          final splitParentIds = <String>{};

          for (final doc in shopOrdersSnapshot!.docs) {
            final data = doc.data();

            final parentOrderId = data['parentOrderId']?.toString().trim() ?? '';

            if (parentOrderId.isNotEmpty) {
              splitParentIds.add(parentOrderId);
            }

            // Hỗ trợ quy ước ID: parentOrderId_shopId.
            for (final parent in legacyOrders) {
              if (doc.id.startsWith('${parent.id}_')) {
                splitParentIds.add(parent.id);
              }
            }
          }

          // Loại bỏ đơn hàng cha nếu đã có đơn con.
          final visibleLegacyOrders =
              legacyOrders.where((order) => !splitParentIds.contains(order.id)).toList();

          // Kết hợp tất cả đơn hàng.
          final allOrders = <OrderModel>[
            ...rootOrders,
            ...shopOrders,
            ...visibleLegacyOrders,
          ];

          // Sắp xếp theo thời gian mới nhất.
          allOrders.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
          );

          controller.add(allOrders);
        } catch (e, stackTrace) {
          controller.addError(e, stackTrace);
        }
      }

      // Luồng 1: Đơn hàng trong collection Orders.
      subscriptions.add(
        _db.collection('Orders').where('userId', isEqualTo: userId).snapshots().listen(
          (snapshot) {
            rootOrdersSnapshot = snapshot;
            emitOrders();
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(error, stackTrace);
          },
        ),
      );

      // Luồng 2: Đơn hàng trong collection ShopOrders.
      subscriptions.add(
        _db.collection('ShopOrders').where('userId', isEqualTo: userId).snapshots().listen(
          (snapshot) {
            shopOrdersSnapshot = snapshot;
            emitOrders();
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(error, stackTrace);
          },
        ),
      );

      // Luồng 3: Đọc trực tiếp subcollection của user.
      // Không yêu cầu document phải có trường userId.
      subscriptions.add(
        _db.collection('Users').doc(userId).collection('Orders').snapshots().listen(
          (snapshot) {
            legacyOrdersSnapshot = snapshot;
            emitOrders();
          },
          onError: (Object error, StackTrace stackTrace) {
            controller.addError(error, stackTrace);
          },
        ),
      );

      // Hủy tất cả subscription khi không còn người nghe.
      controller.onCancel = () async {
        await Future.wait(
          subscriptions.map((subscription) => subscription.cancel()),
        );
      };
    });
  }

  /// Chỉ đọc thông tin khách hàng.
  Future<Map<String, dynamic>?> getUserInfo(String userId) async {
    final doc = await _db.collection('Users').doc(userId).get();

    return doc.data();
  }
}
