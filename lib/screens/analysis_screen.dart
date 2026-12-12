// ----- Imports : on déclare les fichiers/packages dont on a besoin -----
import 'package:flutter/material.dart';      // les widgets Flutter
import 'package:provider/provider.dart';     // context.read (séance 8)
import '../models/food_entry.dart';          // modèle d'un repas enregistré
import '../models/food_sample.dart';         // modèle d'une image de la galerie
import '../providers/food_provider.dart';    // la liste partagée des repas

// ----- Le widget : sa configuration (immuable) -----
// StatefulWidget car l'écran contient des valeurs qui changent
// (portion, date, texte saisi). Séance 6.
class AnalysisScreen extends StatefulWidget {
  // Le plat choisi dans la galerie, reçu par le constructeur (séance 7).
  final FoodSample sample;

  const AnalysisScreen({
    super.key,
    required this.sample, // obligatoire : pas d'écran sans plat
  });

  // Relie le widget à son State, qui contient les données modifiables.
  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

// ----- Le State : les données qui changent + build() (séance 6) -----
class _AnalysisScreenState extends State<AnalysisScreen> {
  // Clé du formulaire : permet d'appeler validate() (séance 6, slide 27).
  final formKey = GlobalKey<FormState>();

  // Controllers : permettent de lire/modifier le texte des champs.
  // Ils vivent dans le State, jamais dans build() (séance 6).
  // "late" : on les initialise plus tard, dans initState().
  late final TextEditingController nameController;
  final notesController = TextEditingController();

  // Les choix possibles pour la portion (demandés par le sujet).
  final portions = const ['Petite', 'Moyenne', 'Grande'];

  // État local : valeurs qui changent quand l'utilisateur agit.
  String portion = 'Moyenne';
  DateTime date = DateTime.now();

  // Appelée une seule fois, à la création du State.
  @override
  void initState() {
    super.initState();
    // Le champ "Nom du plat" est prérempli avec la proposition simulée.
    // "widget.sample" : on accède au widget depuis son State.
    nameController = TextEditingController(text: widget.sample.proposedDish);
  }

  // Appelée quand l'écran est retiré : on libère les controllers
  // (séance 6, slide 23).
  @override
  void dispose() {
    nameController.dispose();
    notesController.dispose();
    super.dispose();
  }

