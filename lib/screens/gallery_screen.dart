import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/food_catalog.dart';
import '../models/food_sample.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_image.dart';
import '../widgets/page_body.dart';
import '../widgets/responsive_grid.dart';
import 'analysis_screen.dart';

// StatefulWidget car les boutons sont désactivés pendant le choix d'une photo.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final picker = ImagePicker();

  // true pendant le choix de la photo.
  bool isBusy = false;

  // Prend ou importe une photo, puis ouvre l'écran d'analyse :
  // c'est lui qui la fait analyser par le modèle IA.
  Future<void> pickPhoto(ImageSource source) async {
    setState(() => isBusy = true);
    try {
      final photo = await picker.pickImage(
        source: source,
        imageQuality: 85,
        // Photo réduite : une ligne SQLite trop lourde (plus de 2 Mo sur
        // Android) ne peut plus être relue.
        maxWidth: 1280,
        maxHeight: 1280,
      );
      if (photo == null || !mounted) return; // l'utilisateur a annulé

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AnalysisScreen(selectedImage: photo),
        ),
      );
    } on PlatformException {
      showMessage('Accès à la caméra ou aux photos impossible.');
    } finally {
      if (mounted) setState(() => isBusy = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un repas')),
      body: Column(
        children: [
          if (isBusy) const LinearProgressIndicator(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 8, bottom: 32),
              child: PageBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildPhotoPanel(),
                    const SizedBox(height: 32),
                    Text('Photos de démonstration', style: text.titleLarge),
                    const SizedBox(height: 4),
                    const Text(
                      'Choisissez une photo : une simulation locale '
                      'proposera le plat.',
                    ),
                    const SizedBox(height: 16),
                    ResponsiveGrid(
                      children: [
                        for (final (index, sample) in foodCatalog.indexed)
                          buildTile(sample, 'Exemple ${index + 1}'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Panneau "Votre photo" : caméra et import.
  Widget buildPhotoPanel() {
    final text = Theme.of(context).textTheme;
    // Caméra masquée là où elle n'est pas gérée (ex. Windows).
    final hasCamera = picker.supportsImageSource(ImageSource.camera);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Votre photo', style: text.titleLarge),
          const SizedBox(height: 4),
          const Text('Le plat est analysé sur votre appareil.'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (hasCamera)
                FilledButton.icon(
                  onPressed:
                      isBusy ? null : () => pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Prendre une photo'),
                ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.green,
                ),
                onPressed:
                    isBusy ? null : () => pickPhoto(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Importer une image'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Une photo de démonstration cliquable avec son étiquette.
  Widget buildTile(FoodSample sample, String label) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        // On passe l'image choisie à l'écran d'analyse (séance 7).
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AnalysisScreen(sample: sample)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: MealImage(assetPath: sample.assetPath),
            ),
          ),
          const SizedBox(height: 6),
          Text(label),
        ],
      ),
    );
  }
}
