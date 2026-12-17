import 'package:flutter/material.dart';

// Grille de 2 colonnes sur téléphone, 3 sur écran plus large.
// La hauteur de chaque case s'adapte à son contenu : aucun texte n'est coupé.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;

  const ResponsiveGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 600 ? 3 : 2;
        final gap = constraints.maxWidth > 600 ? 24.0 : 14.0;
        // floorToDouble évite qu'un arrondi renvoie une case à la ligne.
        final width =
            ((constraints.maxWidth - gap * (columns - 1)) / columns)
                .floorToDouble();

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
