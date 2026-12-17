// À lancer sur un téléphone ou un émulateur :
//   flutter test integration_test/tflite_test.dart -d <appareil>
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nutrivision/services/photo_recognizer.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final (image, dish) in [
    ('pizza', 'Pizza'),
    ('harira', 'Harira'),
    ('salade', 'Salade composée'),
    ('couscous', null), // hésitation du modèle : non reconnu
  ]) {
    testWidgets('Le vrai modèle analyse $image.jpg', (tester) async {
      final data = await rootBundle.load('assets/images/$image.jpg');
      final watch = Stopwatch()..start();
      final result =
          await PhotoRecognizer().recognize(data.buffer.asUint8List());
      debugPrint('$image -> ${result.dish} ${result.confidence} '
          '${watch.elapsedMilliseconds} ms');
      expect(result.isSimulation, isFalse);
      expect(result.dish, dish);
    });
  }
}
