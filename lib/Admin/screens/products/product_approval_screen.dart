import 'package:flutter/material.dart';

import 'package:kc_admin_panel/Admin/controllers/product/product_approval_controller.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/Admin/screens/admin_sidebar.dart';
import 'package:kc_admin_panel/Admin/screens/products/widgets/product_approval_card.dart';
import 'package:kc_admin_panel/Admin/screens/products/widgets/product_detail_dialog.dart';
import 'package:kc_admin_panel/Admin/screens/sidebar/admin_header.dart';
import 'package:kc_admin_panel/routes/routes.dart';

class ProductApprovalScreen extends StatefulWidget {
  const ProductApprovalScreen({super.key});

  @override
  State<ProductApprovalScreen> createState() => _ProductApprovalScreenState();
}

class _ProductApprovalScreenState extends State<ProductApprovalScreen> {
  late final ProductApprovalController _controller;

  final List<Map<String, String>> _tabs = const [
    {
      'label': 'Chờ duyệt',
      'status': 'PENDING',
    },
    {
      'label': 'Đã duyệt',
      'status': 'APPROVED',
    },
    {
      'label': 'Từ chối',
      'status': 'REJECTED',
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = ProductApprovalController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openProductDetail(AdminProductModel product) async {
    try {
      // Lấy dữ liệu mới nhất trước khi mở dialog.
      final latestProduct = await _controller.getProductById(product.id);

      if (!mounted) return;

      if (latestProduct == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sản phẩm không còn tồn tại.'),
          ),
        );
        return;
      }

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return ProductDetailDialog(
            product: latestProduct,
            onApprove: () {
              return _controller.approveProduct(latestProduct.id);
            },
            onReject: (reason) {
              return _controller.rejectProduct(
                latestProduct.id,
                reason: reason,
              );
            },
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể tải chi tiết sản phẩm: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSearch() {
    return TextField(
      onChanged: _controller.setSearchQuery,
      decoration: InputDecoration(
        hintText: 'Tìm theo tên sản phẩm, SKU hoặc cửa hàng...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Colors.green,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _tabs.map((tab) {
        final selected = _controller.selectedStatus == tab['status'];

        return ChoiceChip(
          label: Text(tab['label']!),
          selected: selected,
          onSelected: (_) {
            _controller.setStatus(tab['status']!);
          },
          selectedColor: const Color(0xFFDCFCE7),
          backgroundColor: Colors.white,
          side: BorderSide(
            color: selected ? Colors.green : Colors.grey.shade300,
          ),
          labelStyle: TextStyle(
            color: selected ? Colors.green.shade800 : Colors.grey.shade700,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
          showCheckmark: false,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProductList(List<AdminProductModel> products) {
    final filteredProducts = _controller.filterProducts(products);

    if (filteredProducts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 65),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 55,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                products.isEmpty
                    ? 'Chưa có sản phẩm ở trạng thái này.'
                    : 'Không tìm thấy sản phẩm phù hợp.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        ...filteredProducts.map(
          (product) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProductApprovalCard(
              product: product,
              onTap: () => _openProductDetail(product),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AdminSidebar(
              currentRoute: AppRoutes.productApproval,
            ),
            Expanded(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Column(
                    children: [
                      const AdminHeader(),
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Phê duyệt sản phẩm',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Kiểm tra và quản lý trạng thái phê duyệt sản phẩm từ các cửa hàng.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildSearch(),
                            const SizedBox(height: 18),
                            _buildTabs(),
                            const SizedBox(height: 20),
                            StreamBuilder<List<AdminProductModel>>(
                              stream: _controller.productsStream,
                              builder: (context, snapshot) {
                                if (snapshot.hasError) {
                                  return Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(30),
                                      child: Text(
                                        'Không thể tải sản phẩm: ${snapshot.error}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(40),
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }

                                return _buildProductList(
                                  snapshot.data ?? [],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
