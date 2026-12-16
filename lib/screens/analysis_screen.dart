// ----- Imports : on déclare les fichiers/packages dont on a besoin -----
import 'package:flutter/material.dart';      // les widgets Flutter
import 'package:provider/provider.dart';  
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';   // context.read (séance 8)
import '../models/food_entry.dart';          // modèle d'un repas enregistré
import '../models/food_sample.dart';         // modèle d'une image de la galerie
import '../providers/food_provider.dart';    // la liste partagée des repas

// ----- Le widget : sa configuration (immuable) -----
// StatefulWidget car l'écran contient des valeurs qui changent
// (portion, date, texte saisi). Séance 6.
class AnalysisScreen extends StatefulWidget {
  // Le plat choisi dans la galerie, reçu par le constructeur (séance 7).
final FoodSample? sample;
final XFile? selectedImage;
final String? proposedDish;
// Repas existant : l'écran sert alors à le modifier.
final FoodEntry? entry;

const AnalysisScreen({
  super.key,
  this.sample,
  this.selectedImage,
  this.proposedDish,
  this.entry,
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
  bool isSaving = false; // évite un double enregistrement

  bool get isEditing => widget.entry != null;

  // Appelée une seule fois, à la création du State.
  @override
  void initState() {
    super.initState();
    // Le champ "Nom du plat" est prérempli avec la proposition simulée.
    // "widget.sample" : on accède au widget depuis son State.
    nameController = TextEditingController(
        text: widget.entry?.dishName ??
            widget.sample?.proposedDish ??
            widget.proposedDish ??
            '',
    );

    // En modification, on reprend les valeurs enregistrées.
    final entry = widget.entry;
    if (entry != null) {
      portion = entry.portionLabel;
      date = entry.date;
      notesController.text = entry.notes;
    }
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
      // Le calendrier renvoie minuit : on conserve l'heure du repas.
      setState(() => date = DateTime(picked.year, picked.month, picked.day,
          date.hour, date.minute, date.second));
    }
  }

  // Valide le formulaire puis enregistre le repas.
  
Future<void> save() async {
  // Vérifier les champs du formulaire.
  final isValid = formKey.currentState!.validate();
  if (!isValid || isSaving) return;

  setState(() => isSaving = true);

  // Lus avant tout await.
  final food = context.read<FoodProvider>();
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);

  try {
    if (isEditing) {
      await food.updateEntry(
        widget.entry!.copyWith(
          dishName: nameController.text.trim(),
          portionLabel: portion,
          date: date,
          notes: notesController.text.trim(),
        ),
      );
      // Retour à la fiche du repas.
      if (mounted) navigator.pop();
      return;
    }

    // Récupérer les données de la photo sélectionnée.
    final imageBytes = widget.selectedImage == null
        ? null
        : await widget.selectedImage!.readAsBytes();

    // Enregistrer le repas dans le Provider.
    await food.addEntry(
      FoodEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        dishName: nameController.text.trim(),
        portionLabel: portion,
        date: date,

        // Image de démonstration, ou chaîne vide pour une photo.
        assetPath: widget.sample?.assetPath ?? '',

        // Chemin disponible sur Android, pas sur Web.
        localImagePath: !kIsWeb
            ? widget.selectedImage?.path
            : null,

        // Données de l'image compatibles Web et Android.
        imageBytes: imageBytes,

        notes: notesController.text.trim(),
      ),
    );

    // Retourner à l'écran principal.
    if (mounted) navigator.popUntil((route) => route.isFirst);
  } catch (e) {
    debugPrint('ERREUR ENREGISTREMENT SQLITE : $e');
    if (!mounted) return;
    setState(() => isSaving = false);
    messenger.showSnackBar(
      const SnackBar(content: Text("L'enregistrement a échoué.")),
    );
  }
}

    // build() décrit l'interface à partir de l'état actuel (séance 6).
  // Il est rappelé après chaque setState.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barre du haut. Le bouton retour apparaît automatiquement
      // (séance 7, slide 12).
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier le repas' : 'Analyse'),
      ),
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
                if (!isEditing) ...[
                  buildSimulationBox(),
                  const SizedBox(height: 16),
                ],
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
  // Photo déjà enregistrée (modification).
  final savedBytes = widget.entry?.imageBytes;
  if (savedBytes != null) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.memory(
        savedBytes,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  // Photo choisie depuis le téléphone.
  if (widget.selectedImage != null) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FutureBuilder(
        future: widget.selectedImage!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const SizedBox(
              height: 200,
              child: Center(child: Text('Image indisponible')),
            );
          }

          return Image.memory(
            snapshot.data!,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          );
        },
      ),
    );
  }

  // Image de démonstration.
  final assetPath = widget.sample?.assetPath ?? widget.entry?.assetPath ?? '';
  if (assetPath.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        assetPath,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const SizedBox(
            height: 200,
            child: Center(child: Text('Image indisponible')),
          );
        },
      ),
    );
  }

  return const SizedBox(
    height: 200,
    child: Center(child: Text('Aucune image sélectionnée')),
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
        '${widget.sample?.proposedDish ?? widget.proposedDish ?? "À identifier"}\n'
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
        onPressed: isSaving ? null : save, // callback (séance 6, slide 11)
        icon: const Icon(Icons.save),
        label: Text(isEditing
            ? 'Enregistrer les modifications'
            : 'Enregistrer dans le journal'),
      ),
    );
  }
}