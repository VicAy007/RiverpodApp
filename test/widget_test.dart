import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kickshub/main.dart';

void main() {
  testWidgets('KicksHub app launches and shows the catalog shell', (WidgetTester tester) async {
    // Build the real app inside a ProviderScope, exactly as in main.dart.
    await tester.pumpWidget(const ProviderScope(child: KicksHubApp()));

    // First frame: the product list is still loading (FutureProvider),
    // so we should see a loading indicator, not an empty screen.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Bottom navigation with the 4 required screens must be present.
    expect(find.text('Catalogue'), findsOneWidget);
    expect(find.text('Favoris'), findsOneWidget);
    expect(find.text('Panier'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    // Let the mocked async product fetch (900ms delay) complete.
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Once loaded, at least one product card should be rendered.
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Air Pulse 90'), findsOneWidget);
  });

  testWidgets('Navigating to the Cart tab shows the empty cart message', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KicksHubApp()));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    await tester.tap(find.text('Panier'));
    await tester.pumpAndSettle();

    expect(find.text('Votre panier est vide.'), findsOneWidget);
  });
}
