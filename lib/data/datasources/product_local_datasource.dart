import 'dart:convert';
import '../../core/errors/app_exceptions.dart';
import '../models/product_model.dart';

/// Source de données "fake API" : simule un appel réseau asynchrone
/// (délai + parsing JSON) à partir d'un JSON local embarqué.
/// C'est la SEULE classe qui connaît le format brut des données.
/// Les widgets ne voient jamais ce JSON, et toute erreur de parsing est
/// convertie en [ProductFetchException] pour ne jamais exposer de détail
/// technique brut (FormatException, TypeError...) jusqu'à l'UI.
class ProductLocalDataSource {
  /// JSON brut simulant la réponse d'une API e-commerce de sneakers.
  static const String _rawJson = '''
  [
    {"id":"p1","name":"Air Pulse 90","brand":"Novarun","description":"Chaussure de running légère avec amorti réactif, idéale pour les longues distances.","price":129.99,"imageUrl":"https://picsum.photos/seed/p1/600/600","category":"Running","rating":4.6,"inStock":true},
    {"id":"p2","name":"Urban Glide","brand":"CityStep","description":"Sneaker lifestyle au design minimaliste, parfaite pour un usage quotidien.","price":89.5,"imageUrl":"https://picsum.photos/seed/p2/600/600","category":"Lifestyle","rating":4.2,"inStock":true},
    {"id":"p3","name":"HoopKing Pro","brand":"Skyball","description":"Chaussure de basketball haute avec maintien renforcé de la cheville.","price":159.0,"imageUrl":"https://picsum.photos/seed/p3/600/600","category":"Basketball","rating":4.8,"inStock":true},
    {"id":"p4","name":"TrailBlaze X","brand":"Novarun","description":"Semelle crantée pour terrains accidentés, imperméable et robuste.","price":139.99,"imageUrl":"https://picsum.photos/seed/p4/600/600","category":"Running","rating":4.4,"inStock":false},
    {"id":"p5","name":"Retro Classic 88","brand":"CityStep","description":"Réédition d'un modèle iconique des années 80, cuir premium.","price":109.0,"imageUrl":"https://picsum.photos/seed/p5/600/600","category":"Lifestyle","rating":4.7,"inStock":true},
    {"id":"p6","name":"CourtFlash Low","brand":"Skyball","description":"Version basse et légère pour un jeu rapide sur le terrain.","price":124.5,"imageUrl":"https://picsum.photos/seed/p6/600/600","category":"Basketball","rating":4.1,"inStock":true},
    {"id":"p7","name":"CloudStep Knit","brand":"Novarun","description":"Tige en tricot respirant et mousse ultra-légère.","price":99.99,"imageUrl":"https://picsum.photos/seed/p7/600/600","category":"Running","rating":4.3,"inStock":true},
    {"id":"p8","name":"Heritage Canvas","brand":"CityStep","description":"Modèle en toile inspiré du streetwear vintage.","price":74.0,"imageUrl":"https://picsum.photos/seed/p8/600/600","category":"Lifestyle","rating":3.9,"inStock":true},
    {"id":"p9","name":"SlamDunk Elite","brand":"Skyball","description":"Amorti double densité pour les sauts répétés en match.","price":179.99,"imageUrl":"https://picsum.photos/seed/p9/600/600","category":"Basketball","rating":4.9,"inStock":true},
    {"id":"p10","name":"Featherlight Racer","brand":"Novarun","description":"Chaussure de compétition ultra légère pour le marathon.","price":149.0,"imageUrl":"https://picsum.photos/seed/p10/600/600","category":"Running","rating":4.5,"inStock":true}
  ]
  ''';

  /// Simule un appel réseau : latence + décodage JSON.
  /// Toute erreur de parsing/format est capturée et remplacée par une
  /// exception applicative "safe" (voir core/errors).
  Future<List<ProductModel>> getProducts() async {
    try {
      await Future<dynamic>.delayed(const Duration(milliseconds: 900));

      final decoded = jsonDecode(_rawJson);
      if (decoded is! List) {
        throw const ProductFetchException();
      }

      return decoded
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on AppException {
      rethrow;
    } catch (_) {
      // On n'expose jamais le message d'erreur brut (FormatException,
      // TypeError, etc.) : uniquement le message applicatif générique.
      throw const ProductFetchException();
    }
  }
}
