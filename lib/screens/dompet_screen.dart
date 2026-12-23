import 'dart:async';

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../services/merchant_api.dart';
import '../theme/app_theme.dart';
import '../widgets/wallet_card_stack.dart';

@Preview(name: 'Dompet GoPay Merchant', size: Size(390, 844))
Widget previewDompetScreen() => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: SafeArea(child: DompetScreen(onDetail: (_, _) {})),
  ),
);

class DompetScreen extends StatefulWidget {
  const DompetScreen({super.key, required this.onDetail, this.api});

  final void Function(String title, String description) onDetail;
  final MerchantApi? api;

  @override
  State<DompetScreen> createState() => _DompetScreenState();
}

class _DompetScreenState extends State<DompetScreen> {
  MerchantConfig _config = const MerchantConfig(storeName: 'lashes');
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    _refreshConfig();
    if (widget.api != null) {
      _syncTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _refreshConfig(),
      );
    }
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshConfig() async {
    final fresh = await widget.api?.fetchConfig();
    if (!mounted || fresh == null) return;
    setState(() => _config = fresh);
  }

  void Function(String title, String description) get onDetail =>
      widget.onDetail;

  @override
  Widget build(BuildContext context) {
    final formatted = 'Rp${_config.formattedBalance}';
    return ColoredBox(
      color: AppColors.walletBackground,
      child: RefreshIndicator(
        color: AppColors.walletIcon,
        onRefresh: _refreshConfig,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(0, 14, 0, 96),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dompet saya',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => onDetail(
                        'Outlet aktif',
                        'Dompet untuk outlet ${_config.storeName}.',
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _config.storeName,
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: 12,
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.ink,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 19),
            _section(
              'Saldo tersedia',
              subtitle: 'Dana yang siap dicairkan',
              amount: formatted,
              rows: [
                _tile(
                  'Saldo QRIS',
                  Icons.qr_code_rounded,
                  value: formatted,
                  detail: 'Saldo QRIS yang siap dicairkan: $formatted.',
                ),
              ],
            ),
        const SizedBox(height: 32),
        _section(
          'Saldo operasional',
          subtitle: 'Dana tersedia untuk operasional usaha',
          rows: [
            _tile(
              'GoPay Saldo',
              Icons.account_balance_wallet_rounded,
              value: 'Rp492',
              detail: 'Saldo operasional pada contoh ini: Rp492.',
            ),
          ],
        ),
        const SizedBox(height: 32),
        _section(
          'Pinjaman',
          rows: [
            _tile(
              'Aktifin Pinjam',
              Icons.savings_rounded,
              subtitle: 'Aktifin buat pinjam s.d. 35 juta',
              add: true,
              detail: 'Lihat informasi Aktifin Pinjam.',
            ),
            _tile(
              'Pinjam BPKB 90% cair',
              Icons.directions_car_rounded,
              subtitle: 'Pembiayaan tunai dengan jaminan BPKB',
              add: true,
              detail: 'Lihat informasi pembiayaan dengan jaminan BPKB.',
            ),
          ],
        ),
        const SizedBox(height: 32),
        _section(
          'Akun pencairan',
          subtitle: 'Saldo tersedia akan dicairkan ke sini',
          rows: [
            _tile(
              'Allobank',
              Icons.account_balance_rounded,
              inlineValue: '•••• 4837',
              bank: true,
              detail: 'Rekening contoh untuk pencairan saldo.',
            ),
          ],
        ),
      ],
    ),
    ),
    );
  }

  Widget _section(
    String title, {
    String? subtitle,
    String? amount,
    required List<Widget> rows,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (amount != null)
              Text(
                amount,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      WalletCardStack(rows: rows),
    ],
  );

  Widget _tile(
    String title,
    IconData icon, {
    required String detail,
    String? subtitle,
    String? value,
    String? inlineValue,
    bool add = false,
    bool bank = false,
  }) => InkWell(
    onTap: () => onDetail(title, detail),
    child: Container(
      color: AppColors.walletCard,
      constraints: BoxConstraints(minHeight: subtitle == null ? 46 : 62),
      padding: EdgeInsets.symmetric(
        horizontal: 15,
        vertical: subtitle == null ? 11 : 12,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: bank ? AppColors.ink : AppColors.walletIcon,
            child: Icon(
              icon,
              size: 13,
              color: bank ? AppColors.qrisArtGold : AppColors.surface,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    text: title,
                    children: [
                      if (inlineValue != null)
                        TextSpan(
                          text: '  $inlineValue',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
                  ),
                ],
              ],
            ),
          ),
          if (add) ...[
            const SizedBox(width: 10),
            const Icon(
              Icons.add_circle,
              size: 20,
              color: AppColors.keuanganGreen,
            ),
          ] else if (value != null) ...[
            const SizedBox(width: 10),
            Text(
              value,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ],
      ),
    ),
  );
}
