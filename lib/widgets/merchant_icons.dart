import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 1. Transfer: Two-tone sky-blue folded paper plane.
class PaperPlaneIcon extends StatelessWidget {
  const PaperPlaneIcon({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _PaperPlanePainter(),
  );
}

class _PaperPlanePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final lightBlue = Paint()..color = const Color(0xFF38BDF8);
    final midBlue = Paint()..color = const Color(0xFF0284C7);
    final darkBlue = Paint()..color = const Color(0xFF0369A1);

    // Upper wing
    final topWing = Path()
      ..moveTo(w * 0.08, h * 0.44)
      ..lineTo(w * 0.90, h * 0.14)
      ..lineTo(w * 0.42, h * 0.56)
      ..close();
    canvas.drawPath(topWing, lightBlue);

    // Lower wing
    final bottomWing = Path()
      ..moveTo(w * 0.90, h * 0.14)
      ..lineTo(w * 0.68, h * 0.86)
      ..lineTo(w * 0.46, h * 0.64)
      ..close();
    canvas.drawPath(bottomWing, lightBlue);

    // Center fold shadow
    final fold = Path()
      ..moveTo(w * 0.90, h * 0.14)
      ..lineTo(w * 0.42, h * 0.56)
      ..lineTo(w * 0.44, h * 0.82)
      ..lineTo(w * 0.52, h * 0.66)
      ..close();
    canvas.drawPath(fold, midBlue);

    final innerFold = Path()
      ..moveTo(w * 0.42, h * 0.56)
      ..lineTo(w * 0.52, h * 0.66)
      ..lineTo(w * 0.44, h * 0.82)
      ..close();
    canvas.drawPath(innerFold, darkBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 2. PLN: Bright yellow rounded square with red zigzag lightning bolt.
class PlnBoltIcon extends StatelessWidget {
  const PlnBoltIcon({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFFFDE047),
      borderRadius: BorderRadius.circular(size * 0.24),
    ),
    child: CustomPaint(painter: _PlnBoltPainter()),
  );
}

class _PlnBoltPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final redBolt = Paint()..color = const Color(0xFFEF4444);
    final bolt = Path()
      ..moveTo(w * 0.58, h * 0.16)
      ..lineTo(w * 0.28, h * 0.54)
      ..lineTo(w * 0.49, h * 0.54)
      ..lineTo(w * 0.40, h * 0.84)
      ..lineTo(w * 0.72, h * 0.44)
      ..lineTo(w * 0.51, h * 0.44)
      ..close();
    canvas.drawPath(bolt, redBolt);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 3. Tagih via QRIS: Blue QR frame with cyan pencil/edit badge at bottom-right.
class QrisBillIcon extends StatelessWidget {
  const QrisBillIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Center(
          child: Container(
            width: size * 0.84,
            height: size * 0.84,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: AppColors.primaryBlue, width: 1.6),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              color: AppColors.primaryBlue,
              size: 21,
            ),
          ),
        ),
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: const Color(0xFF0EA5E9),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.4),
            ),
            child: const Icon(Icons.edit_rounded, color: Colors.white, size: 8.5),
          ),
        ),
      ],
    ),
  );
}

/// 4. Buat invoice: Coral/orange document + cyan invoice sheet.
class BuatInvoiceIcon extends StatelessWidget {
  const BuatInvoiceIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _BuatInvoicePainter(),
  );
}

class _BuatInvoicePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back orange card/receipt
    final orangePaint = Paint()..color = const Color(0xFFFB714C);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.30, h * 0.12, w * 0.44, h * 0.56),
        const Radius.circular(5),
      ),
      orangePaint,
    );

    // Front cyan invoice sheet tilted/offset
    final cyanPaint = Paint()..color = const Color(0xFF38BDF8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.28, w * 0.52, h * 0.56),
        const Radius.circular(6),
      ),
      cyanPaint,
    );

    // White lines inside cyan invoice
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.31, h * 0.44),
      Offset(w * 0.61, h * 0.44),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.31, h * 0.58),
      Offset(w * 0.54, h * 0.58),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.31, h * 0.72),
      Offset(w * 0.47, h * 0.72),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 5. Paket data: Dark phone with blue screen + yellow/orange arrows square badge.
class PaketDataIcon extends StatelessWidget {
  const PaketDataIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 3,
          top: 2,
          child: Container(
            width: 21,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(5),
            ),
            padding: const EdgeInsets.all(2.5),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7),
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),
        ),
        Positioned(
          right: 1,
          bottom: 3,
          child: Container(
            width: 17,
            height: 17,
            decoration: BoxDecoration(
              color: const Color(0xFFFACC15),
              borderRadius: BorderRadius.circular(4.5),
              border: Border.all(color: Colors.white, width: 1.2),
            ),
            child: const Icon(
              Icons.swap_vert_rounded,
              color: Color(0xFF9A3412),
              size: 12,
            ),
          ),
        ),
      ],
    ),
  );
}

