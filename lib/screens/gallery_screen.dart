import 'package:flutter/material.dart';
import '../models/food_sample.dart';
import 'analysis_screen.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Plat de test provisoire. Ouijdane le remplacera par la vraie galerie.
    const sample = FoodSample(
      id: 's1',
      assetPath: 'assets/images/salade.jpg',
      proposedDish: 'Salade composée',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Galerie')),
      body: Center(
        child: FilledButton(
          // On passe l'objet choisi à l'écran suivant (séance 7).
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AnalysisScreen(sample: sample),
              ),
            );
          },
          child: const Text('Choisir "Salade composée" (test)'),
        ),
      ),
    );
  }
}