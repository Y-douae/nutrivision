
import 'dart:convert';
import 'dart:typed_data';

// Modèle : représente UN repas enregistré dans le journal.
class FoodEntry {
  final String id;
  final String dishName;
  final String portionLabel;
  final DateTime date;

  // Chemin de l'image de démonstration.
  final String assetPath;

  // Chemin d'une photo locale (Android).
  final String? localImagePath;

  // Contenu de la photo en mémoire (Web et Android).
  final Uint8List? imageBytes;

  final String notes;

  const FoodEntry({
    required this.id,
    required this.dishName,
    required this.portionLabel,
    required this.date,
    required this.assetPath,
    this.localImagePath,
    this.imageBytes,
    this.notes = '',
  });

  // Crée une copie du repas lors d'une modification.
  FoodEntry copyWith({
    String? dishName,
    String? portionLabel,
    DateTime? date,
    String? notes,
  }) {
    return FoodEntry(
      id: id,
      dishName: dishName ?? this.dishName,
      portionLabel: portionLabel ?? this.portionLabel,
      date: date ?? this.date,
      assetPath: assetPath,
      localImagePath: localImagePath,
      imageBytes: imageBytes,
      notes: notes ?? this.notes,
    );
  }

  // Objet -> Map pour la future base de données.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dishName': dishName,
      'portionLabel': portionLabel,
      'date': date.toIso8601String(),
      'assetPath': assetPath,
      'localImagePath': localImagePath,
      'imageBytes': imageBytes == null
          ? null
          : base64Encode(imageBytes!),
      'notes': notes,
    };
  }

  // Map -> objet.
  factory FoodEntry.fromMap(Map<String, dynamic> map) {
    return FoodEntry(
      id: map['id'] as String,
      dishName: map['dishName'] as String,
      portionLabel: map['portionLabel'] as String,
      date: DateTime.parse(map['date'] as String),
      assetPath: (map['assetPath'] as String?) ?? '',
      localImagePath: map['localImagePath'] as String?,
      imageBytes: map['imageBytes'] == null
          ? null
          : base64Decode(map['imageBytes'] as String),
      notes: (map['notes'] as String?) ?? '',
    );
  }
}
