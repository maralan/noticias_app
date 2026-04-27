import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Post> posts = [];
  bool isLoading = false;
  String? error;

  Future<void> getPosts() async {
    isLoading = true;
    error = null; // limpiar error previo
    notifyListeners();

    try {
      posts = await _apiService.fetchPosts();
    } catch (e) {
      error = "Error al cargar noticias";
    }

    isLoading = false;
    notifyListeners();
  }
}