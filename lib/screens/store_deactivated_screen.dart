import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/green_pill_button.dart';
import '../widgets/skeleton_shimmer.dart';

@Preview(name: 'Detail Toko Dinonaktifkan', size: Size(390, 844))
Widget previewStoreDeactivatedScreen() => MaterialApp(
  theme: AppTheme.light,
  home: StoreDeactivatedScreen(onContactUs: () {}, onOpenHelp: () {}),
);

class StoreDeactivatedScreen extends StatefulWidget {
  const StoreDeactivatedScreen({
    super.key,
    this.storeName = 'lashes',
    this.storeId = 'G968562014',
    this.businessType = 'Salon / Barbershop',
    this.address =
        'Jalan Ir. H. Juanda, Margahayu, Bekasi Timur, Bekasi, Jawa Barat, Indonesia',
    required this.onContactUs,
    required this.onOpenHelp,
  });

  final String storeName;
  final String storeId;
  final String businessType;
  final String address;
  final VoidCallback onContactUs;
  final VoidCallback onOpenHelp;

  @override
  State<StoreDeactivatedScreen> createState() => _StoreDeactivatedScreenState();
}

class _StoreDeactivatedScreenState extends State<StoreDeactivatedScreen> {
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
      title: Text(
        widget.storeName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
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
          child: Column(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _loading
                      ? ListView(
                          key: const ValueKey('store-deactivated-skeleton'),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          children: const [
                            ShimmerScope(
                              child: Column(
                                children: [
                                  SkeletonBox(height: 62, radius: 14),
                                  SizedBox(height: 12),
                                  SkeletonBox(height: 46, radius: 18),
                                  SizedBox(height: 12),
                                  SkeletonBox(height: 152, radius: 18),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView(
                          key: const ValueKey('store-deactivated-content'),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.deductionHalo.withValues(
                                  alpha: .35,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.block_rounded,
                                    size: 22,
                                    color: AppColors.alertRed,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Toko ini telah dinonaktifkan',
                                          style: TextStyle(
                                            color: AppColors.alertRed,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Hubungi Bantuan untuk mendapatkan informasi lebih lanjut.',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: AppColors.alertRed
                                                .withValues(alpha: .85),
                                            fontSize: 10.5,
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            AppCard(
                              color: AppColors.surface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              child: Row(
                                children: [
                                  const Text(
                                    'ID Toko',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  const Spacer(),
                                  Flexible(
                                    child: Text(
                                      widget.storeId,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: widget.storeId),
                                      );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'ID Toko berhasil disalin.',
                                          ),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.all(2),
                                      child: Icon(
                                        Icons.file_copy_rounded,
                                        size: 16,
                                        color: AppColors.helpBadgeDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            AppCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Info usaha',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    child: Divider(
                                      height: 1,
                                      color: AppColors.line,
                                    ),
                                  ),
                                  _infoRow('Nama toko', widget.storeName),
                                  const SizedBox(height: 12),
                                  _infoRow('Jenis usaha', widget.businessType),
                                  const SizedBox(height: 12),
                                  _infoRow('Alamat', widget.address),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: .06),
                      blurRadius: 12,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: GreenPillButton(
                  label: 'Hubungi kami',
                  fullWidth: true,
                  minimumSize: const Size(double.infinity, 46),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  onPressed: widget.onContactUs,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _infoRow(String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 98,
        child: Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
            height: 1.35,
          ),
        ),
      ),
    ],
  );
}
