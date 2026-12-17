import '../models/food_sample.dart';

// Jeu d'essai : 6 images de démo.
// "Simulation IA" : chaque image est liée EN DUR à un plat proposé.
const List<FoodSample> foodCatalog = [
  FoodSample(id: 's1', assetPath: 'assets/images/salade.jpg', proposedDish: 'Salade composée'),
  FoodSample(id: 's2', assetPath: 'assets/images/tajine.jpg', proposedDish: 'Tajine'),
  FoodSample(id: 's3', assetPath: 'assets/images/couscous.jpg', proposedDish: 'Couscous'),
  FoodSample(id: 's4', assetPath: 'assets/images/pizza.jpg', proposedDish: 'Pizza'),
  FoodSample(id: 's5', assetPath: 'assets/images/harira.jpg', proposedDish: 'Harira'),
  FoodSample(id: 's6', assetPath: 'assets/images/omelette.jpg', proposedDish: 'Omelette'),
];

// Descriptions neutres et indicatives (pas de calories, pas de conseil santé).
const Map<String, String> dishDescriptions = {
  'Salade composée': 'Plat froid à base de légumes crus variés.',
  'Tajine': 'Plat mijoté traditionnel marocain, cuit dans un plat en terre.',
  'Couscous': 'Semoule de blé servie avec légumes et souvent de la viande.',
  'Burger': 'Pain rond garni d\'une galette, de crudités et de sauce.',
  'Pizza': 'Pâte cuite au four garnie de sauce tomate et de fromage.',
  'Harira': 'Soupe marocaine à base de tomates, lentilles et pois chiches.',
  'Omelette': 'Œufs battus cuits à la poêle, nature ou garnis.',
};