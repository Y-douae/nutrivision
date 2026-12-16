import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/food_provider.dart';
import 'screens/main_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

// Point d'entrée du programme (chapitre 4, section 4.1).
Future<void> main() async {
  // Préparer Flutter avant l'initialisation des plugins.
  WidgetsFlutterBinding.ensureInitialized();

  // Configuration SQLite pour Chrome.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => FoodProvider()..loadEntries(),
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