import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/director_letter_banner.dart';
import '../widgets/merchant_icons.dart';

@Preview(name: 'Profil GoPay Merchant', size: Size(390, 844))
Widget previewProfilScreen() => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    body: SafeArea(child: ProfilScreen(onDetail: (_, _) {})),
  ),
);

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key, required this.onDetail, this.onOpenHelp});

  final void Function(String title, String description) onDetail;
  final VoidCallback? onOpenHelp;

  static const _businessItems = [
    (
      'Toko saya',
      'Lihat detail toko yang Anda miliki',
      Icons.storefront_rounded,
      'Kelola informasi dan outlet toko Anda.',
    ),
    (
      'Jualan online',
      'Atur invoice jualan online Anda di sini',
      Icons.shopping_cart_rounded,
      'Kelola invoice dan penjualan online toko Anda.',
    ),
    (
      'Kelola karyawan',
      'Lakukan pengaturan karyawan di sini',
      Icons.group_rounded,
      'Atur akses karyawan untuk toko Anda.',
    ),
    (
      'Notifikasi',
      'Cek info terbaru seputar aplikasi di sini',
      Icons.notifications_rounded,
      'Lihat pemberitahuan transaksi dan informasi aplikasi.',
    ),
    (
      'GoPay Spiker',
      'Info dan pengaturan GoPay Spiker',
      Icons.speaker_rounded,
      'Kelola perangkat notifikasi suara pembayaran.',
    ),
  ];

  static const _accountItems = [
    (
      'Pengaturan aplikasi',
      'Akses pengaturan terkait aplikasi di sini',
      Icons.phonelink_setup_rounded,
      'Lihat pengaturan aplikasi pada perangkat Anda.',
    ),
    (
      'Bantuan',
      'Kirim dan pantau laporan Anda di sini',
      Icons.help_rounded,
      'Pilih topik bantuan untuk akun dan transaksi.',
    ),
    (
      'Keamanan akun',
      'Lakukan pengaturan keamanan akun Anda di sini',
      Icons.shield_rounded,
      'Lihat pengaturan keamanan akun merchant.',
    ),
    (
      'Berikan saran',
      'Berikan masukan Anda untuk GoPay Merchant',
      Icons.mail_rounded,
      'Bagikan saran Anda tentang aplikasi.',
    ),
    (
      'Kode affiliate',
      'Tampilkan kode affiliate dari rekanan yang merekomendasikan Anda',
      Icons.store_rounded,
      'Lihat informasi kode affiliate dari rekanan Anda.',
    ),
    (
      'Kode referral sales',
      'Bagikan kode ini ke tim sales yang membantu Anda',
      Icons.timer_rounded,
      'Lihat informasi kode referral sales untuk toko Anda.',
    ),
  ];

  static const _moreItems = [
    (
      'Syarat & ketentuan',
      '',
      Icons.description_rounded,
      'Informasi syarat dan ketentuan layanan merchant.',
    ),
    (
      'Kebijakan privasi',
      '',
      Icons.privacy_tip_rounded,
      'Informasi kebijakan penggunaan dan perlindungan data.',
    ),
  ];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.walletBackground,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 18, 16, 14),
          child: Text(
            'Profil & Pengaturan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
            children: [
              DirectorLetterBanner(onDetail: onDetail),
              const SizedBox(height: 14),
              _ownerCard(),
              const SizedBox(height: 14),
              _menuCard(
                'Info usaha',
                _businessItems,
                headerIcon: const TokoIcon(size: 27),
              ),
              const SizedBox(height: 14),
              _menuCard('Akun & aplikasi', _accountItems),
              const SizedBox(height: 14),
              _menuCard('Info lainnya', _moreItems),
              const SizedBox(height: 24),
              _about(),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _ownerCard() => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          AppColors.walletIcon,
          AppColors.headerMid,
          AppColors.airmailNavy,
        ],
      ),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: AppColors.walletCard,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onDetail(
              'Profil pemilik usaha',
              'Informasi akun pemilik usaha.',
            ),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(14, 13, 14, 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ANGGITA FEBRIYANTY',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          '+62 819 •••• 4837',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.surface,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.actionGreenDark,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'Pemilik Usaha',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.surface,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _menuCard(
    String title,
    List<(String, String, IconData, String)> items, {
    Widget? headerIcon,
  }) => AppCard(
    color: AppColors.walletCard,
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 9),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?headerIcon,
            ],
          ),
        ),
        for (final (index, item) in items.indexed) ...[
          if (index > 0)
            const Divider(
              height: 1,
              indent: 14,
              endIndent: 14,
              color: AppColors.line,
            ),
          _menuTile(item),
        ],
      ],
    ),
  );

  Widget _menuTile((String, String, IconData, String) item) {
    final openHelp = item.$1 == 'Bantuan' ? onOpenHelp : null;
    final tile = InkWell(
      splashColor: AppColors.navActivePill,
      onTap: openHelp == null ? () => onDetail(item.$1, item.$4) : null,
      child: Container(
        color: AppColors.walletCard,
        constraints: BoxConstraints(minHeight: item.$2.isEmpty ? 52 : 66),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(item.$3, size: 20, color: AppColors.helpBadgeDark),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (item.$2.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.$2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.subtlePlaceholder,
            ),
          ],
        ),
      ),
    );
    return openHelp == null
        ? tile
        : _HelpPressTile(onPressed: openHelp, child: tile);
  }

  Widget _about() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 7),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Tentang',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            SizedBox(width: 10),
            Icon(
              Icons.account_balance_wallet_rounded,
              color: AppColors.walletIcon,
              size: 14,
            ),
            SizedBox(width: 4),
            Flexible(
              child: Text(
                'gopay merchant',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Text(
          'Kembangkan bisnis dan kelola keuangan usaha Anda dengan mudah. Semua dalam satu aplikasi saja bersama GoPay Merchant!',
          style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.4),
        ),
        SizedBox(height: 14),
        Text.rich(
          TextSpan(
            text: 'Versi aplikasi ',
            children: [
              TextSpan(
                text: '1.0.0',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          style: TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    ),
  );
}

class _HelpPressTile extends StatefulWidget {
  const _HelpPressTile({required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  State<_HelpPressTile> createState() => _HelpPressTileState();
}

class _HelpPressTileState extends State<_HelpPressTile> {
  bool _highlighted = false;
  bool _opening = false;

  Future<void> _activate() async {
    if (_opening) return;
    setState(() => _opening = true);
    if (!MediaQuery.disableAnimationsOf(context)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    if (!mounted) return;
    setState(() {
      _opening = false;
      _highlighted = false;
    });
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _highlighted || _opening;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 90);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: _activate,
        onHighlightChanged: (value) => setState(() => _highlighted = value),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          color: pressed ? AppColors.sectionBand : Colors.transparent,
          child: Stack(
            children: [
              AnimatedSlide(
                duration: duration,
                curve: Curves.easeOut,
                offset: pressed ? const Offset(0, .025) : Offset.zero,
                child: widget.child,
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: duration,
                    opacity: pressed ? 1 : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.ink.withValues(alpha: .09),
                            AppColors.ink.withValues(alpha: 0),
                          ],
                        ),
                      ),
                      child: const SizedBox(height: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
