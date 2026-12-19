
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_entry.dart';

class DatabaseHelper {
  // Instance unique du gestionnaire de base de données.
  DatabaseHelper._([this._path = 'nutrivision.db']);

  // Réservé aux tests : permet d'utiliser un fichier séparé.
  @visibleForTesting
  DatabaseHelper.forTesting(String path) : this._(path);

  final String _path;

  static final DatabaseHelper instance = DatabaseHelper._();

  // Une base par compte : les repas d'un utilisateur ne sont jamais
  // mélangés avec ceux d'un autre sur le même appareil.
  static final Map<String, DatabaseHelper> _perUser = {};

  // Base du compte [uid], ou base locale commune si aucun compte
  // (plateformes où Firebase n'est pas configuré).
  static DatabaseHelper forUser(String? uid) {
    if (uid == null) return instance;
    return _perUser.putIfAbsent(
      uid,
      () => DatabaseHelper._('nutrivision_$uid.db'),
    );
  }

  // On mémorise le Future (et non la base) : deux appels simultanés
  // partagent ainsi la même ouverture.
  Future<Database>? _database;

  // Ouvrir la base de données ou récupérer l'instance existante.
  Future<Database> get database => _database ??= _openSafely();

  Future<Database> _openSafely() async {
    try {
      return await _initDatabase();
    } catch (_) {
      // Permettre une nouvelle tentative après un échec.
      _database = null;
      rethrow;
    }
  }

  // Fermer la base (utilisé par les tests de redémarrage).
  Future<void> close() async {
    final opening = _database;
    _database = null;
    if (opening != null) await (await opening).close();
  }

  // Initialiser la base de données.
  Future<Database> _initDatabase() async {
    return await openDatabase(
      _path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE food_entries (
            id TEXT PRIMARY KEY,
            dishName TEXT NOT NULL,
            portionLabel TEXT NOT NULL,
            date TEXT NOT NULL,
            assetPath TEXT NOT NULL,
            localImagePath TEXT,
            imageBytes TEXT,
            notes TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Ajouter un repas.
  Future<void> insertEntry(FoodEntry entry) async {
    final db = await database;

    await db.insert(
      'food_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Récupérer tous les repas.
  Future<List<FoodEntry>> getEntries() async {
    final db = await database;

    final result = await db.query(
      'food_entries',
      orderBy: 'date DESC',
    );

    // Une ligne illisible ne doit pas masquer tous les autres repas.
    final entries = <FoodEntry>[];
    for (final map in result) {
      try {
        entries.add(FoodEntry.fromMap(map));
      } catch (e) {
        debugPrint('REPAS ILLISIBLE (id ${map['id']}) : $e');
      }
    }
    return entries;
  }

  // Modifier un repas.
  Future<void> updateEntry(FoodEntry entry) async {
    final db = await database;

    final changed = await db.update(
      'food_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );

    if (changed == 0) {
      throw StateError('Repas introuvable : ${entry.id}');
    }
  }

  // Supprimer un repas.
  Future<void> deleteEntry(String id) async {
    final db = await database;

    await db.delete(
      'food_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
