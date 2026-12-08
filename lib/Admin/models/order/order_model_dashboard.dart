import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderItem {
  final String productId;
  final String title;
  final String brandName;
  final String image;
  final double price;
  final int quantity;
  final Map<String, dynamic> selectedVariation;
  final String variationId;

  const OrderItem({
    required this.productId,
    required this.title,
    required this.brandName,
    required this.image,
    required this.price,
    required this.quantity,
    required this.selectedVariation,
    required this.variationId,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      brandName: map['brandName']?.toString() ?? '',
      image: map['image']?.toString() ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      selectedVariation: map['selectedVariation'] is Map
          ? Map<String, dynamic>.from(map['selectedVariation'])
          : {},
      variationId: map['variationId']?.toString() ?? '',
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String status;
  final double totalAmount;
  final String paymentMethod;
  final DateTime orderDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deliveryDate;
  final List<OrderItem> items;
  final Map<String, dynamic> address;
  final String? couponId;
  final String? cancelReason;
  final String? ghnStatus;
  final List<dynamic> timeline;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.totalAmount,
    required this.paymentMethod,
    required this.orderDate,
    required this.createdAt,
    this.updatedAt,
    this.deliveryDate,
    required this.items,
    required this.address,
    this.couponId,
    this.cancelReason,
    this.ghnStatus,
    this.timeline = const [],
  });

  factory OrderModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    final rawItems = data['items'] as List<dynamic>? ?? [];

    return OrderModel(
      id: data['id']?.toString().isNotEmpty == true ? data['id'].toString() : doc.id,
      userId: data['userId']?.toString() ?? '',
      status: data['status']?.toString() ?? 'pending',
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0,
      paymentMethod: data['paymentMethod']?.toString() ?? '',
      orderDate: _parseDate(data['orderDate']) ?? DateTime.now(),
      createdAt: _parseDate(data['createdAt']) ?? _parseDate(data['orderDate']) ?? DateTime.now(),
      updatedAt: _parseDate(data['updatedAt']),
      deliveryDate: _parseDate(data['deliveryDate']),
      items: rawItems
          .whereType<Map>()
          .map(
            (item) => OrderItem.fromMap(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      address: data['address'] is Map ? Map<String, dynamic>.from(data['address']) : {},
      couponId: data['couponId']?.toString(),
      cancelReason: data['cancelReason']?.toString(),
      ghnStatus: data['ghnStatus']?.toString(),
      timeline: data['timeline'] as List<dynamic>? ?? const [],
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  /// Tổng số sản phẩm, tính cả số lượng từng sản phẩm.
  int get itemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'delivered':
        return 'Đã giao';
      case 'cancelled':
        return 'Đã hủy';
      case 'paid':
        return 'Đã thanh toán';
      case 'processing':
        return 'Đang xử lý';
      case 'shipped':
        return 'Đã giao vận';
      case 'pending':
        return 'Chờ xử lý';
      case 'confirmed':
        return 'Đã xác nhận';
      default:
        return status.toUpperCase();
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'delivered':
      case 'paid':
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'shipped':
        return const Color(0xFF7C3AED);
      case 'processing':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
