import 'dart:async';

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../services/merchant_api.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/merchant_icons.dart';

@Preview(name: 'Keuangan GoPay Merchant', size: Size(390, 844))
Widget previewKeuanganScreen() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light,
  home: Scaffold(
    body: SafeArea(child: KeuanganScreen(onDetail: (_, _) {})),
  ),
);

class KeuanganScreen extends StatefulWidget {
  const KeuanganScreen({
    super.key,
    required this.onDetail,
    this.api,
    this.onOpenHelp,
  });

  final void Function(String title, String description) onDetail;
  final MerchantApi? api;
  final VoidCallback? onOpenHelp;

  @override
  State<KeuanganScreen> createState() => _KeuanganScreenState();
}

class _KeuanganScreenState extends State<KeuanganScreen> {
  static const List<String> _rangeOptions = [
    'Hari ini',
    '7 hari',
    '1 bulan',
    '6 bulan',
    'Pilih tanggal',
  ];

  static const List<String> _channelOptions = [
    'Semua',
    'Merchant',
    'Agen',
    'GoPay',
  ];

  static const List<String> _indonesianDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static final DateTime _anchorDate = DateTime(2026, 12, 18);

  int _selectedSegment = 0; // 0 = Pendapatan, 1 = Pencairan
  int _selectedRange = -1; // -1 = single-day view matching initial reference
  int _selectedChannel = 0;
  DateTime _currentDate = _anchorDate;
  String _outletLabel = 'lashes';
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    if (widget.api != null) {
      _refreshConfig();
      _syncTimer = Timer.periodic(
        const Duration(seconds: 6),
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
    final raw = fresh.storeName.trim();
    if (raw.isNotEmpty && raw != 'Toko Merchant') {
      setState(() => _outletLabel = raw);
    }
  }

  bool get _canGoForward => _currentDate.isBefore(_anchorDate);

  void _stepDate(int deltaDays) {
    final next = _currentDate.add(Duration(days: deltaDays));
    if (next.isAfter(_anchorDate)) return;
    setState(() {
      _selectedRange = -1;
      _currentDate = next;
    });
  }

  String _formatDayName(DateTime d) => _indonesianDays[d.weekday - 1];

  String _formatSlashDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String get _periodSubtitle {
    switch (_selectedRange) {
      case 1:
        final start = _currentDate.subtract(const Duration(days: 6));
        return '${_formatSlashDate(start)} - ${_formatSlashDate(_currentDate)}';
      case 2:
        final start = _currentDate.subtract(const Duration(days: 29));
        return '${_formatSlashDate(start)} - ${_formatSlashDate(_currentDate)}';
      case 3:
        final start = DateTime(
          _currentDate.year,
          _currentDate.month - 5,
          _currentDate.day,
        );
        return '${_formatSlashDate(start)} - ${_formatSlashDate(_currentDate)}';
      default:
        return _formatSlashDate(_currentDate);
    }
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _currentDate,
      firstDate: DateTime(2024),
      lastDate: _anchorDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedRange = 4;
      _currentDate = picked;
    });
  }

  void _showOutletSheet() {
    widget.onDetail(
      'Outlet Aktif: $_outletLabel',
      'Menampilkan laporan pendapatan dan pencairan untuk outlet "$_outletLabel".',
    );
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.canvas,
    child: Column(
      children: [
        Container(
          color: AppColors.canvas,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _topBar(),
              const SizedBox(height: 12),
              _segmentedTabs(),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: AppColors.line),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 44),
            children: _selectedSegment == 0
                ? [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _directorLetterBanner(),
                          const SizedBox(height: 14),
                          _sectionHeader(
                            title: 'Pendapatan usaha',
                            subtitle:
                                'Ringkasan pendapatan dan potongan usaha.',
                          ),
                          const SizedBox(height: 10),
                          _dateRangeChips(),
                          const SizedBox(height: 14),
                          _dateNavigator(),
                          const SizedBox(height: 14),
                          _qrisIncomeCard(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(height: 6, color: AppColors.sectionBand),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _channelFilterChips(),
                          const SizedBox(height: 14),
                          _aktivitasTerakhirCard(),
                        ],
                      ),
                    ),
                  ]
                : [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionHeader(
                            title: 'Riwayat pencairan',
                            subtitle:
                                'Daftar pencairan dana ke rekening bank terdaftar.',
                          ),
                          const SizedBox(height: 12),
                          _dateRangeChips(),
                          const SizedBox(height: 16),
                          _dateNavigator(),
                          const SizedBox(height: 16),
                          _pencairanEmptyCard(),
                        ],
                      ),
                    ),
                  ],
          ),
        ),
      ],
    ),
  );

  Widget _topBar() => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Keuangan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: _showOutletSheet,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        _outletLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.ink,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      Semantics(
        button: true,
        label: 'Bantuan Keuangan',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            if (widget.onOpenHelp != null) {
              widget.onOpenHelp!();
            } else {
              widget.onDetail(
                'Pusat Bantuan Keuangan',
                'Hubungi tim GoPay Merchant jika ada kendala laporan pendapatan atau pencairan.',
              );
            }
          },
          child: Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: AppColors.helpBadgeDark,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _segmentedTabs() => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: AppColors.segmentTrack,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        _segmentButton('Pendapatan', 0),
        _segmentButton('Pencairan', 1),
      ],
    ),
  );

  Widget _segmentButton(String label, int index) {
    final active = _selectedSegment == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: () => setState(() => _selectedSegment = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.keuanganGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(21),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: active ? Colors.white : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _directorLetterBanner() => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => widget.onDetail(
      'Kilas Balik Usaha 2026',
      'Lihat rangkuman perjalanan usaha Anda sepanjang tahun 2026 dan klaim kesempatan memenangkan hadiah spesial.',
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.letterPeachTop,
              AppColors.letterPeachBottom,
            ],
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(
                width: 5,
                child: CustomPaint(painter: _AirmailEdgePainter()),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 13, 4, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'Pakeeet... ada sepucuk surat\ndari bapak direktur',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                          height: 1.25,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Buka Kilas Balik untuk lihat rekap usaha\n2026, peluang dapet hadiah!',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w400,
                          color: AppColors.letterSubtext,
                          height: 1.32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 112,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    const Positioned(
                      right: -2,
                      bottom: -2,
                      child: DirectorLetterMascot(width: 114, height: 84),
                    ),
                    Positioned(
                      top: 11,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.bukaPillTop,
                              AppColors.bukaPillBottom,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0x66FFFFFF),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Buka',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _sectionHeader({required String title, required String subtitle}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.muted,
            ),
          ),
        ],
      );

  Widget _dateRangeChips() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: List.generate(_rangeOptions.length, (i) {
        final label = _rangeOptions[i];
        final active = _selectedRange == i;
        return Padding(
          padding: EdgeInsets.only(right: i == _rangeOptions.length - 1 ? 0 : 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              if (i == 4) {
                _pickCustomDate();
              } else {
                setState(() => _selectedRange = i);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              decoration: BoxDecoration(
                color: active ? AppColors.mintSearchBg : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.keuanganGreenLight : AppColors.line,
                  width: active ? 1.2 : 1.0,
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        );
      }),
    ),
  );

  Widget _dateNavigator() => Row(
    children: [
      _circleArrowButton(
        icon: Icons.chevron_left_rounded,
        enabled: true,
        semanticLabel: 'Tanggal sebelumnya',
        onTap: () => _stepDate(-1),
      ),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedRange <= 0 || _selectedRange == 4
                  ? _formatDayName(_currentDate)
                  : _rangeOptions[_selectedRange],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _periodSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
      _circleArrowButton(
        icon: Icons.chevron_right_rounded,
        enabled: _canGoForward,
        semanticLabel: 'Tanggal berikutnya',
        onTap: _canGoForward ? () => _stepDate(1) : null,
      ),
    ],
  );

  Widget _circleArrowButton({
    required IconData icon,
    required bool enabled,
    required String semanticLabel,
    required VoidCallback? onTap,
  }) => Semantics(
    button: true,
    enabled: enabled,
    label: semanticLabel,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: enabled
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.keuanganGreenLight,
                    AppColors.keuanganGreen,
                  ],
                )
              : null,
          color: enabled ? null : AppColors.disabledCircle,
          border: enabled
              ? Border.all(color: const Color(0x40FFFFFF), width: 1)
              : null,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    ),
  );

  Widget _qrisIncomeCard() => AppCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pendapatan QRIS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => widget.onDetail(
                'Laporan Pendapatan QRIS',
                'Unduh atau jadwalkan pengiriman laporan mutasi QRIS harian & bulanan ke email terdaftar.',
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Laporan',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.notifications_rounded,
                      size: 15,
                      color: AppColors.helpBadgeDark,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _breakdownGroupHeader(
          haloColor: AppColors.grossHalo,
          circleColor: AppColors.actionGreen,
          icon: Icons.south_west_rounded,
          title: 'Pendapatan kotor',
        ),
        const SizedBox(height: 10),
        _amountLine('Pembayaran QRIS', 'Rp0'),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1, thickness: 1, color: AppColors.line),
        ),
        _breakdownGroupHeader(
          haloColor: AppColors.deductionHalo,
          circleColor: AppColors.deductionRed,
          icon: Icons.north_east_rounded,
          title: 'Potongan',
        ),
        const SizedBox(height: 10),
        _amountLine('MDR', 'Rp0'),
        const SizedBox(height: 8),
        _amountLine('Promo', 'Rp0'),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 1, thickness: 1, color: AppColors.line),
        ),
        Row(
          children: const [
            Expanded(
              child: Text(
                'Pendapatan bersih',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            Text(
              'Rp0',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _breakdownGroupHeader({
    required Color haloColor,
    required Color circleColor,
    required IconData icon,
    required String title,
  }) => Row(
    children: [
      Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(color: haloColor, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Container(
          width: 17,
          height: 17,
          decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
          child: Icon(icon, size: 11, color: Colors.white),
        ),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
    ],
  );

  Widget _amountLine(String label, String amount) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            color: AppColors.muted,
          ),
        ),
      ),
      Text(
        amount,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: AppColors.muted,
        ),
      ),
    ],
  );

  Widget _channelFilterChips() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: List.generate(_channelOptions.length, (i) {
        final label = _channelOptions[i];
        final active = _selectedChannel == i;
        return Padding(
          padding: EdgeInsets.only(
            right: i == _channelOptions.length - 1 ? 0 : 8,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _selectedChannel = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: active ? AppColors.mintSearchBg : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.keuanganGreenLight : AppColors.line,
                  width: active ? 1.2 : 1.0,
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        );
      }),
    ),
  );

  Widget _aktivitasTerakhirCard() => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Aktivitas terakhir',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => widget.onDetail(
                  'Download Laporan Aktivitas',
                  'Laporan aktivitas untuk kategori "${_channelOptions[_selectedChannel]}" pada ${_formatSlashDate(_currentDate)} siap diunduh dalam format CSV/PDF.',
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Download',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_downward_rounded,
                          size: 11,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: AppColors.line),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => widget.onDetail(
                  'Filter Aktivitas',
                  'Saring riwayat aktivitas berdasarkan status transaksi, metode pembayaran, atau nominal.',
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.filter_alt_rounded,
                        size: 15,
                        color: AppColors.ink,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Filter',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Center(
                child: Text(
                  'Belum ada aktivitas apa pun.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: AppColors.subtlePlaceholder,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _pencairanEmptyCard() => AppCard(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Belum ada pencairan dana',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Pencairan otomatis maupun pencairan manual pada tanggal yang dipilih akan tercatat di sini.',
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.muted,
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}

class _AirmailEdgePainter extends CustomPainter {
  const _AirmailEdgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripeH = 8.0;
    final gap = 5.0;
    var y = 4.0;
    var idx = 0;
    while (y < size.height) {
      final paint = Paint()
        ..color = idx.isEven ? AppColors.alertRed : AppColors.airmailNavy;
      final path = Path()
        ..moveTo(0, y + 3)
        ..lineTo(size.width, y)
        ..lineTo(size.width, y + stripeH)
        ..lineTo(0, y + stripeH + 3)
        ..close();
      canvas.drawPath(path, paint);
      y += stripeH + gap;
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
