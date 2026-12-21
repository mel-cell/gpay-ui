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

    final wavePaint = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.55)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final yRatio in [0.34, 0.50, 0.66]) {
      final y = h * yRatio;
      final wave = Path()
        ..moveTo(w * 0.16, y)
        ..quadraticBezierTo(w * 0.34, y - h * 0.05, w * 0.50, y)
        ..quadraticBezierTo(w * 0.66, y + h * 0.05, w * 0.84, y);
      canvas.drawPath(wave, wavePaint);
    }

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

    // Diagonal coral-orange pill behind the cyan receipt
    canvas.save();
    canvas.translate(w * 0.50, h * 0.50);
    canvas.rotate(-0.45);
    final orangePaint = Paint()..color = const Color(0xFFFB714C);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w * 0.42, height: h * 0.78),
        Radius.circular(w * 0.21),
      ),
      orangePaint,
    );
    canvas.restore();

    // Front cyan invoice sheet
    final cyanPaint = Paint()..color = const Color(0xFF22C3EE);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.24, w * 0.54, h * 0.54),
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
      Offset(w * 0.33, h * 0.40),
      Offset(w * 0.64, h * 0.40),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.33, h * 0.53),
      Offset(w * 0.57, h * 0.53),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.33, h * 0.66),
      Offset(w * 0.49, h * 0.66),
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

/// Bottom nav 'Keuangan' money bag icon (outlined when inactive, solid filled when active).
class MoneyBagOutlineIcon extends StatelessWidget {
  const MoneyBagOutlineIcon({
    super.key,
    required this.color,
    this.size = 23,
    this.filled = false,
  });

  final Color color;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MoneyBagPainter(color, filled: filled),
  );
}

class _MoneyBagPainter extends CustomPainter {
  _MoneyBagPainter(this.color, {required this.filled});
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final neck = Path()
      ..moveTo(w * 0.35, h * 0.15)
      ..lineTo(w * 0.65, h * 0.15)
      ..lineTo(w * 0.57, h * 0.29)
      ..lineTo(w * 0.43, h * 0.29)
      ..close();

    final body = Path()
      ..moveTo(w * 0.43, h * 0.31)
      ..cubicTo(w * 0.15, h * 0.43, w * 0.13, h * 0.87, w * 0.50, h * 0.87)
      ..cubicTo(w * 0.87, h * 0.87, w * 0.85, h * 0.43, w * 0.57, h * 0.31)
      ..close();

    if (filled) {
      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawPath(neck, fillPaint);
      canvas.drawPath(body, fillPaint);

      // Crisp white tie band & center coin dot matching active Keuangan tab
      final cutout = Paint()
        ..color = AppColors.navActivePill
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.36, h * 0.27, w * 0.28, h * 0.055),
          const Radius.circular(2),
        ),
        cutout,
      );
      canvas.drawCircle(Offset(w * 0.50, h * 0.60), w * 0.085, cutout);
      return;
    }

    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(neck, p);
    canvas.drawPath(body, p);
    canvas.drawCircle(Offset(w * 0.50, h * 0.58), w * 0.08, p);
  }

  @override
  bool shouldRepaint(covariant _MoneyBagPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}

/// Keuangan banner illustration: Airmail kraft envelope + white cat wearing black glasses.
class DirectorLetterMascot extends StatelessWidget {
  const DirectorLetterMascot({super.key, this.width = 112, this.height = 76});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, height),
    painter: _DirectorLetterMascotPainter(),
  );
}

