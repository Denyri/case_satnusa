import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: "https://jsonplaceholder.typicode.com",
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _dio.get("/users");
      List<dynamic> body = response.data;
      return body.map((dynamic item) => UserModel.fromJson(item)).toList();
    } catch (e) {
      throw Exception("gagal mengambil users: $e");
    }
  }

  Future<List<PostModel>> getPostsByUser(int userId) async {
    try {
      final response = await _dio.get("/posts", queryParameters: {"userId": userId});
      List<dynamic> body = response.data;
      return body.map((dynamic item) => PostModel.fromJson(item)).toList();
    } catch (e) {
      throw Exception("gagal mengambil post: $e");
    }
  }

  Future<PostModel> createPost(PostModel post) async {
    try {
      final response = await _dio.post(
        "/posts",
        data: post.toJson(),
      );
      return PostModel.fromJson(response.data);
    } catch (e) {
      throw Exception("gagal menambah post: $e");
    }
  }

  Future<PostModel> updatePost(PostModel post) async {
    try {
      final response = await _dio.put(
        "/posts/${post.id}",
        data: post.toJson(),
      );
      return PostModel.fromJson(response.data);
    } catch (e) {
      throw Exception("gagal update post: $e");
    }
  }

  Future<void> deletePost(int postId) async {
    try {
      await _dio.delete("/posts/$postId");
    } catch (e) {
      throw Exception("gagal menghapus post: $e");
    }
  }
}
