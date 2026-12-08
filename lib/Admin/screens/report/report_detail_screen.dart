import 'package:flutter/material.dart';

import 'package:kc_admin_panel/Admin/controllers/report/report_controller.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/Admin/models/report/report_model.dart';
import 'package:kc_admin_panel/Admin/models/report/review_model.dart';

class ReportDetailScreen extends StatefulWidget {
  final ReportModel report;

  const ReportDetailScreen({
    super.key,
    required this.report,
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  final ReportController controller = ReportController();

  late Future<ReviewModel> reviewFuture;

  @override
  void initState() {
    super.initState();
    reviewFuture = controller.getReviewById(widget.report.reviewId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF34C759),
        elevation: 1,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 20,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Report #${widget.report.id.substring(0, widget.report.id.length.clamp(0, 8))}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: FutureBuilder<ReviewModel>(
        future: reviewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text('Không tìm thấy bình luận'),
            );
          }

          final review = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(30),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CỘT TRÁI
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      _buildCard(
                        title: 'Thông tin Báo cáo',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoRow(
                              'Lý do báo cáo',
                              widget.report.reason,
                            ),
                            _infoRow(
                              'Ngày báo cáo',
                              _formatDate(widget.report.createdAt),
                            ),
                            _infoRow(
                              'Review ID',
                              widget.report.reviewId,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildCard(
                        title: 'Nội dung Bình luận',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.grey.shade200,
                                  backgroundImage: review.userAvatar.trim().isNotEmpty
                                      ? NetworkImage(
                                          review.userAvatar.trim(),
                                        )
                                      : null,
                                  child: review.userAvatar.trim().isEmpty
                                      ? const Icon(Icons.person)
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      review.userName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Đánh giá: ${review.rating} ★',
                                      style: const TextStyle(
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              review.comment,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                            if (review.images.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Text(
                                'Hình ảnh đính kèm:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 100,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: review.images.length,
                                  itemBuilder: (context, index) {
                                    final imageUrl = review.images[index].trim();

                                    if (imageUrl.isEmpty) {
                                      return _imagePlaceholder();
                                    }

                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          imageUrl,
                                          height: 100,
                                          width: 100,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 30),

                // CỘT PHẢI
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      _buildCard(
                        title: 'Sản phẩm',
                        child: FutureBuilder<AdminProductModel?>(
                          future: controller.getProductById(
                            review.productId,
                          ),
                          builder: (context, productSnapshot) {
                            if (productSnapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            if (productSnapshot.hasError ||
                                !productSnapshot.hasData ||
                                productSnapshot.data == null) {
                              return const Text(
                                'Không tìm thấy thông tin sản phẩm',
                              );
                            }

                            final product = productSnapshot.data!;

                            // Ưu tiên Thumbnail, nếu không có thì lấy ảnh đầu tiên.
                            final imageUrl = product.thumbnail.trim().isNotEmpty
                                ? product.thumbnail.trim()
                                : product.images
                                    .firstWhere(
                                      (url) => url.trim().isNotEmpty,
                                      orElse: () => '',
                                    )
                                    .trim();

                            // Mô tả được lấy từ rawData để không cần
                            // thay đổi cấu trúc AdminProductModel hiện tại.
                            final description = (product.rawData['Description'] ??
                                    product.rawData['description'] ??
                                    '')
                                .toString();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: imageUrl.isNotEmpty
                                        ? Image.network(
                                            imageUrl,
                                            height: 180,
                                            width: 180,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => _imagePlaceholder(
                                              size: 180,
                                            ),
                                          )
                                        : _imagePlaceholder(size: 180),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  product.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${product.price.toStringAsFixed(0)} vnđ',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _infoRow('Product ID', product.id),
                                _infoRow('Shop', product.shopName),
                                _infoRow('SKU', product.sku),
                                _infoRow('Brand', product.brandName),
                                _infoRow(
                                  'Category ID',
                                  product.categoryId,
                                ),
                                _infoRow(
                                  'Description',
                                  description.isNotEmpty ? description : 'Không có mô tả',
                                ),
                                if (review.variation != null && review.variation!.isNotEmpty)
                                  _infoRow(
                                    'Variation',
                                    review.variation!.entries
                                        .map(
                                          (entry) => '${entry.key}: ${entry.value}',
                                        )
                                        .join(' - '),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildCard(
                        title: 'Hành động',
                        child: Column(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _deleteReview(review.id),
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Xóa Bình luận này',
                                style: TextStyle(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                minimumSize: const Size(
                                  double.infinity,
                                  50,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close),
                              label: const Text('Quay lại'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(
                                  double.infinity,
                                  50,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return '—';

    final date = timestamp.toDate();

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _imagePlaceholder({double size = 100}) {
    return Container(
      height: size,
      width: size,
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported,
        color: Colors.grey,
        size: 40,
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required Widget child,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _deleteReview(String reviewId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Xóa bình luận?'),
        content: const Text(
          'Hành động này không thể hoàn tác. '
          'Bạn có chắc chắn muốn xóa bình luận này không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Xóa',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await controller.deleteReview(reviewId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa bình luận thành công'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
