import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/data/database_helper.dart';
import 'package:nutrivision/models/food_entry.dart';
import 'package:nutrivision/providers/food_provider.dart';
import 'package:nutrivision/screens/journal_screen.dart';
import 'package:nutrivision/utils/dates.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

FoodEntry repas(String id, String nom, DateTime date) {
  return FoodEntry(
    id: id,
    dishName: nom,
    portionLabel: 'Moyenne',
    date: date,
    assetPath: 'assets/images/pizza.jpg',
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
    dossier = Directory.systemTemp.createTempSync('nutrivision_journal');
    base = DatabaseHelper.forTesting('${dossier.path}/test.db');
    food = FoodProvider(database: base);
  });

  tearDown(() async {
    await base.close();
    dossier.deleteSync(recursive: true);
  });

  testWidgets('Le journal regroupe les repas par date, puis en calendrier',
      (tester) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    // Accès à la vraie base : hors de l'horloge simulée des tests.
    await tester.runAsync(() async {
      await food.addEntry(repas('1', 'Pizza', today.add(const Duration(hours: 12))));
      await food.addEntry(repas('2', 'Harira', today.add(const Duration(hours: 20))));
      await food.addEntry(repas('3', 'Tajine', yesterday.add(const Duration(hours: 13))));
    });

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: food,
      child: const MaterialApp(home: JournalScreen()),
    ));

    expect(find.text(formatDate(today)), findsOneWidget);
    expect(find.text(formatDate(yesterday)), findsOneWidget);
    expect(find.text('Pizza'), findsOneWidget);
    expect(find.text('Tajine'), findsOneWidget);

    await tester.tap(find.text('Calendrier'));
    await tester.pumpAndSettle();

    expect(find.text(formatMonth(today)), findsOneWidget);
    // Jour choisi par défaut : aujourd'hui, avec ses deux repas.
    expect(find.text('Harira'), findsOneWidget);
    expect(find.text('Tajine'), findsNothing);
  });
}