class _DirectorLetterMascotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle soft blue swirl arcs in top-right background
    final arcPaint = Paint()
      ..color = AppColors.softBlue.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(Offset(w * 0.72, h * 0.12), w * 0.42, arcPaint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.10), w * 0.26, arcPaint);

    // Tilted kraft airmail envelope on the left-back
    canvas.save();
    canvas.translate(w * 0.30, h * 0.68);
    canvas.rotate(-0.22);
    final envRect = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.50,
      height: h * 0.74,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(envRect, const Radius.circular(4)),
      Paint()..color = AppColors.letterKraft,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(envRect.deflate(2.5), const Radius.circular(3)),
      Paint()
        ..color = AppColors.letterKraftDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Red/blue airmail ticks along left edge of envelope
    final redTick = Paint()..color = AppColors.alertRed;
    final blueTick = Paint()..color = AppColors.airmailNavy;
    for (var i = 0; i < 5; i++) {
      final ty = envRect.top + 5 + i * 9.0;
      canvas.drawRect(
        Rect.fromLTWH(envRect.left + 1.5, ty, 3.2, 4.5),
        i.isEven ? redTick : blueTick,
      );
    }
    canvas.restore();

    // Cute white cat peeking from bottom-right
    final white = Paint()..color = AppColors.surface;
    final outline = Paint()
      ..color = AppColors.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Left & right cat ears
    final leftEar = Path()
      ..moveTo(w * 0.47, h * 0.56)
      ..lineTo(w * 0.50, h * 0.34)
      ..lineTo(w * 0.63, h * 0.47)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.77, h * 0.45)
      ..lineTo(w * 0.91, h * 0.33)
      ..lineTo(w * 0.92, h * 0.55)
      ..close();
    canvas.drawPath(leftEar, white);
    canvas.drawPath(rightEar, white);

    final pinkEar = Paint()..color = AppColors.deductionHalo;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.50, h * 0.53)
        ..lineTo(w * 0.52, h * 0.39)
        ..lineTo(w * 0.60, h * 0.48)
        ..close(),
      pinkEar,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.80, h * 0.47)
        ..lineTo(w * 0.89, h * 0.38)
        ..lineTo(w * 0.89, h * 0.52)
        ..close(),
      pinkEar,
    );

    // Cat head oval
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.70, h * 0.68),
      width: w * 0.52,
      height: h * 0.56,
    );
    canvas.drawOval(headRect, white);
    canvas.drawOval(headRect, outline);

    // Cyan tabby stripes on forehead
    final stripe = Paint()
      ..color = AppColors.qrisBlueTop
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.67, h * 0.44), Offset(w * 0.67, h * 0.50), stripe);
    canvas.drawLine(Offset(w * 0.71, h * 0.43), Offset(w * 0.71, h * 0.51), stripe);
    canvas.drawLine(Offset(w * 0.75, h * 0.44), Offset(w * 0.75, h * 0.50), stripe);

    // Big bold black-rimmed glasses (tilted slightly)
    canvas.save();
    canvas.translate(w * 0.70, h * 0.66);
    canvas.rotate(0.08);
    final glassesPaint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.7;
    final leftLens = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(-w * 0.11, 0), width: w * 0.19, height: h * 0.21),
      const Radius.circular(4),
    );
    final rightLens = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.11, 0), width: w * 0.19, height: h * 0.21),
      const Radius.circular(4),
    );
    canvas.drawRRect(leftLens, glassesPaint);
    canvas.drawRRect(rightLens, glassesPaint);
    canvas.drawLine(
      Offset(-w * 0.015, -1),
      Offset(w * 0.015, -1),
      glassesPaint,
    );
    // Happy curved eyes inside glasses
    final eyePaint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(-w * 0.11, 2), width: 7, height: 6),
      3.4,
      2.6,
      false,
      eyePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.11, 2), width: 7, height: 6),
      3.4,
      2.6,
      false,
      eyePaint,
    );
    canvas.restore();

    // Small pink paw waving near envelope
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.42, h * 0.84), width: 13, height: 11),
      white,
    );
    canvas.drawCircle(Offset(w * 0.42, h * 0.84), 2.5, pinkEar);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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


