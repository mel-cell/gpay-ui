import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/dompet_screen.dart';
import 'screens/help_center_screen.dart';
import 'screens/help_chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/keuangan_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/qris_status_screen.dart';
import 'services/merchant_api.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom_nav.dart';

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
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => HelpChatScreen(api: _api)));
  }

  void _openHelpCenter() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, _, _) => HelpCenterScreen(
          onContactSupport: _openHelpChat,
          onDetail: showDetail,
        ),
        transitionsBuilder: (context, animation, _, child) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
          final motion = animation.drive(CurveTween(curve: Curves.easeOutCubic));
          return FadeTransition(
            opacity: Tween<double>(begin: .65, end: 1).animate(motion),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(.08, 0),
                end: Offset.zero,
              ).animate(motion),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openQrisStatus() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => QrisStatusScreen(
          onClose: () => Navigator.of(routeContext).pop(),
          onContactSupport: _openHelpChat,
        ),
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
    extendBody: true,
    body: SafeArea(
      bottom: false,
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
              DompetScreen(onDetail: showDetail),
              ProfilScreen(onDetail: showDetail, onOpenHelp: _openHelpCenter),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: AppBottomNav(
      selectedIndex: selectedTab,
      onSelect: (index) => setState(() => selectedTab = index),
      onQris: _openQrisStatus,
    ),
  );
}
