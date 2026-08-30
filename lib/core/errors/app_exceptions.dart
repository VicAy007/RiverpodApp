/// Hiérarchie d'exceptions applicatives.
/// Objectif sécurité : ne jamais exposer à l'utilisateur final le détail
/// technique brut d'une erreur (stack trace, message de plateforme...).
/// Chaque exception porte un [message] déjà "safe" pour l'UI.
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Erreur survenue lors de la récupération des produits (source distante
/// ou fake API).
class ProductFetchException extends AppException {
  const ProductFetchException([super.message = 'Impossible de charger les produits pour le moment.']);
}

/// Erreur survenue lors d'une opération de lecture/écriture locale
/// (SharedPreferences pour les favoris, par exemple).
class LocalStorageException extends AppException {
  const LocalStorageException([super.message = 'Impossible d\'accéder au stockage local.']);
}

/// Erreur générique de repli, utilisée quand le type d'erreur n'est pas
/// identifié explicitement. Évite de propager l'exception brute d'un
/// package tiers jusqu'à l'UI.
class UnknownAppException extends AppException {
  const UnknownAppException([super.message = 'Une erreur inattendue est survenue.']);
}
