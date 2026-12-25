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

  static const double _buttonRise = 20;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Stack(
      children: [
        Positioned.fill(
          top: _buttonRise,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.line, width: 1),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: SizedBox(
            height: 78,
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
                    size: 18,
                  ),
                ),
                Expanded(child: _qrisAction()),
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
      ],
    ),
  );

  Widget _qrisAction() => Semantics(
    button: true,
    excludeSemantics: true,
    label: 'Bayar dengan QRIS',
    onTap: onQris,
    child: InkWell(
      onTap: onQris,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        children: [
          const _QrisButtonFace(),
          const Spacer(),
          const Text('QRIS', maxLines: 1, style: _labelStyle),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  static const _labelStyle = TextStyle(
    fontSize: 11,
    height: 1.15,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );

  Widget _toggleItem(
    String label, {
    required IconData activeIcon,
    required IconData inactiveIcon,
    required int index,
  }) => _customItem(
    label,
    index,
    (color, active) =>
        Icon(active ? activeIcon : inactiveIcon, color: color, size: 19),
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
      child: Padding(
        padding: const EdgeInsets.only(top: _buttonRise),
        child: Semantics(
          button: true,
          selected: active,
          excludeSemantics: true,
          label: label,
          onTap: () => onSelect(index),
          child: InkWell(
            onTap: () => onSelect(index),
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.navActivePill
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: iconBuilder(iconColor, active),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _labelStyle.copyWith(
                      color: textColor,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QrisButtonFace extends StatelessWidget {
  const _QrisButtonFace();

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 46,
    padding: const EdgeInsets.all(3),
    decoration: ShapeDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.surface, AppColors.navActivePill],
      ),
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.surface, width: 1),
      ),
      shadows: [
        BoxShadow(
          color: AppColors.headerDark.withValues(alpha: .16),
          offset: const Offset(0, 4),
          blurRadius: 8,
          spreadRadius: 1,
        ),
      ],
    ),
    child: Container(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 3),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.qrisBlueTop,
            AppColors.qrisBlueBottom.withValues(alpha: .64),
          ],
        ),
        shape: const StadiumBorder(),
      ),
      child: Container(
        decoration: const ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.qrisBlueTop, AppColors.qrisBlueBottom],
          ),
          shape: StadiumBorder(),
        ),
        child: const Center(child: _QrisGridIcon(size: 18)),
      ),
    ),
  );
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
      ..strokeWidth = 1.15;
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
    canvas.drawRect(Rect.fromLTWH(brX + boxSize - cell, brY, cell, cell), fill);
    canvas.drawRect(Rect.fromLTWH(brX, brY + boxSize - cell, cell, cell), fill);
    canvas.drawRect(
      Rect.fromLTWH(brX + boxSize - cell, brY + boxSize - cell, cell, cell),
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
