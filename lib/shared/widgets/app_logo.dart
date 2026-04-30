import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Branded app logo icon — can be replaced with an SVG/image asset.
class AppLogo extends StatelessWidget {
  final double size;
  final Color? color;

  const AppLogo({super.key, this.size = 48, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.fitness_center_rounded,
          color: c,
          size: size * 0.55,
        ),
      ),
    );
  }
}
