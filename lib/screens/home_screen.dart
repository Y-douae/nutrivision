import 'package:flutter/material.dart';
import '../auth/auth_service.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import 'gallery_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch : l'écran se redessine quand le journal change (séance 8).
    final food = context.watch<FoodProvider>();
    final today = food.entriesForDay(DateTime.now());

    // Nombre de repas par plat (indicateur "catégories").
    final perDish = <String, int>{};
    for (final e in food.entries) {
      perDish[e.dishName] = (perDish[e.dishName] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
  title: const Text('NutriVision'),
  actions: [
    IconButton(
      icon: const Icon(Icons.logout),
      tooltip: 'Déconnexion',
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Déconnexion'),
            content: const Text('Voulez-vous vraiment vous déconnecter ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Déconnecter'),
              ),
            ],
          ),
        );

        if (confirm == true) {
          await AuthService().logout();
        }
      },
    ),
  ],
),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Mon journal de repas',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Deux cartes côte à côte : aujourd'hui et total.
          Row(
            children: [
              Expanded(child: buildStat("Aujourd'hui", today.length, Icons.today)),
              const SizedBox(width: 12),
              Expanded(child: buildStat('Total', food.count, Icons.restaurant)),
            ],
          ),
          const SizedBox(height: 24),

          const Text(
            'Repas par plat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (perDish.isEmpty)
            const Text('Aucun repas pour le moment.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: perDish.entries
                  .map((d) => Chip(label: Text('${d.key} : ${d.value}')))
                  .toList(),
            ),
          const SizedBox(height: 24),

          const Text(
            'Dernier repas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (food.entries.isEmpty)
            const Text('Aucun repas enregistré.')
          else
            Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: Text(food.entries.first.dishName),
                subtitle: Text(
                  '${food.entries.first.portionLabel} - '
                  '${food.entries.first.date.day}/'
                  '${food.entries.first.date.month}/'
                  '${food.entries.first.date.year}',
                ),
              ),
            ),
          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GalleryScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un repas'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Informations indicatives, sans objectif ni suivi médical.',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Petite carte réutilisable : icône + nombre + libellé.
  Widget buildStat(String label, int value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.green),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}