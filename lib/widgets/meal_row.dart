import 'package:flutter/material.dart';
import '../models/food_entry.dart';
import '../screens/details_screen.dart';
import 'meal_image.dart';

// Une ligne de repas : photo, nom et portion. Utilisée par l'accueil et
// le journal. Un appui ouvre les détails.
class MealRow extends StatelessWidget {
  final FoodEntry entry;

  // Élément facultatif à droite (ex. bouton supprimer).
  final Widget? trailing;

  const MealRow({super.key, required this.entry, this.trailing});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailsScreen(entry: entry)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 92,
                child: MealImage.entry(entry, height: 72),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.dishName, style: text.titleMedium),
                  Text('Portion ${entry.portionLabel.toLowerCase()}', style: text.bodySmall),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
