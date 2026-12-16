
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_entry.dart';
import '../providers/food_provider.dart';
import 'analysis_screen.dart';

class DetailsScreen extends StatelessWidget {
  final FoodEntry entry;

  const DetailsScreen({
    super.key,
    required this.entry,
  });

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Widget buildMealImage(FoodEntry entry) {
    if (entry.imageBytes != null) {
      return Image.memory(
        entry.imageBytes!,
        width: double.infinity,
        height: 280,
        fit: BoxFit.cover,
      );
    }

    if (entry.assetPath.isNotEmpty) {
      return Image.asset(
        entry.assetPath,
        width: double.infinity,
        height: 280,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildImagePlaceholder();
        },
      );
    }

    return buildImagePlaceholder();
  }

  Widget buildImagePlaceholder() {
    return Container(
      height: 280,
      width: double.infinity,
      color: Colors.green.shade50,
      child: Icon(
        Icons.restaurant,
        size: 65,
        color: Colors.green.shade300,
      ),
    );
  }

  Widget buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.green.shade700),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Toujours afficher la dernière version enregistrée du repas.
    final entry = context.watch<FoodProvider>().entries.firstWhere(
          (e) => e.id == this.entry.id,
          orElse: () => this.entry,
        );

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text(
          'Détails du repas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF7F9F7),
        elevation: 0,
        centerTitle: false,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Grande photo du repas.
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: buildMealImage(entry),
            ),

            const SizedBox(height: 22),

            // Nom du plat.
            Text(
              entry.dishName,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF20352A),
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade600,
                  size: 18,
                ),
                const SizedBox(width: 7),
                Text(
                  'Repas enregistré dans votre journal',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Informations du repas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // Portion et date.
            Row(
              children: [
                buildInfoCard(
                  icon: Icons.restaurant,
                  title: 'Portion',
                  value: entry.portionLabel,
                ),
                const SizedBox(width: 12),
                buildInfoCard(
                  icon: Icons.calendar_today,
                  title: 'Date',
                  value: formatDate(entry.date),
                ),
              ],
            ),

            // Notes personnelles.
            if (entry.notes.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Mes notes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  entry.notes,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Information descriptive.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.green.shade700,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'À propos',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Cette fiche conserve les informations '
                          'de votre repas. NutriVision vous permet '
                          'de consulter votre historique alimentaire '
                          'de manière simple et visuelle.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
