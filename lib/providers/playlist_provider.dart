import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlaylistProvider extends ChangeNotifier {
  // 1. Danh sách bài hát Yêu thích (Lưu đường dẫn file - filePath)
  List<String> _favorites = [];

  // 2. Các thư mục tùy chỉnh (Tên thư mục -> Danh sách bài hát)
  Map<String, List<String>> _playlists = {};

  List<String> get favorites => _favorites;
  Map<String, List<String>> get playlists => _playlists;

  PlaylistProvider() {
    _loadData();
  }

  // --- LOGIC YÊU THÍCH ---
  bool isFavorite(String filePath) {
    return _favorites.contains(filePath);
  }

  Future<void> toggleFavorite(String filePath) async {
    if (_favorites.contains(filePath)) {
      _favorites.remove(filePath);
    } else {
      _favorites.add(filePath);
    }
    await _saveData();
    notifyListeners();
  }

  // --- LOGIC THƯ MỤC (PLAYLIST) ---
  Future<void> createPlaylist(String name) async {
    if (!_playlists.containsKey(name)) {
      _playlists[name] = [];
      await _saveData();
      notifyListeners();
    }
  }

  Future<void> deletePlaylist(String name) async {
    _playlists.remove(name);
    await _saveData();
    notifyListeners();
  }

  Future<void> addToPlaylist(String playlistName, String filePath) async {
    if (_playlists.containsKey(playlistName)) {
      if (!_playlists[playlistName]!.contains(filePath)) {
        _playlists[playlistName]!.add(filePath);
        await _saveData();
        notifyListeners();
      }
    }
  }

  // --- LƯU TRỮ DỮ LIỆU (Dùng SharedPreferences) ---
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favorites);
    // Chuyển Map thành chuỗi JSON để lưu
    await prefs.setString('playlists', jsonEncode(_playlists));
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _favorites = prefs.getStringList('favorites') ?? [];

    final String? playlistString = prefs.getString('playlists');
    if (playlistString != null) {
      Map<String, dynamic> decoded = jsonDecode(playlistString);
      _playlists = decoded.map(
        (key, value) => MapEntry(key, List<String>.from(value)),
      );
    }
    notifyListeners();
  }
}
