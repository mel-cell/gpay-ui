import 'dart:async';

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/green_pill_button.dart';
import '../widgets/skeleton_shimmer.dart';

@Preview(name: 'Hal Yang Perlu Dicek', size: Size(390, 844))
Widget previewPerluDicekScreen() => MaterialApp(
  theme: AppTheme.light,
  home: PerluDicekScreen(
    storeName: 'lashes',
    onCheckQris: () {},
    onOpenHelp: () {},
  ),
);

class PerluDicekScreen extends StatefulWidget {
  const PerluDicekScreen({
    super.key,
    this.storeName = 'lashes',
    required this.onCheckQris,
    required this.onOpenHelp,
  });

  final String storeName;
  final VoidCallback onCheckQris;
  final VoidCallback onOpenHelp;

  @override
  State<PerluDicekScreen> createState() => _PerluDicekScreenState();
}

class _PerluDicekScreenState extends State<PerluDicekScreen> {
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 420), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.walletBackground,
    appBar: AppBar(
      backgroundColor: AppColors.walletBackground,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Hal yang perlu dicek',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            widget.storeName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Bantuan',
          onPressed: widget.onOpenHelp,
          icon: const Icon(
            Icons.help_rounded,
            size: 20,
            color: AppColors.helpBadgeDark,
          ),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: RefreshIndicator(
            color: AppColors.walletIcon,
            onRefresh: () async {
              setState(() => _loading = true);
              await Future<void>.delayed(const Duration(milliseconds: 450));
              if (mounted) setState(() => _loading = false);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _loading
                      ? AppCard(
                          key: const ValueKey('perlu-dicek-skeleton'),
                          padding: const EdgeInsets.all(14),
                          child: const ShimmerScope(
                            child: Row(
                              children: [
                                SkeletonBox(width: 40, height: 40, radius: 10),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SkeletonBox(width: 160, height: 14),
                                      SizedBox(height: 8),
                                      SkeletonBox(height: 11),
                                      SizedBox(height: 6),
                                      SkeletonBox(width: 120, height: 11),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 12),
                                SkeletonBox(width: 64, height: 34, radius: 20),
                              ],
                            ),
                          ),
                        )
                      : AppCard(
                          key: const ValueKey('perlu-dicek-content'),
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 40,
                                height: 40,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AppColors.softBlue,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.qr_code_2_rounded,
                                        size: 22,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: AppColors.alertRed,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.surface,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.priority_high_rounded,
                                            size: 10,
                                            color: AppColors.surface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'QRIS toko ini dinonaktifkan',
                                      style: TextStyle(
                                        color: AppColors.alertRed,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Hubungi kami melalui Bantuan untuk informasi lebih lanjut.',
                                      style: TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 12,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              GreenPillButton(
                                label: 'Cek',
                                minimumSize: const Size(64, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                onPressed: widget.onCheckQris,
                              ),
                            ],
                          ),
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
