import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_model.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_application_model.dart';

class SellerListRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _shopsCollection => _firestore.collection('Shops');

  CollectionReference<Map<String, dynamic>> get _applicationsCollection =>
      _firestore.collection('SellerApplications');

  // Lắng nghe danh sách Shop đang hoạt động.
  Stream<List<SellerModel>> getActiveSellers() {
    return _shopsCollection
        .where('status', isEqualTo: 'ACTIVE')
        .snapshots()
        .asyncMap((snapshot) async {
      final sellers = await Future.wait(
        snapshot.docs.map((doc) async {
          final followerSnapshot =
              await _shopsCollection.doc(doc.id).collection('Followers').count().get();

          return SellerModel.fromMap(
            doc.data(),
            doc.id,
            followerCount: followerSnapshot.count ?? 0,
          );
        }),
      );

      // Shop mới nhất lên đầu.
      sellers.sort((a, b) {
        if (a.createdAt == null && b.createdAt == null) return 0;
        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;

        return b.createdAt!.compareTo(a.createdAt!);
      });

      return sellers;
    });
  }

  // Lấy hồ sơ đăng ký tương ứng với Shop.
  Future<SellerApplicationModel?> getApplicationById(
    String applicationId,
  ) async {
    if (applicationId.isEmpty) return null;

    final doc = await _applicationsCollection.doc(applicationId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return SellerApplicationModel.fromMap(
      doc.data()!,
      doc.id,
    );
  }
}
