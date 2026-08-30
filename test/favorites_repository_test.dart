import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kickshub/data/datasources/favorites_local_datasource.dart';
import 'package:kickshub/data/repositories/favorites_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loadFavoriteIds returns an empty set when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FavoritesRepositoryImpl(dataSource: FavoritesLocalDataSource(prefs));

    final result = await repo.loadFavoriteIds();

    expect(result, isEmpty);
  });

  test('saveFavoriteIds persists ids that loadFavoriteIds can read back', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FavoritesRepositoryImpl(dataSource: FavoritesLocalDataSource(prefs));

    await repo.saveFavoriteIds({'p1', 'p3'});
    final result = await repo.loadFavoriteIds();

    expect(result, {'p1', 'p3'});
  });

  test('loadFavoriteIds reads pre-existing values from disk', () async {
    SharedPreferences.setMockInitialValues({
      kFavoritesStorageKey: ['p2'],
    });
    final prefs = await SharedPreferences.getInstance();
    final repo = FavoritesRepositoryImpl(dataSource: FavoritesLocalDataSource(prefs));

    final result = await repo.loadFavoriteIds();

    expect(result, {'p2'});
  });
}
