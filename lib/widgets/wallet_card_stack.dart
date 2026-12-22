import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class WalletCardStack extends StatelessWidget {
  const WalletCardStack({super.key, required this.rows});

  final List<Widget> rows;
  static const _topCorners = BorderRadius.vertical(top: Radius.circular(20));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.walletCard,
            borderRadius: _topCorners,
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: .10),
                blurRadius: 13,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, row) in rows.indexed)
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: _topCorners,
                    boxShadow: index == 0
                        ? null
                        : [
                            BoxShadow(
                              color: AppColors.ink.withValues(alpha: .05),
                              blurRadius: 7,
                              offset: const Offset(0, -2),
                            ),
                          ],
                  ),
                  child: Material(
                    color: AppColors.walletCard,
                    borderRadius: _topCorners,
                    clipBehavior: Clip.antiAlias,
                    child: row,
                  ),
                ),
            ],
          ),
        ),
      ),
      const IgnorePointer(
        child: SizedBox(
          height: 21,
          child: CustomPaint(painter: _WalletWavePainter()),
        ),
      ),
    ],
  );
}

class _WalletWavePainter extends CustomPainter {
  const _WalletWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final ribbon = Path()
      ..moveTo(0, 0)
      ..lineTo(width, 0)
      ..lineTo(width, 8)
      ..cubicTo(width * .78, 7, width * .66, 21, width * .48, 19)
      ..cubicTo(width * .28, 17, width * .15, 6, 0, 8)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.walletCard, AppColors.walletBackground],
          stops: [0.25, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _WalletWavePainter oldDelegate) => false;
}
