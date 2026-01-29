import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/brand_review_model.dart';
import '../services/review_service.dart';
import '../providers/user_provider.dart';

class BrandReviewScreen extends StatefulWidget {
  const BrandReviewScreen({super.key});

  @override
  State<BrandReviewScreen> createState() => _BrandReviewScreenState();
}

class _BrandReviewScreenState extends State<BrandReviewScreen> {
  final ReviewService _reviewService = ReviewService();
  final Map<String, int> _ratings = {};
  final _reviewTextController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // 초기 별점 0으로 설정
    for (final category in ReviewCategories.all) {
      _ratings[category] = 0;
    }
  }

  @override
  void dispose() {
    _reviewTextController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    // 모든 카테고리에 별점이 있는지 확인
    final hasAllRatings = ReviewCategories.all.every(
      (category) => _ratings[category] != null && _ratings[category]! > 0,
    );

    if (!hasAllRatings) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('모든 항목에 별점을 입력해주세요')),
      );
      return;
    }

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      await _reviewService.createReview(
        userId: user.uid,
        brandId: user.brandId,
        ratings: _ratings,
        reviewText: _reviewTextController.text.isEmpty
            ? null
            : _reviewTextController.text,
      );

      if (!mounted) return;

      // 홈 화면으로 이동
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      String errorMessage = '리뷰 작성에 실패했습니다';
      
      // Firebase 관련 예외 처리
      if (e is FirebaseException) {
        if (e.code.contains('permission-denied') || e.code.contains('unavailable')) {
          errorMessage = '데이터베이스 오류: ${e.message ?? e.code}';
        } else {
          errorMessage = 'Firebase 오류: ${e.message ?? e.code}';
        }
      } else {
        errorMessage = '오류가 발생했습니다: ${e.toString()}';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  void _skipText() {
    // 텍스트 없이 별점만으로 제출
    _submitReview();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('브랜드 리뷰'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '브랜드 만족도 평가',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              user?.brandName ?? '',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 32),
            ...ReviewCategories.all.map((category) => Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: _RatingItem(
                    category: category,
                    rating: _ratings[category] ?? 0,
                    onRatingChanged: (rating) {
                      setState(() {
                        _ratings[category] = rating;
                      });
                    },
                  ),
                )),
            const SizedBox(height: 16),
            TextField(
              controller: _reviewTextController,
              decoration: const InputDecoration(
                labelText: '리뷰 작성 (선택사항)',
                hintText: '자유롭게 작성해주세요',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitReview,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('완료'),
            ),
            TextButton(
              onPressed: _isLoading ? null : _skipText,
              child: const Text('다음에 할게요'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingItem extends StatelessWidget {
  final String category;
  final int rating;
  final Function(int) onRatingChanged;

  const _RatingItem({
    required this.category,
    required this.rating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          category,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (index) {
            final starRating = index + 1;
            return IconButton(
              icon: Icon(
                starRating <= rating ? Icons.star : Icons.star_border,
                color: starRating <= rating ? Colors.amber : Colors.grey,
                size: 32,
              ),
              onPressed: () => onRatingChanged(starRating),
            );
          }),
        ),
      ],
    );
  }
}
