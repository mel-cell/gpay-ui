import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  // Header gradient (rich ocean blue-teal matching reference)
  static const headerDark = Color(0xFF055473);
  static const headerMid = Color(0xFF0C7CA5);
  static const headerLight = Color(0xFF075D7F);

  // Brand & action accents
  static const primaryBlue = Color(0xFF0284C7);
  static const softBlue = Color(0xFFE0F2FE);
  static const qrisBlueTop = Color(0xFF38BDF8);
  static const qrisBlueBottom = Color(0xFF0284C7);
  static const actionGreen = Color(0xFF16A34A);
  static const actionGreenDark = Color(0xFF0E8F3C);
  static const mintSearchBg = Color(0xFFF0FDF4);
  static const mintSearchBorder = Color(0xFF86EFAC);
  static const securityLime = Color(0xFF76C82A);

  // Alerts & badges
  static const alertRed = Color(0xFFD92D20);
  static const alertCream = Color(0xFFFFFBEB);

  // Surfaces & neutrals
  static const canvas = Color(0xFFF5F7F9);
  static const surface = Color(0xFFFFFFFF);
  static const tileBg = Color(0xFFF4F7F9);
  static const ink = Color(0xFF172B35);
  static const muted = Color(0xFF526671);
  static const line = Color(0xFFE4E9ED);

  // Legacy aliases
  static const teal = headerMid;
  static const deepTeal = headerDark;
  static const aqua = softBlue;
  static const navy = ink;
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
    );
  }
}
