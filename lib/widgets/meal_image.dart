import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/food_entry.dart';
import '../theme/app_theme.dart';

// Affiche une image de démo (asset) ou une photo de l'utilisateur
// (octets enregistrés dans la base SQLite).
class MealImage extends StatelessWidget {
  final String assetPath;
  final Uint8List? bytes;
  final double? height;

  const MealImage({super.key, this.assetPath = '', this.bytes, this.height});

  // Image d'un repas enregistré : sa photo si elle existe, sinon son asset.
  MealImage.entry(FoodEntry entry, {super.key, this.height})
      : assetPath = entry.assetPath,
        bytes = entry.imageBytes;

  @override
  Widget build(BuildContext context) {
    final ImageProvider? provider;
    if (bytes != null) {
      provider = MemoryImage(bytes!);
    } else if (assetPath.isNotEmpty) {
      provider = AssetImage(assetPath);
    } else {
      provider = null;
    }

    // Fond visible derrière une image transparente ou absente.
    return ColoredBox(
      color: AppColors.mint,
      child: provider == null
          ? buildMissing()
          : Image(
              image: provider,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              // Cas "image absente" demandé par le sujet : l'appli ne plante pas.
              errorBuilder: (context, error, stackTrace) => buildMissing(),
            ),
    );
  }

  Widget buildMissing() {
    return Container(
      height: height,
      alignment: Alignment.center,
      child: const Text('Image indisponible'),
    );
  }
}
