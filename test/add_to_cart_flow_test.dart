import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kickshub/main.dart';

void main() {
  testWidgets('Adding a product from the detail screen updates the cart badge', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KicksHubApp()));
    // Laisse le FutureProvider des produits (délai simulé 900ms) se résoudre.
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Ouvre le détail du premier produit du catalogue.
    await tester.tap(find.text('Air Pulse 90').first);
    await tester.pumpAndSettle();

    expect(find.text('Ajouter au panier'), findsOneWidget);

    // Déclenche l'ajout (+ animation de vol vers le panier).
    await tester.tap(find.text('Ajouter au panier'));
    await tester.pump(); // démarre l'animation
    // Avance le temps jusqu'à la fin de l'animation (~550ms) + marge.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Le panier doit contenir 1 article, quel que soit le rendu exact
    // de l'animation (celle-ci est purement visuelle).
    expect(find.text('1'), findsWidgets);
    expect(find.text('Air Pulse 90 ajouté au panier'), findsOneWidget);
  });
}
