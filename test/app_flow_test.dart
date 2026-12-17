import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/data/database_helper.dart';
import 'package:nutrivision/main.dart';
import 'package:nutrivision/models/food_entry.dart';
import 'package:nutrivision/providers/food_provider.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

FoodEntry repas(String id, String nom, DateTime date) {
  return FoodEntry(
    id: id,
    dishName: nom,
    portionLabel: 'Moyenne',
    date: date,
    assetPath: 'assets/images/tajine.jpg',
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

  setUp(() {
    dossier = Directory.systemTemp.createTempSync('nutrivision_app');
    base = DatabaseHelper.forTesting('${dossier.path}/test.db');
    food = FoodProvider(database: base);
  });

  tearDown(() async {
    await base.close();
    dossier.deleteSync(recursive: true);
  });

  // La base SQLite travaille hors de l'horloge simulée des tests :
  // on lui laisse un peu de temps réel, puis on redessine.
  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> ouvrir(WidgetTester tester) async {
    final midi = DateUtils.dateOnly(DateTime.now()).add(const Duration(hours: 12));
    await tester.runAsync(() async {
      await food.addEntry(repas('1', 'Tajine', midi));
      await food.addEntry(repas('2', 'Pizza', midi.add(const Duration(hours: 1))));
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: food, child: const NutriVisionApp()),
    );
    await tester.pumpAndSettle();
  }

  // Nombre affiché à côté d'un libellé de compteur de l'accueil.
  Finder compteur(String libelle, String valeur) {
    return find.descendant(
      // .first : la Row la plus proche, celle de ce seul compteur.
      of: find.ancestor(of: find.text(libelle), matching: find.byType(Row)).first,
      matching: find.text(valeur),
    );
  }

  testWidgets('Les compteurs suivent une suppression puis son annulation',
      (tester) async {
    await ouvrir(tester);
    expect(compteur('repas au total', '2'), findsOneWidget);
    expect(find.text('Tajine : 1'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Supprimer Tajine'));
    await attendre(tester);
    expect(find.byTooltip('Supprimer Tajine'), findsNothing);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(compteur('repas au total', '1'), findsOneWidget);
    expect(find.text('Tajine : 1'), findsNothing);

    // Annuler : le repas revient, dans la liste et dans la base.
    await tester.tap(find.text('Annuler'));
    await attendre(tester);
    expect(compteur('repas au total', '2'), findsOneWidget);
    expect(food.entries.map((e) => e.id), containsAll(['1', '2']));
  });

  testWidgets('Modifier un repas met à jour sa fiche', (tester) async {
    await ouvrir(tester);
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tajine'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier le repas'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tajine'),
      'Tajine aux olives',
    );
    final bouton = find.text('Enregistrer les modifications');
    await tester.ensureVisible(bouton);
    await tester.tap(bouton);
    await attendre(tester);

    expect(find.text('Détails du repas'), findsOneWidget);
    expect(find.text('Tajine aux olives'), findsOneWidget);
    // La modification est bien dans la base.
    final relus = await tester.runAsync(() => base.getEntries());
    expect(relus!.map((e) => e.dishName), contains('Tajine aux olives'));
  });
}
