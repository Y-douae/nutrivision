import 'package:flutter/material.dart';
import '../models/food_entry.dart';

// Source de vérité unique du journal (séance 8 : ChangeNotifier).
// Tous les écrans lisent et modifient CETTE liste, jamais une copie.
class FoodProvider extends ChangeNotifier {
  // Liste privée (le "_" la rend privée, chapitre 3, section 3.7).
  // Personne ne la modifie directement : seulement via les méthodes ci-dessous.
  final List<FoodEntry> _entries = [];

  // Lecture seule : renvoie les repas triés du plus récent au plus ancien.
  // On trie une COPIE pour ne pas toucher à la liste privée.
  List<FoodEntry> get entries {
    final sorted = List<FoodEntry>.from(_entries);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  // Nombre total de repas (pour l'accueil).
  int get count => _entries.length;

  // AJOUTER un repas.
  void addEntry(FoodEntry entry) {
    _entries.add(entry);
    // Prévient tous les écrans abonnés : "la liste a changé, redessinez-vous".
    notifyListeners();
  }

  // MODIFIER un repas : on remplace l'ancien (même id) par la version modifiée.
  void updateEntry(FoodEntry updated) {
    final index = _entries.indexWhere((e) => e.id == updated.id);
    // indexWhere renvoie -1 si l'id n'est pas trouvé.
    if (index != -1) {
      _entries[index] = updated;
      notifyListeners();
    }
  }

  // SUPPRIMER un repas à partir de son id.
  void deleteEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // Repas d'un jour précis (pour le filtre du journal).
  List<FoodEntry> entriesForDay(DateTime day) {
    return entries.where((e) => _sameDay(e.date, day)).toList();
  }

  // Nombre de repas par jour, ex. {15 déc: 3, 16 déc: 1}.
  // On met l'heure à 00:00 pour que deux repas du même jour aient la même clé.
  Map<DateTime, int> get countPerDay {
    final result = <DateTime, int>{};
    for (final e in _entries) {
      final key = DateTime(e.date.year, e.date.month, e.date.day);
      // "?? 0" : si la clé n'existe pas encore, on part de 0 (section 2.17).
      result[key] = (result[key] ?? 0) + 1;
    }
    return result;
  }

  // Méthode privée : vrai si deux dates tombent le même jour.
  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}