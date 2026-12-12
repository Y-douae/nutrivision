import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/food_provider.dart';
import 'screens/main_screen.dart';

// Point d'entrée du programme (chapitre 4, section 4.1).
void main() {
  runApp(
    // Fournit UNE instance de FoodProvider à toute l'application.
    // Elle est au-dessus de MaterialApp : tous les écrans la retrouvent.
    ChangeNotifierProvider(
      create: (_) => FoodProvider(),
      child: const NutriVisionApp(),
    ),
  );
}

// Widget racine de l'application.
class NutriVisionApp extends StatelessWidget {
  const NutriVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp configure l'application : titre, thème, premier écran
    // (chapitre 4, section 4.4).
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NutriVision',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
      ),
      home: const MainScreen(),
    );
  }
}