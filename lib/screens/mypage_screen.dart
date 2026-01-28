import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/post_service.dart';
import '../models/post_model.dart';
import '../services/review_service.dart';
import '../models/brand_review_model.dart';
import 'post_detail_screen.dart';

class MypageScreen extends StatelessWidget {
  const MypageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('로그인이 필요합니다')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('마이페이지'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.store),
            title: const Text('브랜드'),
            subtitle: Text(user.brandName),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('내가 쓴 글'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => _MyPostsScreen(userId: user.uid),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.comment),
            title: const Text('내가 쓴 댓글'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: 댓글 화면 구현
            },
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('내가 남긴 브랜드 리뷰'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => _MyReviewScreen(
                    userId: user.uid,
                    brandId: user.brandId,
                  ),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('로그아웃'),
            onTap: () async {
              await userProvider.signOut();
              if (context.mounted) {
                context.go('/business-auth');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MyPostsScreen extends StatelessWidget {
  final String userId;

  const _MyPostsScreen({required this.userId});

  @override
  Widget build(BuildContext context) {
    final postService = PostService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('내가 쓴 글'),
      ),
      body: StreamBuilder<List<PostModel>>(
        stream: postService.getMyPosts(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('오류: ${snapshot.error}'));
          }

          final posts = snapshot.data ?? [];

          if (posts.isEmpty) {
            return const Center(child: Text('작성한 글이 없습니다'));
          }

          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return ListTile(
                title: Text(
                  post.content.length > 50
                      ? '${post.content.substring(0, 50)}...'
                      : post.content,
                ),
                subtitle: Text(
                  '조회 ${post.viewCount} · 좋아요 ${post.likeCount}',
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PostDetailScreen(postId: post.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _MyReviewScreen extends StatelessWidget {
  final String userId;
  final String brandId;

  const _MyReviewScreen({
    required this.userId,
    required this.brandId,
  });

  @override
  Widget build(BuildContext context) {
    final reviewService = ReviewService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('브랜드 리뷰'),
      ),
      body: FutureBuilder<BrandReviewModel?>(
        future: reviewService.getUserReview(userId, brandId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('리뷰가 없습니다'));
          }

          final review = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '별점 평가',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...review.ratings.entries.map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key),
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < entry.value
                                    ? Icons.star
                                    : Icons.star_border,
                                color: index < entry.value
                                    ? Colors.amber
                                    : Colors.grey,
                              );
                            }),
                          ),
                        ],
                      ),
                    )),
                if (review.reviewText != null) ...[
                  const SizedBox(height: 24),
                  const Text(
                    '리뷰 내용',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(review.reviewText!),
                ],
                const SizedBox(height: 24),
                const Text(
                  '※ 리뷰는 수정할 수 없습니다',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
