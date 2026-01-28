import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/post_model.dart';

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // 게시글 작성
  Future<PostModel> createPost({
    required String authorId,
    required String content,
    String? brandId,
    required PostScope scope,
    List<File>? images,
    List<File>? videos,
  }) async {
    final postId = _firestore.collection('posts').doc().id;
    final now = DateTime.now();

    // 미디어 업로드
    List<String> imageUrls = [];
    List<String> videoUrls = [];

    if (images != null) {
      for (final image in images) {
        final url = await uploadMedia(image, 'posts/$postId/images');
        imageUrls.add(url);
      }
    }

    if (videos != null) {
      for (final video in videos) {
        final url = await uploadMedia(video, 'posts/$postId/videos');
        videoUrls.add(url);
      }
    }

    final post = PostModel(
      id: postId,
      authorId: authorId,
      brandId: brandId,
      scope: scope,
      content: content,
      imageUrls: imageUrls,
      videoUrls: videoUrls,
      createdAt: now,
      updatedAt: now,
    );

    await _firestore.collection('posts').doc(postId).set(post.toMap());

    return post;
  }

  // 미디어 업로드
  Future<String> uploadMedia(File file, String path) async {
    try {
      final ref = _storage.ref().child(path).child(
            '${DateTime.now().millisecondsSinceEpoch}.${file.path.split('.').last}',
          );
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw Exception('파일 업로드 실패: ${e.message ?? e.code}');
    } catch (e) {
      throw Exception('파일 업로드 실패: ${e.toString()}');
    }
  }

  // 게시글 목록 가져오기 (전체)
  Stream<List<PostModel>> getAllPosts() {
    return _firestore
        .collection('posts')
        .where('scope', isEqualTo: PostScope.all.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap({'id': doc.id, ...doc.data()}))
            .toList());
  }

  // 게시글 목록 가져오기 (브랜드별)
  Stream<List<PostModel>> getBrandPosts(String brandId) {
    return _firestore
        .collection('posts')
        .where('brandId', isEqualTo: brandId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap({'id': doc.id, ...doc.data()}))
            .toList());
  }

  // 게시글 조회수 증가
  Future<void> incrementViewCount(String postId) async {
    await _firestore.collection('posts').doc(postId).update({
      'viewCount': FieldValue.increment(1),
    });
  }

  // 좋아요 토글
  Future<void> toggleLike(String postId, String userId) async {
    final postRef = _firestore.collection('posts').doc(postId);
    final postDoc = await postRef.get();
    
    if (!postDoc.exists) return;

    final post = PostModel.fromMap({'id': postId, ...postDoc.data()!});
    final likedBy = List<String>.from(post.likedBy);

    if (likedBy.contains(userId)) {
      likedBy.remove(userId);
      await postRef.update({
        'likedBy': likedBy,
        'likeCount': FieldValue.increment(-1),
      });
    } else {
      likedBy.add(userId);
      await postRef.update({
        'likedBy': likedBy,
        'likeCount': FieldValue.increment(1),
      });
    }
  }

  // 내가 쓴 글 가져오기
  Stream<List<PostModel>> getMyPosts(String userId) {
    return _firestore
        .collection('posts')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PostModel.fromMap({'id': doc.id, ...doc.data()}))
            .toList());
  }
}
