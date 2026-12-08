import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProductModel {
  final String id;
  final String title;
  final String searchName;
  final String thumbnail;
  final List<String> images;

  final double price;
  final double salePrice;
  final String sku;

  final String categoryId;
  final Map<String, dynamic> brand;
  final String productType;

  final List<Map<String, dynamic>> productAttributes;
  final List<Map<String, dynamic>> productVariations;

  final String shopId;
  final String shopName;
  final String shopEmail;
  final String shopPhone;

  final String approvalStatus;
  final bool isActive;
  final String rejectionReason;
  final String description;

  final int sold;
  final int stock;
  final bool isFeatured;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final Map<String, dynamic> rawData;

  const AdminProductModel({
    required this.id,
    required this.title,
    required this.searchName,
    required this.thumbnail,
    required this.images,
    required this.price,
    required this.salePrice,
    required this.sku,
    required this.categoryId,
    required this.brand,
    required this.productType,
    required this.productAttributes,
    required this.productVariations,
    required this.shopId,
    required this.shopName,
    required this.shopEmail,
    required this.shopPhone,
    required this.approvalStatus,
    required this.isActive,
    required this.rejectionReason,
    required this.sold,
    required this.stock,
    required this.isFeatured,
    required this.createdAt,
    required this.updatedAt,
    required this.rawData,
    required this.description,
  });

  factory AdminProductModel.fromMap(
    Map<String, dynamic> map,
    String documentId, {
    Map<String, dynamic>? shopData,
  }) {
    final shop = shopData ?? {};

    return AdminProductModel(
      id: documentId,
      title: map['Title']?.toString() ?? '',
      searchName: map['SearchName']?.toString() ?? '',
      thumbnail: map['Thumbnail']?.toString() ?? '',
      images: _stringList(map['Images']),
      price: _toDouble(map['Price']),
      salePrice: _toDouble(map['SalePrice']),
      sku: map['SKU']?.toString() ?? '',
      categoryId: map['CategoryId']?.toString() ?? '',
      brand: _toMap(map['Brand']),
      productType: map['ProductType']?.toString() ?? '',
      productAttributes: _mapList(map['ProductAttributes']),
      productVariations: _mapList(map['ProductVariations']),
      shopId: map['shopId']?.toString() ?? '',
      shopName: shop['name']?.toString() ?? '',
      shopEmail: shop['contactEmail']?.toString() ?? '',
      shopPhone: shop['contactPhone']?.toString() ?? '',
      approvalStatus: map['approvalStatus']?.toString().toUpperCase() ?? 'PENDING',
      isActive: map['isActive'] is bool ? map['isActive'] as bool : true,
      rejectionReason: map['rejectionReason']?.toString() ?? '',
      sold: _toInt(map['Sold']),
      stock: _toInt(map['Stock']),
      isFeatured: map['IsFeatured'] == true,
      createdAt: _toDateTime(map['createdAt']),
      updatedAt: _toDateTime(map['updatedAt']),
      rawData: Map<String, dynamic>.from(map),
      description: map['Description']?.toString() ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return [];
    return value.map((e) => e.toString()).toList();
  }

  static Map<String, dynamic> _toMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  static List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) return [];

    return value.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
  }

  String get brandName => brand['Name']?.toString() ?? '';

  String get statusLabel {
    switch (approvalStatus) {
      case 'APPROVED':
        return 'Đã duyệt';
      case 'REJECTED':
        return 'Từ chối';
      default:
        return 'Chờ duyệt';
    }
  }

  String get displayImage {
    final thumbnailUrl = thumbnail.trim();

    if (_isValidImageUrl(thumbnailUrl)) {
      return thumbnailUrl;
    }

    for (final image in images) {
      final imageUrl = image.trim();

      if (_isValidImageUrl(imageUrl)) {
        return imageUrl;
      }
    }

    return '';
  }

  static bool _isValidImageUrl(String url) {
    final uri = Uri.tryParse(url);

    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
  }

  String get activityLabel {
    return isActive ? 'Đang hoạt động' : 'Ngừng hoạt động';
  }

  bool get isVariable {
    return productType.toLowerCase().contains('variable');
  }

  bool get isPending => approvalStatus == 'PENDING';
  bool get isApproved => approvalStatus == 'APPROVED';
  bool get isRejected => approvalStatus == 'REJECTED';
}
