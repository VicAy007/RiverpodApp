import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';

/// Notifier contenant TOUTE la logique métier du panier.
/// Le widget ne fait qu'appeler ces méthodes ; il ne manipule jamais
/// directement la liste.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addProduct(Product product) {
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      state = [
        for (final item in state)
          if (item.product.id == product.id)
            item.copyWith(quantity: item.quantity + 1)
          else
            item,
      ];
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
  }

  void removeProduct(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void incrementQuantity(String productId) {
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
  }

  void decrementQuantity(String productId) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    final current = state[index];
    if (current.quantity > 1) {
      state = [
        for (final item in state)
          if (item.product.id == productId)
            item.copyWith(quantity: item.quantity - 1)
          else
            item,
      ];
    } else {
      // Quantité déjà à 1 : on retire complètement l'article.
      removeProduct(productId);
    }
  }

  void clear() {
    state = [];
  }
}

/// PROVIDER 9 — cartProvider
/// Type   : StateNotifierProvider<CartNotifier, List<CartItem>>
/// Rôle   : source de vérité unique du panier (ajout, suppression,
///          quantités). Toute la logique métier vit dans [CartNotifier],
///          jamais dans les widgets.
/// Usage  : lu/modifié depuis l'écran Détail produit (ajout) et l'écran
///          Panier (suppression, +/-, affichage).
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

/// PROVIDER 10 — cartTotalProvider
/// Type   : Provider<double>
/// Rôle   : calcule le total du panier, dérivé de [cartProvider].
///          Se recalcule automatiquement à chaque changement du panier.
/// Usage  : affiché dans l'écran Panier et dans la barre de navigation.
final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<double>(0, (sum, item) => sum + item.subtotal);
});

/// PROVIDER 11 — cartItemCountProvider
/// Type   : Provider<int>
/// Rôle   : nombre total d'articles (somme des quantités), utilisé pour
///          le badge du panier dans l'AppBar.
final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
});
