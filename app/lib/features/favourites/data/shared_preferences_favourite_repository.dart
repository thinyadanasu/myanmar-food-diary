import 'package:shared_preferences/shared_preferences.dart';

import '../domain/favourite_repository.dart';

class SharedPreferencesFavouriteRepository implements FavouriteRepository {
  SharedPreferencesFavouriteRepository(this._prefs);

  static const storageKey = 'favourite_recipe_ids';

  final SharedPreferences _prefs;

  @override
  Future<List<String>> getAll() async => [
    ...{...?_prefs.getStringList(storageKey)},
  ];

  @override
  Future<void> add(String recipeId) async {
    final ids = await getAll();
    if (ids.contains(recipeId)) return;
    await _prefs.setStringList(storageKey, [...ids, recipeId]);
  }

  @override
  Future<void> remove(String recipeId) async {
    final ids = await getAll();
    if (!ids.contains(recipeId)) return;
    await _prefs.setStringList(storageKey, [...ids]..remove(recipeId));
  }
}
