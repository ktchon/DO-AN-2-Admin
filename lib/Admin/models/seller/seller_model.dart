import 'package:cloud_firestore/cloud_firestore.dart';

class SellerModel {
  final String shopId;
  final String applicationId;
  final String ownerId;

  final String name;
  final String description;
  final String contactEmail;
  final String contactPhone;

  final String logo;
  final String coverImage;

  final List<Map<String, dynamic>> categories;
  final List<String> categoryIds;

  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final int followerCount;

  const SellerModel({
    required this.shopId,
    required this.applicationId,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.contactEmail,
    required this.contactPhone,
    required this.logo,
    required this.coverImage,
    required this.categories,
    required this.categoryIds,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.followerCount = 0,
  });

  factory SellerModel.fromMap(
    Map<String, dynamic> map,
    String documentId, {
    int followerCount = 0,
  }) {
    DateTime? parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    final rawCategories = map['categories'];

    return SellerModel(
      shopId: map['shopId']?.toString() ?? documentId,
      applicationId: map['applicationId']?.toString() ?? '',
      ownerId: map['ownerId']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      contactEmail: map['contactEmail']?.toString() ?? '',
      contactPhone: map['contactPhone']?.toString() ?? '',
      logo: map['logo']?.toString() ?? '',
      coverImage: map['coverImage']?.toString() ?? '',
      categories: rawCategories is List
          ? rawCategories.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
          : [],
      categoryIds: map['categoryIds'] is List
          ? List<String>.from(
              (map['categoryIds'] as List).map((e) => e.toString()),
            )
          : [],
      status: map['status']?.toString() ?? '',
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
      followerCount: followerCount,
    );
  }

  bool get isActive => status == 'ACTIVE';
}
