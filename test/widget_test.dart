import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/data/database_helper.dart';
import 'package:nutrivision/models/food_entry.dart';
import 'package:nutrivision/providers/food_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Petit raccourci pour créer un repas de test.
FoodEntry repas(String id, String nom, DateTime date, {Uint8List? photo}) {
  return FoodEntry(
    id: id,
    dishName: nom,
    portionLabel: 'Moyenne',
    date: date,
    assetPath: 'assets/images/salade.jpg',
    imageBytes: photo,
  );
}

void main() {
  late Directory dossier;
  late DatabaseHelper base;
  late FoodProvider food;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // Chaque test utilise un vrai fichier SQLite, neuf.
  setUp(() {
    dossier = Directory.systemTemp.createTempSync('nutrivision_test');
    base = DatabaseHelper.forTesting('${dossier.path}/test.db');
    food = FoodProvider(database: base);
  });

  tearDown(() async {
    await base.close();
    dossier.deleteSync(recursive: true);
  });

  // Simule un redémarrage : fermeture, puis relecture du fichier.
  Future<FoodProvider> redemarrer() async {
    await base.close();
    base = DatabaseHelper.forTesting('${dossier.path}/test.db');
    final nouveau = FoodProvider(database: base);
    await nouveau.loadEntries();
    expect(nouveau.errorMessage, isNull);
    return nouveau;
  }

  test('Les repas sont triés par date (plus récent en premier)', () async {
    await food.addEntry(repas('1', 'Tajine', DateTime(2026, 12, 10)));
    await food.addEntry(repas('2', 'Pizza', DateTime(2026, 12, 12)));
    await food.addEntry(repas('3', 'Harira', DateTime(2026, 12, 11)));

    final noms = food.entries.map((e) => e.dishName).toList();
    expect(noms, ['Pizza', 'Harira', 'Tajine']);
  });

  test('Un repas et sa photo survivent au redémarrage', () async {
    final photo = Uint8List.fromList([1, 2, 3, 255]);
    await food.addEntry(
      repas('1', 'Couscous', DateTime(2026, 12, 14, 13, 30), photo: photo),
    );

    final relu = (await redemarrer()).entries.single;

    expect(relu.dishName, 'Couscous');
    expect(relu.date, DateTime(2026, 12, 14, 13, 30));
    expect(relu.imageBytes, photo);
  });

  test('Supprimer un repas met à jour la liste et la base', () async {
    await food.addEntry(repas('1', 'Tajine', DateTime(2026, 12, 10)));
    await food.addEntry(repas('2', 'Pizza', DateTime(2026, 12, 10)));

    await food.deleteEntry('1');

    expect(food.count, 1);
    expect(food.countPerDay[DateTime(2026, 12, 10)], 1);
    expect((await redemarrer()).entries.single.id, '2');
  });

  test('Le nom corrigé est bien celui enregistré', () async {
    final entree = repas('1', 'Salade composée', DateTime(2026, 12, 14));
    await food.addEntry(entree);

    await food.updateEntry(entree.copyWith(dishName: 'Salade de thon'));

    expect(food.entries.first.dishName, 'Salade de thon');
    expect((await redemarrer()).entries.single.dishName, 'Salade de thon');
  });
}
