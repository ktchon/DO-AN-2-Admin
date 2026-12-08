import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/controllers/order/order_controller.dart';
import 'package:kc_admin_panel/Admin/models/order/order_model_dashboard.dart';
import 'package:kc_admin_panel/Admin/screens/products/widgets/app_network_image.dart';

class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderController controller = OrderController();

  Map<String, dynamic>? _userInfo;
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      if (widget.order.userId.isEmpty) {
        if (mounted) {
          setState(() => _isLoadingUser = false);
        }
        return;
      }

      final info = await controller.getUserInfo(widget.order.userId);

      if (mounted) {
        setState(() {
          _userInfo = info;
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingUser = false);
      }
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime? date) {
    if (date == null) return '—';

    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')} - '
        '${_formatDate(date)}';
  }

  DateTime? _parseTimelineTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  Widget _buildProductImage(String imageUrl) {
    final url = imageUrl.trim();

    if (url.isEmpty) {
      return Container(
        width: 50,
        height: 50,
        color: Colors.grey.shade200,
        child: const Icon(
          Icons.image_not_supported,
          size: 20,
          color: Colors.grey,
        ),
      );
    }

    return AppNetworkImage(
      width: 50,
      height: 50,
      fit: BoxFit.cover,
      url: url,
    );
  }

  Widget _buildCustomerAvatar() {
    final avatar = _userInfo?['ProfilePicture']?.toString().trim() ?? '';

    if (avatar.isEmpty) {
      return const CircleAvatar(
        radius: 30,
        backgroundColor: Color(0xFFE9ECEF),
        child: Icon(
          Icons.person,
          size: 32,
          color: Colors.grey,
        ),
      );
    }

    return CircleAvatar(
      radius: 30,
      backgroundColor: const Color(0xFFE9ECEF),
      child: ClipOval(
        child: Image.network(
          avatar,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return const Icon(
              Icons.person,
              size: 32,
              color: Colors.grey,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final address = order.address;
    final timeline = order.timeline;

    final fullName = _userInfo == null
        ? '—'
        : '${_userInfo!['FirstName'] ?? ''} '
                '${_userInfo!['LastName'] ?? ''}'
            .trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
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
          'Đơn hàng ${order.id}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= LEFT COLUMN =================
            Expanded(
              flex: 7,
              child: Column(
                children: [
                  _buildCard(
                    title: 'Thông tin đơn hàng',
                    child: Wrap(
                      spacing: 40,
                      runSpacing: 20,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _infoColumn(
                          'Ngày đặt',
                          _formatDate(order.orderDate),
                        ),
                        _infoColumn(
                          'Số lượng',
                          '${order.itemCount}',
                        ),

                        // Trạng thái chỉ đọc
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Trạng thái',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: order.statusColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: order.statusColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Text(
                                order.statusDisplay,
                                style: TextStyle(
                                  color: order.statusColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),

                        _infoColumn(
                          'Tổng tiền',
                          '${order.totalAmount.toStringAsFixed(0)}đ',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Sản phẩm trong đơn hàng
                  _buildCard(
                    title: 'Sản phẩm (${order.items.length})',
                    child: Column(
                      children: order.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _buildProductImage(item.image),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      item.brandName,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                    ),
                                    if (item.selectedVariation.isNotEmpty)
                                      Text(
                                        item.selectedVariation.entries
                                            .map(
                                              (e) => '${e.key}: ${e.value}',
                                            )
                                            .join(', '),
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${item.price.toStringAsFixed(0)}đ '
                                'x ${item.quantity} '
                                '= ${(item.price * item.quantity).toStringAsFixed(0)}đ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tóm tắt
                  _buildCard(
                    title: 'Tóm tắt',
                    child: Column(
                      children: [
                        _summaryRow(
                          'Tạm tính',
                          '${order.totalAmount.toStringAsFixed(0)}đ',
                        ),
                        _summaryRow(
                          'Giảm giá',
                          '—',
                        ),
                        _summaryRow(
                          'Phí vận chuyển',
                          '—',
                        ),
                        _summaryRow(
                          'Mã giảm giá',
                          order.couponId ?? '—',
                        ),
                        const Divider(),
                        _summaryRow(
                          'Tổng cộng',
                          '${order.totalAmount.toStringAsFixed(0)}đ',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Phương thức thanh toán
                  _buildCard(
                    title: 'Phương thức thanh toán',
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.payment,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.paymentMethod.isNotEmpty
                                    ? 'Thanh toán bằng ${order.paymentMethod}'
                                    : 'Chưa có thông tin thanh toán',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Ngày đặt: ${_formatDate(order.orderDate)}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${order.totalAmount.toStringAsFixed(0)}đ',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Thông tin vận chuyển
                  if (order.ghnStatus != null && order.ghnStatus!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildCard(
                      title: 'Trạng thái vận chuyển',
                      child: Text(order.ghnStatus!),
                    ),
                  ],

                  // Lịch sử đơn hàng
                  if (timeline.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildCard(
                      title: 'Lịch sử đơn hàng',
                      child: Column(
                        children: timeline.asMap().entries.map((entry) {
                          final index = entry.key;
                          final raw = entry.value;

                          if (raw is! Map) {
                            return const SizedBox.shrink();
                          }

                          final item = Map<String, dynamic>.from(raw);
                          final isLast = index == timeline.length - 1;
                          final time = _parseTimelineTime(item['time']);

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: index == 0 ? Colors.blue : Colors.grey.shade400,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  if (!isLast)
                                    Container(
                                      width: 2,
                                      height: 36,
                                      color: Colors.grey.shade300,
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['title']?.toString() ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (time != null)
                                        Text(
                                          _formatDateTime(time),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],

                  if (order.cancelReason != null && order.cancelReason!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildCard(
                      title: 'Lý do hủy đơn',
                      child: Text(
                        order.cancelReason!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 30),

            // ================= RIGHT COLUMN =================
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  // Khách hàng
                  _buildCard(
                    title: 'Khách hàng',
                    child: Row(
                      children: [
                        _buildCustomerAvatar(),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _isLoadingUser
                              ? const LinearProgressIndicator()
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      _userInfo?['Email'] ?? '—',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Người liên hệ
                  _buildCard(
                    title: 'Người liên hệ',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(fullName),
                        Text(
                          _userInfo?['Email'] ?? '—',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        Text(
                          _userInfo?['PhoneNumber'] ?? '—',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Địa chỉ giao hàng
                  _buildCard(
                    title: 'Địa chỉ giao hàng',
                    child: _buildAddress(address),
                  ),

                  const SizedBox(height: 24),

                  // Địa chỉ thanh toán
                  _buildCard(
                    title: 'Địa chỉ thanh toán',
                    child: _buildAddress(address),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddress(Map<String, dynamic> address) {
    if (address.isEmpty) {
      return const Text(
        'Không có địa chỉ',
        style: TextStyle(color: Colors.grey),
      );
    }

    final name = address['Name']?.toString() ?? '';
    final phone = address['PhoneNumber']?.toString() ?? '';

    final addressParts = [
      address['Street'],
      address['City'],
      address['State'],
      address['Country'],
      address['PostalCode'],
    ]
        .where((value) => value != null && value.toString().trim().isNotEmpty)
        .map((value) => value.toString())
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (name.isNotEmpty)
          Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        if (phone.isNotEmpty)
          Text(
            phone,
            style: const TextStyle(color: Colors.grey),
          ),
        const SizedBox(height: 4),
        Text(
          addressParts.isEmpty ? 'Chưa có địa chỉ chi tiết' : addressParts.join(', '),
          style: const TextStyle(fontSize: 14),
        ),
      ],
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
        side: const BorderSide(
          color: Color(0xFFD1D1D6),
          width: 1,
        ),
      ),
      child: SizedBox(
        width: double.infinity,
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
      ),
    );
  }

  Widget _infoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 15),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
