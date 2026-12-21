import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/help_chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/keuangan_screen.dart';
import 'services/merchant_api.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/app_card.dart';

void main() => runApp(const MyApp());

@Preview(name: 'GoPay Merchant UI', size: Size(390, 844))
Widget previewSakuApp() => const MyApp();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'GoPay Merchant',
    theme: AppTheme.light,
    home: const WalletHome(),
  );
}

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});

  @override
  State<WalletHome> createState() => _WalletHomeState();
}

class _WalletHomeState extends State<WalletHome> {
  int selectedTab = 0;
  final MerchantApi _api = MerchantApi();

  void _openHelpChat() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HelpChatScreen(api: _api),
      ),
    );
  }

  void showDetail(String title, String description) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(description),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: IndexedStack(
            index: selectedTab,
            children: [
              HomeScreen(
                onDetail: showDetail,
                api: _api,
                onOpenHelp: _openHelpChat,
              ),
              KeuanganScreen(
                onDetail: showDetail,
                api: _api,
                onOpenHelp: _openHelpChat,
                isActive: selectedTab == 1,
              ),
              const _SectionScreen(
                title: 'Dompet',
                icon: Icons.credit_card_outlined,
                content: 'Saldo dan sumber dana',
              ),
              const _SectionScreen(
                title: 'Profil',
                icon: Icons.person_outline_rounded,
                content: 'Informasi akun',
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: AppBottomNav(
      selectedIndex: selectedTab,
      onSelect: (index) => setState(() => selectedTab = index),
      onQris: () => showDetail(
        'Bayar dengan QRIS',
        'Arahkan kamera ke kode QR untuk membayar.',
      ),
    ),
  );
}

class _SectionScreen extends StatelessWidget {
  const _SectionScreen({
    required this.title,
    required this.icon,
    required this.content,
  });

  final String title;
  final IconData icon;
  final String content;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.aqua,
              child: Icon(icon, color: AppColors.deepTeal),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                content,
                style: const TextStyle(color: AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
