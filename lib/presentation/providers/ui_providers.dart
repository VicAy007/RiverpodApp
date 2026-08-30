import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider purement "UI" (pas de logique métier) : expose une [GlobalKey]
/// stable pointant vers l'icône du panier dans la barre de navigation.
/// Elle sert uniquement de cible géométrique pour l'animation "vol vers
/// le panier" (bonus) — elle ne transite aucune donnée métier.
final cartIconKeyProvider = Provider<GlobalKey>((ref) => GlobalKey());
