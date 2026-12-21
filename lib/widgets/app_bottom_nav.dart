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
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 74),
          child: Row(
            children: [
              _item('Beranda', Icons.home_rounded, 0),
              _customItem('Keuangan', 1, (color) => MoneyBagOutlineIcon(color: color)),
              Expanded(
                child: Semantics(
                  button: true,
                  excludeSemantics: true,
                  label: 'Bayar dengan QRIS',
                  child: InkWell(
                    onTap: onQris,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.qrisBlueTop,
                                  AppColors.qrisBlueBottom,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFF7DD3FC),
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x3D0284C7),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.qr_code_2_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'QRIS',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _item('Dompet', Icons.account_balance_wallet_outlined, 2),
              _item('Profil', Icons.person_outline_rounded, 3),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _item(String label, IconData icon, int index) => _customItem(
    label,
    index,
    (color) => Icon(icon, color: color, size: 23),
  );

  Widget _customItem(
    String label,
    int index,
    Widget Function(Color color) iconBuilder,
  ) {
    final active = selectedIndex == index;
    final color = active ? AppColors.primaryBlue : AppColors.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        excludeSemantics: true,
        label: label,
        child: InkWell(
          onTap: () => onSelect(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: active ? AppColors.softBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: iconBuilder(color),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: color,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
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
