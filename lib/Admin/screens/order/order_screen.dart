import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/controllers/order/order_controller.dart';
import 'package:kc_admin_panel/Admin/models/order/order_model_dashboard.dart';
import 'package:kc_admin_panel/Admin/screens/admin_sidebar.dart';
import 'package:kc_admin_panel/Admin/screens/sidebar/admin_header.dart';

import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final OrderController controller = OrderController();

  String searchQuery = '';
  late final Stream<List<OrderModel>> _ordersStream;
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    if (searchQuery.trim().isEmpty) return orders;

    final query = searchQuery.trim().toLowerCase();

    return orders.where((order) {
      return order.id.toLowerCase().contains(query) ||
          order.userId.toLowerCase().contains(query) ||
          order.statusDisplay.toLowerCase().contains(query) ||
          order.paymentMethod.toLowerCase().contains(query) ||
          order.items.any(
            (item) => item.title.toLowerCase().contains(query),
          );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _ordersStream = controller.getAllOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Row(
        children: [
          const AdminSidebar(currentRoute: '/admin/orders'),
          Expanded(
            child: Column(
              children: [
                const AdminHeader(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Đơn hàng',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Tìm kiếm đơn hàng
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'Tìm kiếm mã đơn hàng, khách hàng...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        // Danh sách đơn hàng
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.08),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: StreamBuilder<List<OrderModel>>(
                                stream: _ordersStream,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }

                                  if (snapshot.hasError) {
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Text(
                                          'Lỗi tải đơn hàng: ${snapshot.error}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                    return const Center(
                                      child: Text('Chưa có đơn hàng nào'),
                                    );
                                  }

                                  final orders = _filterOrders(snapshot.data!);

                                  if (orders.isEmpty) {
                                    return const Center(
                                      child: Text(
                                        'Không tìm thấy đơn hàng phù hợp',
                                      ),
                                    );
                                  }

                                  return LayoutBuilder(
                                    builder: (context, constraints) {
                                      return SingleChildScrollView(
                                        scrollDirection: Axis.vertical,
                                        child: SizedBox(
                                          width: constraints.maxWidth,
                                          child: DataTable(
                                            headingRowColor: WidgetStateProperty.all(
                                              const Color(0xFFF1F3F5),
                                            ),
                                            dataRowColor: WidgetStateProperty.resolveWith((states) {
                                              if (states.contains(WidgetState.hovered)) {
                                                return const Color(0xFFF8F9FA);
                                              }
                                              return null;
                                            }),
                                            dataRowMinHeight: 65,
                                            dataRowMaxHeight: 65,
                                            columnSpacing: 0,
                                            horizontalMargin: 24,
                                            headingRowHeight: 60,
                                            border: TableBorder.all(
                                              color: const Color(0xFFE9ECEF),
                                              width: 1,
                                            ),
                                            columns: const [
                                              // Order ID - căn trái
                                              DataColumn(
                                                columnWidth: FlexColumnWidth(2.5),
                                                label: Text(
                                                  'Order ID',
                                                  style: TextStyle(fontWeight: FontWeight.w600),
                                                ),
                                              ),

                                              // Ngày - căn giữa
                                              DataColumn(
                                                columnWidth: FlexColumnWidth(1.2),
                                                headingRowAlignment: MainAxisAlignment.center,
                                                label: Center(
                                                  child: Text(
                                                    'Ngày',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ),

                                              // Số lượng - căn giữa
                                              DataColumn(
                                                columnWidth: FlexColumnWidth(1),
                                                headingRowAlignment: MainAxisAlignment.center,
                                                label: Center(
                                                  child: Text(
                                                    'Số lượng',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ),

                                              // Trạng thái - căn giữa
                                              DataColumn(
                                                columnWidth: FlexColumnWidth(1.5),
                                                headingRowAlignment: MainAxisAlignment.center,
                                                label: Center(
                                                  child: Text(
                                                    'Trạng thái',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ),

                                              // Số tiền - căn giữa
                                              DataColumn(
                                                columnWidth: FlexColumnWidth(1.2),
                                                headingRowAlignment: MainAxisAlignment.center,
                                                label: Center(
                                                  child: Text(
                                                    'Số tiền',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ),

                                              // Thao tác - căn giữa
                                              DataColumn(
                                                columnWidth: FlexColumnWidth(1),
                                                headingRowAlignment: MainAxisAlignment.center,
                                                label: Center(
                                                  child: Text(
                                                    'Thao tác',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ),
                                            ],
                                            rows: orders.map((order) {
                                              return DataRow(
                                                cells: [
                                                  // Order ID - căn trái
                                                  DataCell(
                                                    Text(
                                                      order.id,
                                                      style: const TextStyle(color: Colors.blue),
                                                    ),
                                                  ),

                                                  // Ngày - căn giữa
                                                  DataCell(
                                                    Center(
                                                      child: Text(
                                                        _formatDate(order.orderDate),
                                                        textAlign: TextAlign.center,
                                                      ),
                                                    ),
                                                  ),

                                                  // Số lượng - căn giữa
                                                  DataCell(
                                                    Center(
                                                      child: Text('${order.itemCount}'),
                                                    ),
                                                  ),

                                                  // Trạng thái - căn giữa
                                                  DataCell(
                                                    Center(
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 6,
                                                        ),
                                                        decoration: BoxDecoration(
                                                          color: order.statusColor
                                                              .withValues(alpha: 0.1),
                                                          borderRadius: BorderRadius.circular(20),
                                                        ),
                                                        child: Text(
                                                          order.statusDisplay,
                                                          textAlign: TextAlign.center,
                                                          style: TextStyle(
                                                            color: order.statusColor,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  // Số tiền - căn giữa
                                                  DataCell(
                                                    Center(
                                                      child: Text(
                                                        '${order.totalAmount.toStringAsFixed(0)}đ',
                                                        textAlign: TextAlign.center,
                                                      ),
                                                    ),
                                                  ),

                                                  // Thao tác - căn giữa
                                                  DataCell(
                                                    Center(
                                                      child: IconButton(
                                                        icon: const Icon(
                                                          Icons.visibility,
                                                          color: Colors.blue,
                                                        ),
                                                        tooltip: 'Xem chi tiết',
                                                        onPressed: () {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (_) => OrderDetailScreen(
                                                                order: order,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
