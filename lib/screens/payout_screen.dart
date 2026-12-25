import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../services/merchant_api.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/green_pill_button.dart';
import '../widgets/payout_restriction_illustration.dart';
import '../widgets/skeleton_shimmer.dart';

@Preview(name: 'Pencairan dana', size: Size(390, 844))
Widget previewPayoutScreen() => MaterialApp(
  theme: AppTheme.light,
  home: PayoutScreen(config: const MerchantConfig(), onOpenHelp: () {}),
);

class PayoutScreen extends StatefulWidget {
  const PayoutScreen({
    super.key,
    required this.config,
    required this.onOpenHelp,
  });

  final MerchantConfig config;
  final VoidCallback onOpenHelp;

  @override
  State<PayoutScreen> createState() => _PayoutScreenState();
}

class _PayoutScreenState extends State<PayoutScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 560));
    if (!mounted || !_loading) return;
    await _finishLoading();
  }

  Future<void> _finishLoading() async {
    if (!_loading) return;
    setState(() => _loading = false);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    _showRestriction();
  }

  void _showRestriction() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (sheetContext) => _RestrictionSheet(
      onClose: () => Navigator.of(sheetContext).pop(),
      onHelp: () {
        Navigator.of(sheetContext).pop();
        widget.onOpenHelp();
      },
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.walletBackground,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              _header(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                  children: [
                    const _SectionTitle('Saldo merchant'),
                    const SizedBox(height: 12),
                    if (_loading) ...[
                      for (var index = 0; index < 3; index++) ...[
                        const _PayoutPlaceholder(isBalance: true),
                        if (index < 2) const SizedBox(height: 12),
                      ],
                    ] else
                      _balanceCard(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(child: _SectionTitle('Akun pencairan')),
                        if (!_loading)
                          TextButton.icon(
                            onPressed: _showAccount,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.ink,
                              backgroundColor: AppColors.walletCard,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                              ),
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                            label: const Text('Atur'),
                            icon: const Icon(Icons.settings_rounded, size: 15),
                            iconAlignment: IconAlignment.end,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_loading)
                      const _PayoutPlaceholder(isBalance: false)
                    else
                      const AppCard(
                        color: AppColors.walletCard,
                        child: _BankAccount(),
                      ),
                  ],
                ),
              ),
              _footer(),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _header() => Row(
    children: [
      const BackButton(color: AppColors.ink),
      const Expanded(
        child: Text(
          'Pencairan dana',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
      ),
      IconButton(
        tooltip: 'Bantuan pencairan',
        onPressed: widget.onOpenHelp,
        icon: const Icon(Icons.help, color: AppColors.helpBadgeDark, size: 20),
      ),
      const SizedBox(width: 4),
    ],
  );

  Widget _balanceCard() => AppCard(
    color: AppColors.walletCard,
    padding: const EdgeInsets.all(13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.qr_code_2_rounded, size: 27, color: AppColors.muted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saldo QRIS',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.3,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Rp ${widget.config.formattedBalance}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              if (widget.config.balance < 10000) ...[
                const SizedBox(height: 5),
                const Text(
                  'Jumlah dana yang bisa dicairkan kurang dari Rp10.000',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: AppColors.payoutWarning,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        const Icon(
          Icons.radio_button_unchecked,
          size: 20,
          color: AppColors.muted,
        ),
      ],
    ),
  );

  Widget _footer() => Material(
    color: AppColors.walletCard,
    elevation: 5,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 17),
      child: SizedBox(
        width: double.infinity,
        child: GreenPillButton(
          label: 'Lanjut',
          fullWidth: true,
          minimumSize: const Size(0, 42),
          onPressed: _loading ? _finishLoading : null,
        ),
      ),
    ),
  );

  void _showAccount() => showModalBottomSheet<void>(
    context: context,
    builder: (_) => const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle('Akun pencairan'),
            SizedBox(height: 14),
            _BankAccount(),
          ],
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontSize: 15,
    ),
  );
}

class _BankAccount extends StatelessWidget {
  const _BankAccount();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      CircleAvatar(
        radius: 12,
        backgroundColor: AppColors.ink,
        child: Icon(
          Icons.account_balance_rounded,
          size: 14,
          color: AppColors.qrisArtGold,
        ),
      ),
      SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                text: 'Allobank  ',
                style: TextStyle(fontWeight: FontWeight.w700),
                children: [
                  TextSpan(
                    text: '•••• 4837',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: AppColors.ink),
            ),
            SizedBox(height: 5),
            Text(
              'ANGGITA FEBRIYANTY',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    ],
  );
}

class _PayoutPlaceholder extends StatelessWidget {
  const _PayoutPlaceholder({required this.isBalance});
  final bool isBalance;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.walletCard,
    padding: const EdgeInsets.all(12),
    child: ShimmerScope(
      child: Row(
        children: [
          const SkeletonBox(width: 29, height: 29),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 90, height: 8),
                const SizedBox(height: 6),
                SkeletonBox(width: isBalance ? 160 : 90, height: 9),
                if (isBalance) ...[
                  const SizedBox(height: 6),
                  const SkeletonBox(width: 90, height: 7),
                ],
              ],
            ),
          ),
          if (isBalance)
            const SkeletonBox(width: 22, height: 22, shape: BoxShape.circle),
        ],
      ),
    ),
  );
}

class _RestrictionSheet extends StatelessWidget {
  const _RestrictionSheet({required this.onClose, required this.onHelp});
  final VoidCallback onClose;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 10),
            child: IconButton.filled(
              tooltip: 'Tutup informasi pencairan',
              onPressed: onClose,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.ink,
              ),
              icon: const Icon(Icons.close_rounded, size: 22),
            ),
          ),
        ),
        Material(
          color: AppColors.walletBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 28, 14, 18),
              child: Column(
                children: [
                  const FractionallySizedBox(
                    widthFactor: .87,
                    child: PayoutRestrictionIllustration(),
                  ),
                  const SizedBox(height: 23),
                  const Text(
                    'Tidak bisa melakukan pencairan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Akses pencairan Anda sementara dihentikan. Hubungi Bantuan untuk informasi lebih lanjut.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: GreenPillButton(
                      label: 'Hubungi Bantuan',
                      fullWidth: true,
                      minimumSize: const Size(0, 42),
                      onPressed: onHelp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
