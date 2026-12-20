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

  testWidgets('Navigasi mempertahankan Beranda dan QRIS membuka aksi', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Keuangan'));
    await tester.pump();
    expect(find.text('Ringkasan pemasukan dan pengeluaran'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pump();
    expect(find.text('Saldo tersedia'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bayar dengan QRIS'));
    await tester.pumpAndSettle();
    expect(find.text('Arahkan kamera ke kode QR untuk membayar.'), findsOneWidget);
  });
}
