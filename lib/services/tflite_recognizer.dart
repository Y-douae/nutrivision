import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_litert/flutter_litert.dart';
import 'meal_recognizer.dart';

// VRAI modèle de deep learning (MobileNetV2), exécuté sur l'appareil.
// La photo n'est jamais envoyée sur Internet.
class TfliteMealRecognizer implements MealRecognizer {
  static const _modelPath = 'assets/models/nutrivision.tflite';

  // Une ligne par sortie du modèle, dans l'ordre de l'entraînement.
  // "?" = classe dont on ne connaît pas le nom : elle n'est jamais proposée.
  static const _labelsPath = 'assets/models/labels.txt';

  // Taille d'image attendue par le modèle.
  static const _size = 224;

  // En dessous de 60 % de confiance, on préfère dire "non reconnu".
  static const _minConfidence = 0.6;

  // Chargés une seule fois, à la première photo.
  static CompiledModel? _model;
  static List<String>? _labels;

  @override
  Future<RecognitionResult> recognize(Uint8List imageBytes) async {
    final labels = _labels ??= await _loadLabels();
    final model = _model ??= await _loadModel();

    // Une probabilité par classe ; leur somme vaut 1.
    final outputs = await model.runAsync([await _pixels(imageBytes)]);
    final scores = outputs.first;
    if (labels.length != scores.length) {
      throw StateError('labels.txt : ${labels.length} noms au lieu de '
          '${scores.length}');
    }
    return interpret(scores, labels);
  }

  // Transforme les probabilités en proposition pour l'utilisateur.
  static RecognitionResult interpret(
    List<double> scores,
    List<String> labels,
  ) {
    // Numéros des classes, de la plus probable à la moins probable.
    final ranking = List.generate(scores.length, (i) => i)
      ..sort((a, b) => scores[b].compareTo(scores[a]));
    final best = ranking.first;
    final recognized = scores[best] >= _minConfidence && labels[best] != '?';

    return RecognitionResult(
      dish: recognized ? labels[best] : null,
      confidence: recognized ? scores[best] : null,
      isSimulation: false,
      suggestions: ranking
          .map((i) => labels[i])
          .where((name) => name != '?')
          .take(3)
          .toList(),
    );
  }

  // Téléphone : le moteur d'exécution est inclus dans l'application.
  // Navigateur : il est téléchargé au premier usage (Internet requis).
  Future<CompiledModel> _loadModel() async {
    final data = await rootBundle.load(_modelPath);
    return CompiledModel.fromBufferAsync(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  }

  Future<List<String>> _loadLabels() async {
    final text = await rootBundle.loadString(_labelsPath);
    return text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  // Image -> 224 x 224 x 3 nombres de 0 à 255.
  // La mise à l'échelle vers [-1, 1] est déjà faite DANS le modèle.
  Future<Float32List> _pixels(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: _size,
      targetHeight: _size,
    );
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        final rgba = (await image.toByteData())!.buffer.asUint8List();
        final pixels = Float32List(_size * _size * 3);
        for (var i = 0; i < _size * _size; i++) {
          // Une zone transparente devient blanche.
          final white = 255 - rgba[i * 4 + 3];
          for (var c = 0; c < 3; c++) {
            pixels[i * 3 + c] = (rgba[i * 4 + c] + white).toDouble();
          }
        }
        return pixels;
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }
}
