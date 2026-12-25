import 'package:material_ui/material_ui.dart';

class AppColors {
  // Ocean blue header, from the central highlight to the outer edge.
  static const headerDar2k = Color(0xFF0B5670);
  static const headerMid = Color(0xFF0E7190);
  static const headerLight = Color(0xFF1689A8);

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

  // QRIS disabled screen and officer illustration.
  static const qrisStatusBackground = Color(0xFFECEEF0);
  static const qrisContactTop = Color(0xFF76BE77);
  static const qrisContactBottom = Color(0xFF008811);
  static const qrisArtOrange = Color(0xFFF29100);
  static const qrisArtInk = Color(0xFF111010);
  static const qrisArtSkin = Color(0xFFF6A1A7);
  static const qrisArtSkinShade = Color(0xFFE98590);
  static const qrisArtUniform = Color(0xFF999B99);
  static const qrisArtCharcoal = Color(0xFF444644);
  static const qrisArtGold = Color(0xFFFCC54A);
  static const qrisArtBadge = Color(0xFFD3D5D4);
  static const qrisArtWhistle = Color(0xFFBB3141);

  // Dompet surfaces.
  static const walletBackground = Color(0xFFECEFF0);
  static const walletCard = Color(0xFFF8FAFB);
  static const walletIcon = Color(0xFF0BA9C6);

  static const helpPromo = Color(0xFFD21D8A);

  // Pencairan dana and its restriction illustration.
  static const payoutWarning = Color(0xFF924B17);
  static const payoutArtPink = Color(0xFFF6B1C3);
  static const payoutPhoneFrame = Color(0xFF4324CF);
  static const payoutPhoneScreen = Color(0xFFB5EAEC);

  // Alerts & badges
  static const alertRed = Color(0xFFD92D20);
  static const alertCream = Color(0xFFFFFBEB);

  // Keuangan screen tokens (extracted from Keuangan reference)
  static const keuanganGreen = Color(0xFF0A8A20);
  static const keuanganGreenLight = Color(0xFF28A738);
  static const bukaPillTop = Color(0xFF63BA4B);
  static const bukaPillBottom = Color(0xFF3E9B2D);
  static const segmentTrack = Color(0xFFE6EAEE);
  static const disabledCircle = Color(0xFFB8C0C7);
  static const subtlePlaceholder = Color(0xFF96A2AC);
  static const sectionBand = Color(0xFFECEFF2);
  static const helpBadgeDark = Color(0xFF424A52);
  static const grossHalo = Color(0xFFDCFCE7);
  static const deductionHalo = Color(0xFFFEE2E2);
  static const deductionRed = Color(0xFFEF4444);
  static const letterPeachTop = Color(0xFFFBE9D5);
  static const letterPeachBottom = Color(0xFFF5DEC4);
  static const letterSubtext = Color(0xFF6A5D52);
  static const letterKraft = Color(0xFFC69C72);
  static const letterKraftDark = Color(0xFFA97E55);
  static const airmailNavy = Color(0xFF1E3A8A);
  static const navActiveBlue = Color(0xFF00A5DF);
  static const navActivePill = Color(0xFFDDF4FD);

  // Surfaces & neutrals
  static const canvas = Color(0xFFF5F7F9);
  static const surface = Color(0xFFFFFFFF);
  static const tileBg = Color(0xFFF4F7F9);
  static const ink = Color(0xFF172B35);
  static const muted = Color(0xFF526671);
  static const line = Color(0xFFE4E9ED);
  static const skeletonBase = Color(0xFFE8EDF1);
  static const skeletonHighlight = Color(0xFFF6F8FA);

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
      fontFamily: 'PlusJakartaSans',
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'PlusJakartaSans',
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
    );
  }
}
