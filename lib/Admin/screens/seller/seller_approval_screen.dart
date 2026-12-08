import 'package:flutter/material.dart';

import 'package:kc_admin_panel/Admin/controllers/seller/seller_approval_controller.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_application_model.dart';

import 'package:kc_admin_panel/Admin/screens/admin_sidebar.dart';
import 'package:kc_admin_panel/Admin/screens/sidebar/admin_header.dart';

import 'package:kc_admin_panel/Admin/screens/seller/widgets/seller_application_card.dart';
import 'package:kc_admin_panel/Admin/screens/seller/widgets/seller_application_detail_dialog.dart';
import 'package:kc_admin_panel/Admin/screens/seller/widgets/seller_rejection_dialog.dart';

class SellerApprovalScreen extends StatefulWidget {
  const SellerApprovalScreen({super.key});

  @override
  State<SellerApprovalScreen> createState() => _SellerApprovalScreenState();
}

class _SellerApprovalScreenState extends State<SellerApprovalScreen> {
  late final SellerApprovalController controller;
  late final Stream<List<SellerApplicationModel>> applicationStream;

  @override
  void initState() {
    super.initState();

    controller = SellerApprovalController();
    applicationStream = controller.getPendingApplications();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // Hiển thị thông báo
  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Xác nhận phê duyệt
  Future<bool> _confirmApproval() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Xác nhận phê duyệt'),
          content: const Text(
            'Bạn có chắc chắn muốn phê duyệt hồ sơ đăng ký '
            'người bán này không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: const Text(
                'Phê duyệt',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  // Mở dialog chi tiết hồ sơ
  Future<void> _openApplicationDetail(
    SellerApplicationModel application,
  ) async {
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return SellerApplicationDetailDialog(
          application: application,
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == 'approve') {
      await _approveApplication(application);
    } else if (action == 'reject') {
      await _rejectApplication(application);
    }
  }

  // Phê duyệt
  Future<void> _approveApplication(
    SellerApplicationModel application,
  ) async {
    final confirmed = await _confirmApproval();

    if (!confirmed || !mounted) return;

    try {
      await controller.approveApplication(application.id);

      if (!mounted) return;

      _showMessage('Phê duyệt người bán thành công!');
    } catch (e) {
      _showMessage(
        'Không thể phê duyệt: $e',
        isError: true,
      );
    }
  }

  // Từ chối
  Future<void> _rejectApplication(
    SellerApplicationModel application,
  ) async {
    final reason = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const SellerRejectionDialog(),
    );

    if (!mounted || reason == null) return;

    try {
      await controller.rejectApplication(
        applicationId: application.id,
        reason: reason,
      );

      if (!mounted) return;

      _showMessage('Đã từ chối hồ sơ người bán!');
    } catch (e) {
      _showMessage(
        'Không thể từ chối hồ sơ: $e',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          const AdminSidebar(
            currentRoute: '/admin/seller-approvals',
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AdminHeader(),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Text(
                    'Dashboard / Quản lý người bán / Phê duyệt',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 30),
                    child: Column(
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Phê duyệt người bán',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Quản lý và xét duyệt hồ sơ đăng ký bán hàng.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),

                            // Search
                            SizedBox(
                              width: 300,
                              child: TextField(
                                onChanged: controller.setSearchQuery,
                                decoration: InputDecoration(
                                  hintText: 'Tìm kiếm cửa hàng...',
                                  prefixIcon: const Icon(Icons.search),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE0E0E0),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE0E0E0),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Danh sách hồ sơ
                        Expanded(
                          child: StreamBuilder<List<SellerApplicationModel>>(
                            stream: applicationStream,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting &&
                                  !snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.green,
                                  ),
                                );
                              }

                              if (snapshot.hasError) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        size: 50,
                                        color: Colors.red,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Lỗi tải dữ liệu: ${snapshot.error}',
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          setState(() {
                                            applicationStream = controller.getPendingApplications();
                                          });
                                        },
                                        icon: const Icon(Icons.refresh),
                                        label: const Text('Thử lại'),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final allApplications = snapshot.data ?? [];

                              return AnimatedBuilder(
                                animation: controller,
                                builder: (context, child) {
                                  final applications = controller.filterApplications(
                                    allApplications,
                                  );

                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Tổng số hồ sơ
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.pending_actions,
                                            color: Colors.orange,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Hồ sơ đang chờ duyệt: ${allApplications.length}',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            'Hiển thị: ${applications.length}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 16),

                                      // Nội dung
                                      Expanded(
                                        child: applications.isEmpty
                                            ? Center(
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.store_outlined,
                                                      size: 65,
                                                      color: Colors.grey.shade300,
                                                    ),
                                                    const SizedBox(height: 16),
                                                    Text(
                                                      allApplications.isEmpty
                                                          ? 'Không có hồ sơ nào đang chờ duyệt'
                                                          : 'Không tìm thấy kết quả phù hợp',
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            : RefreshIndicator(
                                                onRefresh: () async {
                                                  // Firestore snapshots tự cập nhật.
                                                  // Đợi một chút để người dùng nhận phản hồi.
                                                  await Future<void>.delayed(
                                                    const Duration(
                                                      milliseconds: 300,
                                                    ),
                                                  );
                                                },
                                                child: ListView.builder(
                                                  physics: const AlwaysScrollableScrollPhysics(),
                                                  itemCount: applications.length,
                                                  itemBuilder: (context, index) {
                                                    final application = applications[index];

                                                    return SellerApplicationCard(
                                                      application: application,
                                                      onTap: () => _openApplicationDetail(
                                                        application,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
