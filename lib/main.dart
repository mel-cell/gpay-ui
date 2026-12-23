import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/dompet_screen.dart';
import 'screens/help_center_screen.dart';
import 'screens/help_chat_screen.dart';
import 'screens/help_tickets_screen.dart';
import 'screens/home_screen.dart';
import 'screens/keuangan_screen.dart';
import 'screens/perlu_dicek_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/qris_status_screen.dart';
import 'screens/reactivate_store_screen.dart';
import 'screens/store_deactivated_screen.dart';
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

  Route<void> _slideRoute(Widget page) => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final enterCurve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final exitCurve = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.22, 0),
        ).animate(exitCurve),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0),
            end: Offset.zero,
          ).animate(enterCurve),
          child: child,
        ),
      );
    },
  );

  void _openHelpChat({bool startNew = false}) {
    Navigator.of(context).push(
      _slideRoute(
        HelpChatScreen(
          api: _api,
          onOpenReports: _openHelpTickets,
          startNew: startNew,
        ),
      ),
    );
  }

  void _openHelpTickets() {
    Navigator.of(context).push(
      _slideRoute(
        HelpTicketsScreen(
          api: _api,
          onOpenTicket: () => _openHelpChat(startNew: false),
          onCreateTicket: () => _openHelpChat(startNew: true),
        ),
      ),
    );
  }

  void _openReactivateStore() {
    Navigator.of(context).push(_slideRoute(const ReactivateStoreScreen()));
  }

  void _openStoreDeactivated() {
    Navigator.of(context).push(
      _slideRoute(
        StoreDeactivatedScreen(
          onContactUs: _openReactivateStore,
          onOpenHelp: _openHelpCenter,
        ),
      ),
    );
  }

  void _openPerluDicek() {
    Navigator.of(context).push(
      _slideRoute(
        PerluDicekScreen(
          onCheckQris: _openStoreDeactivated,
          onOpenHelp: _openHelpCenter,
        ),
      ),
    );
  }

  void _openHelpCenter() {
    Navigator.of(context).push(
      _slideRoute(
        HelpCenterScreen(
          onContactSupport: () => _openHelpChat(startNew: true),
          onDetail: showDetail,
          onOpenTickets: _openHelpTickets,
        ),
      ),
    );
  }

  void _openQrisStatus() {
    Navigator.of(context).push(
      _slideRoute(
        Builder(
          builder: (routeContext) => QrisStatusScreen(
            onClose: () => Navigator.of(routeContext).pop(),
            onContactSupport: _openHelpChat,
          ),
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
                onOpenPerluDicek: _openPerluDicek,
                onCheckQris: _openStoreDeactivated,
              ),
              KeuanganScreen(
                onDetail: showDetail,
                api: _api,
                onOpenHelp: _openHelpChat,
                isActive: selectedTab == 1,
              ),
              DompetScreen(onDetail: showDetail, api: _api),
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
