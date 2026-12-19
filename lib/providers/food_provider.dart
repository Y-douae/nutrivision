
import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/food_entry.dart';

class FoodProvider extends ChangeNotifier {
  FoodProvider({DatabaseHelper? database})
      : _db = database ?? DatabaseHelper.instance;

  DatabaseHelper _db;

  // Augmente à chaque chargement : un ancien chargement qui se termine
  // après un changement de compte est ignoré.
  int _loadGeneration = 0;

  // Changer de compte (connexion ou déconnexion) : on ouvre la base du
  // compte et on recharge ses repas. uid null = aucun compte connecté.
  Future<void> switchUser(String? uid) async {
    _db = DatabaseHelper.forUser(uid);
    _entries.clear();
    notifyListeners();
    if (uid == null) return;
    await loadEntries();
  }

  final List<FoodEntry> _entries = [];

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  String? _errorMessage;

  // Message à afficher si la lecture de la base a échoué.
  String? get errorMessage => _errorMessage;

  // Liste des repas triés du plus récent au plus ancien.
  List<FoodEntry> get entries {
    final sorted = List<FoodEntry>.from(_entries);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  // Nombre total de repas.
  int get count => _entries.length;

  // Charger les repas depuis SQLite.
  Future<void> loadEntries() async {
    final generation = ++_loadGeneration;
    final db = _db;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final savedEntries = await db.getEntries();
      if (generation != _loadGeneration) return;
      _entries
        ..clear()
        ..addAll(savedEntries);
    } catch (e) {
      if (generation != _loadGeneration) return;
      _errorMessage = 'Impossible de charger les repas.';
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Ajouter un repas.
  Future<void> addEntry(FoodEntry entry) async {
    await _db.insertEntry(entry);

    _entries.add(entry);
    notifyListeners();
  }

  // Modifier un repas.
  Future<void> updateEntry(FoodEntry updated) async {
    await _db.updateEntry(updated);

    final index = _entries.indexWhere((e) => e.id == updated.id);
    if (index == -1) {
      _entries.add(updated);
    } else {
      _entries[index] = updated;
    }
    notifyListeners();
  }

  // Supprimer un repas.
  Future<void> deleteEntry(String id) async {
    await _db.deleteEntry(id);

    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // Repas d'un jour précis.
  List<FoodEntry> entriesForDay(DateTime day) {
    return entries.where((e) => _sameDay(e.date, day)).toList();
  }

  // Nombre de repas par jour.
  Map<DateTime, int> get countPerDay {
    final result = <DateTime, int>{};

    for (final e in _entries) {
      final key = DateTime(e.date.year, e.date.month, e.date.day);
      result[key] = (result[key] ?? 0) + 1;
    }

    return result;
  }

  // Vérifier si deux dates correspondent au même jour.
  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }
}