/// Katalog produk: Blue clipboard with cyan inner sheet and lines.
class KatalogProdukIcon extends StatelessWidget {
  const KatalogProdukIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Center(
      child: Container(
        width: 24,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFF1D4ED8),
          borderRadius: BorderRadius.circular(5),
        ),
        padding: const EdgeInsets.fromLTRB(3, 5, 3, 3),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFBAE6FD),
            borderRadius: BorderRadius.circular(2.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(height: 2, width: 12, color: const Color(0xFF0284C7)),
              Container(height: 2, width: 10, color: const Color(0xFF0284C7)),
              Container(height: 2, width: 8, color: const Color(0xFF0284C7)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Pulsa: Dark phone with cyan screen + orange lightning circle badge.
class PulsaIcon extends StatelessWidget {
  const PulsaIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 4,
          top: 2,
          child: Container(
            width: 20,
            height: 29,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(5),
            ),
            padding: const EdgeInsets.all(2.5),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9),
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
              color: const Color(0xFFF59E0B),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.3),
            ),
            child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 11),
          ),
        ),
      ],
    ),
  );
}

/// PDAM: Yellow/orange faucet pipe with blue water droplet.
class PdamIcon extends StatelessWidget {
  const PdamIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      children: [
        Positioned(
          left: 4,
          top: 4,
          child: Icon(
            Icons.plumbing_rounded,
            color: const Color(0xFFF59E0B),
            size: 24,
          ),
        ),
        Positioned(
          left: 7,
          bottom: 3,
          child: Icon(
            Icons.water_drop_rounded,
            color: const Color(0xFF0284C7),
            size: 13,
          ),
        ),
      ],
    ),
  );
}

/// Cicilan: Multi-tone stacked installment card.
class CicilanIcon extends StatelessWidget {
  const CicilanIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Center(
      child: Container(
        width: 28,
        height: 21,
        decoration: BoxDecoration(
          color: const Color(0xFF0284C7),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          children: [
            Container(
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF38BDF8),
                borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFACC15),
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 6,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFB7185),
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Internet & TV Kabel: Cyan TV/monitor with white WiFi signal.
class InternetTvIcon extends StatelessWidget {
  const InternetTvIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 21,
          decoration: BoxDecoration(
            color: const Color(0xFF0EA5E9),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: const Color(0xFFBAE6FD), width: 1.5),
          ),
          child: const Icon(Icons.wifi_rounded, color: Colors.white, size: 14),
        ),
        Container(width: 12, height: 2.5, color: const Color(0xFF0284C7)),
      ],
    ),
  );
}

/// Indihome: Red house silhouette with red center circle.
class IndihomeIcon extends StatelessWidget {
  const IndihomeIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Icon(Icons.home_rounded, color: Color(0xFFDC2626), size: 30),
        Positioned(
          bottom: 9,
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 4.5,
                height: 4.5,
                decoration: const BoxDecoration(
                  color: Color(0xFFDC2626),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// BPJS Kesehatan: Green & navy circular 4-arc emblem.
class BpjsIcon extends StatelessWidget {
  const BpjsIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF16A34A), width: 3.2),
          ),
        ),
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A8A),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 12),
        ),
      ],
    ),
  );
}

/// Spiker: QRIS frame with purple speaker badge at top-left.
class SpikerIcon extends StatelessWidget {
  const SpikerIcon({super.key, this.size = 34});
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
            width: 24,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: AppColors.primaryBlue, width: 1.5),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              color: AppColors.ink,
              size: 18,
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: 1,
          child: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: const Color(0xFFA855F7),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.3),
            ),
            child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 9),
          ),
        ),
      ],
    ),
  );
}

