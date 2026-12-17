// ----- Imports : on déclare les fichiers/packages dont on a besoin -----
import 'package:flutter/foundation.dart';    // kIsWeb, Uint8List
import 'package:flutter/material.dart';      // les widgets Flutter
import 'package:image_picker/image_picker.dart'; // XFile : photo choisie
import 'package:provider/provider.dart';     // context.read (séance 8)
import '../data/food_catalog.dart';          // descriptions des plats
import '../models/food_entry.dart';          // modèle d'un repas enregistré
import '../models/food_sample.dart';         // modèle d'une image de la galerie
import '../providers/food_provider.dart';    // la liste partagée des repas
import '../services/meal_recognizer.dart';   // résultat d'une analyse
import '../services/photo_recognizer.dart';  // modèle IA (.tflite)
import '../theme/app_theme.dart';            // couleurs de l'application
import '../utils/dates.dart';                // date en toutes lettres
import '../widgets/meal_image.dart';         // image de démo ou photo
import '../widgets/page_body.dart';          // largeur maximale du contenu

// ----- Le widget : sa configuration (immuable) -----
// StatefulWidget car l'écran contient des valeurs qui changent
// (portion, date, texte saisi). Séance 6.
// Trois usages : image de démo (sample), photo de l'utilisateur
// (selectedImage) ou modification d'un repas existant (entry).
class AnalysisScreen extends StatefulWidget {
  final FoodSample? sample;
  final XFile? selectedImage;
  final FoodEntry? entry;

  // Résultat déjà calculé (utilisé par les tests). Sinon, une photo
  // choisie est analysée par le modèle IA à l'ouverture de l'écran.
  final RecognitionResult? recognition;

