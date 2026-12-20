import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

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
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Row(
          children: [
            _item('Beranda', Icons.home_rounded, 0),
            _item('Keuangan', Icons.account_balance_wallet_outlined, 1),
            Expanded(
              child: Semantics(
                button: true,
                label: 'Bayar dengan QRIS',
                child: InkWell(
                  onTap: onQris,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.teal,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.qr_code_scanner,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'QRIS',
                          style: TextStyle(fontSize: 11, color: AppColors.ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _item('Dompet', Icons.credit_card_outlined, 2),
            _item('Profil', Icons.person_outline_rounded, 3),
          ],
        ),
      ),
    ),
  );

  Widget _item(String label, IconData icon, int index) {
    final active = selectedIndex == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: () => onSelect(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: active ? AppColors.teal : AppColors.muted,
                  size: 24,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: active ? AppColors.teal : AppColors.muted,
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
