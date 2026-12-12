// Modèle : représente UN repas enregistré dans le journal.
class FoodEntry {
  // Identifiant unique du repas (sert à le retrouver pour modifier/supprimer).
  final String id;

  // Nom du plat, éventuellement corrigé par l'utilisateur.
  final String dishName;

  // Portion approximative : "Petite", "Moyenne" ou "Grande".
  final String portionLabel;

  // Date du repas.
  final DateTime date;

  // Chemin de l'image (ex. assets/images/salade.jpg).
  final String assetPath;

  // Remarques facultatives de l'utilisateur.
  final String notes;

  // Constructeur à paramètres nommés
  // "required" : on doit fournir la valeur.
  // "notes = ''" : facultatif, vide par défaut.
  const FoodEntry({
    required this.id,
    required this.dishName,
    required this.portionLabel,
    required this.date,
    required this.assetPath,
    this.notes = '',
  });

  // Les champs sont "final" : on ne peut pas les changer après création.
  // Pour modifier un repas, on crée donc une COPIE avec les champs changés.
  // Le "?" après le type (String?) veut dire "peut être null" (null safety).
  FoodEntry copyWith({
    String? dishName,
    String? portionLabel,
    DateTime? date,
    String? notes,
  }) {
    return FoodEntry(
      // L'id et l'image ne changent jamais lors d'une modification.
      id: id,
      // "a ?? b" : utilise a, sauf s'il est null, alors utilise b.
      // Ici : si une nouvelle valeur est donnée on la prend,
      // sinon on garde l'ancienne (this.dishName).
      dishName: dishName ?? this.dishName,
      portionLabel: portionLabel ?? this.portionLabel,
      date: date ?? this.date,
      assetPath: assetPath,
      notes: notes ?? this.notes,
    );
  }

  // Objet -> Map
  // Utile pour sauvegarder les données plus tard.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dishName': dishName,
      'portionLabel': portionLabel,
      // Une date ne s'enregistre pas telle quelle : on la convertit en texte.
      'date': date.toIso8601String(),
      'assetPath': assetPath,
      'notes': notes,
    };
  }

  // Map -> objet (chapitre 3, section 3.9).
  // "factory" : constructeur qui construit l'objet à partir d'une Map.
  factory FoodEntry.fromMap(Map<String, dynamic> map) {
    return FoodEntry(
      // "as String" : on affirme que la valeur est bien un texte.
      id: map['id'] as String,
      dishName: map['dishName'] as String,
      portionLabel: map['portionLabel'] as String,
      // On retransforme le texte en vraie date.
      date: DateTime.parse(map['date'] as String),
      assetPath: map['assetPath'] as String,
      // Si 'notes' est absent (null), on met un texte vide.
      notes: (map['notes'] as String?) ?? '',
    );
  }
}