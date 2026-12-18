import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nico_candi/data/candi_data.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favorites = {};

  int get count => _favorites.length;

  bool isFavorite(String name) => _favorites.contains(name);

  FavoriteProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    for (final candi in candiList) {
      if (prefs.getBool('favorite_${candi.name}') ?? false) {
        _favorites.add(candi.name);
      }
    }
    notifyListeners();
  }

  Future<void> toggle(String name) async {
    final bool status = !_favorites.contains(name);
    if (status) {
      _favorites.add(name);
    } else {
      _favorites.remove(name);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('favorite_$name', status);
  }

  Future<void> clearAll() async {
    _favorites.clear();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    for (final candi in candiList) {
      await prefs.remove('favorite_${candi.name}');
    }
  }
}