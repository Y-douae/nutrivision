import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/food_entry.dart';
import '../services/meal_service.dart';

class FoodProvider extends ChangeNotifier {
  final List<FoodEntry> _entries = [];

  final MealService _mealService = MealService();

  StreamSubscription<User?>? _authSubscription;

  String? _currentUid;
  bool isLoading = false;
  String? loadError;

  FoodProvider() {
    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((user) {
      _loadForUser(user);
    });
  }

  List<FoodEntry> get entries {
    final sorted = List<FoodEntry>.from(_entries);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  int get count => _entries.length;

  Future<void> _loadForUser(User? user) async {
    final uid = user?.uid;

    if (uid == _currentUid) return;

    _currentUid = uid;
    _entries.clear();
    loadError = null;
    notifyListeners();

    if (uid == null) return;

    isLoading = true;
    notifyListeners();

    try {
      final meals = await _mealService.getMeals(uid);

      if (_currentUid == uid) {
        _entries
          ..clear()
          ..addAll(meals);
      }
    } catch (e) {
      loadError = e.toString();
    } finally {
      if (_currentUid == uid) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> addEntry(FoodEntry entry) async {
    final uid = _currentUid;
    if (uid == null) {
      throw StateError('Aucun utilisateur connecté.');
    }

    await _mealService.saveMeal(uid, entry);
    _entries.add(entry);
    notifyListeners();
  }

  Future<void> updateEntry(FoodEntry updated) async {
    final uid = _currentUid;
    if (uid == null) {
      throw StateError('Aucun utilisateur connecté.');
    }

    final index = _entries.indexWhere((e) => e.id == updated.id);

    if (index != -1) {
      await _mealService.updateMeal(uid, updated);
      _entries[index] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteEntry(String id) async {
    final uid = _currentUid;
    if (uid == null) {
      throw StateError('Aucun utilisateur connecté.');
    }

    await _mealService.deleteMeal(uid, id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  List<FoodEntry> entriesForDay(DateTime day) {
    return entries.where((e) => _sameDay(e.date, day)).toList();
  }

  Map<DateTime, int> get countPerDay {
    final result = <DateTime, int>{};

    for (final e in _entries) {
      final key = DateTime(e.date.year, e.date.month, e.date.day);
      result[key] = (result[key] ?? 0) + 1;
    }

    return result;
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}