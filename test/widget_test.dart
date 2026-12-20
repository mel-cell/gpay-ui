import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Beranda GoPay Merchant menampilkan elemen utama sesuai referensi', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Saldo tersedia'), findsOneWidget);
    expect(find.text('Cairkan'), findsOneWidget);
    expect(find.text('Belum ada transaksi hari ini'), findsOneWidget);
    expect(find.text('Perlu dicek'), findsOneWidget);
    expect(find.text('QRIS toko ini dinonaktifkan'), findsOneWidget);
    expect(find.text('Cek'), findsOneWidget);
    expect(find.text('Tagih via QRIS'), findsOneWidget);
    expect(find.text('Untuk usaha Anda'), findsOneWidget);

    await tester.tap(find.text('Cek'));
    await tester.pumpAndSettle();
    expect(find.text('Status QRIS Toko'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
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
