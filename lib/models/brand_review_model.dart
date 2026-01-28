import 'package:cloud_firestore/cloud_firestore.dart';

class BrandReviewModel {
  final String id;
  final String userId;
  final String brandId;
  final Map<String, int> ratings; // 카테고리별 별점 (1-5)
  final String? reviewText; // 선택적 리뷰 텍스트
  final DateTime createdAt;
  final DateTime updatedAt;

  BrandReviewModel({
    required this.id,
    required this.userId,
    required this.brandId,
    required this.ratings,
    this.reviewText,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'brandId': brandId,
      'ratings': ratings,
      'reviewText': reviewText,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory BrandReviewModel.fromMap(Map<String, dynamic> map) {
    return BrandReviewModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      brandId: map['brandId'] ?? '',
      ratings: Map<String, int>.from(map['ratings'] ?? {}),
      reviewText: map['reviewText'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

// 리뷰 카테고리 상수
class ReviewCategories {
  static const String headOfficeSupport = '본사 지원 만족도';
  static const String profitability = '수익성 만족도';
  static const String operationDifficulty = '운영 난이도';
  static const String logisticsSupply = '물류/공급 만족도';
  static const String renewalIntention = '재계약 의향';

  static List<String> get all => [
        headOfficeSupport,
        profitability,
        operationDifficulty,
        logisticsSupply,
        renewalIntention,
      ];
}
