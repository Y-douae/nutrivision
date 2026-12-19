import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/food_entry.dart';

class MealService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _mealsCollection(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('meals');
  }

  Future<List<FoodEntry>> getMeals(String uid) async {
    final snapshot = await _mealsCollection(uid).get();

    return snapshot.docs.map((doc) {
      return FoodEntry.fromMap({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  Future<void> saveMeal(String uid, FoodEntry meal) async {
    await _mealsCollection(uid)
        .doc(meal.id)
        .set(meal.toMap());
  }

  Future<void> updateMeal(String uid, FoodEntry meal) async {
    await _mealsCollection(uid)
        .doc(meal.id)
        .update(meal.toMap());
  }

  Future<void> deleteMeal(String uid, String mealId) async {
    await _mealsCollection(uid)
        .doc(mealId)
        .delete();
  }
}