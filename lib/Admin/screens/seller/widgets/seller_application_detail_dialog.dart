import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_application_model.dart';

class SellerApplicationDetailDialog extends StatelessWidget {
  final SellerApplicationModel application;
  final bool readOnly;

  const SellerApplicationDetailDialog({
    super.key,
    required this.application,
    this.readOnly = false,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chưa có dữ liệu';

    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          SelectableText(
            value.isNotEmpty ? value : 'Chưa cung cấp',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    if (application.categories.isEmpty) {
      return const Text(
        'Chưa đăng ký danh mục',
        style: TextStyle(color: Colors.grey),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: application.categories.map((category) {
        final name = category['categoryName']?.toString() ?? 'Không xác định';
        final id = category['categoryId']?.toString() ?? '';

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.shade100),
          ),
          child: Text(
            id.isNotEmpty ? '$name ($id)' : name,
            style: TextStyle(
              color: Colors.green.shade800,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 650,
          maxHeight: 750,
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(22),
              child: Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.store_outlined,
                      color: Colors.green.shade700,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          readOnly ? 'Thông tin người bán' : 'Chi tiết hồ sơ người bán',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          application.shopName,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'THÔNG TIN CỬA HÀNG',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfo('Tên cửa hàng', application.shopName),
                    _buildInfo('Mô tả', application.description),
                    const Divider(height: 25),
                    const Text(
                      'THÔNG TIN LIÊN HỆ',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfo('User ID', application.userId),
                    _buildInfo('Email', application.contactEmail),
                    _buildInfo('Số điện thoại', application.contactPhone),
                    const Divider(height: 25),
                    const Text(
                      'DANH MỤC ĐĂNG KÝ',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildCategoryList(),
                    const SizedBox(height: 14),
                    _buildInfo(
                      'Category IDs',
                      application.categoryIds.join(', '),
                    ),
                    const Divider(height: 25),
                    const Text(
                      'THÔNG TIN XÉT DUYỆT',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfo('Document ID', application.id),
                    _buildInfo('Trạng thái', application.status),
                    _buildInfo(
                      'Lý do từ chối',
                      application.rejectionReason ?? '',
                    ),
                    _buildInfo(
                      'Ngày đăng ký',
                      _formatDate(application.createdAt),
                    ),
                    _buildInfo(
                      'Ngày cập nhật',
                      _formatDate(application.updatedAt),
                    ),
                    _buildInfo(
                      'Ngày xét duyệt',
                      _formatDate(application.reviewedAt),
                    ),
                    _buildInfo(
                      'Người xét duyệt',
                      application.reviewedBy ?? '',
                    ),
                    _buildInfo(
                      'Đã xem chào mừng',
                      application.sellerWelcomeSeen ? 'Có' : 'Chưa',
                    ),
                  ],
                ),
              ),
            ),

            // Actions
            const Divider(height: 1),

            Padding(
              padding: const EdgeInsets.all(18),
              child: readOnly
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        label: const Text('Đóng'),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context, 'reject'),
                          icon: const Icon(
                            Icons.close,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'Từ chối',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context, 'approve'),
                          icon: const Icon(
                            Icons.check,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Phê duyệt',
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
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
