import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import 'gallery_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NutriVision')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Consumer : cette zone se reconstruit quand le journal change
            // (séance 8). Placé autour du seul Text, pas de tout l'écran.
            Consumer<FoodProvider>(
              builder: (context, food, child) {
                return Text('Repas enregistrés : ${food.count}');
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              // Navigator.push : ouvre la galerie au-dessus de l'accueil
              // (séance 7).
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GalleryScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un repas'),
            ),
          ],
        ),
      ),
    );
  }
}