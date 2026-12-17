import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/data/food_catalog.dart';
import 'package:nutrivision/models/food_sample.dart';
import 'package:nutrivision/screens/analysis_screen.dart';
import 'package:nutrivision/services/meal_recognizer.dart';

// Réencode une image en PNG de 800 px, comme une copie redimensionnée.
Future<Uint8List> resizedCopy(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(),
    targetWidth: 800,
  );
  final image = (await codec.getNextFrame()).image;
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

// Image unie, sans rapport avec les plats de démo.
Future<Uint8List> plainImage(Color color) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(color, BlendMode.src);
  final image = await recorder.endRecording().toImage(100, 100);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final recognizer = SimulatedMealRecognizer();

  for (final sample in foodCatalog) {
    test('Une copie redimensionnée est reconnue : ${sample.proposedDish}',
        () async {
      final result =
          await recognizer.recognize(await resizedCopy(sample.assetPath));
      expect(result.dish, sample.proposedDish);
    });
  }

  test('Une image inconnue n\'est pas reconnue', () async {
    for (final color in [Colors.blue, Colors.brown, Colors.grey]) {
      final result = await recognizer.recognize(await plainImage(color));
      expect(result.dish, isNull);
      expect(result.suggestions, hasLength(foodCatalog.length));
    }
  });

  test('Un fichier illisible lève une erreur', () {
    expect(
      recognizer.recognize(Uint8List.fromList([1, 2, 3])),
      throwsA(anything),
    );
  });

  testWidgets('Plat non reconnu : le choix remplit le nom et la description',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AnalysisScreen(
          sample: FoodSample(
            id: 'photo',
            assetPath: 'assets/images/absente.jpg',
            proposedDish: '',
          ),
          recognition: RecognitionResult(
            dish: null,
            suggestions: ['Pizza', 'Tajine'],
          ),
        ),
      ),
    );
    expect(find.text('Plat non reconnu (simulation)'), findsOneWidget);

    await tester.tap(find.text('Pizza'));
    await tester.pump();

    expect(find.widgetWithText(TextFormField, 'Pizza'), findsOneWidget);
    expect(find.text(dishDescriptions['Pizza']!), findsOneWidget);
  });
}
