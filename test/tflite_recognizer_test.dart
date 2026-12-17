import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/data/food_catalog.dart';
import 'package:nutrivision/models/food_sample.dart';
import 'package:nutrivision/screens/analysis_screen.dart';
import 'package:nutrivision/services/tflite_recognizer.dart';

void main() {
  const labels = ['?', 'Burger', 'Pizza', 'Harira'];

  test('La classe la plus probable est proposée avec sa confiance', () {
    final r = TfliteMealRecognizer.interpret([0.05, 0.1, 0.8, 0.05], labels);
    expect(r.dish, 'Pizza');
    expect(r.confidence, 0.8);
    expect(r.isSimulation, isFalse);
    expect(r.suggestions, ['Pizza', 'Burger', 'Harira']);
  });

  test('Confiance trop faible : non reconnu', () {
    final r = TfliteMealRecognizer.interpret([0.1, 0.2, 0.5, 0.2], labels);
    expect(r.dish, isNull);
    expect(r.suggestions.first, 'Pizza');
  });

  test('Une classe sans nom connu n\'est jamais proposée', () {
    final r = TfliteMealRecognizer.interpret([0.9, 0.05, 0.03, 0.02], labels);
    expect(r.dish, isNull);
    expect(r.suggestions, isNot(contains('?')));
  });

  test('labels.txt : 9 lignes, et une description pour chaque plat', () {
    final lines = File('assets/models/labels.txt').readAsLinesSync();
    expect(lines, hasLength(9));
    for (final name in lines.where((l) => l != '?')) {
      expect(dishDescriptions, contains(name));
    }
  });

  testWidgets('L\'écran distingue le modèle IA de la simulation',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: AnalysisScreen(
        sample: const FoodSample(
          id: 'photo',
          assetPath: 'assets/images/pizza.jpg',
          proposedDish: 'Pizza',
        ),
        recognition:
            TfliteMealRecognizer.interpret([0.05, 0.1, 0.8, 0.05], labels),
      ),
    ));
    expect(find.text('Plat reconnu (modèle IA) : Pizza'), findsOneWidget);
    expect(find.text('Confiance du modèle : 80 %'), findsOneWidget);
    expect(find.textContaining('simulation'), findsNothing);
  });
}
