import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/product.dart';
import '../providers/cart_providers.dart';
import '../providers/favorites_providers.dart';
import '../providers/product_providers.dart';
import '../widgets/async_value_view.dart';

class ProductDetailScreen extends ConsumerWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProducts = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Détail produit')),
      body: AsyncValueView(
        value: asyncProducts,
        onRetry: () => ref.invalidate(productsProvider),
        data: (products) {
          final product = _findById(products, productId);
          if (product == null) {
            return const Center(child: Text('Produit introuvable.'));
          }

          final isFavorite =
              ref.watch(favoritesProvider.select((ids) => ids.contains(product.id)));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.background,
                      child: const Icon(Icons.image_not_supported_outlined, size: 48),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.brand, style: const TextStyle(color: AppColors.muted)),
                        Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  IconButton(
                    iconSize: 30,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? AppColors.accent : AppColors.muted,
                    ),
                    onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  const SizedBox(width: 4),
                  Text('${product.rating} · ${product.category}'),
                ],
              ),
              const SizedBox(height: 16),
              Text('${product.price.toStringAsFixed(2)} €',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
              const SizedBox(height: 16),
              const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(product.description, style: const TextStyle(color: AppColors.muted, height: 1.4)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: product.inStock ? AppColors.primary : AppColors.muted,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                  label: Text(
                    product.inStock ? 'Ajouter au panier' : 'Indisponible',
                    style: const TextStyle(color: Colors.white),
                  ),
                  onPressed: product.inStock
                      ? () {
                          ref.read(cartProvider.notifier).addProduct(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${product.name} ajouté au panier')),
                          );
                        }
                      : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Product? _findById(List<Product> products, String id) {
  for (final p in products) {
    if (p.id == id) return p;
  }
  return null;
}
