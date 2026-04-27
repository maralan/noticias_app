import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider with ChangeNotifier {
  List<int> _favorites = [];

  List<int> get favorites => _favorites;

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? data = prefs.getStringList('favorites');

    if (data != null) {
      _favorites = data.map((e) => int.parse(e)).toList();
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(int postId) async {
    final prefs = await SharedPreferences.getInstance();

    if (_favorites.contains(postId)) {
      _favorites.remove(postId);
    } else {
      _favorites.add(postId);
    }

    await prefs.setStringList(
      'favorites',
      _favorites.map((e) => e.toString()).toList(),
    );

    notifyListeners();
  }

  bool isFavorite(int postId) {
    return _favorites.contains(postId);
  }
}