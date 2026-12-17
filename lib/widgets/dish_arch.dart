import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'meal_image.dart';

// Photo d'un plat vue à travers une arche marocaine (image de l'accueil).
class DishArch extends StatelessWidget {
  final String path;
  final double width;
  final double height;

  const DishArch({
    super.key,
    required this.path,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _ArchClipper(),
      child: Container(
        width: width,
        height: height,
        color: AppColors.saffron,
        // Le fond safran dépasse de quelques pixels : il dessine le contour.
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
        child: ClipPath(
          clipper: _ArchClipper(),
          child: MealImage(assetPath: path, height: height),
        ),
      ),
    );
  }
}

// Forme de l'arche : deux murs droits et deux courbes vers la pointe.
class _ArchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final wall = w * 0.5; // hauteur où les courbes commencent
    return Path()
      ..moveTo(0, h)
      ..lineTo(0, wall)
      ..cubicTo(0, wall * 0.45, w * 0.3, wall * 0.25, w / 2, 0)
      ..cubicTo(w * 0.7, wall * 0.25, w, wall * 0.45, w, wall)
      ..lineTo(w, h)
      ..close();
  }

  @override
  bool shouldReclip(_ArchClipper oldClipper) => false;
}
