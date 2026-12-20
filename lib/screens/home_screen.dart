import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/service_tile.dart';

@Preview(name: 'Beranda GoPay Merchant', size: Size(390, 844))
Widget previewHomeScreen() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light,
  home: Scaffold(
    body: SafeArea(
      child: HomeScreen(onDetail: (_, _) {}),
    ),
  ),
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onDetail});

  final void Function(String title, String description) onDetail;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _perluDicekExpanded = true;

  void _detail(String title, String description) =>
      widget.onDetail(title, description);

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.zero,
    children: [
      _header(),
      Transform.translate(
        offset: const Offset(0, -18),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _perluDicekCard(),
              const SizedBox(height: 14),
              _serviceGridCard(),
              const SizedBox(height: 18),
              _forYourBusinessSection(),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _header() => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.headerDark,
          AppColors.headerMid,
          AppColors.headerLight,
        ],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _topBar(),
        const SizedBox(height: 20),
        _balanceAndCairkanRow(),
        const SizedBox(height: 14),
        _todayTransactionsBox(),
        const SizedBox(height: 14),
        _quickInfoPills(),
      ],
    ),
  );

  Widget _topBar() => Row(
    children: [
      InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _detail(
          'Profil Toko',
          'Kelola informasi toko, jam operasional, dan outlet Anda.',
        ),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0x26FFFFFF),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x33FFFFFF)),
          ),
          child: const Icon(
            Icons.storefront_rounded,
            color: Colors.white,
            size: 19,
          ),
        ),
      ),
      const Spacer(),
      InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _detail(
          'Tingkatkan Keamanan',
          'Keamanan akun Anda saat ini 75%. Aktifkan verifikasi 2 langkah untuk 100%.',
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
          decoration: BoxDecoration(
            color: const Color(0x29FFFFFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x29FFFFFF)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.securityLime,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '75%',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Tingkatkan keamanan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ),
      const Spacer(),
      InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _detail(
          'Pusat Bantuan',
          'Hubungi tim Bantuan GoPay Merchant untuk kendala QRIS atau pencairan.',
        ),
        child: Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(
              Icons.question_mark_rounded,
              color: AppColors.headerDark,
              size: 17,
            ),
          ),
        ),
      ),
    ],
  );

  Widget _balanceAndCairkanRow() => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Saldo tersedia',
              style: TextStyle(
                color: Color(0xFFD8EFF5),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Rp',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 4),
                Text(
                  '0',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _detail(
          'Cairkan Saldo',
          'Saldo tersedia Rp 0. Transaksi QRIS masuk akan dapat dicairkan ke rekening terdaftar.',
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0x1AFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x66FFFFFF)),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.move_to_inbox_rounded, color: Colors.white, size: 22),
              SizedBox(height: 2),
              Text(
                'Cairkan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _todayTransactionsBox() => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: () => _detail(
      'Transaksi Hari Ini',
      'Belum ada transaksi QRIS atau invoice yang masuk hari ini.',
    ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x38FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: Color(0x4DFFFFFF),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    'Rp',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Belum ada transaksi hari ini',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFFD8EFF5),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              SizedBox(width: 26),
              Text(
                '- -',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              Spacer(),
              Icon(Icons.chevron_right_rounded, color: Colors.white, size: 19),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _quickInfoPills() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        _headerPill(
          icon: Icons.account_balance_wallet_rounded,
          iconColor: const Color(0xFF38BDF8),
          label: 'GoPay Saldo',
          onTap: () => _detail(
            'GoPay Saldo',
            'Pantau saldo usaha dan riwayat mutasi GoPay Merchant.',
          ),
        ),
        const SizedBox(width: 8),
        _headerPill(
          icon: Icons.monetization_on_rounded,
          iconColor: const Color(0xFF38BDF8),
          label: 'Pinjam s.d. 35jt',
          onTap: () => _detail(
            'GoPay Pinjam Modal',
            'Ajukan modal usaha hingga Rp35.000.000 dengan proses cepat.',
          ),
        ),
        const SizedBox(width: 8),
        _headerPill(
          icon: Icons.verified_user_rounded,
          iconColor: const Color(0xFF38BDF8),
          label: 'Asuransi m...',
          onTap: () => _detail(
            'Asuransi Merchant',
            'Perlindungan usaha dan transaksi untuk ketenangan berjualan.',
          ),
        ),
      ],
    ),
  );

  Widget _headerPill({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x38FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 3),
          const Icon(
            Icons.chevron_right_rounded,
            color: Colors.white,
            size: 15,
          ),
        ],
      ),
    ),
  );

  Widget _perluDicekCard() => AppCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(
                () => _perluDicekExpanded = !_perluDicekExpanded,
              ),
              child: Row(
                children: [
                  Icon(
                    _perluDicekExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.ink,
                    size: 22,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Perlu dicek',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.alertRed,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        '1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _detail(
                'Perlu Dicek',
                'Daftar tindakan penting terkait status aktivasi QRIS toko Anda.',
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat semua',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: AppColors.actionGreen,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (_perluDicekExpanded) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.alertCream,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _qrisAlertIcon(),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QRIS toko ini dinonaktifkan',
                        style: TextStyle(
                          color: AppColors.alertRed,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Hubungi kami melalui Bantuan untuk informasi lebih lanjut.',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _detail(
                    'Status QRIS Toko',
                    'QRIS toko dinonaktifkan sementara. Hubungi Pusat Bantuan untuk pengaktifan kembali.',
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.actionGreen,
                          AppColors.actionGreenDark,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Cek',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Widget _qrisAlertIcon() => SizedBox(
    width: 34,
    height: 34,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.line),
          ),
          child: const Icon(
            Icons.qr_code_2_rounded,
            color: AppColors.primaryBlue,
            size: 20,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 14,
            height: 14,
            decoration: const BoxDecoration(
              color: AppColors.alertRed,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _serviceGridCard() => AppCard(
    padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceTile(
              label: 'Transfer',
              iconWidget: const Icon(
                Icons.send_rounded,
                color: Color(0xFF0EA5E9),
                size: 28,
              ),
              onTap: () => _detail(
                'Transfer',
                'Kirim dana ke rekening bank atau sesama GoPay.',
              ),
            ),
            ServiceTile(
              label: 'PLN',
              iconWidget: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: Color(0xFFEF4444),
                  size: 22,
                ),
              ),
              onTap: () => _detail(
                'Token & Tagihan PLN',
                'Beli token listrik dan bayar tagihan PLN dengan admin hemat.',
              ),
            ),
            ServiceTile(
              label: 'Tagih via QRIS',
              iconWidget: _badgedServiceIcon(
                baseIcon: Icons.qr_code_2_rounded,
                baseColor: AppColors.primaryBlue,
                badgeIcon: Icons.edit_rounded,
                badgeColor: const Color(0xFF0EA5E9),
              ),
              onTap: () => _detail(
                'Tagih via QRIS',
                'Buat nominal tagihan QRIS dinamis untuk pelanggan toko.',
              ),
            ),
            ServiceTile(
              label: 'Buat invoice',
              iconWidget: _badgedServiceIcon(
                baseIcon: Icons.receipt_long_rounded,
                baseColor: const Color(0xFF0EA5E9),
                badgeIcon: Icons.payments_rounded,
                badgeColor: const Color(0xFFFB923C),
              ),
              onTap: () => _detail(
                'Buat Invoice',
                'Kirim tautan invoice pembayaran ke pelanggan lewat WhatsApp.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceTile(
              label: 'Paket data',
              iconWidget: _badgedServiceIcon(
                baseIcon: Icons.smartphone_rounded,
                baseColor: const Color(0xFF0F172A),
                badgeIcon: Icons.swap_vert_rounded,
                badgeColor: const Color(0xFFF59E0B),
              ),
              onTap: () => _detail(
                'Paket Data',
                'Isi paket data dan pulsa semua operator dengan harga merchant.',
              ),
            ),
            ServiceTile(
              label: 'Aktivitas invoice',
              iconWidget: _badgedServiceIcon(
                baseIcon: Icons.calendar_month_rounded,
                baseColor: const Color(0xFFEF4444),
                badgeIcon: Icons.check_circle_rounded,
                badgeColor: const Color(0xFF10B981),
              ),
              onTap: () => _detail(
                'Aktivitas Invoice',
                'Pantau status invoice tertagih, menunggu bayar, dan lunas.',
              ),
            ),
            ServiceTile(
              label: 'GoSend Paket',
              iconWidget: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: AppColors.actionGreen,
                  size: 22,
                ),
              ),
              onTap: () => _detail(
                'GoSend Paket',
                'Pesan kurir instan atau sameday langsung dari dasbor merchant.',
              ),
            ),
            ServiceTile(
              label: 'Lihat semua',
              iconWidget: const Icon(
                Icons.apps_rounded,
                color: AppColors.ink,
                size: 24,
              ),
              onTap: () => _detail(
                'Semua Layanan',
                'Lihat seluruh fitur pembayaran, tagihan, dan pengiriman merchant.',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _badgedServiceIcon({
    required IconData baseIcon,
    required Color baseColor,
    required IconData badgeIcon,
    required Color badgeColor,
  }) => SizedBox(
    width: 34,
    height: 34,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Center(child: Icon(baseIcon, color: baseColor, size: 28)),
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: Icon(badgeIcon, color: Colors.white, size: 9),
          ),
        ),
      ],
    ),
  );

  Widget _forYourBusinessSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Untuk usaha Anda',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: _promoBusinessCard(
              icon: Icons.smartphone_rounded,
              iconColor: AppColors.primaryBlue,
              iconBg: AppColors.softBlue,
              title: 'Paket 3GB Jadi Cuma Rp8rb',
              onTap: () => _detail(
                'Promo Paket Data 3GB',
                'Nikmati harga spesial Paket Data 3GB hanya Rp8.000 untuk transaksi merchant.',
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _promoBusinessCard(
              icon: Icons.bolt_rounded,
              iconColor: AppColors.actionGreen,
              iconBg: const Color(0xFFDCFCE7),
              title: 'Admin PLN Cuma Rp1.700-an',
              onTap: () => _detail(
                'Promo Admin PLN',
                'Biaya admin transaksi PLN hanya Rp1.700-an khusus merchant aktif.',
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _promoBusinessCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required VoidCallback onTap,
  }) => AppCard(
    padding: const EdgeInsets.all(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.ink,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}
