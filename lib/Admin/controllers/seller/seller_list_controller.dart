import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_application_model.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_model.dart';
import 'package:kc_admin_panel/data/seller/seller_list_repository.dart';

class SellerListController extends ChangeNotifier {
  final SellerListRepository _repository = SellerListRepository();

  String searchQuery = '';

  Stream<List<SellerModel>> getActiveSellers() {
    return _repository.getActiveSellers();
  }

  // Lấy hồ sơ đăng ký từ applicationId.
  Future<SellerApplicationModel?> getApplicationById(
    String applicationId,
  ) {
    return _repository.getApplicationById(applicationId);
  }

  // Tìm kiếm Shop.
  List<SellerModel> filterSellers(List<SellerModel> sellers) {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return sellers;

    return sellers.where((seller) {
      return seller.name.toLowerCase().contains(query) ||
          seller.contactEmail.toLowerCase().contains(query) ||
          seller.contactPhone.toLowerCase().contains(query) ||
          seller.ownerId.toLowerCase().contains(query);
    }).toList();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }
}
