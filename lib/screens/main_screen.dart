import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'journal_screen.dart';

// Écran principal : navigation entre Accueil et Journal.
// StatefulWidget car l'onglet choisi (currentIndex) change (séance 6).
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // 0 = Accueil, 1 = Journal.
  int currentIndex = 0;

  // setState : on change l'onglet puis Flutter reconstruit l'écran.
  void selectTab(int index) => setState(() => currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final screen = currentIndex == 0
        ? HomeScreen(onOpenJournal: () => selectTab(1))
        : const JournalScreen();

    // Grand écran : menu à gauche. Téléphone : barre en bas.
    final isWide = MediaQuery.sizeOf(context).width >= wideBreakpoint;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: selectTab,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: Text('Accueil'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: Text('Journal'),
                ),
              ],
            ),
            Expanded(child: screen),
          ],
        ),
      );
    }

    return Scaffold(
      body: screen,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Journal',
          ),
        ],
      ),
    );
  }
}
