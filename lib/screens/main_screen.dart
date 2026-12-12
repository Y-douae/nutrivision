import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'journal_screen.dart';

// Écran principal : une barre en bas pour passer d'Accueil à Journal.
// StatefulWidget car l'onglet choisi (currentIndex) change (séance 6).
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // 0 = Accueil, 1 = Journal.
  int currentIndex = 0;

  final screens = const [
    HomeScreen(),
    JournalScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // On affiche l'écran qui correspond à l'onglet choisi.
      body: screens[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        // setState : on change l'onglet puis Flutter reconstruit l'écran.
        onDestinationSelected: (index) {
          setState(() => currentIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Journal'),
        ],
      ),
    );
  }
}