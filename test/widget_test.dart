import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Beranda GoPay Merchant menampilkan seluruh seksi dari atas sampai bawah', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Saldo tersedia'), findsOneWidget);
    expect(find.text('Cairkan'), findsOneWidget);
    expect(find.text('Belum ada transaksi hari ini'), findsOneWidget);
    expect(find.text('Perlu dicek'), findsOneWidget);
    expect(find.text('QRIS toko ini dinonaktifkan'), findsOneWidget);
    expect(find.text('Untuk usaha Anda'), findsOneWidget);
    expect(find.text('Kilas Balik 2026'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ada masukan untuk kami?'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Jualan online'), findsOneWidget);
    expect(find.text('Katalog produk'), findsOneWidget);
    expect(find.text('GoPay Agen'), findsOneWidget);
    expect(find.text('BPJS Kesehatan'), findsOneWidget);
    expect(find.text('Kelola toko'), findsOneWidget);
    expect(find.text('Cari menu lainnya di sini'), findsOneWidget);
    expect(find.text('Ada masukan untuk kami?'), findsOneWidget);
  });

  testWidgets('Navigasi mempertahankan Beranda, Keuangan lengkap, dan QRIS membuka aksi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Keuangan'));
    await tester.pump();
    // Skeleton loading shimmer muncul saat pertama kali membuka tab Keuangan
    expect(find.byKey(const ValueKey('keuangan-skeleton')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('lashes'), findsOneWidget);
    expect(find.text('Pendapatan'), findsOneWidget);
    expect(find.text('Pencairan'), findsOneWidget);
    expect(
      find.text('Pakeeet... ada sepucuk surat\ndari bapak direktur'),
      findsOneWidget,
    );
    expect(find.text('Pendapatan usaha'), findsOneWidget);
    expect(find.text('Jumat'), findsOneWidget);
    expect(find.text('18/12/2026'), findsOneWidget);
    expect(find.text('Pendapatan QRIS'), findsOneWidget);
    expect(find.text('Pendapatan kotor'), findsOneWidget);
    expect(find.text('Pembayaran QRIS'), findsOneWidget);
    expect(find.text('Potongan'), findsOneWidget);
    expect(find.text('MDR'), findsOneWidget);
    expect(find.text('Promo'), findsOneWidget);
    expect(find.text('Pendapatan bersih'), findsOneWidget);

    // Scroll ke bawah halaman Keuangan -> chip Semua/Merchant/Agen/GoPay & Aktivitas terakhir
    final keuanganScroll = find.descendant(
      of: find.byType(IndexedStack),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Belum ada aktivitas apa pun.'),
      200,
      scrollable: keuanganScroll.last,
    );
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Merchant'), findsOneWidget);
    expect(find.text('Agen'), findsOneWidget);
    expect(find.text('GoPay'), findsOneWidget);
    expect(find.text('Aktivitas terakhir'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);
    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('Belum ada aktivitas apa pun.'), findsOneWidget);

    // Header Keuangan & tab Pendapatan/Pencairan tetap sticky di atas saat di-scroll
    expect(find.text('Pendapatan'), findsOneWidget);
    expect(find.text('Pencairan'), findsOneWidget);

    // Navigasi tanggal mundur 1 hari -> Kamis 17/12/2026
    await tester.tap(find.bySemanticsLabel('Tanggal sebelumnya'));
    await tester.pump();
    expect(find.text('Kamis'), findsOneWidget);
    expect(find.text('17/12/2026'), findsOneWidget);

    // Beralih ke sub-tab Pencairan
    await tester.tap(find.text('Pencairan'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat pencairan'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pump();
    expect(find.text('Saldo tersedia'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bayar dengan QRIS'));
    await tester.pumpAndSettle();
    expect(find.text('Toko ini telah dinonaktifkan'), findsOneWidget);
    expect(find.text('Hubungi kami'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup QRIS'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo tersedia'), findsOneWidget);
  });
}
