import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/Admin/screens/products/widgets/app_network_image.dart';
import 'package:kc_admin_panel/utils/constants/colors.dart';

class ProductDetailDialog extends StatefulWidget {
  final AdminProductModel product;
  final Future<void> Function() onApprove;
  final Future<void> Function(String reason) onReject;

  const ProductDetailDialog({
    super.key,
    required this.product,
    required this.onApprove,
    required this.onReject,
  });

  @override
  State<ProductDetailDialog> createState() => _ProductDetailDialogState();
}

class _ProductDetailDialogState extends State<ProductDetailDialog> {
  final TextEditingController _reasonController = TextEditingController();

  bool _isProcessing = false;

  AdminProductModel get product => widget.product;

  bool get _isVariable => product.productType.toLowerCase().contains('variable');

  @override
  void initState() {
    super.initState();
    _reasonController.text = product.rejectionReason;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    setState(() => _isProcessing = true);

    try {
      await widget.onApprove();

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showError('Không thể phê duyệt sản phẩm: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _reject() async {
    final reason = _reasonController.text.trim();

    if (reason.isEmpty) {
      _showError('Vui lòng nhập lý do từ chối sản phẩm.');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      await widget.onReject(reason);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showError('Không thể từ chối sản phẩm: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  String _formatPrice(num value) {
    return value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Chưa có thông tin' : value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageItem(String url, {double size = 100}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: size,
        height: size,
        child: url.isEmpty
            ? Container(
                color: Colors.grey.shade100,
                child: const Icon(Icons.image_not_supported_outlined),
              )
            : AppNetworkImage(
                url: url,
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
      ),
    );
  }

  Widget _buildImages() {
    final urls = <String>{
      if (product.thumbnail.isNotEmpty) product.thumbnail,
      ...product.images.where((url) => url.isNotEmpty),
    }.toList();

    if (urls.isEmpty) {
      return _imageItem('');
    }

    return SizedBox(
      height: 105,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, index) => _imageItem(urls[index]),
      ),
    );
  }

  Widget _buildAttributes() {
    if (product.productAttributes.isEmpty) {
      return const Text(
        'Không có thuộc tính sản phẩm.',
        style: TextStyle(color: Colors.grey, fontSize: 13),
      );
    }

    return Column(
      children: product.productAttributes.map((attribute) {
        final name = attribute['Name']?.toString() ?? '';
        final values = attribute['Values'];

        final valueText = values is List ? values.map((e) => e.toString()).join(', ') : '';

        return _infoRow(name, valueText);
      }).toList(),
    );
  }

  Widget _buildVariations() {
    if (product.productVariations.isEmpty) {
      return const Text(
        'Không có phiên bản sản phẩm.',
        style: TextStyle(color: Colors.grey, fontSize: 13),
      );
    }

    return Column(
      children: product.productVariations.map((variation) {
        final attributeValues = variation['AttributeValues'];
        final attributes = attributeValues is Map
            ? Map<String, dynamic>.from(attributeValues)
            : <String, dynamic>{};

        final name = attributes.entries.map((entry) => '${entry.key}: ${entry.value}').join(' | ');

        final image = variation['Image']?.toString() ?? '';
        final sku = variation['SKU']?.toString() ?? '';
        final price = variation['Price'] is num ? (variation['Price'] as num).toDouble() : 0.0;
        final salePrice =
            variation['SalePrice'] is num ? (variation['SalePrice'] as num).toDouble() : 0.0;
        final stock = variation['Stock']?.toString() ?? '0';
        final sold = variation['Sold']?.toString() ?? '0';

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _imageItem(image, size: 65),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Phiên bản sản phẩm' : name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _infoRow('SKU', sku),
                    _infoRow('Giá', '${_formatPrice(price)} đ'),
                    if (salePrice > 0)
                      _infoRow(
                        'Giá khuyến mãi',
                        '${_formatPrice(salePrice)} đ',
                      ),
                    _infoRow('Tồn kho', stock),
                    _infoRow('Đã bán', sold),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: TColors.primaryBackground,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 20,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 760,
          maxHeight: 850,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 12, 14),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Chi tiết và kiểm duyệt sản phẩm',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isProcessing ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImages(),
                    _sectionTitle('Thông tin sản phẩm'),
                    _infoRow('Tên sản phẩm', product.title),
                    _infoRow('Mã sản phẩm', product.id),
                    _infoRow('SKU', product.sku),
                    _infoRow('Danh mục', product.categoryId),
                    _infoRow('Thương hiệu', product.brandName),
                    _infoRow(
                      'Loại sản phẩm',
                      _isVariable ? 'Sản phẩm có biến thể' : 'Sản phẩm thường',
                    ),
                    _infoRow('Giá', '${_formatPrice(product.price)} đ'),
                    _infoRow(
                      'Giá khuyến mãi',
                      product.salePrice > 0
                          ? '${_formatPrice(product.salePrice)} đ'
                          : 'Không áp dụng',
                    ),
                    _infoRow('Tồn kho', '${product.stock}'),
                    _infoRow('Đã bán', '${product.sold}'),
                    _infoRow(
                      'Đang kinh doanh',
                      product.isActive ? 'Có' : 'Không',
                    ),
                    _sectionTitle('Thông tin cửa hàng'),
                    _infoRow('Tên cửa hàng', product.shopName),
                    _infoRow('Mã cửa hàng', product.shopId),
                    _infoRow('Email', product.shopEmail),
                    _infoRow('Số điện thoại', product.shopPhone),
                    _sectionTitle('Thuộc tính sản phẩm'),
                    _buildAttributes(),
                    if (_isVariable) ...[
                      _sectionTitle('Danh sách phiên bản'),
                      _buildVariations(),
                    ],
                    _sectionTitle('Trạng thái kiểm duyệt'),
                    _infoRow('Trạng thái', product.statusLabel),
                    if (product.rejectionReason.isNotEmpty)
                      _infoRow('Lý do từ chối', product.rejectionReason),
                    _sectionTitle('Lý do từ chối (nếu có)'),
                    TextField(
                      controller: _reasonController,
                      enabled: !_isProcessing,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Nhập lý do nếu từ chối sản phẩm...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton(
                    onPressed: _isProcessing ? null : () => Navigator.pop(context),
                    child: const Text('Đóng'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isProcessing ? null : _reject,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Từ chối'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isProcessing ? null : _approve,
                    icon: _isProcessing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check, size: 18),
                    label: const Text('Phê duyệt'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
