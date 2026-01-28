import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String phoneNumber;
  final String businessRegistrationNumber; // 사업자등록번호
  final String businessName; // 사업자명
  final String businessType; // 업종
  final String brandId; // 브랜드 ID
  final String brandName; // 브랜드명
  final bool hasWrittenReview; // 리뷰 작성 여부
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  UserModel({
    required this.uid,
    required this.phoneNumber,
    required this.businessRegistrationNumber,
    required this.businessName,
    required this.businessType,
    required this.brandId,
    required this.brandName,
    this.hasWrittenReview = false,
    required this.createdAt,
    this.lastLoginAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'businessRegistrationNumber': businessRegistrationNumber,
      'businessName': businessName,
      'businessType': businessType,
      'brandId': brandId,
      'brandName': brandName,
      'hasWrittenReview': hasWrittenReview,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      businessRegistrationNumber: map['businessRegistrationNumber'] ?? '',
      businessName: map['businessName'] ?? '',
      businessType: map['businessType'] ?? '',
      brandId: map['brandId'] ?? '',
      brandName: map['brandName'] ?? '',
      hasWrittenReview: map['hasWrittenReview'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (map['lastLoginAt'] as Timestamp?)?.toDate(),
    );
  }

  UserModel copyWith({
    String? uid,
    String? phoneNumber,
    String? businessRegistrationNumber,
    String? businessName,
    String? businessType,
    String? brandId,
    String? brandName,
    bool? hasWrittenReview,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      businessRegistrationNumber: businessRegistrationNumber ?? this.businessRegistrationNumber,
      businessName: businessName ?? this.businessName,
      businessType: businessType ?? this.businessType,
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      hasWrittenReview: hasWrittenReview ?? this.hasWrittenReview,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
