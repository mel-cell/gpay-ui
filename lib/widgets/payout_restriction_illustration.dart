import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PayoutRestrictionIllustration extends StatelessWidget {
  const PayoutRestrictionIllustration({super.key});

  @override
  Widget build(BuildContext context) => const AspectRatio(
    aspectRatio: 268 / 165,
    child: CustomPaint(painter: _RestrictedPayoutPainter()),
  );
}

class _RestrictedPayoutPainter extends CustomPainter {
  const _RestrictedPayoutPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 268, size.height / 165);

    void box(Rect rect, double radius, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color,
    );

    const coral = AppColors.qrisArtSkinShade;
    const screen = AppColors.payoutPhoneScreen;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 12, 268, 151),
        const Radius.circular(9),
      ),
      Paint()..color = AppColors.payoutArtPink,
    );

    final rays = Paint()
      ..color = AppColors.surface
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final (start, end) in [
      (const Offset(22, 46), const Offset(47, 58)),
      (const Offset(23, 95), const Offset(41, 95)),
      (const Offset(34, 141), const Offset(49, 129)),
      (const Offset(221, 69), const Offset(245, 61)),
      (const Offset(224, 101), const Offset(236, 103)),
      (const Offset(212, 132), const Offset(237, 147)),
    ]) {
      canvas.drawLine(start, end, rays);
    }

    canvas.drawPath(
      Path()
        ..moveTo(100, 160)
        ..cubicTo(92, 148, 85, 132, 89, 120)
        ..lineTo(139, 124)
        ..quadraticBezierTo(157, 104, 175, 82)
        ..quadraticBezierTo(184, 70, 190, 80)
        ..quadraticBezierTo(190, 89, 182, 108)
        ..quadraticBezierTo(176, 142, 154, 163)
        ..close(),
      Paint()..color = coral,
    );
    canvas.save();
    canvas.translate(127, 80);
    canvas.rotate(.045);
    box(const Rect.fromLTWH(-44, -77, 91, 151), 21, AppColors.payoutPhoneFrame);
    box(const Rect.fromLTWH(-35, -53, 73, 114), 4, screen);
    box(const Rect.fromLTWH(-12, -65, 26, 5), 3, AppColors.primaryBlue);
    canvas.drawCircle(
      const Offset(20, -62.5),
      2.5,
      Paint()..color = AppColors.primaryBlue,
    );

    canvas.drawPath(
      Path()
        ..moveTo(-23, -14)
        ..lineTo(0, -35)
        ..lineTo(24, -14)
        ..close(),
      Paint()..color = AppColors.headerMid,
    );
    canvas.drawCircle(
      const Offset(0, -23),
      4,
      Paint()..color = AppColors.surface,
    );
    for (final x in [-15.0, -3.0, 9.0]) {
      box(Rect.fromLTWH(x, -13, 7, 19), 1, AppColors.walletIcon);
    }
    box(const Rect.fromLTWH(-23, 7, 47, 5), 2, AppColors.walletIcon);
    for (final y in [19.0, 30.0]) {
      box(
        Rect.fromLTWH(-23, y, 47, 5),
        3,
        AppColors.walletIcon.withValues(alpha: .32),
      );
    }
    canvas.restore();

    for (final (x, y, width) in [
      (76.0, 56.0, 15.0),
      (78.0, 80.0, 16.0),
      (81.0, 103.0, 16.0),
      (85.0, 125.0, 13.0),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(-.35);
      box(Rect.fromLTWH(-width / 2, -9, width, 22), 8, coral);
      canvas.restore();
    }

    const badge = Offset(183, 36);
    canvas.drawCircle(badge, 31, Paint()..color = AppColors.alertRed);
    final whiteStroke = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(badge, 18, whiteStroke);
    canvas.drawLine(
      badge + const Offset(-12, 12),
      badge + const Offset(12, -12),
      whiteStroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RestrictedPayoutPainter oldDelegate) => false;
}
