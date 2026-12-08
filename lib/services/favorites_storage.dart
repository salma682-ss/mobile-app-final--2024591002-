
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  static const String key = 'favorite_meal_ids';

  Future<Set<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    return (prefs.getStringList(key) ?? []).toSet();
  }

  Future<void> saveFavorites(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(key, ids.toList());
  }
}
