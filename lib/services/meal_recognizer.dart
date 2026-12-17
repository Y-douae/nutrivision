import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import '../data/food_catalog.dart';

// Résultat de l'analyse d'une image.
class RecognitionResult {
  // Plat reconnu, ou null si aucun plat n'est assez probable.
  final String? dish;

  // Plats du catalogue, du plus ressemblant au moins ressemblant.
  final List<String> suggestions;

  // Confiance du modèle entre 0 et 1 ; null pour la simulation.
  final double? confidence;

  // false seulement si le vrai modèle IA a été exécuté.
  final bool isSimulation;

  const RecognitionResult({
    required this.dish,
    required this.suggestions,
    this.confidence,
    this.isSimulation = true,
  });
}

// Contrat commun à la simulation et au vrai modèle (tflite_recognizer.dart).
abstract class MealRecognizer {
  Future<RecognitionResult> recognize(Uint8List imageBytes);
}

// SIMULATION locale : aucun modèle IA n'est exécuté.
// On réduit l'image à une grille de 16 x 16 couleurs, puis on la compare aux
// images de démo. Seule une image (quasi) identique à une démo est reconnue.
class SimulatedMealRecognizer implements MealRecognizer {
  static const _gridSize = 16;

  // Chaque case de la grille = moyenne d'un bloc de 8 x 8 pixels.
  static const _blockSize = 8;

  // Écart moyen maximal par couleur (0 = identique, 255 = opposé).
  static const _maxDistance = 12.0;

  // Grilles des images de démo, calculées une seule fois (plat -> grille).
  static Map<String, List<int>>? _references;

  @override
  Future<RecognitionResult> recognize(Uint8List imageBytes) async {
    final grid = await _colorGrid(imageBytes);
    final references = _references ??= await _loadReferences();

    final distances = references.map(
      (dish, reference) => MapEntry(dish, _distance(grid, reference)),
    );
    final dishes = distances.keys.toList()
      ..sort((a, b) => distances[a]!.compareTo(distances[b]!));

    final recognized =
        dishes.isNotEmpty && distances[dishes.first]! <= _maxDistance;
    return RecognitionResult(
      dish: recognized ? dishes.first : null,
      suggestions: dishes,
    );
  }

  Future<Map<String, List<int>>> _loadReferences() async {
    final result = <String, List<int>>{};
    for (final sample in foodCatalog) {
      final data = await rootBundle.load(sample.assetPath);
      result[sample.proposedDish] = await _colorGrid(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    }
    return result;
  }

  // Décode l'image en 128 x 128, puis calcule la couleur moyenne (rouge,
  // vert, bleu) de chaque bloc : le résultat dépend peu de la taille d'origine.
  // Lève une exception si le fichier n'est pas une image lisible.
  Future<List<int>> _colorGrid(Uint8List bytes) async {
    const size = _gridSize * _blockSize;
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: size,
      targetHeight: size,
    );
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        final pixels = (await image.toByteData())!.buffer.asUint8List();
        final grid = List.filled(_gridSize * _gridSize * 3, 0);
        for (var y = 0; y < size; y++) {
          for (var x = 0; x < size; x++) {
            final cell = (y ~/ _blockSize) * _gridSize + x ~/ _blockSize;
            // 4 valeurs par pixel (RGBA) : on ignore la transparence.
            for (var c = 0; c < 3; c++) {
              grid[cell * 3 + c] += pixels[(y * size + x) * 4 + c];
            }
          }
        }
        return [for (final sum in grid) sum ~/ (_blockSize * _blockSize)];
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  // Moyenne des écarts entre deux grilles.
  double _distance(List<int> a, List<int> b) {
    var total = 0;
    for (var i = 0; i < a.length; i++) {
      total += (a[i] - b[i]).abs();
    }
    return total / a.length;
  }
}
