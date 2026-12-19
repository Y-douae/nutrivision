import 'package:firebase_auth/firebase_auth.dart';
import 'auth/auth_service.dart';
import 'screens/login_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/food_provider.dart';
import 'screens/main_screen.dart';

// Point d'entrée du programme (chapitre 4, section 4.1).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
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
      home: StreamBuilder<User?>(
  stream: AuthService().authStateChanges,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (snapshot.hasData) {
      return const MainScreen();
    }

    return const LoginScreen();
  },
),
    );
  }
}