  // Ouvre le calendrier. "async/await" : on attend le choix de l'utilisateur
  // sans bloquer l'application (chapitre 3, section 3.22).
  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,           // date affichée à l'ouverture
      firstDate: DateTime(2020),   // date la plus ancienne autorisée
      lastDate: DateTime.now(),    // pas de date dans le futur
    );
    // picked est null si l'utilisateur annule.
    // "mounted" : après un await, on vérifie que l'écran existe encore
    // (séance 7, slide 22).
    if (picked != null && mounted) {
      // setState : change la date ET redessine l'écran (séance 6).
      setState(() => date = picked);
    }
  }

  // Valide le formulaire puis enregistre le repas.
  void save() {
    // validate() exécute tous les validator ; true si tout est correct.
    final isValid = formKey.currentState!.validate();
    // Si une erreur existe, les messages s'affichent et on s'arrête.
    if (!isValid) return;

    // read, pas watch : on déclenche une ACTION, on n'écoute pas
    // (séance 8, slide 33).
    context.read<FoodProvider>().addEntry(
          FoodEntry(
            // Identifiant unique basé sur l'heure actuelle.
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            // Le nom CORRIGÉ par l'utilisateur est celui enregistré
            // (test de validation du sujet). trim() enlève les espaces.
            dishName: nameController.text.trim(),
            portionLabel: portion,
            date: date,
            assetPath: widget.sample.assetPath,
            notes: notesController.text.trim(),
          ),
        );

    // Retour jusqu'au premier écran de la pile (séance 7 : pile Navigator).
    Navigator.popUntil(context, (route) => route.isFirst);
  }
    // build() décrit l'interface à partir de l'état actuel (séance 6).
  // Il est rappelé après chaque setState.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barre du haut. Le bouton retour apparaît automatiquement
      // (séance 7, slide 12).
      appBar: AppBar(title: const Text('Analyse')),
      body: SafeArea(                    // évite l'encoche et les barres système
        child: SingleChildScrollView(    // l'écran défile : pas de débordement
          padding: const EdgeInsets.all(16),
          child: Form(                   // regroupe les champs à valider ensemble
            key: formKey,
            child: Column(               // empile les éléments verticalement
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Le build ne montre que la STRUCTURE : chaque morceau
                // est défini dans une méthode plus bas (chapitre 4,
                // décomposer l'interface en petits morceaux).
                buildImage(),
                const SizedBox(height: 16),   // espace vertical
                buildSimulationBox(),
                const SizedBox(height: 16),
                buildNameField(),
                const SizedBox(height: 16),
                buildPortionField(),
                const SizedBox(height: 16),
                buildDateTile(),
                const SizedBox(height: 16),
                buildNotesField(),
                const SizedBox(height: 24),
                buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
    // Image choisie, visible AVANT l'enregistrement (test du sujet).
  Widget buildImage() {
    return ClipRRect(                          // arrondit les coins de l'image
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(                      // image locale du dossier assets
        widget.sample.assetPath,
        height: 200,
        width: double.infinity,                // toute la largeur disponible
        fit: BoxFit.cover,                     // remplit le cadre sans déformer
        // Appelé si l'image est introuvable : cas "image absente"
        // demandé par le sujet. L'appli ne plante pas.
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 200,
            color: Colors.grey.shade200,
            alignment: Alignment.center,
            child: const Text('Image indisponible'),
          );
        },
      ),
    );
  }

  // Encadré vert : résultat de la simulation, avec la mention obligatoire
  // "simulation locale" / "résultat illustratif" (sujet, section 6).
  Widget buildSimulationBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      // Deux chaînes côte à côte sont collées automatiquement par Dart.
      // ${...} insère une valeur dans le texte (chapitre 2, section 2.6).
      child: Text(
        'Plat reconnu (simulation locale) : '
        '${widget.sample.proposedDish}\n'
        'Résultat illustratif : aucun modèle IA réel n\'est exécuté.',
      ),
    );
  }

  // Champ "Nom du plat" : modifiable, avec validation (séance 6).
  Widget buildNameField() {
    return TextFormField(
      controller: nameController,          // relie le champ au controller
      decoration: const InputDecoration(
        labelText: 'Nom du plat',
        border: OutlineInputBorder(),
      ),
      // validator : retourne un message si erreur, null si tout va bien
      // (séance 6, slide 28).
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Le nom du plat est obligatoire';
        }
        if (value.trim().length < 3) {
          return 'Au moins 3 caractères';
        }
        return null; // valeur correcte
      },
    );
  }

  // Liste déroulante pour la portion.
  Widget buildPortionField() {
    return DropdownButtonFormField<String>(
      initialValue: portion,               // valeur affichée au départ
      decoration: const InputDecoration(
        labelText: 'Portion approximative',
        border: OutlineInputBorder(),
      ),
      // On transforme chaque texte de la liste en élément de menu
      // (map + toList : chapitre 3, section 3.12).
      items: portions
          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
          .toList(),
      // Appelé quand l'utilisateur choisit une portion.
      onChanged: (value) {
        if (value != null) {
          setState(() => portion = value); // met à jour l'état + redessine
        }
      },
    );
  }

  // Ligne cliquable qui affiche la date et ouvre le calendrier.
  Widget buildDateTile() {
    return ListTile(
      shape: RoundedRectangleBorder(       // bordure pour ressembler aux champs
        side: const BorderSide(color: Colors.grey),
        borderRadius: BorderRadius.circular(4),
      ),
      leading: const Icon(Icons.calendar_today),
      title: Text('Date : ${date.day}/${date.month}/${date.year}'),
      trailing: const Icon(Icons.edit),
      onTap: pickDate,                     // touche = ouvre le calendrier
    );
  }

  // Champ de notes, facultatif : pas de validator.
  Widget buildNotesField() {
    return TextFormField(
      controller: notesController,
      maxLines: 2,
      decoration: const InputDecoration(
        labelText: 'Notes (facultatif)',
        border: OutlineInputBorder(),
      ),
    );
  }

  // Bouton d'enregistrement : appelle save() au clic.
  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,              // bouton sur toute la largeur
      child: FilledButton.icon(
        onPressed: save,                   // callback (séance 6, slide 11)
        icon: const Icon(Icons.save),
        label: const Text('Enregistrer dans le journal'),
      ),
    );
  }
}