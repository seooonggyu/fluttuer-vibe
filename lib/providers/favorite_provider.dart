import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider extends ChangeNotifier {
  // ChangeNotifier = Spring @Service + ApplicationEventPublisher 역할
  // 상태가 바뀌면 notifyListeners()로 구독자에게 알림

  static const String _key = 'favorite_movie_ids';
  final Set<int> _favoriteIds = {}; // Set으로 중복 방지

  Set<int> get favoriteIds => _favoriteIds;

  // 앱 시작 시 저장된 찜 목록 불러오기
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    _favoriteIds.addAll(saved.map((e) => int.parse(e)));
    notifyListeners(); // 구독 중인 모든 Widget에게 "상태 바뀜" 알림
  }

  // 찜 토글
  Future<void> toggleFavorite(int movieId) async {
    if (_favoriteIds.contains(movieId)) {
      _favoriteIds.remove(movieId);
    } else {
      _favoriteIds.add(movieId);
    }

    // SharedPreferences에도 동기화
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _favoriteIds.map((e) => e.toString()).toList(),
    );

    notifyListeners(); // 화면들에게 갱신 신호
  }

  // 특정 영화 찜 여부 확인
  bool isFavorite(int movieId) => _favoriteIds.contains(movieId);
}
