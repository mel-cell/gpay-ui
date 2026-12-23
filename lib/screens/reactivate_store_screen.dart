import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/green_pill_button.dart';
import '../widgets/skeleton_shimmer.dart';

@Preview(name: 'Aktifkan Kembali Toko', size: Size(390, 844))
Widget previewReactivateStoreScreen() => MaterialApp(
  theme: AppTheme.light,
  home: const ReactivateStoreScreen(),
);

class ReactivateStoreScreen extends StatefulWidget {
  const ReactivateStoreScreen({super.key, this.storeName = 'lashes'});

  final String storeName;

  @override
  State<ReactivateStoreScreen> createState() => _ReactivateStoreScreenState();
}

class _ReactivateStoreScreenState extends State<ReactivateStoreScreen> {
  final _ktpCtrl = TextEditingController();
  final _businessTypeCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  String? _selectedStore;
  String? _fromThirdParty;
  String? _matchesRegistered;
  String? _operationMode;
  String? _locationChanged;
  bool _bankBookAttached = false;
  bool _statementAttached = false;
  bool _confirmAccurate = false;
  bool _confirmAssessment = false;
  bool? _helpful;
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 520), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ktpCtrl.dispose();
    _businessTypeCtrl.dispose();
    _hoursCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedStore == null ||
        _ktpCtrl.text.trim().length < 6 ||
        _businessTypeCtrl.text.trim().isEmpty ||
        _reasonCtrl.text.trim().length < 30 ||
        !_confirmAccurate ||
        !_confirmAssessment) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lengkapi kolom wajib (6 digit KTP, kendala min. 30 karakter, dan 2 centang pernyataan).',
          ),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Formulir pengaktifan kembali toko berhasil dikirim untuk ditinjau.',
        ),
      ),
    );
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
      title: const Text(
        'Bantuan',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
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
                  duration: const Duration(milliseconds: 240),
                  child: _loading
                      ? ListView(
                          key: const ValueKey('reactivate-skeleton'),
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                          children: [
                            const Text(
                              'Mengaktifkan kembali toko yang dinonaktifkan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const ShimmerScope(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SkeletonBox(height: 14),
                                  SizedBox(height: 10),
                                  SkeletonBox(width: 280, height: 14),
                                  SizedBox(height: 10),
                                  SkeletonBox(width: 210, height: 14),
                                  SizedBox(height: 22),
                                  SkeletonBox(height: 46, radius: 24),
                                  SizedBox(height: 22),
                                  SkeletonBox(height: 140, radius: 16),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView(
                          key: const ValueKey('reactivate-content'),
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                  children: [
                    const Text(
                      'Mengaktifkan kembali toko yang dinonaktifkan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _richBody(
                      'Jika Anda mendapatkan notifikasi penonaktifan, jangan khawatir, hal ini dilakukan sebagai langkah pencegahan untuk melindungi keamanan karena sistem kami mendeteksi adanya ',
                      'aktivitas yang tidak wajar',
                      ' di akun Anda.',
                      highlightColor: AppColors.alertRed,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Aktivitas tidak wajar yang dimaksud meliputi, namun tidak terbatas pada:',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _bullet(
                      'Gesek Tunai (Gestun)',
                      ' - praktik mencairkan saldo kartu kredit, dompet digital, maupun paylater seolah-olah pelanggan membeli produk',
                    ),
                    _bullet('Judi online', ''),
                    _bullet(
                      'Penipuan',
                      ' - transaksi palsu, pencucian uang, atau aktivitas lain yang dapat menyebabkan kerugian',
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Apa dampaknya jika toko saya dinonaktifkan?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Selama proses ini berlangsung, Anda mungkin akan mengalami beberapa kendala berikut:',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _bullet(
                      '',
                      'Tidak bisa menampilkan dan/atau menerima pembayaran QRIS',
                    ),
                    _bullet('', 'Tidak menerima pencairan saldo'),
                    _bullet(
                      '',
                      'Tidak bisa mengubah data toko/profil/karyawan',
                    ),
                    _bullet('', 'Tidak bisa membuat/mengikuti promo'),
                    _bullet(
                      '',
                      'Tidak bisa menugaskan karyawan di toko yang dinonaktifkan',
                    ),
                    _bullet(
                      '',
                      'Tidak bisa melakukan pemesanan GoPay Spiker dan QRIS cetak',
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Bagaimana cara mengaktifkan kembali toko saya?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _richBody(
                      'Silakan isi ',
                      'formulir di bawah ini',
                      ' dengan data-data yang dibutuhkan.',
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Catatan:',
                      style: TextStyle(fontSize: 13, color: AppColors.ink),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Salah satu dokumen yang perlu Anda lampirkan adalah surat pernyataan:',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: '1. ',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.ink,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                  text: 'KLIK DI SINI',
                                  style: const TextStyle(
                                    color: AppColors.keuanganGreen,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.keuanganGreen,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Template surat pernyataan siap diunduh.',
                                          ),
                                        ),
                                      );
                                    },
                                ),
                                const TextSpan(
                                  text: ' untuk download template-nya',
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            '2. Print, isi, dan tanda tangani',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.ink,
                              height: 1.5,
                            ),
                          ),
                          const Text(
                            '3. Foto dan upload dokumen di bawah ini',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.ink,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Setelah data-data dikirimkan, kami akan melakukan evaluasi yang didasari beragam faktor dan berdasarkan hasil evaluasi tersebut, toko Anda dapat diaktifkan kembali atau tidak.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _dropdownField(
                            label: 'Toko yang dinonaktifkan',
                            hint: 'Silakan pilih',
                            value: _selectedStore,
                            items: [widget.storeName],
                            onChanged: (v) =>
                                setState(() => _selectedStore = v),
                          ),
                          _textField(
                            label: '6 digit terakhir nomor KTP Pemilik usaha',
                            hint: 'Contoh: 690019',
                            controller: _ktpCtrl,
                            keyboardType: TextInputType.number,
                          ),
                          _textField(
                            label:
                                'Jenis usaha yang sedang Anda jalankan saat ini',
                            hint: 'Contoh: Makanan & minuman',
                            controller: _businessTypeCtrl,
                          ),
                          _dropdownField(
                            label:
                                'Apakah produk yang Anda jual berasal dari pihak ketiga?',
                            hint: 'Ya/Tidak',
                            value: _fromThirdParty,
                            items: const ['Ya', 'Tidak'],
                            onChanged: (v) =>
                                setState(() => _fromThirdParty = v),
                          ),
                          _dropdownField(
                            label:
                                'Apakah produk yang Anda jual sesuai dengan jenis usaha yang Anda pilih pada saat pendaftaran GoPay Merchant?',
                            hint: 'Ya/Tidak',
                            value: _matchesRegistered,
                            items: const ['Ya', 'Tidak'],
                            onChanged: (v) =>
                                setState(() => _matchesRegistered = v),
                          ),
                          _textField(
                            label: 'Mohon informasikan jam operasional usaha Anda',
                            hint: 'Contoh: 10.00 - 22.00',
                            controller: _hoursCtrl,
                          ),
                          _dropdownField(
                            label:
                                'Apakah usaha Anda dijalankan secara online atau offline?',
                            hint: 'Silakan pilih',
                            value: _operationMode,
                            items: const ['Online', 'Offline', 'Keduanya'],
                            onChanged: (v) =>
                                setState(() => _operationMode = v),
                          ),
                          _dropdownField(
                            label:
                                'Apakah terdapat perubahan lokasi usaha dari alamat yang pertama didaftarkan?',
                            hint: 'Silakan pilih',
                            value: _locationChanged,
                            items: const ['Ya', 'Tidak'],
                            onChanged: (v) =>
                                setState(() => _locationChanged = v),
                          ),
                          _uploadField(
                            label:
                                'Lampirkan foto buku tabungan atau screenshot mobile banking yang menampilkan detail rekening pencairan terdaftar di GoPay Merchant (nama bank, nama pemilik, dan nomor rekening)',
                            attached: _bankBookAttached,
                            onTap: () => setState(
                              () => _bankBookAttached = !_bankBookAttached,
                            ),
                          ),
                          _uploadField(
                            label:
                                'Lampirkan surat pernyataan (sesuai template yang bisa di-download di konten artikel dan telah ditandatangani Pemilik usaha)',
                            attached: _statementAttached,
                            onTap: () => setState(
                              () => _statementAttached = !_statementAttached,
                            ),
                          ),
                          _textField(
                            label: 'Ceritakan kendala yang Anda alami',
                            hint: 'Ceritakan dengan min. 30 karakter',
                            controller: _reasonCtrl,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 6),
                          _label('Mohon centang pernyataan di bawah ini:'),
                          const SizedBox(height: 8),
                          _statementCheck(
                            'Saya menyatakan bahwa seluruh informasi yang saya berikan adalah benar.',
                            _confirmAccurate,
                            (v) => setState(() => _confirmAccurate = v),
                          ),
                          const Divider(height: 16, color: AppColors.line),
                          _statementCheck(
                            'Saya memahami bahwa apabila terdapat ketidaklengkapan atau ketidaksesuaian data, hal tersebut dapat memengaruhi penilaian terkait pengaktifan kembali toko saya.',
                            _confirmAssessment,
                            (v) => setState(() => _confirmAssessment = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    GreenPillButton(
                      label: 'KIRIM',
                      fullWidth: true,
                      minimumSize: const Size(double.infinity, 46),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: .06),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Apakah artikel ini membantu?',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    _helpfulButton(
                      icon: Icons.thumb_up_rounded,
                      selected: _helpful == true,
                      activeColor: AppColors.keuanganGreen,
                      tooltip: 'Membantu',
                      onTap: () => setState(() => _helpful = true),
                    ),
                    const SizedBox(width: 8),
                    _helpfulButton(
                      icon: Icons.thumb_down_rounded,
                      selected: _helpful == false,
                      activeColor: AppColors.alertRed,
                      tooltip: 'Tidak membantu',
                      onTap: () => setState(() => _helpful = false),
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

  Widget _helpfulButton({
    required IconData icon,
    required bool selected,
    required Color activeColor,
    required String tooltip,
    required VoidCallback onTap,
  }) => Tooltip(
    message: tooltip,
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 38,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: selected ? activeColor : AppColors.helpBadgeDark,
        ),
      ),
    ),
  );

  Widget _richBody(
    String prefix,
    String bold,
    String suffix, {
    Color? highlightColor,
  }) => Text.rich(
    TextSpan(
      text: prefix,
      style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.ink),
      children: [
        TextSpan(
          text: bold,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: highlightColor ?? AppColors.ink,
          ),
        ),
        TextSpan(text: suffix),
      ],
    ),
  );

  Widget _bullet(String bold, String rest) => Padding(
    padding: const EdgeInsets.only(left: 10, bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6, right: 8),
          child: CircleAvatar(radius: 2.5, backgroundColor: AppColors.ink),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.ink,
              ),
              children: [
                if (bold.isNotEmpty)
                  TextSpan(
                    text: bold,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                TextSpan(text: rest),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _label(String text) => Text.rich(
    TextSpan(
      text: text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
        height: 1.35,
      ),
      children: const [
        TextSpan(
          text: ' *',
          style: TextStyle(color: AppColors.alertRed),
        ),
      ],
    ),
  );

  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 12.5,
              color: AppColors.subtlePlaceholder,
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.line),
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.line),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.keuanganGreen),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _dropdownField({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.subtlePlaceholder,
            ),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppColors.ink),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.line),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.line),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _uploadField({
    required String label,
    required bool attached,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 10),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    color: attached
                        ? AppColors.grossHalo
                        : AppColors.segmentTrack,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: attached
                          ? AppColors.keuanganGreen
                          : AppColors.line,
                    ),
                  ),
                  child: Icon(
                    attached ? Icons.check_circle_rounded : Icons.image_rounded,
                    size: 40,
                    color: attached
                        ? AppColors.keuanganGreen
                        : AppColors.subtlePlaceholder,
                  ),
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: attached
                          ? AppColors.actionGreenDark
                          : AppColors.keuanganGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: Icon(
                      attached ? Icons.edit_rounded : Icons.add_rounded,
                      size: 15,
                      color: AppColors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _statementCheck(
    String text,
    bool value,
    ValueChanged<bool> onChanged,
  ) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => onChanged(!value),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Checkbox(
          value: value,
          activeColor: AppColors.keuanganGreen,
          onChanged: (v) => onChanged(v ?? false),
        ),
      ],
    ),
  );
}
