import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_colors.dart';
import 'presentation/screens/home_shell.dart';

void main() {
  runApp(
    // ProviderScope : racine obligatoire pour que tous les providers
    // Riverpod de l'application soient accessibles.
    const ProviderScope(child: KicksHubApp()),
  );
}

class KicksHubApp extends StatelessWidget {
  const KicksHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KicksHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: AppColors.surface,
        ),
      ),
      home: const HomeShell(),
    );
  }
}
