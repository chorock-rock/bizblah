import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:io';
import '../models/post_model.dart';
import '../services/post_service.dart';
import '../providers/user_provider.dart';

class CreatePostScreen extends StatefulWidget {
  final String? postId; // 수정 모드일 경우

  const CreatePostScreen({
    super.key,
    this.postId,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  final PostService _postService = PostService();
  final ImagePicker _imagePicker = ImagePicker();
  PostScope _selectedScope = PostScope.all;
  final List<File> _selectedImages = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final images = await _imagePicker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((e) => File(e.path)));
      });
    }
  }

  Future<void> _pickImageFromCamera() async {
    final image = await _imagePicker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImages.add(File(image.path));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      await _postService.createPost(
        authorId: user.uid,
        content: _contentController.text,
        brandId: _selectedScope == PostScope.brand ? user.brandId : null,
        scope: _selectedScope,
        images: _selectedImages.isEmpty ? null : _selectedImages,
      );

      if (!mounted) return;

      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      String errorMessage = '게시글 작성에 실패했습니다';
      
      // Firebase 관련 예외 처리
      if (e is FirebaseException) {
        // Firebase 오류 코드에 따른 메시지 처리
        if (e.code.contains('storage')) {
          errorMessage = '파일 업로드 오류: ${e.message ?? e.code}';
        } else if (e.code.contains('permission-denied') || e.code.contains('unavailable')) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('게시글 작성'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _submitPost,
            child: const Text('완료'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<PostScope>(
                segments: const [
                  ButtonSegment(
                    value: PostScope.all,
                    label: Text('전체 공유'),
                  ),
                  ButtonSegment(
                    value: PostScope.brand,
                    label: Text('브랜드 공유'),
                  ),
                ],
                selected: {_selectedScope},
                onSelectionChanged: (Set<PostScope> newSelection) {
                  setState(() {
                    _selectedScope = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: '내용',
                  hintText: '익명으로 작성됩니다',
                  border: OutlineInputBorder(),
                ),
                maxLines: 10,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '내용을 입력해주세요';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('사진 선택'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _pickImageFromCamera,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('카메라'),
                  ),
                ],
              ),
              if (_selectedImages.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: FileImage(_selectedImages[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 12,
                            child: IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => _removeImage(index),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                '💡 익명으로 작성되며, 점주들만 볼 수 있습니다',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
