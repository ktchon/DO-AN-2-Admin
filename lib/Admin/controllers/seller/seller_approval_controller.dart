import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_application_model.dart';
import 'package:kc_admin_panel/data/seller/seller_approval_repository.dart';

class SellerApprovalController extends ChangeNotifier {
  final SellerApprovalRepository _repository = SellerApprovalRepository();

  String searchQuery = '';

  bool isProcessing = false;
  String? processingApplicationId;

  String? errorMessage;
  String? successMessage;

  // Stream danh sách hồ sơ chờ duyệt
  Stream<List<SellerApplicationModel>> getPendingApplications() {
    return _repository.getPendingApplications();
  }

  // Lọc danh sách theo tên shop, email, số điện thoại
  List<SellerApplicationModel> filterApplications(
    List<SellerApplicationModel> applications,
  ) {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return applications;

    return applications.where((application) {
      return application.shopName.toLowerCase().contains(query) ||
          application.contactEmail.toLowerCase().contains(query) ||
          application.contactPhone.toLowerCase().contains(query);
    }).toList();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  // Lấy UID Admin hiện tại từ Firebase Authentication
  String _getAdminUid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null || uid.isEmpty) {
      throw Exception(
        'Không tìm thấy tài khoản Admin đang đăng nhập.',
      );
    }

    return uid;
  }

  // Phê duyệt hồ sơ
  Future<void> approveApplication(
    String applicationId,
  ) async {
    if (isProcessing) return;

    try {
      isProcessing = true;
      processingApplicationId = applicationId;
      errorMessage = null;
      successMessage = null;
      notifyListeners();

      await _repository.approveApplication(
        applicationId: applicationId,
        adminUid: _getAdminUid(),
      );

      successMessage = 'Đã phê duyệt hồ sơ người bán thành công.';
    } catch (e) {
      errorMessage = 'Không thể phê duyệt hồ sơ: $e';
      rethrow;
    } finally {
      isProcessing = false;
      processingApplicationId = null;
      notifyListeners();
    }
  }

  // Từ chối hồ sơ
  Future<void> rejectApplication({
    required String applicationId,
    required String reason,
  }) async {
    if (isProcessing) return;

    if (reason.trim().isEmpty) {
      throw Exception('Vui lòng nhập lý do từ chối.');
    }

    try {
      isProcessing = true;
      processingApplicationId = applicationId;
      errorMessage = null;
      successMessage = null;
      notifyListeners();

      await _repository.rejectApplication(
        applicationId: applicationId,
        adminUid: _getAdminUid(),
        reason: reason,
      );

      successMessage = 'Đã từ chối hồ sơ người bán.';
    } catch (e) {
      errorMessage = 'Không thể từ chối hồ sơ: $e';
      rethrow;
    } finally {
      isProcessing = false;
      processingApplicationId = null;
      notifyListeners();
    }
  }
}
