import 'package:flutter/material.dart';

import 'package:kc_admin_panel/Admin/controllers/seller/seller_list_controller.dart';
import 'package:kc_admin_panel/Admin/models/seller/seller_model.dart';
import 'package:kc_admin_panel/Admin/screens/admin_sidebar.dart';
import 'package:kc_admin_panel/Admin/screens/seller/widgets/seller_list_card.dart';
import 'package:kc_admin_panel/Admin/screens/seller/widgets/seller_application_detail_dialog.dart';
import 'package:kc_admin_panel/Admin/screens/sidebar/admin_header.dart';
import 'package:kc_admin_panel/routes/routes.dart';

class SellerListScreen extends StatefulWidget {
  const SellerListScreen({super.key});

  @override
  State<SellerListScreen> createState() => _SellerListScreenState();
}

class _SellerListScreenState extends State<SellerListScreen> {
  late final SellerListController _controller;
  late final Stream<List<SellerModel>> _sellerStream;

  @override
  void initState() {
    super.initState();

    _controller = SellerListController();
    _sellerStream = _controller.getActiveSellers();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showSellerDetail(SellerModel seller) async {
    try {
      if (seller.applicationId.isEmpty) {
        _showMessage('Shop không có applicationId.');
        return;
      }

      final application = await _controller.getApplicationById(
        seller.applicationId,
      );

      if (!mounted) return;

      if (application == null) {
        _showMessage('Không tìm thấy hồ sơ đăng ký của người bán.');
        return;
      }

      await showDialog(
        context: context,
        builder: (context) {
          return SellerApplicationDetailDialog(
            application: application,
            readOnly: true,
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage('Không thể tải thông tin người bán: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildSearch() {
    return TextField(
      onChanged: _controller.setSearchQuery,
      decoration: InputDecoration(
        hintText: 'Tìm kiếm theo tên Shop, email, số điện thoại...',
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

  Widget _buildSellerList(List<SellerModel> sellers) {
    final filteredSellers = _controller.filterSellers(sellers);

    if (filteredSellers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.store_outlined,
                size: 55,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                _controller.searchQuery.isEmpty
                    ? 'Chưa có người bán đang hoạt động.'
                    : 'Không tìm thấy người bán phù hợp.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredSellers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final seller = filteredSellers[index];

        return SellerListCard(
          seller: seller,
          onTap: () => _showSellerDetail(seller),
        );
      },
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
            // Sidebar quản trị
            const AdminSidebar(
              currentRoute: AppRoutes.sellerList,
            ),
            // Nội dung chính
            Expanded(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Column(
                    children: [
                      const AdminHeader(),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Danh sách người bán',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                'Quản lý và theo dõi thông tin các cửa hàng đã được phê duyệt.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 24),
                              _buildSearch(),
                              const SizedBox(height: 20),
                              StreamBuilder<List<SellerModel>>(
                                stream: _sellerStream,
                                builder: (context, snapshot) {
                                  if (snapshot.hasError) {
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(30),
                                        child: Text(
                                          'Không thể tải danh sách người bán: ${snapshot.error}',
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

                                  return _buildSellerList(snapshot.data ?? []);
                                },
                              ),
                            ],
                          ),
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
