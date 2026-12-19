import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../auth/logout_button.dart';
import '../data/food_catalog.dart';
import '../models/food_sample.dart';
import '../providers/food_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dish_arch.dart';
import '../widgets/meal_image.dart';
import '../widgets/meal_row.dart';
import '../widgets/page_body.dart';
import '../widgets/responsive_grid.dart';
import 'analysis_screen.dart';
import 'gallery_screen.dart';

class HomeScreen extends StatelessWidget {
  // Appelée par "Voir le journal" : MainScreen change alors d'onglet.
  final VoidCallback onOpenJournal;

  const HomeScreen({super.key, required this.onOpenJournal});

  @override
  Widget build(BuildContext context) {
    // watch : l'écran se redessine quand le journal change (séance 8).
    final food = context.watch<FoodProvider>();
    final recent = food.entries.take(3).toList();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      // Icônes de la barre d'état en blanc, car le haut de l'écran est vert.
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SingleChildScrollView(
          child: Column(
            children: [
              buildHero(context),
              const SizedBox(height: 32),

              PageBody(child: buildOverview(context, food)),
              const SizedBox(height: 32),

              // Derniers repas : seulement s'il y en a.
              if (recent.isNotEmpty) ...[
                PageBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vos derniers repas', style: text.titleLarge),
                      const SizedBox(height: 8),
                      for (final entry in recent) MealRow(entry: entry),
                      TextButton(
                        onPressed: onOpenJournal,
                        child: const Text('Voir le journal'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              PageBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Les plats du catalogue', style: text.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Touchez un plat pour l\'ajouter à votre journal.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    ResponsiveGrid(
                      children: [
                        for (final sample in foodCatalog)
                          buildDish(context, sample),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Informations indicatives, sans objectif ni suivi '
                      'médical.',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Indicateurs simples demandés par le sujet : repas du jour, total,
  // et nombre de repas par plat. Mis à jour à chaque ajout ou suppression.
  Widget buildOverview(BuildContext context, FoodProvider food) {
    final text = Theme.of(context).textTheme;

    if (food.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (food.errorMessage != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(food.errorMessage!),
          TextButton(
            onPressed: food.loadEntries,
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    final today = food.entriesForDay(DateTime.now()).length;
    // Nombre de repas enregistrés par plat.
    final perDish = <String, int>{};
    for (final entry in food.entries) {
      perDish[entry.dishName] = (perDish[entry.dishName] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Vue d\'ensemble', style: text.titleLarge),
        const SizedBox(height: 12),
        // IntrinsicHeight + stretch : les deux cadres ont la même hauteur,
        // même si un libellé passe sur deux lignes.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: buildCount(context, today, 'aujourd\'hui', Icons.today),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: buildCount(
                  context,
                  food.count,
                  'au total',
                  Icons.restaurant,
                ),
              ),
            ],
          ),
        ),
        if (perDish.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Repas par plat', style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final dish in perDish.entries)
                Chip(
                  label: Text('${dish.key} : ${dish.value}'),
                  backgroundColor: AppColors.mint,
                  side: BorderSide.none,
                ),
            ],
          ),
        ],
      ],
    );
  }

  // Un compteur : icône, nombre, libellé.
  Widget buildCount(
    BuildContext context,
    int value,
    String label,
    IconData icon,
  ) {
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: text.headlineMedium?.copyWith(color: AppColors.green),
                ),
                Text('repas $label', style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Grand bandeau d'ouverture. Téléphone : texte puis image.
  // Grand écran : texte à gauche, image à droite.
  Widget buildHero(BuildContext context) {
    const image = 'assets/images/harira.jpg';

    return Container(
      width: double.infinity,
      color: AppColors.green,
      child: SafeArea(
        bottom: false,
        child: PageBody(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;

              if (width < 640) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    buildHeroText(context, 38),
                    const SizedBox(height: 28),
                    Center(
                      child: DishArch(
                        path: image,
                        width: width * 0.86,
                        height: width * 0.8,
                      ),
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 56),
                      child: buildHeroText(context, width < 900 ? 44 : 56),
                    ),
                  ),
                  const SizedBox(width: 40),
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: DishArch(
                      path: image,
                      width: width * 0.42,
                      height: width * 0.42,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget buildHeroText(BuildContext context, double titleSize) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'NutriVision',
                style: text.titleLarge?.copyWith(color: AppColors.saffron),
              ),
            ),
            const LogoutButton(color: Colors.white),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Vos repas, jour après jour, en photos',
          style: text.displaySmall?.copyWith(
            color: Colors.white,
            fontSize: titleSize,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Prenez votre plat en photo, vérifiez le nom proposé, '
          'puis gardez-le dans votre journal.',
          style: text.bodyLarge?.copyWith(color: AppColors.mint),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.saffron,
            foregroundColor: AppColors.ink,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GalleryScreen()),
            );
          },
          icon: const Icon(Icons.photo_camera),
          label: const Text('Ajouter un repas'),
        ),
      ],
    );
  }

  // Un plat du catalogue : photo, nom et description.
  Widget buildDish(BuildContext context, FoodSample sample) {
    final text = Theme.of(context).textTheme;
    final name = sample.proposedDish;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AnalysisScreen(sample: sample)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AspectRatio : la photo garde ses proportions à toute largeur.
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: MealImage(assetPath: sample.assetPath),
            ),
          ),
          const SizedBox(height: 8),
          Text(name, style: text.titleMedium),
          Text(dishDescriptions[name] ?? '', style: text.bodySmall),
        ],
      ),
    );
  }
}
