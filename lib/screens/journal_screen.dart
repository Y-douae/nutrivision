import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import 'details_screen.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      // Consumer : la liste se redessine à chaque changement du Provider.
      body: Consumer<FoodProvider>(
        builder: (context, food, child) {
          final entries = food.entries;

          if (food.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (food.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(food.errorMessage!),
                  TextButton(
                    onPressed: food.loadEntries,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          // Cas "liste vide" demandé par le sujet.
          if (entries.isEmpty) {
            return const Center(child: Text('Aucun repas enregistré'));
          }

          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return ListTile(
                title: Text(entry.dishName),
                subtitle: Text(
                  '${entry.portionLabel} - '
                  '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                ),
                // Suppression : le Provider notifie, la liste et le compteur
                // de l'accueil se mettent à jour.
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await food.deleteEntry(entry.id);
                    } catch (e) {
                      debugPrint('ERREUR SUPPRESSION SQLITE : $e');
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('La suppression a échoué.'),
                        ),
                      );
                    }
                  },
                ),
                // On passe le repas touché à l'écran de détails.
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailsScreen(entry: entry),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}