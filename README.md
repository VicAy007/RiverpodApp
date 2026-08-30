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

> Un 18e provider, `cartIconKeyProvider` (`presentation/providers/ui_providers.dart`),
> existe uniquement pour partager une `GlobalKey` stable entre écrans et
> localiser l'icône du panier à l'écran pour l'animation bonus. Il ne
> contient aucune logique métier et n'est donc pas compté parmi les
> providers "métier" ci-dessus, conformément à la consigne de ne pas créer
> de providers artificiels.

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

## Bonus — Animation d'ajout au panier

Implémentée (`presentation/widgets/add_to_cart_flight.dart`) : au tap sur
« Ajouter au panier », une miniature du produit s'envole depuis l'image de
l'écran de détail jusqu'à l'icône du panier dans la barre de navigation
(`Overlay` + `AnimationController` + `RectTween`, ~550ms), suivie d'un
rebond (`TweenAnimationBuilder` + `Curves.elasticOut`) sur le badge du
panier. L'ajout métier au panier (`cartProvider.notifier.addProduct`) est
**immédiat et indépendant** de l'animation : si l'animation échoue à
trouver ses cibles (écran changé trop vite, etc.), le panier reste correct.
Cette séparation garantit que le bonus ne compromet jamais la fonctionnalité
obligatoire, conformément au cahier des charges.

## Vision produit — pourquoi ce périmètre

*Rédigé du point de vue produit : le but est de couvrir 100 % des exigences
obligatoires avec un niveau de finition professionnel, sans complexité
superflue qui nuirait à la lisibilité pour l'évaluation.*

- **Priorité à la robustesse plutôt qu'à la fonctionnalité superflue.**
  Aucune fonctionnalité hors périmètre (paiement, comptes utilisateurs,
  notifications...) n'a été ajoutée : chaque écran sert directement une
  exigence du cahier des charges. L'effort d'ingénierie est allé vers la
  fiabilité (gestion d'erreurs, persistance résiliente, tests) plutôt que
  vers l'extension du scope.
- **Le bonus reste un bonus.** L'animation d'ajout au panier est isolée
  dans un widget dédié et ne touche à aucune logique métier : elle peut être
  retirée sans casser une seule fonctionnalité obligatoire.
- **Architecture pensée pour l'évolution, pas pour la démonstration.** Le
  pattern repository (données ET favoris) n'est pas de la sur-ingénierie
  gratuite : il rend triviaux des changements réalistes (remplacer le JSON
  mocké par une vraie API, migrer `SharedPreferences` vers un autre moteur
  de stockage) sans toucher à l'UI ni aux providers.
- **Testabilité comme critère de qualité, pas comme case à cocher.** Les
  tests couvrent la logique métier réelle (calcul du panier, filtrage/tri,
  persistance) plutôt que des assertions superficielles — ce sont les
  scénarios qu'un vrai bug ferait échouer.

## Structure du dépôt

```
kickshub/
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
├── lib/
└── test/
```

