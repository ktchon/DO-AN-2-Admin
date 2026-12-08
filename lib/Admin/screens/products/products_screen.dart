import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/controllers/product/admin_product_controller.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/Admin/screens/admin_sidebar.dart';
import 'package:kc_admin_panel/Admin/screens/products/widgets/app_network_image.dart';
import 'package:kc_admin_panel/Admin/screens/sidebar/admin_header.dart';
import 'package:kc_admin_panel/Admin/screens/products/widgets/product_view_dialog.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final AdminProductController controller;

  @override
  void initState() {
    super.initState();
    controller = AdminProductController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          const AdminSidebar(currentRoute: '/admin/products'),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AdminHeader(),
                const Padding(
                  padding: EdgeInsets.only(left: 30),
                  child: Text(
                    'Dashboard / Products',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                Expanded(
                    child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Sản phẩm',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(
                            width: 300,
                            child: TextField(
                              onChanged: controller.setSearchQuery,
                              decoration: InputDecoration(
                                hintText: 'Tìm kiếm sản phẩm...',
                                prefixIcon: const Icon(Icons.search),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: AnimatedBuilder(
                          animation: controller,
                          builder: (context, _) {
                            return StreamBuilder<List<AdminProductModel>>(
                              stream: controller.getProducts(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (snapshot.hasError) {
                                  return Center(
                                    child: Text(
                                      'Không thể tải sản phẩm: ${snapshot.error}',
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  );
                                }

                                final products = controller.filterProducts(
                                  snapshot.data ?? [],
                                );

                                if (products.isEmpty) {
                                  return Center(
                                    child: Text(
                                      snapshot.data?.isEmpty ?? true
                                          ? 'Chưa có sản phẩm nào.'
                                          : 'Không tìm thấy sản phẩm phù hợp.',
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  );
                                }

                                return _buildProductTable(products);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ))
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductTable(List<AdminProductModel> products) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth,
                ),
                child: SingleChildScrollView(
                  child: DataTable(
                    headingRowHeight: 56,
                    dataRowMinHeight: 76,
                    dataRowMaxHeight: 90,
                    horizontalMargin: 20,
                    columnSpacing: 28,
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFF8F9FA),
                    ),
                    dataRowColor: WidgetStateProperty.resolveWith<Color?>((states) {
                      if (states.contains(WidgetState.hovered)) {
                        return const Color(0xFFF5F7FA);
                      }
                      return Colors.white;
                    }),
                    border: const TableBorder(
                      horizontalInside: BorderSide(
                        color: Color(0xFFEDEDED),
                        width: 1,
                      ),
                    ),

                    // Không sử dụng onSelectChanged ở DataRow.
                    // Nhờ đó DataTable không tạo checkbox chọn dòng.
                    columns: const [
                      DataColumn(
                        label: Text(
                          'Sản phẩm',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Cửa hàng',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Tồn kho',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Đã bán',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Thương hiệu',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Giá',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Phê duyệt',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Hoạt động',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Ngày tạo',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Thao tác',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],

                    rows: products.map((product) {
                      return DataRow(
                        cells: [
                          DataCell(_buildProductCell(product)),
                          DataCell(
                            SizedBox(
                              width: 140,
                              child: Text(
                                product.shopName.isEmpty ? 'Chưa xác định' : product.shopName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataCell(Text('${product.stock}')),
                          DataCell(Text('${product.sold}')),
                          DataCell(
                            Text(
                              product.brandName.isEmpty ? 'N/A' : product.brandName,
                            ),
                          ),
                          DataCell(_buildPriceCell(product)),
                          DataCell(
                            _buildStatusBadge(
                              product.statusLabel,
                              product.isApproved
                                  ? Colors.green
                                  : product.isRejected
                                      ? Colors.red
                                      : Colors.orange,
                            ),
                          ),
                          DataCell(
                            _buildStatusBadge(
                              product.activityLabel,
                              product.isActive ? Colors.green : Colors.red,
                            ),
                          ),
                          DataCell(Text(_formatDate(product.createdAt))),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Xem chi tiết',
                                  icon: const Icon(
                                    Icons.visibility_outlined,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _showProductDetail(product),
                                ),
                                IconButton(
                                  tooltip: 'Xóa sản phẩm',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _confirmDelete(product),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductCell(AdminProductModel product) {
    final imageUrl = product.displayImage;

    return SizedBox(
      width: 240,
      child: Row(
        children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 58,
                height: 58,
                child: imageUrl.isEmpty
                    ? _imagePlaceholder()
                    : AppNetworkImage(url: imageUrl, width: 58, height: 58),
              )),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              product.title.isEmpty ? 'Sản phẩm chưa có tên' : product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey.shade400,
        size: 25,
      ),
    );
  }

  Widget _buildPriceCell(AdminProductModel product) {
    final currentPrice = product.salePrice > 0 ? product.salePrice : product.price;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatPrice(currentPrice),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.green,
          ),
        ),
        if (product.salePrice > 0 && product.salePrice < product.price)
          Text(
            _formatPrice(product.price),
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }

  Widget _buildStatusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Future<void> _showProductDetail(
    AdminProductModel product,
  ) async {
    try {
      final latestProduct = await controller.getProductById(product.id);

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
        builder: (_) => ProductViewDialog(
          product: latestProduct,
        ),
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

  Future<void> _confirmDelete(AdminProductModel product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Xóa sản phẩm?'),
        content: Text(
          'Bạn có chắc chắn muốn xóa "${product.title}" không? '
          'Thao tác này sẽ xóa dữ liệu sản phẩm khỏi Firestore.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Xóa sản phẩm',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await controller.deleteProduct(product.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa sản phẩm thành công.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể xóa sản phẩm: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatPrice(double value) {
    return '${value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        )} đ';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}
