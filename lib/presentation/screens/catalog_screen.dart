import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../providers/product_providers.dart';
import '../widgets/async_value_view.dart';
import '../widgets/filter_sort_bar.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncFilteredProducts = ref.watch(filteredSortedProductsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            maxLength: kMaxSearchQueryLength,
            decoration: InputDecoration(
              hintText: 'Rechercher une sneaker, une marque...',
              prefixIcon: const Icon(Icons.search),
              counterText: '',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
            onChanged: (value) => setSearchQuery(ref, value),
          ),
        ),
        const FilterSortBar(),
        const SizedBox(height: 4),
        Expanded(
          child: AsyncValueView(
            value: asyncFilteredProducts,
            onRetry: () => ref.invalidate(productsProvider),
            data: (products) {
              if (products.isEmpty) {
                return const Center(
                    child:
                        Text('Aucun produit ne correspond à votre recherche.'));
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.62,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) =>
                                ProductDetailScreen(productId: product.id)),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
