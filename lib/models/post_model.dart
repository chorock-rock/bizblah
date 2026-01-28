import 'package:cloud_firestore/cloud_firestore.dart';

enum PostScope {
  all, // 전체 공유
  brand, // 브랜드 공유
}

class PostModel {
  final String id;
  final String authorId; // 작성자 UID (익명이지만 추적용)
  final String? brandId; // 브랜드 ID (브랜드 게시판용)
  final PostScope scope; // 공개 범위
  final String content;
  final List<String> imageUrls; // 이미지 URL 리스트
  final List<String> videoUrls; // 영상 URL 리스트
  final int viewCount;
  final int likeCount;
  final List<String> likedBy; // 좋아요한 사용자 UID 리스트
  final DateTime createdAt;
  final DateTime updatedAt;

  PostModel({
    required this.id,
    required this.authorId,
    this.brandId,
    required this.scope,
    required this.content,
    this.imageUrls = const [],
    this.videoUrls = const [],
    this.viewCount = 0,
    this.likeCount = 0,
    this.likedBy = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorId': authorId,
      'brandId': brandId,
      'scope': scope.name,
      'content': content,
      'imageUrls': imageUrls,
      'videoUrls': videoUrls,
      'viewCount': viewCount,
      'likeCount': likeCount,
      'likedBy': likedBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'] ?? '',
      authorId: map['authorId'] ?? '',
      brandId: map['brandId'],
      scope: PostScope.values.firstWhere(
        (e) => e.name == map['scope'],
        orElse: () => PostScope.all,
      ),
      content: map['content'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      videoUrls: List<String>.from(map['videoUrls'] ?? []),
      viewCount: map['viewCount'] ?? 0,
      likeCount: map['likeCount'] ?? 0,
      likedBy: List<String>.from(map['likedBy'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
