import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/food_catalog.dart';
import '../models/food_entry.dart';
import '../providers/food_provider.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/meal_image.dart';
import '../widgets/page_body.dart';
import 'analysis_screen.dart';

class DetailsScreen extends StatelessWidget {
  // Le repas à afficher, reçu par le constructeur (séance 7).
  final FoodEntry entry;

  const DetailsScreen({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Toujours afficher la dernière version enregistrée du repas
    // (après une modification, la fiche se met à jour).
    final entry = context.watch<FoodProvider>().entries.firstWhere(
          (e) => e.id == this.entry.id,
          orElse: () => this.entry,
        );
    // null si le nom a été corrigé et n'est pas dans le catalogue.
    final description = dishDescriptions[entry.dishName];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du repas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Modifier le repas',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AnalysisScreen(entry: entry),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 8, bottom: 32),
          child: PageBody(
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 3 / 2,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: MealImage.entry(entry),
                  ),
                ),
                const SizedBox(height: 20),
                Text(entry.dishName, style: text.headlineMedium),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(description, style: text.bodyLarge),
                ],
                const SizedBox(height: 20),
                buildInfo(Icons.calendar_today, formatDate(entry.date)),
                buildInfo(
                  Icons.restaurant,
                  'Portion ${entry.portionLabel.toLowerCase()}',
                ),
                if (entry.notes.isNotEmpty) buildInfo(Icons.notes, entry.notes),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Une information : icône + texte.
  Widget buildInfo(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.green),
          const SizedBox(width: 14),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
