import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class QrisStatusIllustration extends StatelessWidget {
  const QrisStatusIllustration({super.key});

  @override
  Widget build(BuildContext context) => const AspectRatio(
    aspectRatio: 220 / 136,
    child: CustomPaint(painter: _OfficerPainter()),
  );
}

class _OfficerPainter extends CustomPainter {
  const _OfficerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 220, size.height / 136);

    void fill(Path path, Color color) {
      canvas.drawPath(path, Paint()..color = color);
    }

    void oval(double x, double y, double w, double h, Color color) {
      canvas.drawOval(Rect.fromLTWH(x, y, w, h), Paint()..color = color);
    }

    void line(Path path, [double width = 2]) {
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.qrisArtInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    const ink = AppColors.qrisArtInk;
    const skin = AppColors.qrisArtSkin;
    const shade = AppColors.qrisArtSkinShade;
    const uniform = AppColors.qrisArtUniform;
    const charcoal = AppColors.qrisArtCharcoal;
    const gold = AppColors.qrisArtGold;

    final panel = RRect.fromRectAndRadius(
      const Rect.fromLTRB(1, 13, 219, 135),
      const Radius.circular(29),
    );
    canvas.drawRRect(panel, Paint()..color = AppColors.qrisArtOrange);
    canvas.save();
    canvas.clipRRect(panel);
    fill(
      Path()
        ..moveTo(68, 136)
        ..lineTo(80, 104)
        ..quadraticBezierTo(89, 90, 122, 91)
        ..lineTo(166, 97)
        ..quadraticBezierTo(199, 99, 207, 113)
        ..lineTo(224, 136)
        ..close(),
      uniform,
    );
    fill(
      Path()
        ..moveTo(80, 104)
        ..lineTo(99, 94)
        ..lineTo(112, 100)
        ..lineTo(104, 111)
        ..lineTo(78, 117)
        ..close(),
      charcoal,
    );
    fill(
      Path()
        ..moveTo(181, 99)
        ..lineTo(206, 106)
        ..lineTo(209, 115)
        ..lineTo(183, 111)
        ..close(),
      charcoal,
    );
    for (final x in [89.0, 96.0, 188.0, 195.0]) {
      fill(
        Path()
          ..moveTo(x, x < 100 ? 101 : 102)
          ..relativeLineTo(3, 1)
          ..relativeLineTo(4, 8)
          ..relativeLineTo(-3, -1)
          ..close(),
        gold,
      );
    }
    fill(
      Path()
        ..moveTo(94, 136)
        ..lineTo(92, 122)
        ..lineTo(133, 117)
        ..lineTo(139, 133)
        ..lineTo(126, 137)
        ..close(),
      charcoal,
    );
    fill(
      Path()
        ..moveTo(114, 95)
        ..lineTo(123, 85)
        ..lineTo(169, 98)
        ..lineTo(155, 118)
        ..lineTo(144, 114)
        ..lineTo(134, 123)
        ..quadraticBezierTo(123, 117, 114, 95)
        ..close(),
      charcoal,
    );
    canvas.restore();

    // Face, sideburns and cap.
    fill(
      Path()
        ..moveTo(105, 38)
        ..quadraticBezierTo(130, 23, 178, 39)
        ..lineTo(179, 65)
        ..quadraticBezierTo(181, 87, 169, 102)
        ..quadraticBezierTo(145, 114, 126, 92)
        ..quadraticBezierTo(119, 84, 116, 73)
        ..quadraticBezierTo(104, 75, 103, 61)
        ..close(),
      skin,
    );
    fill(
      Path()
        ..moveTo(101, 32)
        ..lineTo(180, 33)
        ..lineTo(180, 55)
        ..quadraticBezierTo(158, 64, 128, 48)
        ..lineTo(124, 68)
        ..lineTo(117, 68)
        ..quadraticBezierTo(115, 53, 105, 58)
        ..close(),
      ink,
    );
    oval(104, 56, 15, 21, skin);
    line(
      Path()
        ..moveTo(108, 60)
        ..quadraticBezierTo(115, 60, 115, 69)
        ..quadraticBezierTo(110, 70, 112, 64),
      1.6,
    );
    fill(
      Path()
        ..moveTo(91, 17)
        ..lineTo(182, 14)
        ..quadraticBezierTo(179, 34, 172, 41)
        ..quadraticBezierTo(143, 52, 102, 35)
        ..close(),
      charcoal,
    );
    oval(91, 2, 92, 24, ink);
    fill(
      Path()
        ..moveTo(101, 32)
        ..quadraticBezierTo(144, 47, 178, 31)
        ..lineTo(177, 42)
        ..quadraticBezierTo(147, 56, 105, 42)
        ..close(),
      ink,
    );
    fill(
      Path()
        ..moveTo(104, 38)
        ..quadraticBezierTo(146, 52, 176, 38)
        ..lineTo(174, 42)
        ..quadraticBezierTo(146, 57, 107, 43)
        ..close(),
      gold,
    );
    fill(
      Path()
        ..moveTo(142, 23)
        ..quadraticBezierTo(153, 25, 162, 22)
        ..lineTo(160, 35)
        ..quadraticBezierTo(155, 41, 150, 42)
        ..lineTo(142, 36)
        ..close(),
      AppColors.qrisArtBadge,
    );
    fill(
      Path()
        ..moveTo(151, 24)
        ..lineTo(162, 22)
        ..lineTo(160, 35)
        ..lineTo(150, 42)
        ..close(),
      AppColors.surface,
    );

    oval(128, 51, 20, 14, AppColors.surface);
    oval(158, 52, 17, 13, AppColors.surface);
    oval(137, 56, 5, 5, ink);
    oval(164, 56, 5, 5, ink);
    line(
      Path()
        ..moveTo(130, 51)
        ..lineTo(144, 54)
        ..moveTo(159, 54)
        ..lineTo(172, 50),
    );
    fill(
      Path()
        ..moveTo(149, 58)
        ..quadraticBezierTo(155, 66, 158, 72)
        ..quadraticBezierTo(154, 75, 148, 72)
        ..close(),
      shade,
    );
    line(
      Path()
        ..moveTo(151, 60)
        ..quadraticBezierTo(156, 70, 156, 73),
      1.5,
    );
    fill(
      Path()
        ..moveTo(135, 83)
        ..quadraticBezierTo(132, 78, 139, 76)
        ..quadraticBezierTo(141, 71, 147, 75)
        ..quadraticBezierTo(150, 71, 154, 76)
        ..quadraticBezierTo(162, 74, 166, 82)
        ..quadraticBezierTo(157, 80, 152, 85)
        ..quadraticBezierTo(144, 80, 135, 83)
        ..close(),
      ink,
    );
    line(
      Path()
        ..moveTo(140, 88)
        ..quadraticBezierTo(147, 84, 157, 87),
      2.4,
    );

    // Whistle and the hand holding it.
    fill(
      Path()
        ..moveTo(150, 86)
        ..lineTo(164, 88)
        ..lineTo(177, 96)
        ..lineTo(170, 101)
        ..lineTo(155, 93)
        ..close(),
      AppColors.qrisArtWhistle,
    );
    fill(
      Path()
        ..moveTo(205, 135)
        ..lineTo(190, 135)
        ..quadraticBezierTo(179, 132, 172, 125)
        ..quadraticBezierTo(162, 125, 159, 120)
        ..quadraticBezierTo(157, 117, 164, 115)
        ..quadraticBezierTo(154, 114, 154, 109)
        ..quadraticBezierTo(154, 106, 165, 106)
        ..quadraticBezierTo(153, 103, 155, 99)
        ..quadraticBezierTo(156, 95, 173, 101)
        ..quadraticBezierTo(183, 104, 186, 112)
        ..quadraticBezierTo(193, 123, 205, 135)
        ..close(),
      shade,
    );
    line(
      Path()
        ..moveTo(158, 101)
        ..lineTo(172, 105)
        ..moveTo(158, 109)
        ..lineTo(170, 112)
        ..moveTo(162, 117)
        ..lineTo(171, 118),
      1.4,
    );

    // Raised palm in the foreground.
    final palm = Path()
      ..moveTo(12, 103)
      ..quadraticBezierTo(7, 89, 5, 62)
      ..lineTo(3, 45)
      ..quadraticBezierTo(2, 37, 7, 37)
      ..quadraticBezierTo(12, 36, 15, 45)
      ..lineTo(20, 64)
      ..lineTo(11, 28)
      ..quadraticBezierTo(9, 19, 15, 17)
      ..quadraticBezierTo(22, 15, 25, 26)
      ..lineTo(33, 56)
      ..lineTo(24, 13)
      ..quadraticBezierTo(23, 4, 30, 4)
      ..quadraticBezierTo(36, 4, 39, 15)
      ..lineTo(48, 54)
      ..lineTo(40, 19)
      ..quadraticBezierTo(39, 10, 46, 10)
      ..quadraticBezierTo(52, 10, 55, 21)
      ..lineTo(65, 72)
      ..quadraticBezierTo(66, 64, 71, 54)
      ..quadraticBezierTo(79, 43, 85, 49)
      ..quadraticBezierTo(90, 53, 84, 63)
      ..quadraticBezierTo(79, 80, 80, 98)
      ..quadraticBezierTo(82, 116, 70, 126)
      ..quadraticBezierTo(58, 137, 40, 133)
      ..quadraticBezierTo(19, 132, 12, 103)
      ..close();
    fill(palm, skin);
    line(
      Path()
        ..moveTo(13, 102)
        ..quadraticBezierTo(18, 131, 41, 134)
        ..quadraticBezierTo(62, 136, 74, 124),
    );
    line(
      Path()
        ..moveTo(12, 46)
        ..lineTo(19, 68)
        ..lineTo(21, 67)
        ..moveTo(24, 32)
        ..lineTo(34, 64)
        ..lineTo(37, 63)
        ..moveTo(39, 24)
        ..lineTo(49, 61)
        ..lineTo(51, 60)
        ..moveTo(65, 72)
        ..lineTo(64, 79)
        ..moveTo(22, 99)
        ..quadraticBezierTo(40, 87, 62, 81)
        ..moveTo(45, 120)
        ..quadraticBezierTo(49, 103, 69, 91),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OfficerPainter oldDelegate) => false;
}
