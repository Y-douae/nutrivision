const _days = [
  'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche',
];
const _months = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août',
  'septembre', 'octobre', 'novembre', 'décembre',
];

// Date en toutes lettres, ex. "Mardi 15 décembre 2026".
String formatDate(DateTime date) {
  // weekday et month commencent à 1, les listes à 0.
  final day = date.day == 1 ? '1er' : '${date.day}';
  return '${_days[date.weekday - 1]} $day '
      '${_months[date.month - 1]} ${date.year}';
}

// Mois en toutes lettres, ex. "Décembre 2026".
String formatMonth(DateTime date) {
  final name = _months[date.month - 1];
  return '${name[0].toUpperCase()}${name.substring(1)} ${date.year}';
}
