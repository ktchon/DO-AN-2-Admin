import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/Admin/screens/products/widgets/app_network_image.dart';

class ProductViewDialog extends StatelessWidget {
  final AdminProductModel product;

  const ProductViewDialog({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final images = <String>{
      if (product.displayImage.isNotEmpty) product.displayImage,
      ...product.images.where((image) => image.trim().isNotEmpty),
      ...product.productVariations
          .map((variation) => variation['Image']?.toString() ?? '')
          .where((image) => image.trim().isNotEmpty),
    }.toList();

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 850,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(
                      'Hình ảnh sản phẩm',
                      _buildImages(images),
                    ),
                    _buildSection(
                      'Thông tin cơ bản',
                      _buildBasicInformation(),
                    ),
                    _buildSection(
                      'Thông tin giá và kho hàng',
                      _buildInventoryInformation(),
                    ),
                    _buildSection(
                      'Thông tin cửa hàng',
                      _buildShopInformation(),
                    ),
                    _buildSection(
                      'Trạng thái sản phẩm',
                      _buildStatusInformation(),
                    ),
                    if (product.productAttributes.isNotEmpty)
                      _buildSection(
                        'Thuộc tính sản phẩm',
                        _buildAttributes(),
                      ),
                    if (product.productVariations.isNotEmpty)
                      _buildSection(
                        'Biến thể sản phẩm',
                        _buildVariations(),
                      ),
                    if (product.rejectionReason.isNotEmpty)
                      _buildSection(
                        'Lý do từ chối',
                        Text(
                          product.rejectionReason,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Đóng'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 16, 18),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Chi tiết sản phẩm',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildImages(List<String> images) {
    if (images.isEmpty) {
      return _emptyText('Sản phẩm chưa có hình ảnh.');
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: images.map((url) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AppNetworkImage(
            width: 115,
            height: 115,
            fit: BoxFit.cover,
            url: url,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBasicInformation() {
    return Column(
      children: [
        _info('Tên sản phẩm', product.title),
        _info('Product ID', product.id),
        _info('SKU', product.sku),
        _info('Danh mục ID', product.categoryId),
        _info('Thương hiệu', product.brandName),
        _info('Loại sản phẩm', product.productType),
        _info(
          'Mô tả',
          product.description.isEmpty ? 'Chưa có mô tả' : product.description,
        ),
      ],
    );
  }

  Widget _buildInventoryInformation() {
    return Column(
      children: [
        _info('Giá gốc', _formatPrice(product.price)),
        _info(
          'Giá khuyến mãi',
          product.salePrice > 0 ? _formatPrice(product.salePrice) : 'Không áp dụng',
        ),
        _info('Tồn kho', '${product.stock}'),
        _info('Đã bán', '${product.sold}'),
        _info(
          'Sản phẩm nổi bật',
          product.isFeatured ? 'Có' : 'Không',
        ),
      ],
    );
  }

  Widget _buildShopInformation() {
    return Column(
      children: [
        _info('Shop ID', product.shopId),
        _info('Tên cửa hàng', product.shopName),
        _info('Email cửa hàng', product.shopEmail),
        _info('Số điện thoại', product.shopPhone),
      ],
    );
  }

  Widget _buildStatusInformation() {
    return Column(
      children: [
        _info(
          'Trạng thái phê duyệt',
          product.statusLabel,
          valueColor: product.isApproved
              ? Colors.green
              : product.isRejected
                  ? Colors.red
                  : Colors.orange,
        ),
        _info(
          'Trạng thái hoạt động',
          product.activityLabel,
          valueColor: product.isActive ? Colors.green : Colors.red,
        ),
        _info(
          'Ngày tạo',
          _formatDate(product.createdAt),
        ),
        _info(
          'Cập nhật lần cuối',
          _formatDate(product.updatedAt),
        ),
      ],
    );
  }

  Widget _buildAttributes() {
    return Column(
      children: product.productAttributes.map((attribute) {
        final name = attribute['Name']?.toString() ?? '';
        final values = attribute['Values'];

        final valueText = values is List ? values.map((value) => value.toString()).join(', ') : '';

        return _info(name, valueText);
      }).toList(),
    );
  }

  Widget _buildVariations() {
    return Column(
      children: product.productVariations.map((variation) {
        final attributes = variation['AttributeValues'];
        final attributeText = attributes is Map
            ? attributes.entries.map((entry) => '${entry.key}: ${entry.value}').join(', ')
            : '';

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Biến thể ${variation['Id'] ?? ''}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _info('Thuộc tính', attributeText),
              _info('SKU', '${variation['SKU'] ?? ''}'),
              _info('Giá', _formatPrice(_toDouble(variation['Price']))),
              _info(
                'Giá khuyến mãi',
                _toDouble(variation['SalePrice']) > 0
                    ? _formatPrice(_toDouble(variation['SalePrice']))
                    : 'Không áp dụng',
              ),
              _info('Tồn kho', '${variation['Stock'] ?? 0}'),
              _info('Đã bán', '${variation['Sold'] ?? 0}'),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _info(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 175,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Chưa có thông tin' : value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyText(String value) {
    return Text(
      value,
      style: TextStyle(color: Colors.grey.shade600),
    );
  }

  String _formatPrice(double value) {
    return '${value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        )} đ';
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chưa có thông tin';

    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');

    return '$d/$m/${date.year}';
  }
}
