import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'merchant_icons.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.onQris,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onQris;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    child: SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SizedBox(
          height: 70,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _toggleItem(
                'Beranda',
                activeIcon: Icons.home_rounded,
                inactiveIcon: Icons.home_outlined,
                index: 0,
              ),
              _customItem(
                'Keuangan',
                1,
                (color, active) => MoneyBagOutlineIcon(
                  color: color,
                  filled: active,
                ),
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  excludeSemantics: true,
                  label: 'Bayar dengan QRIS',
                  child: InkWell(
                    onTap: onQris,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned(
                          top: -16,
                          child: Container(
                            width: 60,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF3BB2F6),
                                  Color(0xFF0284C7),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFF7DD3FC),
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x380284C7),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(child: _QrisGridIcon(size: 22)),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'QRIS',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _toggleItem(
                'Dompet',
                activeIcon: Icons.account_balance_wallet_rounded,
                inactiveIcon: Icons.account_balance_wallet_outlined,
                index: 2,
              ),
              _toggleItem(
                'Profil',
                activeIcon: Icons.person_rounded,
                inactiveIcon: Icons.person_outline_rounded,
                index: 3,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _toggleItem(
    String label, {
    required IconData activeIcon,
    required IconData inactiveIcon,
    required int index,
  }) => _customItem(
    label,
    index,
    (color, active) => Icon(
      active ? activeIcon : inactiveIcon,
      color: color,
      size: 22,
    ),
  );

  Widget _customItem(
    String label,
    int index,
    Widget Function(Color color, bool active) iconBuilder,
  ) {
    final active = selectedIndex == index;
    final iconColor = active ? AppColors.navActiveBlue : AppColors.muted;
    final textColor = active ? AppColors.ink : AppColors.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        excludeSemantics: true,
        label: label,
        child: InkWell(
          onTap: () => onSelect(index),
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: active ? AppColors.navActivePill : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: iconBuilder(iconColor, active),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: textColor,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QrisGridIcon extends StatelessWidget {
  const _QrisGridIcon({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _QrisGridPainter());
}

class _QrisGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;

    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65;
    final fill = Paint()..color = Colors.white;

    final boxSize = w * 0.41;
    final gap = w * 0.18;
    final r = const Radius.circular(1.5);

    // 3 finder squares: top-left, top-right, bottom-left
    final rects = [
      Rect.fromLTWH(0, 0, boxSize, boxSize),
      Rect.fromLTWH(boxSize + gap, 0, boxSize, boxSize),
      Rect.fromLTWH(0, boxSize + gap, boxSize, boxSize),
    ];

    for (final rect in rects) {
      canvas.drawRRect(RRect.fromRectAndRadius(rect, r), stroke);
      final inner = rect.deflate(boxSize * 0.28);
      canvas.drawRect(inner, fill);
    }

    // Bottom-right: clean 2x2 QR mini modules
    final brX = boxSize + gap;
    final brY = boxSize + gap;
    final cell = boxSize * 0.40;
    canvas.drawRect(Rect.fromLTWH(brX, brY, cell, cell), fill);
    canvas.drawRect(
      Rect.fromLTWH(brX + boxSize - cell, brY, cell, cell),
      fill,
    );
    canvas.drawRect(
      Rect.fromLTWH(brX, brY + boxSize - cell, cell, cell),
      fill,
    );
    canvas.drawRect(
      Rect.fromLTWH(brX + boxSize - cell, brY + boxSize - cell, cell, cell),
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
