import 'package:flutter/foundation.dart';import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/app_exceptions.dart';

/// Widget générique qui factorise l'affichage des 3 états d'un AsyncValue
/// (loading / data / error), pour ne pas dupliquer ce code dans chaque écran.
///
/// Sécurité : en mode release, seul le message "safe" porté par une
/// [AppException] (ou un message générique) est affiché à l'utilisateur.
/// Le détail technique brut (stack trace, type d'exception tiers) n'est
/// jamais montré, et n'est journalisé qu'en mode debug.
class AsyncValueView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final String emptyMessage;
  final VoidCallback? onRetry;

  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.emptyMessage = 'Aucune donnée disponible.',
    this.onRetry,
  });

  String _safeMessage(Object error) {
    if (error is AppException) return error.message;
    return 'Une erreur est survenue. Merci de réessayer.';
  }

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (error, stackTrace) {
        if (kDebugMode) {
          debugPrint('[AsyncValueView] $error\n$stackTrace');
        }
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: AppColors.error, size: 40),
                const SizedBox(height: 12),
                Text(
                  _safeMessage(error),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: onRetry, child: const Text('Réessayer')),
                ],
              ],
            ),
          ),
        );
      },
      data: (value) => data(value),
    );
  }
}