/// 6. Aktivitas invoice: White calendar with red top bar + green clock badge.
class AktivitasInvoiceIcon extends StatelessWidget {
  const AktivitasInvoiceIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 3,
          top: 3,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
            ),
            child: Column(
              children: [
                Container(
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(4.5),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 16,
                  height: 2,
                  color: const Color(0xFFCBD5E1),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 12,
                  height: 2,
                  color: const Color(0xFFCBD5E1),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: const Icon(
              Icons.access_time_filled_rounded,
              color: Colors.white,
              size: 9.5,
            ),
          ),
        ),
      ],
    ),
  );
}

/// 7. GoSend Paket: 3D isometric green delivery box.
class GoSendBoxIcon extends StatelessWidget {
  const GoSendBoxIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _GoSendBoxPainter(),
  );
}

class _GoSendBoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topFace = Paint()..color = const Color(0xFF4ADE80);
    final leftFace = Paint()..color = const Color(0xFF22C55E);
    final rightFace = Paint()..color = const Color(0xFF16A34A);
    final tapePaint = Paint()..color = const Color(0xFF166534);

    // Top diamond
    final top = Path()
      ..moveTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.86, h * 0.32)
      ..lineTo(w * 0.50, h * 0.50)
      ..lineTo(w * 0.14, h * 0.32)
      ..close();
    canvas.drawPath(top, topFace);

    // Left face
    final left = Path()
      ..moveTo(w * 0.14, h * 0.32)
      ..lineTo(w * 0.50, h * 0.50)
      ..lineTo(w * 0.50, h * 0.86)
      ..lineTo(w * 0.14, h * 0.68)
      ..close();
    canvas.drawPath(left, leftFace);

    // Right face
    final right = Path()
      ..moveTo(w * 0.86, h * 0.32)
      ..lineTo(w * 0.50, h * 0.50)
      ..lineTo(w * 0.50, h * 0.86)
      ..lineTo(w * 0.86, h * 0.68)
      ..close();
    canvas.drawPath(right, rightFace);

    // Tape strip across top
    final tape = Path()
      ..moveTo(w * 0.34, h * 0.22)
      ..lineTo(w * 0.42, h * 0.18)
      ..lineTo(w * 0.66, h * 0.42)
      ..lineTo(w * 0.58, h * 0.46)
      ..close();
    canvas.drawPath(tape, tapePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 8. Lihat semua: Exact 2x2 four-dot grid matching screenshot.
class FourDotsGridIcon extends StatelessWidget {
  const FourDotsGridIcon({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    final dotSize = size * 0.34;
    final gap = size * 0.20;
    Widget dot() => Container(
      width: dotSize,
      height: dotSize,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [dot(), SizedBox(width: gap), dot()]),
        SizedBox(height: gap),
        Row(mainAxisSize: MainAxisSize.min, children: [dot(), SizedBox(width: gap), dot()]),
      ],
    );
  }
}

/// Bottom nav 'Keuangan' outlined money bag icon.
class MoneyBagOutlineIcon extends StatelessWidget {
  const MoneyBagOutlineIcon({
    super.key,
    required this.color,
    this.size = 23,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MoneyBagPainter(color),
  );
}

class _MoneyBagPainter extends CustomPainter {
  _MoneyBagPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Neck tie
    final neck = Path()
      ..moveTo(w * 0.36, h * 0.16)
      ..lineTo(w * 0.64, h * 0.16)
      ..lineTo(w * 0.58, h * 0.30)
      ..lineTo(w * 0.42, h * 0.30)
      ..close();
    canvas.drawPath(neck, p);

    // Rounded bag body
    final body = Path()
      ..moveTo(w * 0.42, h * 0.30)
      ..cubicTo(w * 0.16, h * 0.42, w * 0.14, h * 0.86, w * 0.50, h * 0.86)
      ..cubicTo(w * 0.86, h * 0.86, w * 0.84, h * 0.42, w * 0.58, h * 0.30);
    canvas.drawPath(body, p);

    // Small center coin mark
    canvas.drawCircle(Offset(w * 0.50, h * 0.58), w * 0.08, p);
  }

  @override
  bool shouldRepaint(covariant _MoneyBagPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Promo card 2 icon: Mint shield with yellow lightning bolt.
class PromoPlnShieldIcon extends StatelessWidget {
  const PromoPlnShieldIcon({super.key, this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.shield_rounded, color: const Color(0xFF2DD4BF), size: size),
        Icon(Icons.bolt_rounded, color: const Color(0xFFFACC15), size: size * 0.62),
      ],
    ),
  );
}
