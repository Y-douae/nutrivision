import 'package:flutter/material.dart';
import '../models/food_entry.dart';

class DetailsScreen extends StatelessWidget {
  // Le repas à afficher, reçu par le constructeur (séance 7).
  final FoodEntry entry;

  const DetailsScreen({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(entry.dishName)),
      body: Center(child: Text('Portion : ${entry.portionLabel}')),
    );
  }
}