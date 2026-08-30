/// Options de tri disponibles pour le catalogue.
enum SortOption {
  none('Par défaut'),
  priceAsc('Prix croissant'),
  priceDesc('Prix décroissant'),
  ratingDesc('Meilleures notes'),
  nameAsc('Nom (A-Z)');

  final String label;
  const SortOption(this.label);
}
