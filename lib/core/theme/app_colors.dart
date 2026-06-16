import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1BC7F2);
  static const Color background = Color(0xFF00111D);
  static const Color surface = Color(0xFF264156);
  static const Color cardBg = Color(0xFF1D3141);
  
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textPlaceholder = Color(0xFF637381);
  
  static const Color border = Color(0xFF2C4155);
  static const Color error = Color(0xFFFF4B4B);
  static const Color success = Color(0xFF4CAF50);

  static const Gradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00C2FF), Color(0xFF0089B5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient darkGradient = LinearGradient(
    colors: [Color(0xFF00111D), Color(0xFF002233)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
