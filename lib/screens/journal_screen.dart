import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_entry.dart';
import '../providers/food_provider.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/meal_calendar.dart';
import '../widgets/meal_row.dart';
import '../widgets/page_body.dart';
import 'gallery_screen.dart';

// StatefulWidget : l'affichage (liste ou calendrier), le mois et le jour
// choisis changent quand l'utilisateur agit.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  bool showCalendar = false;

  // DateUtils.dateOnly enlève l'heure : on compare seulement des jours.
  DateTime selectedDay = DateUtils.dateOnly(DateTime.now());
  late DateTime month = DateTime(selectedDay.year, selectedDay.month);

  // Regroupe les repas par jour, du plus récent au plus ancien.
  // Les repas arrivent déjà triés par le Provider, et une Map garde
  // l'ordre d'ajout des clés.
  Map<DateTime, List<FoodEntry>> groupByDay(List<FoodEntry> entries) {
    final result = <DateTime, List<FoodEntry>>{};
    for (final entry in entries) {
      final day = DateUtils.dateOnly(entry.date);
      // putIfAbsent : crée la liste du jour si elle n'existe pas encore.
      result.putIfAbsent(day, () => []).add(entry);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GalleryScreen()),
          );
        },
        icon: const Icon(Icons.photo_camera),
        label: const Text('Ajouter un repas'),
      ),
      // Consumer : la liste se redessine à chaque changement du Provider.
      body: Consumer<FoodProvider>(
        builder: (context, food, child) {
          if (food.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (food.errorMessage != null) {
            return buildError(food);
          }

          final mealsByDay = groupByDay(food.entries);
          // Cas "liste vide" demandé par le sujet.
          if (mealsByDay.isEmpty) return buildEmpty(context);

          return Column(
            children: [
              buildViewSwitch(),
              Expanded(
                child: showCalendar
                    ? buildCalendar(mealsByDay)
                    : buildList(mealsByDay),
              ),
            ],
          );
        },
      ),
    );
  }

  // Choix de l'affichage : liste ou calendrier.
  Widget buildViewSwitch() {
    return PageBody(
      maxWidth: 760,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.view_agenda_outlined),
                label: Text('Liste'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.calendar_month),
                label: Text('Calendrier'),
              ),
            ],
            showSelectedIcon: false,
            selected: {showCalendar},
            onSelectionChanged: (choice) {
              setState(() => showCalendar = choice.first);
            },
          ),
        ),
      ),
    );
  }

  // Tous les jours qui ont des repas, du plus récent au plus ancien.
  Widget buildList(Map<DateTime, List<FoodEntry>> mealsByDay) {
    final days = mealsByDay.entries.toList();

    return ListView.builder(
      // Espace en bas pour que le bouton ne cache pas le dernier repas.
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: days.length,
      itemBuilder: (context, index) => PageBody(
        maxWidth: 760,
        child: buildDay(days[index].key, days[index].value),
      ),
    );
  }

  // Le mois en photos, puis les repas du jour choisi.
  Widget buildCalendar(Map<DateTime, List<FoodEntry>> mealsByDay) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: PageBody(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: MealCalendar(
                  month: month,
                  selectedDay: selectedDay,
                  mealsByDay: mealsByDay,
                  onMonthChanged: (value) => setState(() => month = value),
                  onDaySelected: (day) => setState(() => selectedDay = day),
                ),
              ),
            ),
            const SizedBox(height: 24),
            buildDay(selectedDay, mealsByDay[selectedDay] ?? const []),
          ],
        ),
      ),
    );
  }

  // Un jour : la date, puis les repas de ce jour.
  Widget buildDay(DateTime day, List<FoodEntry> meals) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatDate(day),
            style: text.titleLarge?.copyWith(color: AppColors.green),
          ),
          const Divider(color: AppColors.line),
          if (meals.isEmpty) const Text('Aucun repas ce jour-là.'),
          for (final entry in meals)
            MealRow(
              // La clé relie chaque ligne à son repas après une suppression.
              key: ValueKey(entry.id),
              entry: entry,
              trailing: IconButton(
                tooltip: 'Supprimer ${entry.dishName}',
                icon: const Icon(Icons.delete_outline),
                color: AppColors.inkSoft,
                onPressed: () => deleteMeal(entry),
              ),
            ),
        ],
      ),
    );
  }

  // Supprime le repas de la base et propose d'annuler quelques secondes.
  // La liste et les compteurs de l'accueil se mettent à jour.
  Future<void> deleteMeal(FoodEntry entry) async {
    final food = context.read<FoodProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await food.deleteEntry(entry.id);
    } catch (e) {
      debugPrint('ERREUR SUPPRESSION SQLITE : $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('La suppression a échoué.')),
      );
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false, // disparaît seul, même avec un bouton
          content: Text('${entry.dishName} supprimé du journal'),
          action: SnackBarAction(
            label: 'Annuler',
            // Le repas est réinséré tel quel, photo comprise.
            onPressed: () => food.addEntry(entry),
          ),
        ),
      );
  }

  Widget buildError(FoodProvider food) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(food.errorMessage!),
          TextButton(
            onPressed: food.loadEntries,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget buildEmpty(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu_book, size: 48, color: AppColors.green),
            const SizedBox(height: 16),
            Text('Aucun repas enregistré', style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Ajoutez un repas : il apparaîtra ici, à sa date.',
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
