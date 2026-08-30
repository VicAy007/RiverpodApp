import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exceptions.dart';
import 'core_providers.dart';
import 'product_providers.dart';

/// Notifier gérant l'ensemble des ids de produits favoris.
/// Toute modification est immédiatement persistée via [FavoritesRepository]
/// (voir core_providers.dart), ce qui garantit que les favoris survivent
/// à la fermeture de l'app.
///
/// Sécurité / robustesse : une panne de stockage local (LocalStorageException)
/// ne fait jamais planter l'app — l'état en mémoire reste utilisable, et
/// l'erreur est journalisée en mode debug uniquement (jamais affichée avec
/// son détail technique à l'utilisateur).
class FavoritesNotifier extends StateNotifier<Set<String>> {
  final Ref ref;

  FavoritesNotifier(this.ref) : super(<String>{}) {
    _loadFromDisk();
  }

  Future<void> _loadFromDisk() async {
    try {
      final repository = await ref.read(favoritesRepositoryProvider.future);
      state = await repository.loadFavoriteIds();
    } on AppException catch (e) {
      _logError('Chargement des favoris impossible', e);
      // On garde un état vide plutôt que de faire planter l'app.
    }
  }

  Future<void> _persist() async {
    try {
      final repository = await ref.read(favoritesRepositoryProvider.future);
      await repository.saveFavoriteIds(state);
    } on AppException catch (e) {
      _logError('Sauvegarde des favoris impossible', e);
      // L'état en mémoire reste correct pour la session en cours,
      // même si la persistance a échoué.
    }
  }

  void _logError(String context, Object error) {
    if (kDebugMode) {
      debugPrint('[FavoritesNotifier] $context: $error');
    }
  }

  bool isFavorite(String productId) => state.contains(productId);

  Future<void> toggle(String productId) async {
    if (state.contains(productId)) {
      state = {...state}..remove(productId);
    } else {
      state = {...state, productId};
    }
    await _persist();
  }

  Future<void> remove(String productId) async {
    if (!state.contains(productId)) return;
    state = {...state}..remove(productId);
    await _persist();
  }
}

/// PROVIDER 12 — favoritesProvider
/// Type   : StateNotifierProvider<FavoritesNotifier, Set<String>>
/// Rôle   : gère l'ajout/suppression des favoris ET déclenche leur
///          persistance locale via [FavoritesRepository]. C'est le seul
///          endroit où la logique métier des favoris est écrite.
/// Usage  : lu depuis le Catalogue et le Détail produit (icône cœur),
///          lu depuis l'écran Favoris pour l'affichage de la liste.
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier(ref);
});

/// PROVIDER 13 — favoriteProductsProvider
/// Type   : Provider<AsyncValue<List<Product>>>
/// Rôle   : croise les ids favoris avec la liste des produits chargés pour
///          fournir directement les objets Product favoris à l'écran Favoris.
final favoriteProductsProvider = Provider((ref) {
  final favoriteIds = ref.watch(favoritesProvider);
  final asyncProducts = ref.watch(productsProvider);
  return asyncProducts.whenData(
    (products) => products.where((p) => favoriteIds.contains(p.id)).toList(),
  );
});
