import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/post_model.dart';
import '../models/board_scope.dart';
import '../services/post_service.dart';
import '../services/brand_service.dart';
import '../constants/app_constants.dart';

class BoardScreen extends StatefulWidget {
  final BoardScope scope;
  final String? brandId;

  const BoardScreen({
    super.key,
    required this.scope,
    this.brandId,
  });

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final PostService _postService = PostService();
  final BrandService _brandService = BrandService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PostModel>>(
      stream: widget.scope == BoardScope.all
          ? _postService.getAllPosts()
          : _postService.getBrandPosts(widget.brandId ?? ''),
      builder: (context, snapshot) {
        if (widget.scope == BoardScope.brand && widget.brandId != null) {
          return FutureBuilder(
            future: _brandService.getBrand(widget.brandId!),
            builder: (context, brandSnapshot) {
              if (brandSnapshot.hasData) {
                final brand = brandSnapshot.data!;
                if (!brand.isActive) {
                  return _buildInactiveBoard(brand.memberCount);
                }
              }
              return _buildPostList(snapshot);
            },
          );
        }

        return _buildPostList(snapshot);
      },
    );
  }

  Widget _buildInactiveBoard(int memberCount) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              '현재 참여 인원 $memberCount / ${AppConstants.minMembersForBoardActivation}명입니다.',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              '7명이 모이면 게시판이 열려요 🙌',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostList(AsyncSnapshot<List<PostModel>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return Center(child: Text('오류: ${snapshot.error}'));
    }

    final posts = snapshot.data ?? [];

    if (posts.isEmpty) {
      return const Center(
        child: Text('게시글이 없습니다'),
      );
    }

    return ListView.builder(
      itemCount: posts.length,
      padding: const EdgeInsets.all(8),
      itemBuilder: (context, index) {
        final post = posts[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            title: Text(
              post.content.length > 50
                  ? '${post.content.substring(0, 50)}...'
                  : post.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Row(
              children: [
                const Icon(Icons.visibility, size: 16),
                const SizedBox(width: 4),
                Text('${post.viewCount}'),
                const SizedBox(width: 16),
                const Icon(Icons.favorite, size: 16),
                const SizedBox(width: 4),
                Text('${post.likeCount}'),
              ],
            ),
            trailing: post.imageUrls.isNotEmpty
                ? const Icon(Icons.image)
                : null,
            onTap: () {
              context.push('/post/${post.id}');
            },
          ),
        );
      },
    );
  }
}
