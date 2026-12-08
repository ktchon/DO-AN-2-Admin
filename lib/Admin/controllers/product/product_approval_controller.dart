import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/data/product/admin_product_repository.dart';

class ProductApprovalController extends ChangeNotifier {
  final AdminProductRepository _repository = AdminProductRepository();

  String _selectedStatus = 'PENDING';
  String _searchQuery = '';

  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;

  final Map<String, Stream<List<AdminProductModel>>> _streamCache = {};

  Stream<List<AdminProductModel>> get productsStream {
    return _streamCache.putIfAbsent(
      _selectedStatus,
      () => _repository.watchProducts(status: _selectedStatus),
    );
  }

  void setStatus(String status) {
    if (_selectedStatus == status) return;

    _selectedStatus = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  List<AdminProductModel> filterProducts(
    List<AdminProductModel> products,
  ) {
    if (_searchQuery.isEmpty) return products;

    return products.where((product) {
      return product.title.toLowerCase().contains(_searchQuery) ||
          product.searchName.toLowerCase().contains(_searchQuery) ||
          product.sku.toLowerCase().contains(_searchQuery) ||
          product.shopName.toLowerCase().contains(_searchQuery) ||
          product.id.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  Future<void> approveProduct(String productId) {
    return _repository.approveProduct(productId);
  }

  Future<void> rejectProduct(
    String productId, {
    required String reason,
  }) {
    return _repository.rejectProduct(
      productId,
      reason: reason,
    );
  }

  Future<AdminProductModel?> getProductById(String productId) {
    return _repository.getProductById(productId);
  }
}
