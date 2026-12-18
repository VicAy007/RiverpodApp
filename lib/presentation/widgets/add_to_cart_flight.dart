import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Animation "vol vers le panier" (bonus du cahier des charges).
/// Anime une miniature du produit depuis sa position d'origine jusqu'à
/// l'icône du panier dans la barre de navigation, avec un rétrécissement
/// et un fondu progressifs. Purement visuel — n'a aucun effet sur l'état
/// métier (le produit est ajouté au panier indépendamment de l'animation).
Future<void> flyToCart({
  required BuildContext context,
  required GlobalKey sourceKey,
  required GlobalKey cartIconKey,
  required String imageUrl,
}) async {
  final overlayState = Overlay.of(context);

  final sourceBox = sourceKey.currentContext?.findRenderObject() as RenderBox?;
  final cartBox = cartIconKey.currentContext?.findRenderObject() as RenderBox?;

  // Si l'une des cibles n'est pas montée (ex: navigation trop rapide),
  // on abandonne silencieusement l'animation : l'ajout au panier reste
  // fonctionnel indépendamment de ce bonus visuel.
  if (sourceBox == null ||
      cartBox == null ||
      !sourceBox.attached ||
      !cartBox.attached) {
    return;
  }

  final sourceOffset = sourceBox.localToGlobal(Offset.zero);
  final sourceCenter = sourceOffset +
      Offset(sourceBox.size.width / 2, sourceBox.size.height / 2);
  final cartOffset = cartBox.localToGlobal(Offset.zero);
  final cartCenter =
      cartOffset + Offset(cartBox.size.width / 2, cartBox.size.height / 2);

  const startSize = 64.0;
  const endSize = 18.0;

  final startRect = Rect.fromCenter(
      center: sourceCenter, width: startSize, height: startSize);
  final endRect =
      Rect.fromCenter(center: cartCenter, width: endSize, height: endSize);

  final completer = Completer<void>();
  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (_) => _FlightWidget(
      startRect: startRect,
      endRect: endRect,
      imageUrl: imageUrl,
      onCompleted: () {
        entry.remove();
        if (!completer.isCompleted) completer.complete();
      },
    ),
  );

  overlayState.insert(entry);
  return completer.future;
}

class _FlightWidget extends StatefulWidget {
  final Rect startRect;
  final Rect endRect;
  final String imageUrl;
  final VoidCallback onCompleted;

  const _FlightWidget({
    required this.startRect,
    required this.endRect,
    required this.imageUrl,
    required this.onCompleted,
  });

  @override
  State<_FlightWidget> createState() => _FlightWidgetState();
}

class _FlightWidgetState extends State<_FlightWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Rect?> _rect;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550));

    // Trajectoire courbée (arc) plutôt qu'une ligne droite : on anime
    // séparément x et y avec des courbes différentes pour un effet "jeté".
    _rect = RectTween(begin: widget.startRect, end: widget.endRect).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInCubic),
    );
    _opacity = Tween<double>(begin: 1, end: 0.15).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.55, 1.0, curve: Curves.easeOut)),
    );

    _controller.forward().whenComplete(widget.onCompleted);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final rect = _rect.value ?? widget.endRect;
        return Positioned.fromRect(
          rect: rect,
          child: Opacity(
            opacity: _opacity.value,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(widget.imageUrl, fit: BoxFit.cover),
            ),
          ),
        );
      },
    );
  }
}
