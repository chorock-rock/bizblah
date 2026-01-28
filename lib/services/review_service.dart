import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/brand_review_model.dart';
import 'brand_service.dart';
import 'auth_service.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final BrandService _brandService = BrandService();
  final AuthService _authService = AuthService();

  // 브랜드 리뷰 작성
  Future<BrandReviewModel> createReview({
    required String userId,
    required String brandId,
    required Map<String, int> ratings,
    String? reviewText,
  }) async {
    final reviewId = _firestore.collection('brandReviews').doc().id;
    final now = DateTime.now();

    final review = BrandReviewModel(
      id: reviewId,
      userId: userId,
      brandId: brandId,
      ratings: ratings,
      reviewText: reviewText,
      createdAt: now,
      updatedAt: now,
    );

    await _firestore.collection('brandReviews').doc(reviewId).set(review.toMap());

    // 사용자 리뷰 작성 여부 업데이트
    await _firestore.collection('users').doc(userId).update({
      'hasWrittenReview': true,
    });

    // 브랜드 평균 별점 업데이트
    await _brandService.updateAverageRatings(brandId);

    // 리뷰를 브랜드 게시판에 게시글로 자동 생성
    await _createReviewPost(review);

    return review;
  }

  // 리뷰를 게시글로 자동 생성
  Future<void> _createReviewPost(BrandReviewModel review) async {
    final user = await _authService.getUser(review.userId);
    if (user == null) return;

    final ratingsText = review.ratings.entries
        .map((e) => '${e.key}: ${e.value}점')
        .join('\n');

    final content = review.reviewText != null
        ? '$ratingsText\n\n${review.reviewText}'
        : ratingsText;

    await _firestore.collection('posts').add({
      'authorId': review.userId,
      'brandId': review.brandId,
      'scope': 'brand',
      'content': content,
      'imageUrls': [],
      'videoUrls': [],
      'viewCount': 0,
      'likeCount': 0,
      'likedBy': [],
      'createdAt': Timestamp.fromDate(review.createdAt),
      'updatedAt': Timestamp.fromDate(review.updatedAt),
      'isReviewPost': true, // 리뷰 게시글 표시
    });
  }

  // 사용자의 브랜드 리뷰 가져오기
  Future<BrandReviewModel?> getUserReview(String userId, String brandId) async {
    final snapshot = await _firestore
        .collection('brandReviews')
        .where('userId', isEqualTo: userId)
        .where('brandId', isEqualTo: brandId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    return BrandReviewModel.fromMap({'id': doc.id, ...doc.data()});
  }
}
