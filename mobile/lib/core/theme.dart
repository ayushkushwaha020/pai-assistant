import 'package:flutter/material.dart';

class PaiTheme {
  static const Color bgCanvas = Color(0xFF070B14);
  static const Color bgSurface = Color(0xFF0D1424);
  static const Color bgElevated = Color(0xFF131C31);
  static const Color borderSubtle = Color(0xFF1E293B);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentViolet = Color(0xFF8B5CF6);
  static const Color verifiedGreen = Color(0xFF10B981);
  static const Color approvalAmber = Color(0xFFF59E0B);
  static const Color securityRed = Color(0xFFEF4444);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgCanvas,
        colorScheme: const ColorScheme.dark(
          primary: accentBlue,
          secondary: accentViolet,
          surface: bgSurface,
          error: securityRed,
        ),
        cardTheme: CardThemeData(
          color: bgSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: borderSubtle),
          ),
        ),
        useMaterial3: true,
      );
}
