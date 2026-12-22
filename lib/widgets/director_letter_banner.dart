import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'merchant_icons.dart';

class DirectorLetterBanner extends StatelessWidget {
  const DirectorLetterBanner({super.key, required this.onDetail});

  final void Function(String title, String description) onDetail;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => onDetail(
      'Kilas Balik Usaha 2026',
      'Lihat rangkuman perjalanan usaha Anda sepanjang tahun 2026 dan klaim kesempatan memenangkan hadiah spesial.',
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.letterPeachTop, AppColors.letterPeachBottom],
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(
                width: 5,
                child: CustomPaint(painter: _AirmailEdgePainter()),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 13, 4, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'Pakeeet... ada sepucuk surat\ndari bapak direktur',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Buka Kilas Balik untuk lihat rekap usaha\n2026, peluang dapet hadiah!',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w400,
                          color: AppColors.letterSubtext,
                          height: 1.32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 112,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: _LetterPostmarkPainter()),
                    ),
                    const Positioned(
                      right: -2,
                      bottom: -2,
                      child: DirectorLetterMascot(width: 120, height: 94),
                    ),
                    Positioned(
                      top: 11,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.bukaPillTop,
                              AppColors.bukaPillBottom,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.keuanganGreen.withValues(
                                alpha: .18,
                              ),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Buka',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _AirmailEdgePainter extends CustomPainter {
  const _AirmailEdgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripeH = 8.0;
    final gap = 5.0;
    var y = 4.0;
    var idx = 0;
    while (y < size.height) {
      final paint = Paint()
        ..color = idx.isEven ? AppColors.alertRed : AppColors.airmailNavy;
      final path = Path()
        ..moveTo(0, y + 3)
        ..lineTo(size.width, y)
        ..lineTo(size.width, y + stripeH)
        ..lineTo(0, y + stripeH + 3)
        ..close();
      canvas.drawPath(path, paint);
      y += stripeH + gap;
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LetterPostmarkPainter extends CustomPainter {
  const _LetterPostmarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wash = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.letterPeachTop, AppColors.surface],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wash);

    final line = Paint()
      ..color = AppColors.walletIcon.withValues(alpha: .15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(Offset(size.width * .62, 23), 33, line);
    canvas.drawCircle(Offset(size.width * .62, 23), 28, line);
    for (final offset in [8.0, 15.0, 22.0, 29.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(size.width * .64, offset)
          ..cubicTo(
            size.width * .76,
            offset - 7,
            size.width * .88,
            offset + 7,
            size.width,
            offset + 2,
          ),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LetterPostmarkPainter oldDelegate) => false;
}
