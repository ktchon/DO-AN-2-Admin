import 'package:cloud_firestore/cloud_firestore.dart';

class SellerApplicationStatus {
  static const String pending = 'PENDING';
  static const String approved = 'APPROVED';
  static const String rejected = 'REJECTED';
}

class SellerApplicationModel {
  final String id;
  final String userId;
  final String shopName;
  final String description;
  final String contactEmail;
  final String contactPhone;

  final List<Map<String, dynamic>> categories;
  final List<String> categoryIds;

  final String status;
  final String? rejectionReason;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? reviewedAt;

  final String? reviewedBy;
  final bool sellerWelcomeSeen;

  const SellerApplicationModel({
    required this.id,
    required this.userId,
    required this.shopName,
    required this.description,
    required this.contactEmail,
    required this.contactPhone,
    required this.categories,
    required this.categoryIds,
    required this.status,
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
    this.reviewedAt,
    this.reviewedBy,
    required this.sellerWelcomeSeen,
  });

  factory SellerApplicationModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    DateTime? parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    final rawCategories = map['categories'];

    return SellerApplicationModel(
      id: documentId,
      userId: map['userId']?.toString() ?? documentId,
      shopName: map['shopName']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      contactEmail: map['contactEmail']?.toString() ?? '',
      contactPhone: map['contactPhone']?.toString() ?? '',
      categories: rawCategories is List
          ? rawCategories.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
          : [],
      categoryIds: map['categoryIds'] is List
          ? List<String>.from(
              (map['categoryIds'] as List).map((e) => e.toString()),
            )
          : [],
      status: map['status']?.toString() ?? SellerApplicationStatus.pending,
      rejectionReason: map['rejectionReason']?.toString(),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
      reviewedAt: parseDate(map['reviewedAt']),
      reviewedBy: map['reviewedBy']?.toString(),
      sellerWelcomeSeen: map['sellerWelcomeSeen'] == true,
    );
  }

  String get categoryNames {
    return categories
        .map((category) => category['categoryName']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .join(', ');
  }

  bool get isPending => status == SellerApplicationStatus.pending;

  bool get isApproved => status == SellerApplicationStatus.approved;

  bool get isRejected => status == SellerApplicationStatus.rejected;
}
