import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/sort_option.dart';
import '../../domain/entities/product.dart';
import 'core_providers.dart';

/// PROVIDER 4 — productsProvider
/// Type   : FutureProvider<List<Product>>
/// Rôle   : charge la liste des produits de façon asynchrone via le
///          repository. C'est la source de vérité de l'état
///          loading / data / error pour le catalogue (AsyncValue natif).
/// Usage  : consommé par [filteredSortedProductsProvider] et par
///          l'écran Catalogue pour afficher loading/erreur/données.
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.fetchProducts();
});

/// PROVIDER 5 — categoryFilterProvider
/// Type   : StateProvider<String?>
/// Rôle   : conserve la catégorie actuellement sélectionnée par l'utilisateur
///          (null = "Toutes"). Simple état synchrone, modifié par un tap.
/// Usage  : lu par [filteredSortedProductsProvider], modifié par la barre de
///          filtres du catalogue.
final categoryFilterProvider = StateProvider<String?>((ref) => null);

/// PROVIDER 6 — sortOptionProvider
/// Type   : StateProvider<SortOption>
/// Rôle   : conserve l'option de tri actuellement choisie.
/// Usage  : lu par [filteredSortedProductsProvider], modifié depuis le menu
///          de tri du catalogue.
final sortOptionProvider = StateProvider<SortOption>((ref) => SortOption.none);

/// Longueur maximale acceptée pour une requête de recherche.
/// Défense en profondeur : même si l'UI limite déjà la saisie (maxLength),
/// on borne aussi la donnée côté état pour éviter tout traitement inutile
/// sur une chaîne anormalement longue.
const kMaxSearchQueryLength = 60;

/// PROVIDER 7 — searchQueryProvider
/// Type   : StateProvider<String>
/// Rôle   : terme de recherche texte saisi par l'utilisateur, toujours
///          borné en longueur avant d'être stocké dans l'état.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Applique une requête de recherche de façon sûre (trim + troncature).
void setSearchQuery(WidgetRef ref, String rawValue) {
  final safeValue = rawValue.length > kMaxSearchQueryLength
      ? rawValue.substring(0, kMaxSearchQueryLength)
      : rawValue;
  ref.read(searchQueryProvider.notifier).state = safeValue;
}

/// PROVIDER 8 — filteredSortedProductsProvider
/// Type   : Provider<AsyncValue<List<Product>>>
/// Rôle   : combine productsProvider (async) + filtre catégorie + recherche
///          + tri, pour produire la liste finale à afficher. Recalculé
///          automatiquement dès qu'une de ses dépendances change.
/// Usage  : seul provider écouté par l'écran Catalogue pour l'affichage.
final filteredSortedProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final asyncProducts = ref.watch(productsProvider);
  final category = ref.watch(categoryFilterProvider);
  final sort = ref.watch(sortOptionProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return asyncProducts.whenData((products) {
    var result = products.where((p) {
      final matchesCategory = category == null || p.category == category;
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (sort) {
      case SortOption.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.ratingDesc:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.nameAsc:
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.none:
        break;
    }

    return result;
  });
});

/// Liste des catégories disponibles, dérivée des produits chargés.
/// Type   : Provider<List<String>>
final availableCategoriesProvider = Provider<List<String>>((ref) {
  final asyncProducts = ref.watch(productsProvider);
  return asyncProducts.maybeWhen(
    data: (products) => products.map((p) => p.category).toSet().toList()..sort(),
    orElse: () => <String>[],
  );
});
