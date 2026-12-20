import 'package:material_ui/material_ui.dart';

class AppColors {
  static const ink = Color(0xFF172B35);
  static const muted = Color(0xFF526671);
  static const teal = Color(0xFF007D91);
  static const deepTeal = Color(0xFF005B6B);
  static const aqua = Color(0xFFDDF5F7);
  static const canvas = Color(0xFFF5F7F8);
  static const line = Color(0xFFDCE4E7);
  static const navy = Color(0xFF102A3A);
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
    ),
  );
}
