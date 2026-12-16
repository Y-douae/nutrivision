import 'package:flutter/material.dart';
import '../data/food_catalog.dart';
import 'analysis_screen.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choisir une image')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Choisissez une photo de démonstration. '
              'Le plat sera proposé par une simulation locale.',
            ),
          ),
          Expanded(
            // LayoutBuilder : 2 colonnes sur téléphone,
            // 3 sur grand écran (chapitre 5).
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 600 ? 3 : 2;

                // GridView.builder : construit les cases à la demande.
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: foodCatalog.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final sample = foodCatalog[index];
                    return buildTile(context, sample.assetPath, index, () {
                      // On passe l'image choisie à l'écran d'analyse (séance 7).
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AnalysisScreen(sample: sample),
                        ),
                      );
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Une case de la grille : image cliquable + numéro.
  Widget buildTile(
    BuildContext context,
    String assetPath,
    int index,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              assetPath,
              fit: BoxFit.cover,
              // Cas "image absente" demandé par le sujet.
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  alignment: Alignment.center,
                  child: const Text('Image indisponible'),
                );
              },
            ),
            // Petite étiquette en bas : "Exemple 1", "Exemple 2"...
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Exemple ${index + 1}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}