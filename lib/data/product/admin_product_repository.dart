import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';

class AdminProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _products => _firestore.collection('Products');

  CollectionReference<Map<String, dynamic>> get _shops => _firestore.collection('Shops');

  /// Lắng nghe sản phẩm theo trạng thái.
  ///
  /// Truyền null nếu muốn lấy tất cả sản phẩm.
  Stream<List<AdminProductModel>> watchProducts({
    String? status,
  }) {
    Query<Map<String, dynamic>> query = _products;

    if (status != null && status.isNotEmpty) {
      query = query.where('approvalStatus', isEqualTo: status);
    }

    final shopCache = <String, Map<String, dynamic>>{};

    return query.snapshots().asyncMap((snapshot) async {
      final shopIds = snapshot.docs
          .map((doc) => doc.data()['shopId']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();

      // Chỉ truy vấn mỗi Shop một lần trong mỗi lần cập nhật snapshot.
      await Future.wait(
        shopIds.map((shopId) async {
          try {
            final shopSnapshot = await _shops.doc(shopId).get();

            shopCache[shopId] = shopSnapshot.data() ?? {};
          } catch (_) {
            shopCache[shopId] = {};
          }
        }),
      );

      final products = snapshot.docs.map((doc) {
        final data = doc.data();
        final shopId = data['shopId']?.toString() ?? '';

        return AdminProductModel.fromMap(
          data,
          doc.id,
          shopData: shopCache[shopId],
        );
      }).toList();

      products.sort((a, b) {
        final dateA = a.createdAt;
        final dateB = b.createdAt;

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });

      return products;
    });
  }

  /// Lấy chi tiết một sản phẩm.
  Future<AdminProductModel?> getProductById(String productId) async {
    final snapshot = await _products.doc(productId).get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    final data = snapshot.data()!;
    final shopId = data['shopId']?.toString() ?? '';

    Map<String, dynamic> shopData = {};

    if (shopId.isNotEmpty) {
      final shopSnapshot = await _shops.doc(shopId).get();
      shopData = shopSnapshot.data() ?? {};
    }

    return AdminProductModel.fromMap(
      data,
      snapshot.id,
      shopData: shopData,
    );
  }

  /// Phê duyệt sản phẩm.
  Future<void> approveProduct(String productId) async {
    await _products.doc(productId).update({
      'approvalStatus': 'APPROVED',
      'rejectionReason': '',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Từ chối sản phẩm.
  Future<void> rejectProduct(
    String productId, {
    required String reason,
  }) async {
    final normalizedReason = reason.trim();

    if (normalizedReason.isEmpty) {
      throw Exception('Vui lòng nhập lý do từ chối sản phẩm.');
    }

    await _products.doc(productId).update({
      'approvalStatus': 'REJECTED',
      'rejectionReason': normalizedReason,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteProduct(String productId) async {
    if (productId.trim().isEmpty) {
      throw ArgumentError('Product ID không được để trống.');
    }

    await _products.doc(productId).delete();
  }
}
