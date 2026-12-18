import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../providers/cart_providers.dart';
import '../providers/ui_providers.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

/// Coquille principale : gère uniquement la navigation entre les 4 écrans.
/// L'onglet actuellement sélectionné est un état local simple (pas besoin
/// de Riverpod ici, ce n'est pas une donnée métier partagée).
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _titles = ['KicksHub', 'Favoris', 'Panier', 'Profil'];

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartItemCountProvider);
    final cartIconKey = ref.watch(cartIconKeyProvider);

    final screens = const [
      CatalogScreen(),
      FavoritesScreen(),
      CartScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_titles[_index]),
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.primary,
      ),
      body: SafeArea(child: screens[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Catalogue'),
          const NavigationDestination(
              icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favoris'),
          NavigationDestination(
            // La clé sert de cible géométrique à l'animation "vol vers le
            // panier" (bonus) déclenchée depuis l'écran Détail produit.
            icon: KeyedSubtree(
              key: cartIconKey,
              child: _BouncingCartBadge(count: cartCount),
            ),
            selectedIcon: const Icon(Icons.shopping_bag),
            label: 'Panier',
          ),
          const NavigationDestination(
              icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

/// Petit rebond (scale) sur le badge du panier à chaque fois que le nombre
/// d'articles change — renforce le retour visuel de l'ajout, en complément
/// de l'animation de vol.
class _BouncingCartBadge extends StatelessWidget {
  final int count;

  const _BouncingCartBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(count),
      tween: Tween(begin: count > 0 ? 1.3 : 1.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Badge(
        label: Text('$count'),
        isLabelVisible: count > 0,
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