  const AnalysisScreen({
    super.key,
    this.sample,
    this.selectedImage,
    this.entry,
    this.recognition,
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

  // Plat du catalogue dont on affiche la description.
  String? selectedDish;

  // Résultat du modèle IA pour la photo choisie.
  RecognitionResult? recognition;
  bool isAnalysing = false;

  // Contenu de la photo choisie, lu une seule fois.
  Future<Uint8List>? photoBytes;

  bool get isEditing => widget.entry != null;

  // Appelée une seule fois, à la création du State.
  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    final proposed = widget.sample?.proposedDish ?? '';

    // Le champ "Nom du plat" est prérempli : nom enregistré (modification)
    // ou plat proposé par la simulation (image de démo).
    selectedDish = entry?.dishName ?? (proposed.isEmpty ? null : proposed);
    nameController = TextEditingController(text: selectedDish ?? '');

    // En modification, on reprend les valeurs enregistrées.
    if (entry != null) {
      portion = entry.portionLabel;
      date = entry.date;
      notesController.text = entry.notes;
    }

    photoBytes = widget.selectedImage?.readAsBytes();
    recognition = widget.recognition;
    if (photoBytes != null && recognition == null && !isEditing) {
      analysePhoto();
    }
  }

  // Envoie la photo au modèle de deep learning, sur l'appareil.
  Future<void> analysePhoto() async {
    setState(() => isAnalysing = true);
    RecognitionResult? result;
    try {
      result = await PhotoRecognizer().recognize(await photoBytes!);
    } catch (e) {
      // Fichier illisible : l'utilisateur saisit le nom lui-même.
      debugPrint('ANALYSE IMPOSSIBLE : $e');
    }
    if (!mounted) return;
    setState(() {
      isAnalysing = false;
      recognition = result;
      // On ne remplace pas un nom déjà saisi par l'utilisateur.
      final dish = result?.dish;
      if (dish != null && nameController.text.trim().isEmpty) {
        chooseDish(dish);
      }
    });
  }

  // L'utilisateur choisit un plat proposé : on remplit le nom.
  void chooseDish(String dish) {
    setState(() {
      selectedDish = dish;
      nameController.text = dish;
    });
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

  // Valide le formulaire puis enregistre le repas dans la base SQLite.
  Future<void> save() async {
    // validate() exécute tous les validator ; true si tout est correct.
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
        messenger.showSnackBar(
          const SnackBar(content: Text('Modifications enregistrées')),
        );
        // Retour à la fiche du repas.
        if (mounted) navigator.pop();
        return;
      }

      await food.addEntry(
        FoodEntry(
          // Identifiant unique basé sur l'heure actuelle.
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          // Le nom CORRIGÉ par l'utilisateur est celui enregistré
          // (test de validation du sujet). trim() enlève les espaces.
          dishName: nameController.text.trim(),
          portionLabel: portion,
          date: date,
          // Image de démonstration, ou chaîne vide pour une photo.
          assetPath: widget.sample?.assetPath ?? '',
          // Chemin disponible sur Android, pas sur Web.
          localImagePath: kIsWeb ? null : widget.selectedImage?.path,
          // Contenu de la photo, enregistré dans la base (Web et Android).
          imageBytes: photoBytes == null ? null : await photoBytes!,
          notes: notesController.text.trim(),
        ),
      );

      messenger.showSnackBar(
        const SnackBar(content: Text('Repas enregistré dans le journal')),
      );
      // Retour jusqu'au premier écran de la pile (séance 7 : pile Navigator).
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
        title: Text(isEditing ? 'Modifier le repas' : 'Vérifier le repas'),
      ),
      body: SafeArea(                    // évite l'encoche et les barres système
        child: SingleChildScrollView(    // l'écran défile : pas de débordement
          padding: const EdgeInsets.only(top: 8, bottom: 32),
          child: PageBody(
            child: Form(                 // regroupe les champs à valider ensemble
              key: formKey,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Téléphone : tout est empilé.
                  if (constraints.maxWidth < 700) {
                    return Column(
                      children: [
                        buildImage(),
                        const SizedBox(height: 16),
                        buildFields(),
                      ],
                    );
                  }
                  // Grand écran : photo à gauche, formulaire à droite.
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: buildImage()),
                      const SizedBox(width: 32),
                      Expanded(child: buildFields()),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Résultat de l'analyse puis champs du formulaire.
  Widget buildFields() {
    return Column(
      children: [
        if (!isEditing) ...[
          buildResultBox(),
          const SizedBox(height: 20),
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
    );
  }

  // Image choisie, visible AVANT l'enregistrement (test du sujet).
  Widget buildImage() {
    final Widget image;
    final entry = widget.entry;
    if (entry != null) {
      image = MealImage.entry(entry);
    } else if (photoBytes != null) {
      // La photo est lue de façon asynchrone : chargement en attendant.
      image = FutureBuilder<Uint8List>(
        future: photoBytes,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const MealImage();
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return MealImage(bytes: snapshot.data);
        },
      );
    } else {
      // Image de démo ; gère aussi le cas "image absente".
      image = MealImage(assetPath: widget.sample?.assetPath ?? '');
    }

    return AspectRatio(
      aspectRatio: 3 / 2,
      child: ClipRRect(                        // arrondit les coins de l'image
        borderRadius: BorderRadius.circular(20),
        child: image,
      ),
    );
  }

  // Encadré : résultat de l'analyse. La mention "simulation" est obligatoire
  // quand aucun modèle IA réel n'est exécuté (sujet, section 6).
  Widget buildResultBox() {
    final text = Theme.of(context).textTheme;

    if (isAnalysing) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Analyse de la photo par le modèle IA…')),
          ],
        ),
      );
    }

    final result = recognition;
    // Photo : plat trouvé par l'analyse. Démo : plat lié à l'image.
    final proposed = widget.sample?.proposedDish ?? '';
    final String? recognized;
    if (result != null) {
      recognized = result.dish;
    } else {
      recognized = proposed.isEmpty ? null : proposed;
    }
    final isSimulation = result?.isSimulation ?? true;
    final confidence = result?.confidence;
    final suggestions = result?.suggestions ?? const <String>[];
    // Description issue du catalogue local (null si aucun plat choisi).
    final description = dishDescriptions[selectedDish];

    final source = isSimulation ? 'simulation' : 'modèle IA';
    final title = recognized != null
        ? 'Plat reconnu ($source) : $recognized'
        : 'Plat non reconnu ($source)';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: recognized != null ? AppColors.mint : AppColors.saffronLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          if (confidence != null)
            Text('Confiance du modèle : ${(confidence * 100).round()} %'),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(description),
          ],
          // Autres plats possibles : un appui remplace le nom proposé.
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              recognized != null
                  ? 'Ce n\'est pas le bon plat ? Choisissez-en un autre ou '
                      'corrigez le nom.'
                  : 'Choisissez un plat ou saisissez son nom ci-dessous.',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestions
                  .map(
                    (dish) => ChoiceChip(
                      label: Text(dish),
                      selected: dish == selectedDish,
                      onSelected: (_) => chooseDish(dish),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            '${isSimulation ? 'Résultat illustratif : aucun modèle IA réel '
                'n\'est exécuté.' : 'Le modèle peut se tromper, surtout sur '
                'un plat qu\'il ne connaît pas : vérifiez le nom.'} '
            'La portion et les apports réels ne peuvent pas être déduits '
            'de façon fiable d\'une simple photo.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }

  // Champ "Nom du plat" : modifiable, avec validation (séance 6).
  Widget buildNameField() {
    return TextFormField(
      controller: nameController,          // relie le champ au controller
      decoration: const InputDecoration(
        labelText: 'Nom du plat',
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
        side: const BorderSide(color: AppColors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      tileColor: Colors.white,
      leading: const Icon(Icons.calendar_today),
      title: Text(formatDate(date)),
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
