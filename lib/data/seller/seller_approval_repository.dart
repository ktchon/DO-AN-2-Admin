import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_application_model.dart';

class SellerApprovalRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('SellerApplications');

  // Lắng nghe danh sách hồ sơ đang chờ phê duyệt
  Stream<List<SellerApplicationModel>> getPendingApplications() {
    return _collection
        .where('status', isEqualTo: SellerApplicationStatus.pending)
        .snapshots()
        .map((snapshot) {
      final applications = snapshot.docs.map((doc) {
        return SellerApplicationModel.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();

      // Sắp xếp hồ sơ mới nhất lên đầu
      applications.sort((a, b) {
        final dateA = a.createdAt;
        final dateB = b.createdAt;

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });

      return applications;
    });
  }

  // Lấy chi tiết một hồ sơ
  Future<SellerApplicationModel?> getApplicationById(
    String applicationId,
  ) async {
    final doc = await _collection.doc(applicationId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return SellerApplicationModel.fromMap(
      doc.data()!,
      doc.id,
    );
  }

  // Phê duyệt người bán
  Future<void> approveApplication({
    required String applicationId,
    required String adminUid,
  }) async {
    await _collection.doc(applicationId).update({
      'status': SellerApplicationStatus.approved,
      'rejectionReason': null,
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewedBy': adminUid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Từ chối hồ sơ người bán
  Future<void> rejectApplication({
    required String applicationId,
    required String adminUid,
    required String reason,
  }) async {
    await _collection.doc(applicationId).update({
      'status': SellerApplicationStatus.rejected,
      'rejectionReason': reason.trim(),
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewedBy': adminUid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
