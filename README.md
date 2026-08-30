# KicksHub — App e-commerce Flutter & Riverpod

Application e-commerce de sneakers construite avec **Flutter** et **Riverpod** comme
unique solution de state management, dans une architecture en couches
(Clean-Architecture-like) : `presentation → domain → data`.

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Architecture](#architecture)
- [Providers Riverpod](#providers-riverpod-17)
- [Sécurité & robustesse](#sécurité--robustesse)
- [Lancer le projet](#lancer-le-projet)
- [Tests](#tests)
- [Structure du dépôt](#structure-du-dépôt)

## Fonctionnalités

- **Catalogue** : liste de produits (grille), recherche texte, filtrage par
  catégorie, tri (prix, note, nom).
- **Détail produit** : image, description, prix, note, action « Ajouter au
  panier » et bascule favori.
- **Panier** : ajout, suppression, incrémentation/décrémentation de
  quantité, calcul du total et du nombre d'articles.
- **Favoris** : ajout/suppression, liste dédiée, **persistance locale**
  (survit à la fermeture de l'app) via `SharedPreferences`.
- **Profil utilisateur** : écran dédié, données mockées.
- **Gestion asynchrone complète** : `AsyncValue` (loading / data / error)
  pour le chargement des produits, avec retry en cas d'erreur.

## Architecture

```
lib/
├── main.dart                          # point d'entrée, ProviderScope
├── core/
│   ├── constants/app_colors.dart
│   ├── errors/app_exceptions.dart     # hiérarchie d'exceptions "safe"
│   └── utils/sort_option.dart
├── data/                              # détails techniques (JSON, SharedPreferences)
│   ├── models/product_model.dart
│   ├── datasources/
│   │   ├── product_local_datasource.dart      # fake API (JSON local + délai)
│   │   └── favorites_local_datasource.dart    # accès brut à SharedPreferences
│   └── repositories/
│       ├── product_repository_impl.dart
│       └── favorites_repository_impl.dart
├── domain/                            # cœur métier, aucune dépendance externe
│   ├── entities/{product,cart_item,user_profile}.dart
│   └── repositories/{product_repository,favorites_repository}.dart   # abstractions
└── presentation/
    ├── providers/                     # état Riverpod (voir tableau ci-dessous)
    ├── screens/                       # catalog, product_detail, cart, favorites, profile, home_shell
    └── widgets/                       # product_card, filter_sort_bar, cart_item_tile, async_value_view
```

**Flux de dépendance strict** :

```
UI (ConsumerWidget)
   ↓ ref.watch / ref.read
Provider Riverpod (état + orchestration)
   ↓
Repository (abstraction, domain/repositories)
   ↓
DataSource (implémentation concrète, data/datasources)
```

Les widgets ne connaissent **jamais** `SharedPreferences` ni le JSON brut des
produits : ils ne parlent qu'aux providers. Le domaine (`domain/`) ne dépend
d'aucun package Flutter/tiers, ce qui le rend testable en isolation.

## Providers Riverpod (17)

| # | Provider | Type | Rôle |
|---|---|---|---|
| 1 | `sharedPreferencesProvider` | `FutureProvider<SharedPreferences>` | instance unique, base de la persistance |
| 2 | `productLocalDataSourceProvider` | `Provider` | source de données produits mockée |
| 3 | `productRepositoryProvider` | `Provider<ProductRepository>` | abstraction injectée (inversion de dépendance) |
| 4 | `favoritesLocalDataSourceProvider` | `FutureProvider` | accès bas niveau aux favoris persistés |
| 5 | `favoritesRepositoryProvider` | `FutureProvider<FavoritesRepository>` | abstraction de persistance des favoris |
| 6 | `productsProvider` | `FutureProvider<List<Product>>` | chargement asynchrone → `AsyncValue` |
| 7 | `categoryFilterProvider` | `StateProvider<String?>` | catégorie sélectionnée |
| 8 | `sortOptionProvider` | `StateProvider<SortOption>` | option de tri sélectionnée |
| 9 | `searchQueryProvider` | `StateProvider<String>` | texte de recherche (borné en longueur) |
| 10 | `filteredSortedProductsProvider` | `Provider<AsyncValue<List<Product>>>` | combine 6+7+8+9, recalcul auto |
| 11 | `availableCategoriesProvider` | `Provider<List<String>>` | catégories disponibles, dérivées des produits |
| 12 | `cartProvider` | `StateNotifierProvider<CartNotifier, List<CartItem>>` | logique métier complète du panier |
| 13 | `cartTotalProvider` | `Provider<double>` | total dérivé du panier |
| 14 | `cartItemCountProvider` | `Provider<int>` | nombre d'articles, pour le badge |
| 15 | `favoritesProvider` | `StateNotifierProvider<FavoritesNotifier, Set<String>>` | favoris + déclenchement de la persistance |
| 16 | `favoriteProductsProvider` | `Provider<AsyncValue<List<Product>>>` | favoris croisés avec les produits |
| 17 | `userProfileProvider` | `Provider<UserProfile>` | profil utilisateur mocké |

### Comment Riverpod est utilisé

- **`FutureProvider` + `AsyncValue`** pour toute donnée asynchrone
  (`productsProvider`, `favoritesLocalDataSourceProvider`,
  `favoritesRepositoryProvider`). L'UI gère systématiquement `loading`,
  `data` et `error` via le widget partagé `AsyncValueView`.
- **`StateNotifierProvider`** pour tout état métier avec des règles de
  transition (panier, favoris) : la logique vit dans le `StateNotifier`,
  jamais dans le widget.
- **`StateProvider`** pour de l'état UI simple et synchrone (filtre,
  tri, recherche).
- **`Provider`** pour toute valeur dérivée/calculée (total du panier,
  produits filtrés, injection de dépendances). Ces providers se
  recalculent automatiquement dès qu'une dépendance change (`ref.watch`).
- **`select`** est utilisé dans `ProductCard` et `ProductDetailScreen` pour
  ne reconstruire un widget que lorsque la donnée qui le concerne
  vraiment change (le statut favori d'*un* produit), plutôt qu'à chaque
  modification de l'ensemble des favoris.

## Sécurité & robustesse

- **Aucune fuite de détail technique vers l'UI.** Toute exception levée par
  une source de données (parsing JSON, `SharedPreferences`) est capturée et
  convertie en exception applicative *safe* (`core/errors/app_exceptions.dart`)
  avant de remonter à la couche présentation. `AsyncValueView` n'affiche que
  ce message *safe* ; le détail brut (stack trace, type d'exception tiers)
  n'est journalisé qu'en mode debug (`kDebugMode`), jamais affiché à
  l'utilisateur en production.
- **Résilience de la persistance.** Une panne de `SharedPreferences`
  (stockage plein, erreur plateforme) ne fait jamais planter l'app : l'état
  des favoris reste utilisable en mémoire pour la session en cours.
- **Entités immuables et validées.** `Product` et `CartItem` sont `@immutable`,
  avec des `assert` sur les invariants (prix ≥ 0, note entre 0 et 5,
  quantité > 0) et une égalité par valeur (`==`/`hashCode`), ce qui évite les
  états incohérents et les rebuilds inutiles.
- **Entrées utilisateur bornées.** Le champ de recherche est limité en
  longueur côté UI (`maxLength`) *et* côté état (`kMaxSearchQueryLength`),
  en défense en profondeur.
- **Aucun secret dans le dépôt.** `.gitignore` exclut explicitement les
  fichiers de configuration sensibles (`key.properties`, `google-services.json`,
  `.env`...). Ce projet ne contient aucune clé d'API — les données sont
  mockées localement.
- **Analyse statique stricte.** `analysis_options.yaml` active
  `strict-casts`, `strict-inference`, `strict-raw-types` et des règles de
  lint supplémentaires (pas de fuite de `Stream`/`Sink`, pas de logique dans
  `createState`, etc.).

## Lancer le projet

```bash
flutter pub get
flutter run
```

> Sur Windows, si `flutter pub get` signale un problème de symlink lors de
> l'installation de plugins, activez le Mode développeur
> (`start ms-settings:developers`) puis relancez la commande.

## Tests

```bash
flutter test
```

Le dossier `test/` couvre :

- `cart_notifier_test.dart` — logique métier du panier (ajout, quantités,
  suppression, total, compteur), en isolation via `ProviderContainer`.
- `filtered_products_test.dart` — filtrage par catégorie/recherche et tri,
  avec `productsProvider` surchargé pour ne pas dépendre de la couche data.
- `favorites_repository_test.dart` — persistance des favoris via
  `SharedPreferences.setMockInitialValues`, sans dépendre de Riverpod.
- `widget_test.dart` — smoke test de l'app complète (navigation, chargement,
  panier vide).

## Structure du dépôt

```
kickshub/
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
├── lib/
└── test/
```

## Bonus

Une animation sur l'ajout au panier peut être ajoutée ultérieurement
(ex: `Hero` animation ou `AnimatedScale` sur le bouton) sans impact sur les
fonctionnalités obligatoires ci-dessus.
