import 'package:flutter/foundation.dart';
import 'meal_recognizer.dart';
import 'tflite_recognizer.dart';

// Vrai modèle si possible, sinon simulation locale.
class PhotoRecognizer implements MealRecognizer {
  final MealRecognizer _model = TfliteMealRecognizer();
  final MealRecognizer _simulation = SimulatedMealRecognizer();

  @override
  Future<RecognitionResult> recognize(Uint8List imageBytes) async {
    try {
      return await _model.recognize(imageBytes);
    } catch (error) {
      // L'écran indiquera clairement "simulation" dans ce cas.
      debugPrint('Modèle IA indisponible : $error');
      return _simulation.recognize(imageBytes);
    }
  }
}
