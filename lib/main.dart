import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'auth/auth_service.dart';
import 'firebase_options.dart';
import 'providers/food_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

// Point d'entrée du programme (chapitre 4, section 4.1).
Future<void> main() async {
  // Préparer Flutter avant l'initialisation des plugins.
  WidgetsFlutterBinding.ensureInitialized();

  // Configuration SQLite pour Chrome.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Connexion par compte (Firebase). Seul Android est configuré dans
  // firebase_options.dart : ailleurs, l'application démarre sans compte.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AuthService.enabled = true;
  } catch (e) {
    debugPrint('Firebase indisponible sur cette plateforme : $e');
  }

  final food = FoodProvider();
  if (AuthService.enabled) {
    // Chaque compte a sa propre base de repas.
    FirebaseAuth.instance.authStateChanges().listen(
      (user) => food.switchUser(user?.uid),
    );
  } else {
    food.loadEntries();
  }

  runApp(
    ChangeNotifierProvider.value(value: food, child: const NutriVisionApp()),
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
      theme: buildAppTheme(),
      home: AuthService.enabled ? const AuthGate() : const MainScreen(),
    );
  }
}

// Affiche l'écran de connexion tant qu'aucun compte n'est connecté.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.hasData ? const MainScreen() : const LoginScreen();
      },
    );
  }
}
