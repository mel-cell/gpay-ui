import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/help_topic_icon.dart';
import '../widgets/merchant_icons.dart';

typedef _HelpTopic = ({String title, String description, Widget icon});

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({
    super.key,
    required this.onContactSupport,
    required this.onDetail,
    this.onOpenTickets,
  });

  final VoidCallback onContactSupport;
  final void Function(String title, String description) onDetail;
  final VoidCallback? onOpenTickets;

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  String _query = '';

  static const _popular = [
    (
      'Belum menerima pencairan saldo',
      'Periksa status pada tab Keuangan, bagian Pencairan. Hubungi bantuan jika membutuhkan pengecekan lebih lanjut.',
    ),
    (
      'Mekanisme pencairan saldo GoPay Merchant',
      'Lihat status dan riwayat pencairan di Keuangan, serta rekening tujuan di Dompet.',
    ),
    (
      'Cara top up saldo GoPay & GoPay Tabungan Usaha by Jago',
      'Hubungi bantuan untuk mengetahui pilihan isi saldo yang tersedia untuk akun Anda.',
    ),
    (
      'Cara mencairkan saldo instan',
      'Pilih Cairkan dari Beranda untuk melihat informasi pencairan saldo.',
    ),
  ];

  static const List<_HelpTopic> _transactions = [
    (
      title: 'QRIS',
      description: 'Bantuan untuk penerimaan pembayaran dan status QRIS toko.',
      icon: HelpTopicIcon(HelpTopicSymbol.qris),
    ),
    (
      title: 'Pencairan & keuangan',
      description:
          'Pertanyaan tentang saldo, pendapatan, dan riwayat pencairan.',
      icon: HelpTopicIcon(HelpTopicSymbol.payout),
    ),
    (
      title: 'GoPay Spiker',
      description: 'Bantuan untuk pengaturan dan notifikasi perangkat Spiker.',
      icon: Icon(
        Icons.volume_up_rounded,
        size: 23,
        color: AppColors.walletIcon,
      ),
    ),
    (
      title: 'Pinjaman',
      description: 'Pertanyaan tentang informasi dan layanan pinjaman.',
      icon: MoneyBagOutlineIcon(
        color: AppColors.walletIcon,
        size: 33,
        filled: true,
      ),
    ),
    (
      title: 'Transfer',
      description: 'Bantuan untuk riwayat dan status transfer.',
      icon: PaperPlaneIcon(),
    ),
    (
      title: 'Jual pulsa & tagihan',
      description:
          'Bantuan untuk penjualan pulsa, paket data, dan pembayaran tagihan.',
      icon: HelpTopicIcon(HelpTopicSymbol.airtime),
    ),
    (
      title: 'GoPay Asuransi',
      description: 'Informasi bantuan terkait layanan asuransi.',
      icon: Icon(
        Icons.verified_user_rounded,
        size: 22,
        color: AppColors.walletIcon,
      ),
    ),
    (
      title: 'Invoice',
      description: 'Bantuan untuk membuat dan mengelola invoice toko.',
      icon: BuatInvoiceIcon(),
    ),
  ];

  static const List<_HelpTopic> _account = [
    (
      title: 'Penipuan & keamanan',
      description: 'Hubungi bantuan untuk melaporkan aktivitas mencurigakan pada akun Anda.',
      icon: Icon(
        Icons.gpp_maybe_rounded,
        size: 22,
        color: AppColors.qrisArtGold,
      ),
    ),
    (
      title: 'Pengaturan akun',
      description: 'Bantuan terkait informasi dan akses akun merchant.',
      icon: HelpTopicIcon(HelpTopicSymbol.account),
    ),
    (
      title: 'Pengaturan toko',
      description: 'Bantuan terkait informasi dan pengaturan toko.',
      icon: TokoIcon(size: 22),
    ),
    (
      title: 'Kelola karyawan',
      description: 'Informasi mengenai akses karyawan ke toko.',
      icon: KaryawanIcon(),
    ),
    (
      title: 'Promo',
      description: 'Pertanyaan mengenai promo yang tampil di aplikasi.',
      icon: CircleAvatar(
        radius: 13,
        backgroundColor: AppColors.helpPromo,
        child: Icon(Icons.percent_rounded, color: AppColors.surface, size: 16),
      ),
    ),
    (
      title: 'Lainnya',
      description:
          'Hubungi bantuan untuk pertanyaan di luar topik yang tersedia.',
      icon: Icon(Icons.settings_rounded, size: 22, color: AppColors.headerDark),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final popular = _popular.where((item) => _matches(item.$1)).toList();
    final transactions = _transactions
        .where(
          (item) =>
              _matches(item.title) ||
              (item.title == 'QRIS' && _query.contains('mdr')),
        )
        .toList();
    final account = _account.where((item) => _matches(item.title)).toList();

    return Scaffold(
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
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: [
                      _intro(),
                      if (popular.isNotEmpty) ...[
                        _heading('Topik yang sering dicari'),
                        _popularCard(popular),
                      ],
                      if (transactions.isNotEmpty) ...[
                        _heading('Transaksi & Pembayaran'),
                        _topicGrid(transactions),
                      ],
                      if (account.isNotEmpty) ...[
                        _heading('Akun & Toko', top: 34),
                        _topicGrid(account),
                      ],
                      if (popular.isEmpty &&
                          transactions.isEmpty &&
                          account.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text('Topik tidak ditemukan.')),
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
  }

  bool _matches(String title) => title.toLowerCase().contains(_query);

  Widget _header() => Padding(
    padding: const EdgeInsets.only(right: 16),
    child: Row(
      children: [
        const BackButton(color: AppColors.ink),
        const Expanded(
          child: Text(
            'Bantuan',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: widget.onContactSupport,
          style: TextButton.styleFrom(
            backgroundColor: AppColors.walletCard,
            foregroundColor: AppColors.ink,
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          icon: const Icon(
            Icons.call_rounded,
            color: AppColors.keuanganGreen,
            size: 15,
          ),
          label: const Text('Hubungi Kami'),
        ),
      ],
    ),
  );

  Widget _intro() => AppCard(
    color: AppColors.walletCard,
    child: Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hai, butuh bantuan apa?',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Silakan pilih topik di bawah ini.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: widget.onOpenTickets ?? widget.onContactSupport,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.ink,
                padding: const EdgeInsets.all(4),
              ),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.help_center_rounded,
                        color: AppColors.keuanganGreen,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Laporan saya',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          label: 'Cari topik bantuan',
          child: TextField(
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Ganti MDR 0%',
              prefixIcon: const Icon(Icons.search_rounded, size: 17),
              filled: true,
              fillColor: AppColors.sectionBand,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _heading(String title, {double top = 22}) => Padding(
    padding: EdgeInsets.fromLTRB(14, top, 0, 14),
    child: Text(
      title,
      style: const TextStyle(
        color: AppColors.ink,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _popularCard(List<(String, String)> topics) => AppCard(
    color: AppColors.walletCard,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (index, topic) in topics.indexed) ...[
          if (index > 0)
            const Divider(
              height: 1,
              indent: 20,
              endIndent: 12,
              color: AppColors.line,
            ),
          InkWell(
            hoverColor: AppColors.walletCard,
            onTap: () => widget.onDetail(topic.$1, topic.$2),
            child: Container(
              color: AppColors.walletCard,
              constraints: const BoxConstraints(minHeight: 65),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      topic.$1,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.subtlePlaceholder,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _topicGrid(List<_HelpTopic> topics) => GridView.builder(
    padding: EdgeInsets.zero,
    primary: false,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: topics.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      mainAxisExtent: 84,
    ),
    itemBuilder: (context, index) {
      final topic = topics[index];
      return Material(
        color: AppColors.walletCard,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => widget.onDetail(topic.title, topic.description),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 28,
                  child: ClipRect(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox.square(
                        dimension: 36,
                        child: Center(child: topic.icon),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    switch (topic.title) {
                      'Pencairan & keuangan' => 'Pencairan &\nkeuangan',
                      'Penipuan & keamanan' => 'Penipuan &\nkeamanan',
                      _ => topic.title,
                    },
                    semanticsLabel: topic.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