/// Cetak QRIS: Printed QRIS card with red top accent.
class CetakQrisIcon extends StatelessWidget {
  const CetakQrisIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Center(
      child: Container(
        width: 23,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF94A3B8), width: 1.3),
        ),
        child: Column(
          children: [
            Container(
              height: 5,
              decoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                borderRadius: BorderRadius.vertical(top: Radius.circular(3.5)),
              ),
            ),
            const Expanded(
              child: Icon(Icons.qr_code_2_rounded, color: AppColors.ink, size: 17),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Toko: Blue/cyan storefront awning icon.
class TokoIcon extends StatelessWidget {
  const TokoIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => const Icon(
    Icons.storefront_rounded,
    color: Color(0xFF0284C7),
    size: 29,
  );
}

/// Karyawan: Merchant staff with pink/red cap and green shirt.
class KaryawanIcon extends StatelessWidget {
  const KaryawanIcon({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 14,
          height: 6,
          decoration: const BoxDecoration(
            color: Color(0xFFEC4899),
            borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        Container(
          width: 13,
          height: 10,
          decoration: BoxDecoration(
            color: const Color(0xFFFED7AA),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(height: 1),
        Container(
          width: 20,
          height: 8,
          decoration: const BoxDecoration(
            color: Color(0xFF16A34A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
      ],
    ),
  );
}

/// Promo card 3: Kilas Balik 2026 blue badge with glasses mascot.
class KilasBalikIcon extends StatelessWidget {
  const KilasBalikIcon({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFF0EA5E9),
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Icon(Icons.face_retouching_natural_rounded, color: Colors.white, size: 18),
  );
}

/// Promo card 4: Akses cepat speed badge.
class AksesCepatIcon extends StatelessWidget {
  const AksesCepatIcon({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.softBlue,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Icon(Icons.speed_rounded, color: AppColors.primaryBlue, size: 18),
  );
}

/// Feedback card: Friendly blue/green mascot circle.
class MascotFeedbackIcon extends StatelessWidget {
  const MascotFeedbackIcon({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: Color(0xFFD1FAE5),
      shape: BoxShape.circle,
    ),
    child: const Center(
      child: Icon(
        Icons.sentiment_satisfied_alt_rounded,
        color: Color(0xFF0EA5E9),
        size: 24,
      ),
    ),
  );
}


/// Top-left GoPay Merchant cap/storefront silhouette icon.
class MerchantCapIcon extends StatelessWidget {
  const MerchantCapIcon({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MerchantCapPainter(),
  );
}

class _MerchantCapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final white = Paint()..color = Colors.white;

    // Rounded dome
    final dome = Path()
      ..moveTo(w * 0.22, h * 0.50)
      ..cubicTo(w * 0.22, h * 0.22, w * 0.78, h * 0.22, w * 0.78, h * 0.50)
      ..close();
    canvas.drawPath(dome, white);

    // Curved visor brim
    final brim = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.50, w * 0.72, h * 0.14),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(brim, white);

    // Small smile/dot below brim
    canvas.drawCircle(Offset(w * 0.50, h * 0.74), w * 0.08, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Top-right Cairkan icon: White top bar + rounded white bucket with down arrow cutout.
class CairkanTrayIcon extends StatelessWidget {
  const CairkanTrayIcon({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _CairkanTrayPainter(),
  );
}

class _CairkanTrayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final white = Paint()..color = Colors.white;
    final arrowPaint = Paint()
      ..color = AppColors.headerDark
      ..strokeWidth = w * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // Top flat bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.14, w * 0.56, h * 0.11),
        Radius.circular(w * 0.05),
      ),
      white,
    );

    // White rounded bucket body
    final bucket = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.24, h * 0.30, w * 0.52, h * 0.56),
      topLeft: Radius.circular(w * 0.06),
      topRight: Radius.circular(w * 0.06),
      bottomLeft: Radius.circular(w * 0.22),
      bottomRight: Radius.circular(w * 0.22),
    );
    canvas.drawRRect(bucket, white);

    // Down arrow inside bucket
    canvas.drawLine(
      Offset(w * 0.50, h * 0.42),
      Offset(w * 0.50, h * 0.70),
      arrowPaint,
    );
    final head = Path()
      ..moveTo(w * 0.38, h * 0.58)
      ..lineTo(w * 0.50, h * 0.71)
      ..lineTo(w * 0.62, h * 0.58);
    canvas.drawPath(head, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
