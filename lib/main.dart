import 'dart:async';

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/dompet_screen.dart';
import 'screens/help_center_screen.dart';
import 'screens/help_chat_screen.dart';
import 'screens/help_tickets_screen.dart';
import 'screens/home_screen.dart';
import 'screens/keuangan_screen.dart';
import 'screens/payout_screen.dart';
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
  MerchantConfig _config = const MerchantConfig();
  bool _checkingLicense = false;
  Timer? _licenseTimer;

  @override
  void initState() {
    super.initState();
    _syncLicense();
    _licenseTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _syncLicense(),
    );
  }

  @override
  void dispose() {
    _licenseTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncLicense({bool showLoading = false}) async {
    if (showLoading && mounted) {
      setState(() => _checkingLicense = true);
    }
    final cfg = await _api.fetchConfig();
    if (!mounted) return;
    setState(() {
      _checkingLicense = false;
      if (cfg != null) _config = cfg;
    });
  }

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

  void _openPayout(MerchantConfig config) {
    Navigator.of(context).push(
      _slideRoute(PayoutScreen(config: config, onOpenHelp: _openHelpCenter)),
    );
  }

  void _openHelpChat({bool startNew = false}) {
    Navigator.of(context).push(
      _slideRoute(
        HelpChatScreen(
          api: _api,
          onOpenReports: _openHelpTickets,
          onOpenHelp: _openHelpCenter,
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
  Widget build(BuildContext context) {
    if (_config.appLocked) {
      return _appLockedView();
    }
    return Scaffold(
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
                onOpenPayout: _openPayout,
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

  Widget _appLockedView() => Scaffold(
    backgroundColor: AppColors.canvas,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.deductionHalo,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.alertRed,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Akses Aplikasi Dinonaktifkan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _config.appLockMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _checkingLicense
                          ? null
                          : () => _syncLicense(showLoading: true),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.actionGreen,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: _checkingLicense
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Cek Ulang Status',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
