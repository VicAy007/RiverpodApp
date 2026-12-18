import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/sort_option.dart';
import '../providers/product_providers.dart';

/// Barre de filtrage (par catégorie, chips horizontales) + tri (menu).
/// Widget "bête" : lit et modifie uniquement l'état via ref, aucune
/// logique de filtrage/tri n'est écrite ici (elle vit dans
/// filteredSortedProductsProvider).
class FilterSortBar extends ConsumerWidget {
  const FilterSortBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(availableCategoriesProvider);
    final selectedCategory = ref.watch(categoryFilterProvider);
    final sortOption = ref.watch(sortOptionProvider);

    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _CategoryChip(
                label: 'Toutes',
                selected: selectedCategory == null,
                onTap: () => ref.read(categoryFilterProvider.notifier).state = null,
              ),
              for (final category in categories)
                _CategoryChip(
                  label: category,
                  selected: selectedCategory == category,
                  onTap: () => ref.read(categoryFilterProvider.notifier).state = category,
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Icon(Icons.sort, size: 18, color: AppColors.muted),
              const SizedBox(width: 6),
              DropdownButton<SortOption>(
                value: sortOption,
                underline: const SizedBox.shrink(),
                items: SortOption.values
                    .map((opt) => DropdownMenuItem(value: opt, child: Text(opt.label)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    ref.read(sortOptionProvider.notifier).state = value;
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(color: selected ? Colors.white : AppColors.primary),
        backgroundColor: AppColors.surface,
      ),
    );
  }
}
