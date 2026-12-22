import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum HelpTopicSymbol { qris, payout, airtime, account }

class HelpTopicIcon extends StatelessWidget {
  const HelpTopicIcon(this.symbol, {super.key});

  final HelpTopicSymbol symbol;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 34,
    child: CustomPaint(painter: _HelpTopicPainter(symbol)),
  );
}

class _HelpTopicPainter extends CustomPainter {
  const _HelpTopicPainter(this.symbol);

  final HelpTopicSymbol symbol;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 34, size.height / 34);

    void card(Rect rect, Color color, [double radius = 3]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        Paint()..color = color,
      );
    }

    switch (symbol) {
      case HelpTopicSymbol.qris:
        canvas.save();
        canvas.translate(13, 18);
        canvas.rotate(-.25);
        card(const Rect.fromLTWH(-8, -12, 16, 24), AppColors.headerDark);
        card(const Rect.fromLTWH(-5, -9, 10, 15), AppColors.surface, 1);
        canvas.restore();
        card(const Rect.fromLTWH(16, 6, 14, 16), AppColors.qrisArtGold);
        for (final (x, y) in [(18.0, 8.0), (24.0, 8.0), (18.0, 14.0)]) {
          card(Rect.fromLTWH(x, y, 4, 4), AppColors.ink, 0);
          card(Rect.fromLTWH(x + 1, y + 1, 2, 2), AppColors.qrisArtGold, 0);
        }
        card(const Rect.fromLTWH(24, 15, 3, 4), AppColors.ink, 0);
      case HelpTopicSymbol.payout:
        card(const Rect.fromLTWH(4, 20, 8, 8), AppColors.headerDark, 1);
        canvas.drawPath(
          Path()
            ..moveTo(12, 21)
            ..lineTo(18, 17)
            ..lineTo(25, 19)
            ..quadraticBezierTo(29, 18, 29, 21)
            ..lineTo(23, 26)
            ..quadraticBezierTo(20, 28, 12, 26)
            ..close(),
          Paint()..color = AppColors.qrisArtSkin,
        );
        canvas.save();
        canvas.translate(21, 12);
        canvas.rotate(-.25);
        card(const Rect.fromLTWH(-9, -6, 18, 12), AppColors.keuanganGreen, 2);
        canvas.drawCircle(
          Offset.zero,
          3,
          Paint()..color = AppColors.securityLime,
        );
        canvas.restore();
      case HelpTopicSymbol.airtime:
        canvas.save();
        canvas.translate(11, 15);
        canvas.rotate(.15);
        card(const Rect.fromLTWH(-7, -10, 14, 22), AppColors.walletIcon);
        card(const Rect.fromLTWH(-4, -7, 8, 10), AppColors.navActivePill, 1);
        canvas.restore();
        canvas.save();
        canvas.translate(23, 19);
        canvas.rotate(.2);
        card(const Rect.fromLTWH(-7, -10, 14, 22), AppColors.qrisArtOrange);
        card(const Rect.fromLTWH(-4, -7, 8, 12), AppColors.primaryBlue, 1);
        card(const Rect.fromLTWH(-2, 7, 4, 1), AppColors.surface, 0);
        canvas.restore();
      case HelpTopicSymbol.account:
        card(const Rect.fromLTWH(7, 5, 20, 25), AppColors.headerMid);
        card(const Rect.fromLTWH(10, 8, 14, 19), AppColors.navActivePill, 1);
        card(const Rect.fromLTWH(13, 3, 8, 6), AppColors.walletIcon, 2);
        card(const Rect.fromLTWH(12, 12, 4, 5), AppColors.walletIcon, 1);
        for (final y in [14.0, 20.0, 23.0]) {
          card(
            Rect.fromLTWH(y == 14 ? 18 : 12, y, y == 14 ? 4 : 10, 1),
            AppColors.headerMid,
            0,
          );
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HelpTopicPainter oldDelegate) =>
      oldDelegate.symbol != symbol;
}
