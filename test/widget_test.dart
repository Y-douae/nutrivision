import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/models/food_entry.dart';
import 'package:nutrivision/providers/food_provider.dart';

// Petit raccourci pour créer un repas de test.
FoodEntry repas(String id, String nom, DateTime date) {
  return FoodEntry(
    id: id,
    dishName: nom,
    portionLabel: 'Moyenne',
    date: date,
    assetPath: 'assets/images/salade.jpg',
  );
}

void main() {
  test('Les repas sont triés par date (plus récent en premier)', () {
    final food = FoodProvider();
    food.addEntry(repas('1', 'Tajine', DateTime(2026, 12, 10)));
    food.addEntry(repas('2', 'Pizza', DateTime(2026, 12, 12)));
    food.addEntry(repas('3', 'Harira', DateTime(2026, 12, 11)));

    final noms = food.entries.map((e) => e.dishName).toList();
    expect(noms, ['Pizza', 'Harira', 'Tajine']);
  });

  test('Supprimer un repas met à jour la liste et les compteurs', () {
    final food = FoodProvider();
    food.addEntry(repas('1', 'Tajine', DateTime(2026, 12, 10)));
    food.addEntry(repas('2', 'Pizza', DateTime(2026, 12, 10)));

    food.deleteEntry('1');

    expect(food.count, 1);
    expect(food.countPerDay[DateTime(2026, 12, 10)], 1);
  });

  test('Le nom corrigé est bien celui enregistré', () {
    final food = FoodProvider();
    final entree = repas('1', 'Salade composée', DateTime(2026, 12, 14));
    food.addEntry(entree);

    food.updateEntry(entree.copyWith(dishName: 'Salade de thon'));

    expect(food.entries.first.dishName, 'Salade de thon');
  });
}