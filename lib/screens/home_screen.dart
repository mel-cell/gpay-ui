import 'dart:async';

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../services/merchant_api.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/merchant_icons.dart';
import '../widgets/service_tile.dart';
import '../widgets/skeleton_shimmer.dart';

@Preview(name: 'Beranda GoPay Merchant', size: Size(390, 844))
Widget previewHomeScreen() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light,
  home: Scaffold(
    body: SafeArea(child: HomeScreen(onDetail: (_, _) {})),
  ),
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onDetail,
    this.api,
    this.onOpenHelp,
  });

  final void Function(String title, String description) onDetail;
  final MerchantApi? api;
  final VoidCallback? onOpenHelp;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _perluDicekExpanded = true;
  bool _isRefreshing = false;
  MerchantConfig _config = const MerchantConfig();
  Timer? _syncTimer;
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    if (widget.api != null) {
      _refreshConfig();
      _syncTimer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _refreshConfig(),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _syncTimer?.cancel();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final next = _scrollController.offset.clamp(0.0, 120.0);
    if ((next - _scrollOffset).abs() > 0.5 && mounted) {
      setState(() => _scrollOffset = next);
    }
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    await _refreshConfig();
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    setState(() => _isRefreshing = false);
  }

  Future<void> _refreshConfig() async {
    final fresh = await widget.api?.fetchConfig();
    if (!mounted || fresh == null) return;
    setState(() => _config = fresh);
  }

  void _detail(String title, String description) =>
      widget.onDetail(title, description);

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: AppColors.actionGreen,
    onRefresh: _onRefresh,
    child: ListView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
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
                if (_config.qrisAlertEnabled) ...[
                  _perluDicekCard(),
                  const SizedBox(height: 14),
                ],
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: _isRefreshing
                      ? const HomeServiceGridSkeleton(
                          key: ValueKey('home-grid-skeleton'),
                        )
                      : KeyedSubtree(
                          key: const ValueKey('home-grid-real'),
                          child: _serviceGridCard(),
                        ),
                ),
                const SizedBox(height: 18),
                _forYourBusinessSection(),
                const SizedBox(height: 14),
                _jualanOnlineCard(),
                const SizedBox(height: 14),
                _gopayAgenCard(),
                const SizedBox(height: 14),
                _kelolaTokoCard(),
                const SizedBox(height: 14),
                _searchMoreMenusButton(),
                const SizedBox(height: 12),
                _feedbackCard(),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _header() {
    final headerFade = (1.0 - (_scrollOffset / 180.0)).clamp(0.75, 1.0);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.15, -0.35),
          radius: 1.15,
          colors: [
            AppColors.headerMid,
            AppColors.headerLight,
            AppColors.headerDark,
          ],
        ),
      ),
      child: Opacity(
        opacity: headerFade,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _topBar(),
            const SizedBox(height: 18),
            _balanceAndCairkanRow(),
            const SizedBox(height: 14),
            _todayTransactionsBox(),
            const SizedBox(height: 14),
            _quickInfoPills(),
          ],
        ),
      ),
    );
  }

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
            color: const Color(0x1EFFFFFF),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x2EFFFFFF)),
          ),
          child: const Center(child: MerchantCapIcon(size: 19)),
        ),
      ),
      Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _detail(
                'Tingkatkan Keamanan',
                'Keamanan akun Anda saat ini 75%. Aktifkan verifikasi 2 langkah untuk 100%.',
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                decoration: BoxDecoration(
                  color: const Color(0x1EFFFFFF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.securityLime,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_config.securityPct}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 1,
                      height: 13,
                      color: const Color(0x38FFFFFF),
                    ),
                    const Flexible(
                      child: Text(
                        'Tingkatkan keamanan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onOpenHelp ??
            () => _detail(
              'Pusat Bantuan',
              'Hubungi tim Bantuan GoPay Merchant untuk kendala QRIS atau pencairan.',
            ),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0x1EFFFFFF),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x2EFFFFFF)),
          ),
          child: Center(
            child: Container(
              width: 19,
              height: 19,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  '?',
                  style: TextStyle(
                    color: AppColors.headerDark,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
              ),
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
          children: [
            const Text(
              'Saldo tersedia',
              style: TextStyle(
                color: Color(0xFFDCEFF5),
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                const Text(
                  'Rp',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _config.formattedBalance,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        height: 1.0,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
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
          'Saldo tersedia Rp ${_config.formattedBalance}. Transaksi QRIS masuk akan dapat dicairkan ke rekening terdaftar.',
        ),
        child: Container(
          width: 66,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0x14FFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x55FFFFFF)),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CairkanTrayIcon(size: 23),
              SizedBox(height: 3),
              Text(
                'Cairkan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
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
              Expanded(
                child: Text(
                  _config.todayTxLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD8EFF5),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const SizedBox(width: 26),
              Expanded(
                child: Text(
                  _config.todayTxValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 19),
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
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(
                    () => _perluDicekExpanded = !_perluDicekExpanded,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        turns: _perluDicekExpanded ? 0.0 : 0.5,
                        child: const Icon(
                          Icons.keyboard_arrow_up_rounded,
                          color: AppColors.ink,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Flexible(
                        child: Text(
                          'Perlu dicek',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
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
              ),
            ),
            const SizedBox(width: 8),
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
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _perluDicekExpanded
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _config.qrisAlertTitle,
                                style: const TextStyle(
                                  color: AppColors.alertRed,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _config.qrisAlertDesc,
                                style: const TextStyle(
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
                          onTap: widget.onOpenHelp ??
                              () => _detail(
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
                )
              : const SizedBox.shrink(),
        ),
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
              iconWidget: const PaperPlaneIcon(),
              onTap: () => _detail(
                'Transfer',
                'Kirim dana ke rekening bank atau sesama GoPay.',
              ),
            ),
            ServiceTile(
              label: 'PLN',
              iconWidget: const PlnBoltIcon(),
              onTap: () => _detail(
                'Token & Tagihan PLN',
                'Beli token listrik dan bayar tagihan PLN dengan admin hemat.',
              ),
            ),
            ServiceTile(
              label: 'Tagih via QRIS',
              iconWidget: const QrisBillIcon(),
              onTap: () => _detail(
                'Tagih via QRIS',
                'Buat nominal tagihan QRIS dinamis untuk pelanggan toko.',
              ),
            ),
            ServiceTile(
              label: 'Buat invoice',
              iconWidget: const BuatInvoiceIcon(),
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
              iconWidget: const PaketDataIcon(),
              onTap: () => _detail(
                'Paket Data',
                'Isi paket data dan pulsa semua operator dengan harga merchant.',
              ),
            ),
            ServiceTile(
              label: 'Aktivitas invoice',
              iconWidget: const AktivitasInvoiceIcon(),
              onTap: () => _detail(
                'Aktivitas Invoice',
                'Pantau status invoice tertagih, menunggu bayar, dan lunas.',
              ),
            ),
            ServiceTile(
              label: 'GoSend Paket',
              iconWidget: const GoSendBoxIcon(),
              onTap: () => _detail(
                'GoSend Paket',
                'Pesan kurir instan atau sameday langsung dari dasbor merchant.',
              ),
            ),
            ServiceTile(
              label: 'Lihat semua',
              iconWidget: const FourDotsGridIcon(),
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
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _promoBusinessCard(
                iconWidget: const Icon(
                  Icons.smartphone_rounded,
                  color: AppColors.primaryBlue,
                  size: 17,
                ),
                iconBg: AppColors.softBlue,
                title: 'Paket 3GB Jadi Cuma Rp8rb',
                subtitle: 'Spesial Indosat dan Tri lagi ada harga promo!',
                onTap: () => _detail(
                  'Promo Paket Data 3GB',
                  'Nikmati harga spesial Paket Data 3GB hanya Rp8.000 untuk transaksi merchant.',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _promoBusinessCard(
                iconWidget: const PromoPlnShieldIcon(),
                iconBg: const Color(0xFFE6FFFA),
                title: 'Admin PLN Cuma Rp1.700-an',
                subtitle: 'Menangkan hadiah akhir tahun!',
                onTap: () => _detail(
                  'Promo Admin PLN',
                  'Biaya admin transaksi PLN hanya Rp1.700-an khusus merchant aktif.',
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _promoBusinessCard(
                iconWidget: const KilasBalikIcon(),
                iconBg: Colors.transparent,
                title: 'Kilas Balik 2026',
                subtitle: 'Lihat rekap usaha selama setahun ini!',
                onTap: () => _detail(
                  'Kilas Balik 2026',
                  'Ringkasan pencapaian transaksi dan pertumbuhan usaha Anda sepanjang 2026.',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _promoBusinessCard(
                iconWidget: const AksesCepatIcon(),
                iconBg: Colors.transparent,
                title: 'Akses cepat',
                subtitle: 'Buka fitur favorit Anda di layar utama HP',
                onTap: () => _detail(
                  'Akses Cepat',
                  'Tambahkan shortcut fitur favorit langsung ke layar utama ponsel Anda.',
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _promoBusinessCard({
    required Widget iconWidget,
    required Color iconBg,
    required String title,
    required String subtitle,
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
                child: Center(child: iconWidget),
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
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.35,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _sectionHeader(String title, {VoidCallback? onSeeAll}) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      if (onSeeAll != null)
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onSeeAll,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
  );

  Widget _jualanOnlineCard() => AppCard(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
    child: Column(
      children: [
        _sectionHeader(
          'Jualan online',
          onSeeAll: () => _detail(
            'Jualan Online',
            'Kelola invoice, katalog produk, dan pengiriman paket untuk jualan online.',
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceTile(
              label: 'Buat invoice',
              iconWidget: const BuatInvoiceIcon(),
              onTap: () => _detail(
                'Buat Invoice',
                'Buat dan kirim tautan invoice ke pembeli.',
              ),
            ),
            ServiceTile(
              label: 'Katalog produk',
              iconWidget: const KatalogProdukIcon(),
              onTap: () => _detail(
                'Katalog Produk',
                'Atur daftar produk, harga, dan stok toko Anda.',
              ),
            ),
            ServiceTile(
              label: 'Aktivitas invoice',
              iconWidget: const AktivitasInvoiceIcon(),
              onTap: () => _detail(
                'Aktivitas Invoice',
                'Pantau riwayat invoice yang terkirim dan lunas.',
              ),
            ),
            ServiceTile(
              label: 'GoSend Paket',
              iconWidget: const GoSendBoxIcon(),
              onTap: () => _detail(
                'GoSend Paket',
                'Kirim pesanan pelanggan lewat kurir GoSend.',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _gopayAgenCard() => AppCard(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
    child: Column(
      children: [
        _sectionHeader(
          'GoPay Agen',
          onSeeAll: () => _detail(
            'GoPay Agen',
            'Jual pulsa, paket data, token PLN, PDAM, cicilan, hingga BPJS.',
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceTile(
              label: 'Pulsa',
              iconWidget: const PulsaIcon(),
              onTap: () => _detail('Pulsa', 'Isi ulang pulsa semua operator.'),
            ),
            ServiceTile(
              label: 'Paket data',
              iconWidget: const PaketDataIcon(),
              onTap: () =>
                  _detail('Paket Data', 'Beli paket data internet harga agen.'),
            ),
            ServiceTile(
              label: 'PLN',
              iconWidget: const PlnBoltIcon(),
              onTap: () =>
                  _detail('PLN', 'Beli token listrik dan bayar tagihan PLN.'),
            ),
            ServiceTile(
              label: 'PDAM',
              iconWidget: const PdamIcon(),
              onTap: () =>
                  _detail('PDAM', 'Bayar tagihan air PDAM berbagai wilayah.'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceTile(
              label: 'Cicilan',
              iconWidget: const CicilanIcon(),
              onTap: () => _detail(
                'Cicilan',
                'Bayar angsuran multifinance dan cicilan bulanan.',
              ),
            ),
            ServiceTile(
              label: 'Internet & TV Kabel',
              iconWidget: const InternetTvIcon(),
              onTap: () => _detail(
                'Internet & TV Kabel',
                'Bayar tagihan WiFi dan TV berlangganan.',
              ),
            ),
            ServiceTile(
              label: 'Indihome',
              iconWidget: const IndihomeIcon(),
              onTap: () =>
                  _detail('IndiHome', 'Bayar tagihan internet IndiHome.'),
            ),
            ServiceTile(
              label: 'BPJS Kesehatan',
              iconWidget: const BpjsIcon(),
              onTap: () => _detail(
                'BPJS Kesehatan',
                'Bayar iuran BPJS Kesehatan bulanan.',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _kelolaTokoCard() => AppCard(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
    child: Column(
      children: [
        _sectionHeader('Kelola toko'),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceTile(
              label: 'Spiker',
              iconWidget: const SpikerIcon(),
              onTap: () => _detail(
                'GoPay Spiker',
                'Kelola perangkat notifikasi suara pembayaran QRIS.',
              ),
            ),
            ServiceTile(
              label: 'Cetak QRIS',
              iconWidget: const CetakQrisIcon(),
              onTap: () => _detail(
                'Cetak QRIS',
                'Unduh atau pesan cetakan QRIS fisik toko Anda.',
              ),
            ),
            ServiceTile(
              label: 'Toko',
              iconWidget: const TokoIcon(),
              onTap: () => _detail(
                'Kelola Toko',
                'Ubah alamat, jam buka, dan profil outlet.',
              ),
            ),
            ServiceTile(
              label: 'Karyawan',
              iconWidget: const KaryawanIcon(),
              onTap: () => _detail(
                'Kelola Karyawan',
                'Atur akses kasir dan staf outlet Anda.',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _searchMoreMenusButton() => InkWell(
    borderRadius: BorderRadius.circular(24),
    onTap: () => _detail(
      'Cari Menu Lainnya',
      'Ketik nama layanan atau fitur yang ingin Anda cari di GoPay Merchant.',
    ),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.mintSearchBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mintSearchBorder),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              'Cari menu lainnya di sini',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.search_rounded, color: AppColors.actionGreen, size: 18),
        ],
      ),
    ),
  );

  Widget _feedbackCard() => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _detail(
        'Beri Masukan',
        'Bagikan saran dan komentar Anda untuk meningkatkan GoPay Merchant.',
      ),
      child: const Row(
        children: [
          MascotFeedbackIcon(),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ada masukan untuk kami?',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Berikan saran dan komentar Anda.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_rounded,
            color: AppColors.actionGreen,
            size: 20,
          ),
        ],
      ),
    ),
  );
}
