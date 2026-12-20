import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/service_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onDetail});

  final void Function(String title, String description) onDetail;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool balanceVisible = true;

  void _detail(String title, String description) =>
      widget.onDetail(title, description);

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      _header(),
      Transform.translate(
        offset: const Offset(0, -28),
        child: Column(
          children: [
            _services(),
            const SizedBox(height: 16),
            _contacts(),
            const SizedBox(height: 24),
            _promotions(),
            const SizedBox(height: 24),
            _activity(),
            const SizedBox(height: 28),
          ],
        ),
      ),
    ],
  );

  Widget _header() => Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 16, 58),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.deepTeal, AppColors.teal, Color(0xFF159CAF)],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.account_balance_wallet,
              color: Colors.white,
              size: 21,
            ),
            const SizedBox(width: 7),
            const Text(
              'saku',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0x33002935),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Perlindungan akun',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
            IconButton(
              tooltip: 'Bantuan',
              onPressed: () => _detail(
                'Bantuan',
                'Temukan jawaban tentang akun dan transaksi.',
              ),
              icon: const Icon(Icons.help_outline, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 27),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Saldo tersedia',
                    style: TextStyle(color: Color(0xFFDCF4F7), fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      balanceVisible ? 'Rp1.500.000' : 'Rp •••••••',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: balanceVisible
                        ? 'Sembunyikan saldo'
                        : 'Tampilkan saldo',
                    onPressed: () =>
                        setState(() => balanceVisible = !balanceVisible),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 44,
                    ),
                    alignment: Alignment.centerLeft,
                    icon: Icon(
                      balanceVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const Text(
                    '530 poin',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                _headerAction(
                  'Isi saldo',
                  Icons.add_circle_outline,
                  'Pilih cara untuk mengisi saldo.',
                ),
                const SizedBox(height: 8),
                _headerAction(
                  'Tarik tunai',
                  Icons.south_rounded,
                  'Lihat pilihan tarik tunai.',
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 25),
        InkWell(
          onTap: () => _detail(
            'Ringkasan bulan ini',
            'Pengeluaran contoh bulan ini Rp50.000.',
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(Icons.bar_chart, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Rp50.000 terpakai bulan ini',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 32,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              _InfoChip(icon: Icons.verified_user_outlined, label: 'Akun aman'),
              _InfoChip(icon: Icons.savings_outlined, label: 'Atur uang'),
              _InfoChip(
                icon: Icons.local_offer_outlined,
                label: 'Promo pilihan',
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _headerAction(String label, IconData icon, String detail) => SizedBox(
    width: 94,
    height: 62,
    child: OutlinedButton(
      onPressed: () => _detail(label, detail),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0x80FFFFFF)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    ),
  );

  Widget _services() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
      child: Column(
        children: [
          Row(
            children: [
              ServiceTile(
                label: 'Transfer',
                icon: Icons.send_rounded,
                onTap: () =>
                    _detail('Transfer', 'Kirim uang ke teman atau rekening.'),
              ),
              ServiceTile(
                label: 'Pulsa',
                icon: Icons.phone_android,
                onTap: () => _detail('Pulsa', 'Beli pulsa untuk nomor ponsel.'),
              ),
              ServiceTile(
                label: 'Paket data',
                icon: Icons.wifi,
                onTap: () => _detail('Paket data', 'Beli paket data.'),
              ),
              ServiceTile(
                label: 'Listrik',
                icon: Icons.bolt_rounded,
                onTap: () => _detail('Listrik', 'Bayar tagihan listrik.'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ServiceTile(
                label: 'Isi e-wallet',
                icon: Icons.account_balance_wallet_outlined,
                onTap: () =>
                    _detail('Isi e-wallet', 'Isi saldo dompet digital.'),
              ),
              ServiceTile(
                label: 'Tagihan',
                icon: Icons.receipt_long_outlined,
                onTap: () => _detail('Tagihan', 'Lihat dan bayar tagihan.'),
              ),
              ServiceTile(
                label: 'Patungan',
                icon: Icons.group_outlined,
                onTap: () => _detail('Patungan', 'Bagi tagihan bersama teman.'),
              ),
              ServiceTile(
                label: 'Lihat semua',
                icon: Icons.grid_view_rounded,
                onTap: () =>
                    _detail('Semua layanan', 'Jelajahi layanan pembayaran.'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _contacts() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: AppCard(
      child: Row(
        children: [
          _contact('Naya', 'N'),
          _contact('Dina', 'D'),
          _contact('Bima', 'B'),
          _contact('Lainnya', '···'),
        ],
      ),
    ),
  );

  Widget _contact(String name, String initial) => Expanded(
    child: InkWell(
      onTap: () => _detail(
        name,
        name == 'Lainnya' ? 'Lihat semua kontak.' : 'Kirim uang ke $name.',
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: AppColors.aqua,
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.deepTeal,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            name,
            style: const TextStyle(fontSize: 12, color: AppColors.ink),
          ),
        ],
      ),
    ),
  );

  Widget _promotions() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilihan untuk kamu',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _promo(
              'Promo pilihan',
              'Lihat penawaran hari ini',
              Icons.local_offer_outlined,
              const Color(0xFFFFE5B2),
            ),
            const SizedBox(width: 10),
            _promo(
              'Bayar lebih mudah',
              'Coba transaksi QRIS',
              Icons.qr_code_rounded,
              AppColors.aqua,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _promo(String title, String subtitle, IconData icon, Color color) =>
      Expanded(
        child: InkWell(
          onTap: () => _detail(title, subtitle),
          child: AppCard(
            child: SizedBox(
              height: 106,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: color,
                    child: Icon(icon, color: AppColors.deepTeal),
                  ),
                  const Spacer(),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _activity() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aktivitas terbaru',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.aqua,
              child: Icon(Icons.receipt_long, color: AppColors.deepTeal),
            ),
            title: const Text('Pembayaran kopi'),
            subtitle: const Text('Hari ini · Berhasil'),
            trailing: const Text('−Rp24.000'),
            onTap: () =>
                _detail('Pembayaran kopi', 'Pembayaran berhasil · Rp24.000'),
          ),
        ),
      ],
    ),
  );
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0x33002935),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}
