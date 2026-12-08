import 'package:kc_admin_panel/Admin/controllers/product/admin_product_controller.dart';
import 'package:kc_admin_panel/Admin/models/products/admin_product_model.dart';
import 'package:kc_admin_panel/Admin/models/report/review_model.dart';
import 'package:kc_admin_panel/data/report/report_repository.dart';

import '../../models/report/report_model.dart';

class ReportController {
  final ReportRepository repo = ReportRepository();

  // Sử dụng controller quản lý sản phẩm mới.
  final AdminProductController productController = AdminProductController();

  // Lấy danh sách báo cáo.
  Stream<List<ReportModel>> getAllReports() {
    return repo.getAllReports();
  }

  // Lấy thông tin bình luận.
  Future<ReviewModel> getReviewById(String reviewId) {
    return repo.getReviewById(reviewId);
  }

  // Xóa bình luận.
  Future<void> deleteReview(String reviewId) {
    return repo.deleteReview(reviewId);
  }

  // Lấy thông tin sản phẩm bằng AdminProductModel.
  Future<AdminProductModel?> getProductById(String productId) {
    return productController.getProductById(productId);
  }
}
