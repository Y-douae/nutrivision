import 'package:flutter/material.dart';
import '../models/food_entry.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import 'meal_image.dart';

// Calendrier d'un mois : chaque jour montre la photo de son dernier repas.
class MealCalendar extends StatelessWidget {
  final DateTime month; // premier jour du mois affiché
  final DateTime selectedDay;
  final Map<DateTime, List<FoodEntry>> mealsByDay;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;

  const MealCalendar({
    super.key,
    required this.month,
    required this.selectedDay,
    required this.mealsByDay,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final isCurrentMonth = month.year == now.year && month.month == now.month;

    // Cases vides avant le 1er (la semaine commence le lundi).
    final offset = month.weekday - 1;
    // Le "jour 0" du mois suivant est le dernier jour de ce mois.
    final dayCount = DateTime(month.year, month.month + 1, 0).day;
    final weekCount = ((offset + dayCount) / 7).ceil();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(formatMonth(month), style: text.titleLarge),
            ),
            IconButton(
              tooltip: 'Mois précédent',
              icon: const Icon(Icons.chevron_left),
              onPressed: () =>
                  onMonthChanged(DateTime(month.year, month.month - 1)),
            ),
            IconButton(
              tooltip: 'Mois suivant',
              icon: const Icon(Icons.chevron_right),
              // Pas de repas dans le futur : on s'arrête au mois en cours.
              onPressed: isCurrentMonth
                  ? null
                  : () => onMonthChanged(DateTime(month.year, month.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final name in ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'])
              Expanded(
                child: Text(
                  name,
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < weekCount; week++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: buildCell(week * 7 + column - offset + 1, dayCount),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  // Une case ; vide si le numéro ne fait pas partie du mois.
  Widget buildCell(int number, int dayCount) {
    if (number < 1 || number > dayCount) return const SizedBox();

    final day = DateTime(month.year, month.month, number);
    final meals = mealsByDay[day] ?? const <FoodEntry>[];
    final hasMeals = meals.isNotEmpty;
    final isFuture = day.isAfter(DateTime.now());
    final isSelected = day == selectedDay;

    final Color numberColor;
    if (hasMeals) {
      numberColor = Colors.white;
    } else if (isFuture) {
      numberColor = AppColors.inkSoft.withValues(alpha: 0.5);
    } else {
      numberColor = AppColors.ink;
    }

    return Semantics(
      button: !isFuture,
      selected: isSelected,
      label: hasMeals
          ? '${formatDate(day)} : ${meals.map((e) => e.dishName).join(', ')}'
          : formatDate(day),
      excludeSemantics: true,
      onTap: isFuture ? null : () => onDaySelected(day),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: InkWell(
          key: ValueKey(day),
          borderRadius: BorderRadius.circular(10),
          onTap: isFuture ? null : () => onDaySelected(day),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: isFuture ? null : AppColors.mint,
            ),
            // Contour du jour choisi, dessiné par-dessus la photo.
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: isSelected
                  ? Border.all(color: AppColors.saffron, width: 3)
                  : null,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hasMeals) ...[
                  MealImage.entry(meals.first),
                  // Voile sombre : le numéro reste lisible sur la photo.
                  const ColoredBox(color: Color(0x59000000)),
                ],
                Center(
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: hasMeals ? FontWeight.w800 : FontWeight.w500,
                      color: numberColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
