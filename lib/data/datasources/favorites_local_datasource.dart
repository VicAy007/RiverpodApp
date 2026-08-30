import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/app_exceptions.dart';

const kFavoritesStorageKey = 'favorite_product_ids';

/// Source de données locale : seule classe autorisée à parler directement
/// à SharedPreferences pour les favoris. Toute erreur de plateforme
/// (stockage plein, corruption, permission...) est convertie en
/// [LocalStorageException] pour ne jamais remonter d'exception technique
/// brute jusqu'à l'UI.
class FavoritesLocalDataSource {
  final SharedPreferences preferences;

  FavoritesLocalDataSource(this.preferences);

  Set<String> getFavoriteIds() {
    try {
      final stored = preferences.getStringList(kFavoritesStorageKey) ?? const <String>[];
      return stored.toSet();
    } catch (_) {
      throw const LocalStorageException();
    }
  }

  Future<void> setFavoriteIds(Set<String> ids) async {
    try {
      await preferences.setStringList(kFavoritesStorageKey, ids.toList());
    } catch (_) {
      throw const LocalStorageException();
    }
  }
}
