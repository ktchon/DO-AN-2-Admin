
import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/data/product/admin_product_repository.dart';

class ProductController extends ChangeNotifier {
  final AdminProductRepository _repository = AdminProductRepository();

  String _searchQuery = '';

  String get searchQuery => _searchQuery;

  Stream<List<AdminProductModel>>? _productsStream;

  /// Chỉ tạo một stream để tránh đăng ký lại listener
  /// mỗi lần giao diện rebuild.
  Stream<List<AdminProductModel>> getProducts() {
    return _productsStream ??= _repository.watchProducts();
  }

  /// Tìm kiếm theo tên sản phẩm, SKU, Shop và ID.
  void setSearchQuery(String value) {
    final query = value.trim().toLowerCase();

    if (_searchQuery == query) return;

    _searchQuery = query;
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
          product.id.toLowerCase().contains(_searchQuery) ||
          product.brandName.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  /// Xem chi tiết sản phẩm mới nhất.
  Future<AdminProductModel?> getProductById(String productId) {
    return _repository.getProductById(productId);
  }

  /// Admin chỉ được phép xóa sản phẩm.
  Future<void> deleteProduct(String productId) async {
    await _repository.deleteProduct(productId);
  }
}
