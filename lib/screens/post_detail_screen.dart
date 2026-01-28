import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';
import '../providers/user_provider.dart';

class PostDetailScreen extends StatefulWidget {
  final String postId;

  const PostDetailScreen({
    super.key,
    required this.postId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final PostService _postService = PostService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final doc = snapshot.data!;
        if (!doc.exists) {
          return const Scaffold(
            body: Center(child: Text('게시글을 찾을 수 없습니다')),
          );
        }

        final post = PostModel.fromMap({'id': doc.id, ...doc.data() as Map<String, dynamic>});
        final userProvider = Provider.of<UserProvider>(context);
        final currentUserId = userProvider.user?.uid;

        // 조회수 증가 (한 번만)
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _postService.incrementViewCount(widget.postId);
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text('게시글'),
            actions: [
              if (currentUserId == post.authorId)
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    context.push('/post/edit/${post.id}');
                  },
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.content,
                  style: const TextStyle(fontSize: 16),
                ),
                if (post.imageUrls.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: post.imageUrls.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: CachedNetworkImage(
                            imageUrl: post.imageUrls[index],
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        post.likedBy.contains(currentUserId)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: post.likedBy.contains(currentUserId)
                            ? Colors.red
                            : null,
                      ),
                      onPressed: currentUserId != null
                          ? () {
                              _postService.toggleLike(post.id, currentUserId);
                            }
                          : null,
                    ),
                    Text('${post.likeCount}'),
                    const SizedBox(width: 16),
                    const Icon(Icons.visibility, size: 20),
                    const SizedBox(width: 4),
                    Text('${post.viewCount}'),
                  ],
                ),
                const Divider(),
                // 댓글 섹션 (추후 구현)
                const Text(
                  '댓글',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // TODO: 댓글 리스트 구현
              ],
            ),
          ),
        );
      },
    );
  }
}
