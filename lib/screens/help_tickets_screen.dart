import 'dart:async';

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../services/merchant_api.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

@Preview(name: 'Tiket Bantuan - Tiket Aktif', size: Size(390, 844))
Widget previewHelpTicketsScreen() => MaterialApp(
  theme: AppTheme.light,
  home: HelpTicketsScreen(
    onOpenTicket: () {},
    onCreateTicket: () {},
    initialConfig: const MerchantConfig(
      ticketOpen: true,
      ticketChatEnabled: true,
    ),
  ),
);

@Preview(name: 'Tiket Bantuan - Belum Ada Tiket', size: Size(390, 844))
Widget previewEmptyHelpTicketsScreen() => MaterialApp(
  theme: AppTheme.light,
  home: HelpTicketsScreen(onOpenTicket: () {}),
);

class HelpTicketsScreen extends StatefulWidget {
  const HelpTicketsScreen({
    super.key,
    required this.onOpenTicket,
    this.onCreateTicket,
    this.api,
    this.initialConfig = const MerchantConfig(),
  });

  final VoidCallback onOpenTicket;
  final VoidCallback? onCreateTicket;
  final MerchantApi? api;
  final MerchantConfig initialConfig;

  @override
  State<HelpTicketsScreen> createState() => _HelpTicketsScreenState();
}

class _HelpTicketsScreenState extends State<HelpTicketsScreen> {
  final PageController _pageController = PageController();
  MerchantConfig _config = const MerchantConfig();
  int _selectedTab = 0;
  int _rating = 0;
  Timer? _configTimer;
  bool _refreshingConfig = false;

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig;
    if (widget.api != null) {
      _loadConfig();
      _configTimer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _loadConfig(),
      );
    }
  }

  Future<void> _loadConfig() async {
    final api = widget.api;
    if (api == null || _refreshingConfig) return;
    _refreshingConfig = true;
    try {
      final cfg = await api.fetchConfig();
      if (!mounted || cfg == null) return;
      setState(() => _config = cfg);
    } finally {
      _refreshingConfig = false;
    }
  }

  @override
  void dispose() {
    _configTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _selectedTab = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.canvas,
    appBar: AppBar(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 0,
      title: const Text(
        'Tiket bantuan',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: _slidingSegmentedTabs(),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (index) =>
                      setState(() => _selectedTab = index),
                  children: [
                    _config.ticketOpen ? _ticketCardTab() : _emptyTicketsTab(),
                    _config.ticketOpen ? _emptyTicketsTab() : _ticketCardTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _slidingSegmentedTabs() => Container(
    height: 42,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: AppColors.segmentTrack,
      borderRadius: BorderRadius.circular(24),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final halfWidth = constraints.maxWidth / 2;
        return Stack(
          children: [
            AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                final page = _pageController.hasClients
                    ? (_pageController.page ?? _selectedTab.toDouble())
                    : _selectedTab.toDouble();
                return Positioned(
                  left: (page * halfWidth).clamp(0, halfWidth),
                  top: 0,
                  bottom: 0,
                  width: halfWidth,
                  child: child!,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.keuanganGreenLight,
                      AppColors.keuanganGreen,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(21),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _tabLabel(
                    label: 'Tiket aktif',
                    active: _selectedTab == 0,
                    showDot: false,
                    onTap: () => _selectTab(0),
                  ),
                ),
                Expanded(
                  child: _tabLabel(
                    label: 'Tiket ditutup',
                    active: _selectedTab == 1,
                    showDot: !_config.ticketOpen,
                    onTap: () => _selectTab(1),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );

  Widget _tabLabel({
    required String label,
    required bool active,
    required bool showDot,
    required VoidCallback onTap,
  }) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(21),
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: onTap,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.surface : AppColors.muted,
                ),
              ),
            ),
            if (showDot) ...[
              const SizedBox(width: 4),
              Transform.translate(
                offset: const Offset(0, -4),
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.alertRed,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active
                          ? AppColors.surface
                          : AppColors.segmentTrack,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _emptyTicketsTab() => SingleChildScrollView(
    physics: const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    padding: const EdgeInsets.fromLTRB(21, 16, 21, 32),
    child: Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                // The JPEG has 75 px of white padding on each edge.
                width: 1194,
                height: 606,
                child: Stack(
                  children: [
                    Positioned(
                      left: -75,
                      top: -75,
                      width: 1344,
                      height: 756,
                      child: Image.asset(
                        'assets/images/tiket_empty.jpg',
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'Belum ada tiket saat ini',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Semua tiket bantuan Anda akan muncul di sini',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, height: 1.3, color: AppColors.muted),
        ),
      ],
    ),
  );

  Widget _ticketCardTab() => ListView(
    physics: const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
    children: [
      AppCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: widget.onOpenTicket,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _config.ticketDate,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _config.ticketTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.layers_outlined,
                            size: 14,
                            color: AppColors.ink,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _config.ticketNumber,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                _config.ticketOpen
                                    ? 'Aktif'
                                    : _config.ticketStatus,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.access_time_filled_rounded,
                              size: 18,
                              color: AppColors.qrisArtOrange,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (!_config.ticketOpen) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.deductionHalo,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.campaign_rounded,
                            size: 14,
                            color: AppColors.qrisArtSkinShade,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Bagaimana pengalaman Anda?',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(5, (index) {
                            final star = index + 1;
                            final filled = star <= _rating;
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setState(() => _rating = star);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Terima kasih atas penilaian $star bintang Anda.',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                child: Icon(
                                  Icons.star_rounded,
                                  size: 20,
                                  color: filled
                                      ? AppColors.qrisArtGold
                                      : AppColors.disabledCircle,
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
