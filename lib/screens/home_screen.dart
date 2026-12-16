
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'analysis_screen.dart';
import '../providers/food_provider.dart';
import 'gallery_screen.dart';
import '../models/food_entry.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

Future<void> pickMealImage(
  BuildContext context,
  ImageSource source,
) async {
  final picker = ImagePicker();

  final XFile? image = await picker.pickImage(
    source: source,
    imageQuality: 85,
    // Photo réduite : une ligne SQLite trop lourde (plus de 2 Mo sur
    // Android) ne peut plus être relue.
    maxWidth: 1280,
    maxHeight: 1280,
  );

  // L'utilisateur a annulé la sélection.
  if (image == null) return;

  if (!context.mounted) return;

  // Ouvrir l'écran Analyse avec la photo sélectionnée.
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AnalysisScreen(
        selectedImage: image,
        proposedDish: 'À identifier',
      ),
    ),
  );
}



  // Ouvre les possibilités d'ajout d'un repas.
  void showAddMealOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ajouter un repas',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Comment souhaitez-vous ajouter votre repas ?',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(Icons.photo_library, color: Colors.green),
                  ),
                  title: const Text('Images de démonstration'),
                  subtitle: const Text('Choisir parmi les six plats'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GalleryScreen(),
                      ),
                    );
                  },
                ),

                // La caméra et la galerie personnelle seront intégrées ensuite.
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(Icons.camera_alt, color: Colors.green),
                  ),
                  title: const Text('Prendre une photo'),
                  subtitle: const Text('Caméra du téléphone'),
                  onTap: () {
                          Navigator.pop(sheetContext);
                          pickMealImage(context, ImageSource.camera);
                  },
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(Icons.image, color: Colors.green),
                  ),
                  title: const Text('Choisir depuis mon téléphone'),
                  subtitle: const Text('Galerie personnelle'),
                  onTap: () {
                        Navigator.pop(sheetContext);
                        pickMealImage(context, ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Formate une date en français.
  String formatDate(DateTime date) {
    const months = [
      'janvier', 'février', 'mars', 'avril',
      'mai', 'juin', 'juillet', 'août',
      'septembre', 'octobre', 'novembre', 'décembre',
    ];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final mealDay = DateTime(date.year, date.month, date.day);

    if (mealDay == today) {
      return "Aujourd'hui";
    }

    if (mealDay == today.subtract(const Duration(days: 1))) {
      return 'Hier';
    }

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final food = context.watch<FoodProvider>();
    final entries = food.entries;
    final today = food.entriesForDay(DateTime.now());

    // Nombre de repas enregistrés par plat.
    final perDish = <String, int>{};

    for (final entry in entries) {
      perDish[entry.dishName] =
          (perDish[entry.dishName] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F9F7),
        elevation: 0,
        title: Row(
          children: [
            const Icon(
              Icons.restaurant_menu,
              color: Color(0xFF2E7D32),
              size: 27,
            ),
            const SizedBox(width: 9),
            const Text(
              'NutriVision',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF245B36),
              ),
            ),
          ],
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Carte de bienvenue.
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF2E7D32),
                  Color(0xFF66A66A),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bienvenue !',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Votre journal\nalimentaire',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Gardez une trace de vos repas chaque jour.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.restaurant,
                  size: 76,
                  color: Colors.white,
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // Titre des statistiques.
          const Text(
            'Vue d’ensemble',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF26352A),
            ),
          ),
          const SizedBox(height: 12),

          // Cartes statistiques.
          Row(
            children: [
              Expanded(
                child: buildStatCard(
                  label: "Aujourd'hui",
                  value: today.length,
                  icon: Icons.today,
                  color: const Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildStatCard(
                  label: 'Total des repas',
                  value: food.count,
                  icon: Icons.restaurant,
                  color: const Color(0xFF397D91),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Bouton principal.
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: () => showAddMealOptions(context),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text(
                'Ajouter un repas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          // Dernier repas.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Dernier repas',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF26352A),
                ),
              ),
              if (entries.isNotEmpty)
                Text(
                  '${entries.length} repas',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (food.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (food.errorMessage != null)
            Column(
              children: [
                Text(food.errorMessage!),
                TextButton(
                  onPressed: food.loadEntries,
                  child: const Text('Réessayer'),
                ),
              ],
            )
          else if (entries.isEmpty)
            buildEmptyState()
          else
            buildLastMeal(entries.first),

          const SizedBox(height: 26),

          // Catégories.
          const Text(
            'Repas par plat',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF26352A),
            ),
          ),
          const SizedBox(height: 12),

          if (perDish.isEmpty)
            const Text(
              'Les plats enregistrés apparaîtront ici.',
              style: TextStyle(color: Colors.grey),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: perDish.entries.map((dish) {
                return Chip(
                  avatar: const Icon(
                    Icons.restaurant_menu,
                    size: 17,
                    color: Color(0xFF2E7D32),
                  ),
                  label: Text('${dish.key} (${dish.value})'),
                  backgroundColor: const Color(0xFFE8F5E9),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }).toList(),
            ),

          const SizedBox(height: 28),

          const Text(
            'NutriVision — Votre journal visuel de repas.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Carte statistique.
  Widget buildStatCard({
    required String label,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(height: 12),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: Color(0xFF26352A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // Affichage du dernier repas.

  // Affichage du dernier repas.
  Widget buildLastMeal(FoodEntry entry) {
    Widget mealImage;

    // Cas 1 : Photo importée depuis le PC ou le téléphone.
    if (entry.imageBytes != null) {
      mealImage = Image.memory(
        entry.imageBytes!,
        width: 90,
        height: 90,
        fit: BoxFit.cover,
      );
    }

    // Cas 2 : Image provenant de la galerie de démonstration.
    else if (entry.assetPath.isNotEmpty) {
      mealImage = Image.asset(
        entry.assetPath,
        width: 90,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return buildMealPlaceholder();
        },
      );
    }

    // Cas 3 : Aucune image disponible.
    else {
      mealImage = buildMealPlaceholder();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: mealImage,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.dishName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Portion : ${entry.portionLabel}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatDate(entry.date),
                  style: const TextStyle(
                    color: Color(0xFF2E7D32),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.restaurant,
            color: Color(0xFF81A987),
          ),
        ],
      ),
    );
  }

  // Image de remplacement si aucune photo n'est disponible.
  Widget buildMealPlaceholder() {
    return Container(
      width: 90,
      height: 90,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.restaurant,
        size: 35,
        color: Colors.grey,
      ),
    );
  }

  // État vide du journal.
  Widget buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons.no_meals_outlined,
            size: 45,
            color: Colors.green.shade300,
          ),
          const SizedBox(height: 10),
          const Text(
            'Aucun repas enregistré',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Ajoutez votre premier repas pour commencer.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
