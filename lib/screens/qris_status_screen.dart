import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/green_pill_button.dart';
import '../widgets/qris_status_illustration.dart';

@Preview(name: 'Status QRIS Merchant', size: Size(390, 844))
Widget previewQrisStatusScreen() => MaterialApp(
  theme: AppTheme.light,
  home: QrisStatusScreen(onClose: () {}, onContactSupport: () {}),
);

class QrisStatusScreen extends StatelessWidget {
  const QrisStatusScreen({
    super.key,
    required this.onClose,
    required this.onContactSupport,
  });

  final VoidCallback onClose;
  final VoidCallback onContactSupport;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.qrisStatusBackground,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Tutup QRIS',
                    onPressed: onClose,
                    icon: const Icon(
                      Icons.close,
                      size: 19,
                      color: AppColors.ink,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'QRIS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bantuan QRIS',
                    onPressed: onContactSupport,
                    icon: const Icon(
                      Icons.help,
                      size: 17,
                      color: AppColors.helpBadgeDark,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 44, 16, 24),
                  child: _statusContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _statusContent() => Column(
    children: [
      const FractionallySizedBox(
        widthFactor: .78,
        child: QrisStatusIllustration(),
      ),
      const SizedBox(height: 21),
      const Text(
        'Toko ini telah dinonaktifkan',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Untuk saat ini, toko tidak dapat menerima pembayaran. Hubungi Pusat Bantuan GoPay Merchant untuk bantuan lebih lanjut.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          height: 1.4,
          color: AppColors.helpBadgeDark,
        ),
      ),
      const SizedBox(height: 13),
      GreenPillButton(
        label: 'Hubungi kami',
        minimumSize: const Size(128, 34),
        onPressed: onContactSupport,
      ),
    ],
  );
}
