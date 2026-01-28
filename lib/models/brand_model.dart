import 'package:cloud_firestore/cloud_firestore.dart';

class BrandModel {
  final String id;
  final String name;
  final String? logoUrl;
  final int memberCount; // 가입 점주 수
  final bool isActive; // 게시판 활성화 여부 (7명 이상)
  final Map<String, double> averageRatings; // 카테고리별 평균 별점
  final DateTime createdAt;

  BrandModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.memberCount = 0,
    this.isActive = false,
    Map<String, double>? averageRatings,
    required this.createdAt,
  }) : averageRatings = averageRatings ?? {};

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'logoUrl': logoUrl,
      'memberCount': memberCount,
      'isActive': isActive,
      'averageRatings': averageRatings,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BrandModel.fromMap(Map<String, dynamic> map) {
    return BrandModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      logoUrl: map['logoUrl'],
      memberCount: map['memberCount'] ?? 0,
      isActive: map['isActive'] ?? false,
      averageRatings: Map<String, double>.from(map['averageRatings'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
