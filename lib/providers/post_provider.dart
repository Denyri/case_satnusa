import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';

class PostProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPosts(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _posts = await _apiService.getPostsByUser(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPost(PostModel newPost) async {
    try {
      final createdPost = await _apiService.createPost(newPost);

      final uniqueId = createdPost.id >= 101
          ? DateTime.now().millisecondsSinceEpoch
          : createdPost.id;

      final uniquePost = PostModel(
        id: uniqueId,
        userId: createdPost.userId,
        title: createdPost.title,
        body: createdPost.body,
      );

      _posts.insert(0, uniquePost);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePost(PostModel updatedPost) async {
    try {
      PostModel result;
      if (updatedPost.id > 100) {
        result = updatedPost;
        await Future.delayed(const Duration(milliseconds: 500));
      } else {
        result = await _apiService.updatePost(updatedPost);
      }

      final index = _posts.indexWhere((p) => p.id == updatedPost.id);
      if (index != -1) {
        _posts[index] = result;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePost(int postId) async {
    try {
      if (postId > 100) {
        await Future.delayed(const Duration(milliseconds: 500));
      } else {
        await _apiService.deletePost(postId);
      }

      _posts.removeWhere((p) => p.id == postId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
